# alex-skills

These are the agent skills, hooks, CLI helpers, and engineering guidelines I use
every day in Claude Code, Codex, and Cursor. Some of the skills use
[T3 Code](https://github.com/pingdotgg/t3code) features when they're available
and fall back to native tools when they aren't.

It started as a fork of [tstack](https://github.com/t3dotgg/tstack). My checkout
lives at `~/Dev/alex-skills`.

## Skills

| Skill | Say | What it does |
|---|---|---|
| `full-send` | "full send" | Takes a change all the way to a merged PR with nobody watching: proves it, reviews it, files it, babysits it, merges it. |
| `full-stop` | "full stop" | Same as `full-send`, but stops when the PR is ready for me to merge. |
| `council` | "council" | Gets a review from three models from different providers and loops until they agree. |
| `sol-loop` | "sol loop" | Reviews a change with GPT Sol in a loop until both agents agree. |
| `file-pr` | "file a PR" | Files a short PR that leads with the problem, not a list of changes. |
| `file-issue` | "file an issue" | Turns a task I explain into a GitHub issue that's quick to read: a plain title, a short summary and a checklist of what done means. |
| `takeover` | "take over" | Finishes someone else's PR, branch or agent thread and keeps their credit. |
| `babysit-pr` | "babysit" | Watches a PR through CI and review bots and fixes the real findings. |
| `modernize` | "modernize" | Rebases an old PR and decides whether it should still exist. |
| `design-critique` | "design review" | Has Opus and Sol critique a screen, component or flow like senior product designers, then merges their findings into one ranked report. |
| `mockups` | "make mockups" | Turns inspiration into four options to pick from, then a draft, a critique and a final mockup. Works for websites, app screens and app icons, and finds inspiration on the web if I don't have any. |
| `brainstorming` | "let's design X" | Works out intent, requirements and design before building something new. |
| `writing-plans` | "write the plan" | Turns a spec into a task-by-task plan where each task can go to a subagent or a Codex job. |
| `engineering-investigation` | "investigate" | Writes an evidence-backed investigation report where every claim is labelled Proven, Derived, Hypothesis or Unknown. |
| `qa-tester` | "QA this" | Tests an app or PR like a QA engineer: a test plan, a run through it and a bug report. |
| `voice-rewrite` | "de-AI this" | Rewrites a draft so it stops reading like AI, or so it sounds like me with `/as-alex`. |
| `handoff` | "handoff" | Starts a new T3 Code thread with a handoff capsule, or writes the capsule to a file for another tool. |
| `fan-out` | "fan out" | Splits a plan or a list of fixes across parallel subagents in one session, one worktree and one self-contained brief each. Add "full send" or "full stop" and this session takes each task's PR to merged or ready. |
| `stakeholder-redteam` | "red-team this for review/standup" | Stress-tests any PR, ticket, RFC, or demo against skeptical reviewer archetypes, triages each doubt into `FIX` / `DEFEND` / `ALIGN`, and builds a 30-second spoken opener plus an optional Q&A cheat sheet. |
| `tech-deep-dive` | "deep dive on <repo/tool>" | Researches a GitHub repo, tool, framework, or protocol from primary sources (shallow-cloning source, auditing security, telemetry, benchmarks, and pricing), checks fit against local context, and optionally opens a sanitized `field-notes` PR. |
| `topic-deep-dive` | "deep dive on <topic>" | Checks primary sources, study design and scope before drawing a conclusion. |
| `source-research` | "research this across sources" | Collects evidence by question and checks the claims behind the verdict against the original sources. |
| `youtube-rabbit-hole` | "go down a YouTube rabbit hole" | Surveys related videos, then hands timestamped claims to a research skill for verification. |
| `anti-slop-motion` | "prepare a scroll video" | Plans motion and checks rendered output with local video tools. |
| `repo-test-guide` | "how do I test this repo?" | Finds local commands, CI jobs and preview options before a change. |
| `recording-to-skill` | "turn this walkthrough into a skill" | Converts a redacted local walkthrough into steps and acceptance checks. |
| `mine-sendbacks` | "mine chats for skills" | Mines local Claude Code, Codex, and T3 Code transcripts via `mine-sendbacks` for recurring human corrections, clusters by root cause, and triages into minimal rules, deterministic guards, or skills. |
| `leaving-pr-comments` | (automatic) | Formats comments an agent posts on my behalf. |

Some skills call others:

- `full-send` uses `sol-loop`, `file-pr` and `babysit-pr`, and asks before
  switching to `council` if Sol is unavailable.
- `full-stop` uses `full-send`.
- `mockups` uses `design-critique`.
- `takeover` uses `modernize`, `file-pr`, `babysit-pr` and `leaving-pr-comments`.
- `file-pr`, `babysit-pr` and `modernize` use `leaving-pr-comments`.
- `brainstorming` hands off to `writing-plans` and offers `mockups` for visual questions.
- `fan-out` uses `writing-plans` when the work has no plan file yet, and pairs
  with `full-send` or `full-stop` when I ask for one (subagents implement and
  prove in parallel while the parent session runs `sol-loop`, `file-pr`,
  `babysit-pr` and merges).
- `qa-tester` can use `council` to review its test plan.
- Both deep dives use `source-research` for gathering, claim verification and optional publishing.
- `youtube-rabbit-hole` pauses after the survey so you can pick which claims to check.

`brainstorming` and `writing-plans` started as trimmed versions of the
[superpowers](https://github.com/obra/superpowers) skills with the same names.
If you also use the superpowers plugin, check which copy your client selects.
Plugin settings, credentials and schedules stay local to each machine.

## Guidelines

[`guidelines/`](guidelines) is how I work:

- [`AGENTS.md`](guidelines/AGENTS.md) has the rules every agent gets:
  engineering principles, scope, evidence, delegation, git and writing.
- [`how-i-work.md`](guidelines/how-i-work.md) is the process behind those
  rules and which skill I use at each step.

## How it's wired up on my machines

Nothing gets copied over. Everything links back to this repo so a `git pull`
updates Claude Code, Codex, and Cursor at once. [`install.sh`](install.sh) does
all of the linking below in one go. Run it again after adding a skill or
changing the guidelines.

**Skills** are symlinked one folder at a time into `~/.claude/skills` and
`~/.codex/skills` (Cursor auto-discovers `~/.claude/skills`). Skills that only
live on one machine sit next to them as normal folders.

```bash
cd ~/Dev/alex-skills
for h in ~/.claude/skills ~/.codex/skills; do
  mkdir -p "$h"
  for s in skills/*/; do
    ln -sfn "$PWD/${s%/}" "$h/$(basename "$s")"
  done
done
ln -sfn "$PWD/commands/as-alex.md" ~/.claude/commands/as-alex.md
```

`install.sh` runs this loop. If a skill is already there as a copied
folder you'll need to delete it first since `ln` won't replace a real directory.

**Cursor.** If `~/.cursor` exists, the installer links the [local plugin](cursor-plugin)
under `~/.cursor/plugins/local/alex-global`. It points Cursor to the shared guidelines
and provides `/as-alex`. Existing plugins at that path stay untouched. Check the
plugin in Cursor after reloading. The installer leaves marketplace plugins alone.
For reference, my optional plugins include Frontend Design and Superpowers in
both clients, GitHub and Playwright in Claude Code, and Firecrawl in Codex.

**Claude Code rules.** `~/.claude/CLAUDE.md` imports the guidelines, then adds
the rules that are only mine:

```markdown
# Global Rules

@~/Dev/alex-skills/guidelines/AGENTS.md

The sections below are personal to this machine. Where they differ from the
guidelines, they win.

## Git
## Cloudflare
```

**Codex rules.** Codex can't import files so `~/.codex/AGENTS.md` gets built
from the guidelines plus my personal sections in `~/.codex/AGENTS.personal.md`.
`install.sh` rebuilds it, so rerun it whenever the guidelines change:

```bash
cat ~/Dev/alex-skills/guidelines/AGENTS.md ~/.codex/AGENTS.personal.md > ~/.codex/AGENTS.md
```

**Push guard.** [`hooks/pre-push`](hooks/pre-push) refuses any push to `main`
or `master`, so the branch-and-PR rule holds even on repos where GitHub can't
enforce branch protection. `install.sh` sets it globally with
`git config --global core.hooksPath ~/Dev/alex-skills/hooks`. That setting makes git
ignore `.git/hooks`, so the script runs a repo's own `pre-push` after its
check. Other hook types in `.git/hooks` won't run while it's set, and a repo
that sets its own `core.hooksPath` (husky does) skips the guard.

**Secrets guard.** [`claude-hooks/protect-secrets.sh`](claude-hooks/protect-secrets.sh)
is a cross-harness `PreToolUse` / `preToolUse` hook for Claude Code, Codex, and
Cursor. It blocks reads and edits of `.env` files (the `.env.example` kind are
fine), anything in `~/.secrets/` or a `secrets/` folder, and plain force pushes
across file tools, `apply_patch`, and shell commands. `install.sh` links it to
`~/.claude/hooks/`. It needs `jq`, and it runs in Claude Code once
`~/.claude/settings.json` has this:

```json
"hooks": {
  "PreToolUse": [
    {
      "matcher": "Bash|Read|Edit|Write|NotebookEdit|Grep",
      "hooks": [{ "type": "command", "command": "$HOME/.claude/hooks/protect-secrets.sh" }]
    }
  ]
}
```

Use [`bin/with-secret`](bin/with-secret) (`with-secret NAME -- cmd`) when a
command needs a key from `~/.secrets/env` without exposing the file or printing
the value. Table tests live in `claude-hooks/test-protect-secrets.sh`.

**Laws guard.** [`claude-hooks/protect-laws.sh`](claude-hooks/protect-laws.sh)
plus [`claude-hooks/protect-laws-bash.py`](claude-hooks/protect-laws-bash.py)
keep agents from editing the property tests they are checked against (`tests/laws/`
and `LAWS.bend`) as well as live hook and harness configs (`~/.claude/hooks/`,
`~/.claude/settings*.json`, `~/.codex/hooks.json`, `~/.codex/config.toml`,
`~/.cursor/hooks*`, and this repo's `claude-hooks/` and `hooks/`). File tools
and `apply_patch` are blocked outright; shell commands are parsed so reading and
running laws is fine while writes, redirects, inline scripts, and destructive
git commands block. To change a law yourself, start that session with
`ALLOW_LAW_EDITS=1`; an agent can't set it from its own shell. `install.sh`
links both files to `~/.claude/hooks/`, and Claude Code runs the guard once its
command sits beside the secrets guard:

```json
"hooks": [
  { "type": "command", "command": "$HOME/.claude/hooks/protect-secrets.sh" },
  { "type": "command", "command": "$HOME/.claude/hooks/protect-laws.sh" }
]
```

Codex runs both guards via [`codex-hooks/hooks.json`](codex-hooks/hooks.json)
(linked to `~/.codex/hooks.json` by `install.sh`). Codex skips a hook until you
trust it, and skips it again whenever its definition changes, so after
installing or changing it run `codex`, open `/hooks` and trust it.

Cursor runs both guards via [`cursor-hooks/hooks.json`](cursor-hooks/hooks.json).
`install.sh` links it to `~/.cursor/hooks.json` if that file doesn't already
exist (otherwise merge the two `preToolUse` entries into your existing file).

Table tests live in `claude-hooks/protect-laws.test.sh`; run it with
`sh claude-hooks/protect-laws.test.sh`.

**CLI helpers (`bin/`).** `install.sh` links these into `~/.local/bin/`:

- [`bin/prove-red-green`](bin/prove-red-green): temporarily reverts changed
  production files to `<base>` while keeping tests at their current state,
  requires the test command to fail (red), restores exact bytes, and requires it
  to pass (green). Use `--sabotage manifest.json` to check that tests catch
  each planted fault. Only use trusted manifests in a disposable checkout.
  Self-test: `sh bin/test-prove-red-green.sh`.
- [`bin/check-agent-diff`](bin/check-agent-diff): fast (<1s) pre-PR gate that
  catches unauthorized `tests/laws/` or `LAWS.bend` edits, added test-skipping
  or lint-disable markers, snapshot echo assertions, silent broad Python
  `except` fallbacks, Bend drift, deleted tests, Rust suppressions and
  `REVIEW.md` changes. `--review-context` reads rules from the base revision
  and selects checks by changed path. Self-test:
  `sh bin/test-check-agent-diff.sh`.
- [`bin/mine-sendbacks`](bin/mine-sendbacks): zero-dependency Python CLI that
  extracts human follow-up corrections from local Claude Code, Codex, and T3
  Code (`statev2.sqlite`, read-only) logs with secret redaction and bounded
  output. Self-test: `sh bin/test-mine-sendbacks.sh`.
- [`bin/check-field-note`](bin/check-field-note) checks the note and README
  entry before publishing. Set up a private `~/.config/field-notes/denylist.txt`
  with one term per line. Include local ticket patterns such as
  `re:\bDEMO-[0-9]+\b` to catch bare IDs. Use `--draft` while writing. Publication checks fail
  if the list is missing or empty. Self-test: `sh bin/test-check-field-note.sh`.
- [`bin/weekly-review-history`](bin/weekly-review-history) keeps public candidate
  names, decisions and source coverage in `~/.local/state/weekly-ai-review/`.
  Run `weekly-review-history show` before checking for changes. Record only
  sources you checked, for example `weekly-review-history record --checked codex
  cursor --decision example-tool:trial:evidence`. Use `--maintenance` for a
  separate maintenance item. Self-test: `python3 bin/test-weekly-review.py`.
- [`bin/rea-sandbox`](bin/rea-sandbox): runs pinned `rea-agents` one-off CLI
  inspections inside an ephemeral `--network=none --read-only --cap-drop=ALL`
  Docker/OrbStack container with secret-path refusals. Self-test:
  `sh bin/test-rea-sandbox.sh`.
- [`bin/with-secret`](bin/with-secret): injects named keys from `~/.secrets/env`
  into a command's environment and redacts their values from stdout and stderr.
  Self-test: `sh bin/test-with-secret.sh`.

**Weekly reviews.** Run `mine-sendbacks --weekly --days 14` for per-app coverage
and fixed topic counts across at least two sessions. It groups likely copies
across apps within two minutes. Treat those counts as leads. If coverage is
partial, report the gap. Never substitute interactive mode, which includes
excerpts. Propose at most one workflow trial and one maintenance change, each
with a test, pass condition and rollback. Wait for approval before adoption.

**Voice profile.** `/as-alex` needs `~/.claude/voice-profile.md`. It holds real
messages, so it stays out of this repo. `~/.codex/voice-profile.md` is a
symlink to it.
[`references/voice-profile-template.md`](skills/voice-rewrite/references/voice-profile-template.md)
shows how to build one.

The links point at whatever branch the checkout is on, so if I'm editing a skill
on a branch that's the version both harnesses run until I switch back.

## What the skills need

- An authenticated [GitHub CLI](https://cli.github.com) (`gh`).
- `python3` for `babysit-pr`'s `pr-wait` script, `protect-laws-bash.py`,
  `bin/` verification/mining helpers, and `engineering-investigation`'s report
  validator. `pr-wait` runs on macOS and Linux, not Windows.
- `jq` for `protect-secrets.sh` and `protect-laws.sh`, and `perl` for
  `with-secret` output redaction.
- `youtube-rabbit-hole` uses a separately installed `streamkeep` CLI with
  YouTube search, `info` and `transcribe --no-whisper`, plus `jq`. Without that
  CLI, use the deep dives directly on supplied transcripts.
- `anti-slop-motion` uses `ffmpeg` and `ffprobe`. Run
  `skills/anti-slop-motion/scripts/test_video_prep.sh` for a synthetic smoke test.
- Structured Sol CLI reviews need schema support and jq 1.7 or newer. Test
  with `sh skills/sol-loop/scripts/test-review.sh`. Other routes use text.
- Docker or OrbStack if you use `bin/rea-sandbox`.
- `council`, `sol-loop` and `design-critique` need subagents on other
  providers' models. T3 Code does this with `delegate_task`. Otherwise you
  need a harness that can run those models.
- `mockups` puts mockups on a claude.ai Design canvas when the
  claude-artifacts connector is available and writes local HTML files either
  way. A browser tool lets it screenshot the draft for review, and web search
  plus a browser tool let it find inspiration.
- `qa-tester` uses the Playwright MCP for web apps and falls back to manual
  steps without it.
- `voice-rewrite`'s de-AI mode works without a voice profile. Only `/as-alex`
  needs one.

## Using these yourself

Clone the repo and run the same linking loop from your checkout. Then copy
`guidelines/AGENTS.md` into your own `~/.claude/CLAUDE.md` or
`~/.codex/AGENTS.md` and edit it. It's written for how I work so treat it as a
starting point. `/as-alex` is built around my voice too, so you'll want to
build your own profile for it.

## License

[MIT](LICENSE)
