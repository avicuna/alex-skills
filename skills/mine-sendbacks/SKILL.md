---
name: mine-sendbacks
description: "Mine local Claude Code, Codex, and T3 Code transcripts for human follow-up corrections ('what did I have to send back?'), cluster recurring friction by root cause, and propose minimal rules, deterministic guards, or skills. Use when asked to mine chats for skills, audit recurring AI mistakes, find automation candidates from past sessions, or run /mine-sendbacks."
---

# Mine Send-Backs (Transcript Friction Audit)

This interactive workflow includes excerpts. For a scheduled weekly AI workflow review,
use only the configured aggregate command with `--weekly`. If it is unavailable,
report the coverage gap. Never substitute the interactive command below.

Find what keeps needing human rework across recent Claude Code, Codex, and T3 Code sessions, then turn only the real recurring patterns into minimal rules, deterministic guards, or skills.

Focus on **rework and corrections** ("what did I have to send back?"), not raw frequency ("what did I use AI for?"). If the agent already gets a task right on the first try, it does not need a new skill.

## 1. Extract Bounded Evidence First

Run the local deterministic extractor (never grep raw JSONL transcripts by hand or load megabytes of history into context):

```bash
mine-sendbacks --days 14 --json
```

Useful flags:
- `--days N` (default `14`; use `30` for a broader monthly sweep)
- `--project <substr>` to scope to one repo (e.g. `api`, `frontend`, `cli`)
- `--limit N` (default `40`) to cap context size
- `--all-followups` if cue filtering missed softer redirections in a specific project

The CLI already strips subagent sidechains, compaction continuations, task notifications, skill re-invocations, automated T3/council prompts, and secret-shaped tokens.

## 2. Cluster by Root Cause

Group the returned send-backs into **3-7 concrete failure themes** rather than listing every turn. For each cluster, record:
- **Count and date span** (e.g. 4 send-backs across 3 sessions, Nov 28 to Dec 6)
- **Representative scrubbed quotes** (1-2 short quotes + project name)
- **Root cause:** missing repo/tool rule, weak verification gate, missing repeatable recipe, or noisy prompt/context

Drop one-off typos, simple follow-up steering ("do step 2 next"), and problems already fixed by a recent rule or hook. Check your global `AGENTS.md`, `~/Dev/alex-skills/README.md`, and the target repo's `AGENTS.md` before proposing anything that already exists.

## 3. Triage with Subtract-First Discipline

Assign each surviving cluster to the **lightest layer that actually holds**:

| Bucket | When to pick it | Target |
| --- | --- | --- |
| **`RULE`** | Clear behavioral miss that a single concrete sentence prevents | 1 line in global `AGENTS.md` or `<repo>/AGENTS.md` |
| **`GUARD`** | Prose rule exists (or would be ignored under pressure) and can be checked mechanically | `check-agent-diff`, a `PreToolUse` hook, a CI script, or a `tests/laws/` property law |
| **`SKILL`** | Multi-step recurring workflow (3+ steps, specific tool/API order, domain traps) that keeps failing the same way | New or updated skill in `~/Dev/alex-skills/skills/<name>/SKILL.md` |
| **`SKIP`** | One-off edge case, ambiguous one-time preference, or already solved | No change |

## 4. Present the Proposal Before Editing

Output a short table (`Cluster | Count | Evidence | Bucket | Proposed Minimal Change`) plus the exact 1-3 top recommendations.

**Do not edit `AGENTS.md`, hooks, or skills automatically without confirmation** unless the user explicitly asked you to apply the top fixes right away. When applying a new skill or `bin/` helper in `~/Dev/alex-skills`, put it on a branch, add a test, and re-run `~/Dev/alex-skills/install.sh`.
