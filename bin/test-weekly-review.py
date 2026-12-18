"""Offline weekly review checks. All three history inputs and HOME are synthetic."""
import datetime as dt
import json
import os
from pathlib import Path
import sqlite3
import subprocess
import sys
import tempfile
import unittest

BIN = Path(__file__).resolve().parent
NOW = dt.datetime.now(dt.timezone.utc).replace(microsecond=0)
NOTE = "You missed the tests for private@example.invalid at https://team.invalid/path"


class WeeklyReview(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.env = dict(os.environ, HOME=tmp.name)
        (self.root / "codex").mkdir()
        (self.root / "claude").mkdir()

    def session(self, name, text=NOTE, when=NOW):
        rows = [("user_message", "Start"), ("agent_message", "private output"), ("user_message", text)]
        path = self.root / "codex" / f"rollout-{name}.jsonl"
        path.write_text("".join(json.dumps({"type": "event_msg", "timestamp": when.isoformat(),
                        "payload": {"type": kind, "message": msg}}) + "\n" for kind, msg in rows))

    def t3(self, when=NOW):
        stamp = when.isoformat().replace("+00:00", "Z")
        with sqlite3.connect(self.root / "t3.sqlite") as db:
            self.addCleanup(db.close)
            db.executescript("""
            CREATE TABLE projection_projects(project_id, title);
            CREATE TABLE orchestration_v2_projection_threads(thread_id,project_id,default_provider,updated_at,deleted_at);
            CREATE TABLE orchestration_v2_projection_subagents(child_thread_id);
            CREATE TABLE orchestration_v2_projection_messages(thread_id,created_at,role,payload_json,search_text);
            INSERT INTO projection_projects VALUES('p','private-project');
            """)
            db.execute("INSERT INTO orchestration_v2_projection_threads VALUES('secret-thread','p','codex',?,NULL)", (stamp,))
            for n, (role, text) in enumerate([("user", "Start"), ("assistant", "Done"), ("user", NOTE+"!")]):
                at = (when - dt.timedelta(seconds=2-n)).isoformat().replace("+00:00", "Z")
                db.execute("INSERT INTO orchestration_v2_projection_messages VALUES('secret-thread',?,?,?,NULL)",
                           (at, role, json.dumps({"text": text})))

    def scan(self):
        raw = subprocess.check_output([BIN / "mine-sendbacks", "--weekly", "--days", "14", "--limit", "1",
                 "--codex-dir", "codex", "--claude-dir", "claude", "--t3-db", "t3.sqlite"],
                 cwd=self.root, env=self.env, text=True)
        for token in ("private", "secret", "invalid", "https", "missed", "user_text", "session_id"):
            self.assertNotIn(token, raw)
        return json.loads(raw)

    def test_repeat_survives_limit_and_short_id_collision(self):
        self.session("secret-a-123456789012")
        self.session("secret-b-123456789012")
        self.assertEqual(self.scan()["topics"]["testing"]["sessions"], 2)

    def test_mirror_is_one_session_even_at_minute_boundary(self):
        at = NOW.replace(second=0)
        self.session("secret", when=at-dt.timedelta(seconds=1))
        self.t3(at)
        report = self.scan()
        self.assertEqual(report["coverage"]["t3"]["status"], "ok")
        self.assertEqual(report["mirrors"], 1)
        self.assertNotIn("testing", report["topics"])

    def test_independent_apps_repeat(self):
        self.session("secret", when=NOW-dt.timedelta(days=1))
        self.t3()
        self.assertEqual(self.scan()["topics"]["testing"]["sessions"], 2)

    def test_one_mirror_cannot_consume_two_native_sessions(self):
        self.t3(NOW-dt.timedelta(minutes=1))
        self.session("first")
        self.session("second")
        report = self.scan()
        self.assertEqual(report["mirrors"], 1)
        self.assertEqual(report["topics"]["testing"]["sessions"], 2)

    def test_bad_source_does_not_hide_healthy_sources(self):
        self.session("secret")
        (self.root / "t3.sqlite").write_text("corrupt")
        (self.root / "claude").rmdir()
        coverage = self.scan()["coverage"]
        self.assertEqual(coverage["claude"]["status"], "missing")
        self.assertEqual(coverage["t3"]["status"], "error")
        self.assertEqual(coverage["codex"]["matches"], 1)

    def test_empty_partial_and_missing(self):
        (self.root / "codex/rollout-malformed.jsonl").write_text("{\n")
        coverage = self.scan()["coverage"]
        self.assertEqual(coverage["claude"]["status"], "empty")
        self.assertEqual(coverage["t3"]["status"], "missing")
        self.assertEqual(coverage["codex"]["status"], "partial")

    def test_deep_json_does_not_abort_weekly_scan(self):
        # A truncated record raises RecursionError on recursive decoders,
        # JSONDecodeError on decoders that can reach the end of this input.
        nested = "[" * (2 * sys.getrecursionlimit())
        self.session("valid")
        (self.root / "codex/rollout-deep.jsonl").write_text(nested)
        project = self.root / "claude/project"
        project.mkdir()
        (project / "deep.jsonl").write_text(nested)
        self.t3(NOW - dt.timedelta(days=1))
        with sqlite3.connect(self.root / "t3.sqlite") as db:
            self.addCleanup(db.close)
            db.execute("INSERT INTO orchestration_v2_projection_messages VALUES"
                       "('secret-thread',?,'user',?,NULL)", (NOW.isoformat(), nested))
        report = self.scan()
        for app in ("claude", "codex", "t3"):
            self.assertEqual(report["coverage"][app]["issues"], {"malformed": 1})
        self.assertEqual(report["topics"]["testing"]["sessions"], 2)

    def test_malformed_record_keeps_valid_turns_and_topics(self):
        self.session("one")
        self.session("two")
        path = self.root / "codex/rollout-one.jsonl"
        rows = path.read_text().splitlines()
        bad = json.loads(rows[-1])
        bad["timestamp"] = 42
        rows.insert(-1, json.dumps(bad))
        path.write_text("\n".join(rows))
        project = self.root / "claude/project"
        project.mkdir()
        (project / "one.jsonl").write_text("\n".join(json.dumps(dict(type=role, message=msg))
            for role, msg in [("user", {"content": "Start"}), ("assistant", {"content": "Done"}),
                              ("user", "private"), ("user", {"content": NOTE + " again"})]))
        self.t3(NOW - dt.timedelta(days=1))
        with sqlite3.connect(self.root / "t3.sqlite") as db:
            self.addCleanup(db.close)
            db.execute("INSERT INTO orchestration_v2_projection_messages VALUES('secret-thread',"
                       "'bad-date','user',NULL,'private')")
        report = self.scan()
        for app, count in (("claude", 1), ("codex", 2), ("t3", 1)):
            source = report["coverage"][app]
            self.assertEqual(source["status"], "partial")
            self.assertEqual(source["issues"], {"malformed": 1})
            self.assertEqual(source["matches"], count)
        self.assertEqual(report["topics"]["testing"]["sessions"], 4)

    def history(self, *args):
        return subprocess.run([BIN / "weekly-review-history", *args], cwd=self.root, env=self.env,
                              capture_output=True, text=True, check=True).stdout

    def test_private_history_survives_process_restart_and_partial_checks(self):
        self.assertEqual(json.loads(self.history("show"))["decisions"], {})
        self.history("record", "--checked", "codex", "--decision", "astra:watch:pricing")
        self.history("record", "--checked", "cursor")
        state = json.loads(self.history("show"))
        self.assertEqual(state["decisions"]["astra"]["trigger"], "pricing")
        self.assertEqual(set(state["last_checked"]), {"codex", "cursor"})
        file = self.root / ".local/state/weekly-ai-review/history.jsonl"
        self.assertEqual(file.stat().st_mode & 0o777, 0o600)
        self.assertEqual(file.parent.stat().st_mode & 0o777, 0o700)
        self.assertEqual(len(file.read_text().splitlines()), 2)

    def test_maintenance_and_workflow_can_both_qualify(self):
        self.history("record", "--decision", "example-review:trial:evidence",
                     "--maintenance", "example-pricing:propose:pricing")
        decisions = json.loads(self.history("show"))["decisions"]
        self.assertEqual(decisions["example-review"]["category"], "workflow")
        self.assertEqual(decisions["example-pricing"]["category"], "maintenance")
        for flag in ("--decision", "--maintenance"):
            with self.assertRaises(subprocess.CalledProcessError):
                self.history("record", flag, "a:propose:release", flag, "b:trial:access")

    def test_legacy_checkpoint_still_loads(self):
        root = self.root / ".local/state/weekly-ai-review"
        root.mkdir(parents=True, mode=0o700)
        (root / "history.jsonl").write_text(json.dumps(dict(
            date=NOW.date().isoformat(), checked=["cursor"], decisions=["example:propose:release"])) + "\n")
        state = json.loads(self.history("show"))
        self.assertEqual(state["decisions"]["example"]["category"], "legacy")
        self.assertIn("cursor", state["last_checked"])

    def test_public_history_directory_needs_explicit_repair(self):
        root = self.root / ".local/state/weekly-ai-review"
        root.mkdir(parents=True)
        root.chmod(0o755)
        for action in ("show", "record"):
            with self.assertRaises(subprocess.CalledProcessError) as failure:
                self.history(action)
            self.assertIn("chmod 700", failure.exception.stderr)
        self.assertFalse((root / "history.jsonl").exists())
        root.chmod(0o700)
        self.history("record", "--checked", "cursor")
        self.assertIn("cursor", json.loads(self.history("show"))["last_checked"])

    def test_window_resumes_from_last_success_even_after_missed_weeks(self):
        self.history("record", "--checked", "claude")
        file = self.root / ".local/state/weekly-ai-review/history.jsonl"
        old = NOW.date() - dt.timedelta(days=30)
        row = json.loads(file.read_text())
        row["date"] = old.isoformat()
        file.write_text(json.dumps(row) + "\n")
        self.history("record", "--checked", "cursor")
        start = json.loads(self.history("show"))["search_from"]
        self.assertEqual(start["claude"], (old - dt.timedelta(days=1)).isoformat())
        self.assertEqual(start["t3"], (old - dt.timedelta(days=14)).isoformat())
        with self.assertRaises(subprocess.CalledProcessError):
            self.history("record", "--decision", "private@example.invalid:watch:pricing")
        self.assertEqual(len(file.read_text().splitlines()), 2)


if __name__ == "__main__":
    unittest.main()
