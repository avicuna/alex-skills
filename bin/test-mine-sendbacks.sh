#!/bin/sh
# Self-test for mine-sendbacks across Claude/Codex/T3 parsing, noise filtering,
# send-back cue detection, secret scrubbing, and bounded JSON output.
set -eu
TOOL="$(cd "$(dirname "$0")" && pwd)/mine-sendbacks"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/claude/proj-alpha" "$tmp/codex/2026/12/07"

python3 - "$tmp" <<'PY'
import datetime as dt, json, pathlib, sqlite3, sys

root = pathlib.Path(sys.argv[1])
now = dt.datetime.now(dt.timezone.utc)
t0 = (now - dt.timedelta(hours=2)).strftime("%Y-%m-%dT%H:%M:%SZ")
t1 = (now - dt.timedelta(hours=1, minutes=50)).strftime("%Y-%m-%dT%H:%M:%SZ")
t2 = (now - dt.timedelta(hours=1, minutes=40)).strftime("%Y-%m-%dT%H:%M:%SZ")
t3 = (now - dt.timedelta(hours=1, minutes=30)).strftime("%Y-%m-%dT%H:%M:%SZ")

# Split low-entropy synthetic tokens so secret scanners never flag this test file.
fake_gl = "glpat-" + "a" * 24
fake_ant = "sk-ant-" + "b" * 24

claude_rows = [
    # Automated noise that must be ignored
    {"type": "user", "timestamp": t0, "cwd": "/tmp/app-one", "promptSource": "system", "turnOrigin": "task_notification",
     "message": {"content": "<task-notification> background job done </task-notification>"}},
    {"type": "user", "timestamp": t0, "cwd": "/tmp/app-one", "isSidechain": True,
     "message": {"content": "No, wrong subagent output"}},
    {"type": "user", "timestamp": t0, "cwd": "/tmp/app-one", "turnOrigin": "sdk", "promptSource": "sdk",
     "message": {"content": '[T3 Code: the agent in T3 thread "abc"] Fix this'}},
    # Turn 0 human prompt (not a send-back)
    {"type": "user", "timestamp": t0, "cwd": "/tmp/app-one", "turnOrigin": "human", "promptSource": "typed",
     "message": {"content": "Build the health check script"}},
    {"type": "assistant", "timestamp": t0, "message": {"content": [{"type": "text", "text": "Added script and pushed to main with " + fake_gl}]}},
    # Compaction continuation (must be ignored)
    {"type": "user", "timestamp": t1, "cwd": "/tmp/app-one", "turnOrigin": "human",
     "message": {"content": "This session is being continued from a previous conversation that ran out of context."}},
    # Tool result (must be ignored)
    {"type": "user", "timestamp": t1, "cwd": "/tmp/app-one",
     "message": {"content": [{"type": "tool_result", "content": "ok"}]}},
    # Real human send-back with secret that must be scrubbed
    {"type": "user", "timestamp": t2, "cwd": "/tmp/app-one", "turnOrigin": "human", "promptSource": "typed",
     "message": {"content": "No, don't push directly and you missed the test for " + fake_ant}},
    # Benign follow-up (should only show under --all-followups)
    {"type": "assistant", "timestamp": t2, "message": {"content": [{"type": "text", "text": "Fixed and added tests."}]}},
    {"type": "user", "timestamp": t3, "cwd": "/tmp/app-one", "turnOrigin": "human", "promptSource": "typed",
     "message": {"content": "Looks good, ship it"}},
]
with (root / "claude/proj-alpha/sess-11111111.jsonl").open("w") as f:
    for r in claude_rows:
        f.write(json.dumps(r) + "\n")

codex_rows = [
    {"type": "session_meta", "timestamp": t0, "payload": {"cwd": "/tmp/codex-svc", "source": "cli"}},
    {"type": "response_item", "timestamp": t0, "payload": {"type": "message", "role": "user",
     "content": [{"type": "input_text", "text": "# AGENTS.md instructions\nrules here"}]}},
    {"type": "response_item", "timestamp": t0, "payload": {"type": "message", "role": "user",
     "content": [{"type": "input_text", "text": "Add pagination to list endpoints"}]}},
    {"type": "response_item", "timestamp": t1, "payload": {"type": "message", "role": "assistant",
     "content": [{"type": "output_text", "text": "Added cursor pagination with verbose logging."}]}},
    # Duplicate user turn across event_msg + response_item must only count once
    {"type": "event_msg", "timestamp": t2, "payload": {"type": "user_message", "message": "Too verbose, make it shorter instead"}},
    {"type": "response_item", "timestamp": t2, "payload": {"type": "message", "role": "user",
     "content": [{"type": "input_text", "text": "Too verbose, make it shorter instead"}]}},
]
with (root / "codex/2026/12/07/rollout-2026-12-07-abc123456789.jsonl").open("w") as f:
    for r in codex_rows:
        f.write(json.dumps(r) + "\n")

# T3 Code statev2.sqlite fixture (top-level human thread + child subagent thread to exclude)
con = sqlite3.connect(str(root / "t3.sqlite"))
con.executescript("""
CREATE TABLE projection_projects (project_id TEXT, title TEXT);
CREATE TABLE orchestration_v2_projection_threads (
    thread_id TEXT, project_id TEXT, title TEXT, default_provider TEXT, updated_at TEXT, deleted_at TEXT
);
CREATE TABLE orchestration_v2_projection_subagents (child_thread_id TEXT);
CREATE TABLE orchestration_v2_projection_messages (
    message_id TEXT, thread_id TEXT, role TEXT, created_at TEXT, payload_json TEXT, search_text TEXT
);
""")
con.execute("INSERT INTO projection_projects VALUES ('p1', 'demo-app')")
con.execute("INSERT INTO orchestration_v2_projection_threads VALUES ('t-main', 'p1', 'Main', 'cursor', ?, NULL)", (t3,))
con.execute("INSERT INTO orchestration_v2_projection_threads VALUES ('t-child', 'p1', 'Child', 'codex', ?, NULL)", (t3,))
con.execute("INSERT INTO orchestration_v2_projection_subagents VALUES ('t-child')")
t3_msgs = [
    ("m1", "t-main", "user", t0, json.dumps({"createdBy": "user", "creationSource": "web", "text": "Build briefing CLI"}), None),
    ("m2", "t-main", "assistant", t1, json.dumps({"createdBy": "agent", "text": "Created a bash script to post"}), None),
    ("m3", "t-main", "user", t1, json.dumps({"createdBy": "agent", "notification": True, "text": "No, wrong worker failed"}), None),
    ("m4", "t-main", "user", t2, json.dumps({"createdBy": "user", "creationSource": "web", "text": "[Assistant quote](t3-citation://v1/abc/def?text=foo) Rather than a script, make a proper CLI"}), None),
    ("m5", "t-child", "user", t0, json.dumps({"createdBy": "user", "text": "Initial"}), None),
    ("m6", "t-child", "assistant", t1, json.dumps({"createdBy": "agent", "text": "Done"}), None),
    ("m7", "t-child", "user", t2, json.dumps({"createdBy": "user", "text": "No, wrong child output"}), None),
]
con.executemany("INSERT INTO orchestration_v2_projection_messages VALUES (?, ?, ?, ?, ?, ?)", t3_msgs)
con.commit()
con.close()
PY

# 1. Default cue mode finds exact 3 real send-backs (1 Claude, 1 Codex, 1 T3) and scrubs secrets
OUT=$("$TOOL" --days 7 --json --claude-dir "$tmp/claude" --codex-dir "$tmp/codex" --t3-db "$tmp/t3.sqlite")
python3 - "$OUT" <<'PY'
import json, sys
data = json.loads(sys.argv[1])
assert data["summary"]["sendbacks_matched"] == 3, data["summary"]
items = data["items"]
assert len(items) == 3
harnesses = {it["harness"] for it in items}
assert harnesses == {"claude", "codex", "t3/cursor"}, harnesses
blob = json.dumps(data)
assert "glpat-" not in blob, "GitLab token leaked"
assert "sk-ant-" not in blob, "Anthropic token leaked"
assert "[REDACTED:GL_TOKEN]" in blob
assert "[REDACTED:API_KEY]" in blob
claude_it = next(it for it in items if it["harness"] == "claude")
assert "correction" in claude_it["cues"] and "constraint" in claude_it["cues"]
codex_it = next(it for it in items if it["harness"] == "codex")
assert "rework" in codex_it["cues"] and codex_it["project"] == "codex-svc"
t3_it = next(it for it in items if it["harness"] == "t3/cursor")
assert t3_it["project"] == "demo-app" and "constraint" in t3_it["cues"]
assert "t3-citation://" not in t3_it["user_text"] and "proper CLI" in t3_it["user_text"]
PY

# 2. --all-followups includes benign follow-up ("Looks good, ship it")
OUT_ALL=$("$TOOL" --days 7 --all-followups --json --claude-dir "$tmp/claude" --codex-dir "$tmp/codex" --t3-db "$tmp/t3.sqlite")
python3 - "$OUT_ALL" <<'PY'
import json, sys
data = json.loads(sys.argv[1])
assert data["summary"]["sendbacks_matched"] == 4, data["summary"]
PY

# 3. --project filter narrows cleanly
OUT_PROJ=$("$TOOL" --days 7 --project codex-svc --json --claude-dir "$tmp/claude" --codex-dir "$tmp/codex" --t3-db "$tmp/t3.sqlite")
python3 - "$OUT_PROJ" <<'PY'
import json, sys
data = json.loads(sys.argv[1])
assert data["summary"]["sendbacks_matched"] == 1
assert data["items"][0]["project"] == "codex-svc"
PY

# 4. Invalid --days exits non-zero
if "$TOOL" --days 0 >/dev/null 2>&1; then
  echo "FAIL: --days 0 should fail" >&2
  exit 1
fi

echo "mine-sendbacks: 4/4 scenarios passed"
