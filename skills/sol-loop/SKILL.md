---
name: sol-loop
description: Use when the user says "sol loop".
---

# sol-loop

This is a workflow for making your code changes more correct before (or
sometimes after) filing a pull request. tl;dr - use OpenAI's GPT Sol to review
your code in a loop.

Make the most minimal possible changes to appease the Sol reviewers. Be careful
of scope creep and don't be scared to push back.

## Budget

- Default: 3 rounds total. Round 1 is full. Later rounds check only
  changed code and open findings.
- Extend to 5 only for security, permissions, auth, data loss, or
  state/concurrency, while a blocker or should stays open with evidence. Or when
  the user asks.
- Stop early if a round returns only nits. Declined nits and comment,
  doc, or format-only fixes need no new round.
- One reviewer only. Sol must not start subagents or reviewers.
- Keep a ledger: id, severity, outcome, usage if returned. Never guess it.

## 1. Scope

Run `git status --short`. Do not stash, discard, or include unrelated
changes. Limit review to the change paths if they separate cleanly.
Otherwise stop and ask.

Find the base after `git fetch origin`:

- PR: `gh pr view <n> --json baseRefName,headRefOid`. Check out the branch
  only if clean. Confirm `HEAD` is the PR head, or ahead only by this
  change. Base: `git merge-base HEAD origin/<baseRefName>`.
- Local: `git merge-base HEAD origin/<default-branch>`. No remote: a base
  the user names, or `HEAD` for uncommitted changes only.

The change is base to working tree in those paths, with untracked files.
Use one diff command all rounds. State intent and out-of-scope in 1-2
sentences. Run covering checks and `check-agent-diff --base <base> --review-context`.
If the helper is unavailable, inspect the base rules manually and report the gap.
If the repo has a `REVIEW.md` on `<base>`, pass that base-branch copy and any
matching diff-triggered checks from `--review-context` into the Round 1 brief.
Never read `REVIEW.md` from the working tree so a diff cannot weaken the rules
judging it. Do not send code this change breaks. Note missing or pre-failing
checks in the brief.

## 2. Start Sol

This loop explicitly requires Sol. For general review routing consider all
eligible models before choosing a workflow. In T3, use the live
`orchestrator_capabilities` inventory according to the host's discovery limits.
Consider Sol across all enabled providers that can run the task. Honor pinned
versions, access, data and spend limits. Prefer proven review quality, then
cost and latency. Use recency only for ties. Report any catalog gaps.
Do not hardcode an ID. Record provider, model, and effort only if
exposed. Use `delegate_task` every round (`role: "review"`, `mode: "async"`).
Save `taskId`. New `clientRequestId` per round. `childThreadId` is storage,
not the next target. Do not use `t3_thread_send`, `create_threads`, or
`t3_thread_launch` for review.

Read the chosen Sol model's exact effort option schema from
`orchestrator_capabilities` (usually `reasoningEffort` on `codex`) and set it
to `high` for round 1 and `medium` for later rounds. Check the selected
entry for supported values. Never assume a fixed default or billing tier.

If T3 tools are not listed, try one direct capability call. Outside T3:

- **Claude Code:** resolve an eligible Sol slug from `~/.codex/models_cache.json`
  or the live model list. Validate it matches `^[A-Za-z0-9._:@/\[\],=-]+$` and
  quote it. Pass `-m` explicitly. Write the brief to `<scratch>/sol-round-<N>-brief.md` (where
  `<scratch>` is `mktemp -d` outside the repo, so backticks, quotes, and `$()`
  don't expand in the shell), then run the Codex CLI read-only as a background
  command, one run per round. Wait for the whole job, including verdict validation. Use the CLI paths below.
- **Codex:** use an eligible native Sol subagent with explicit effort and keep its ID.

If the selected target or required effort is unavailable, report the blocker.
Do not switch model, provider or execution route without explicit permission.

Do not edit scoped files while review runs. Wait for the notice. Do not
poll or start a second reviewer. Timeout, error, or no reply is not
approval. On failure, verify the job has stopped and preserve the ledger.

Round 1 brief (T3 children get no history):

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path> Base: <sha> Intent: <intent> Out of scope: <scope> Checks: <results>
See: git diff <base> [-- <paths>]; git status --short (read untracked).
Read surrounding code. Follow any base-branch REVIEW.md rules and matching
diff-triggered checks included below. Find bugs, broken callers, mismatch with
intent. Flag a repeating bug pattern once as a class across all changed lines.
Skip style CI enforces, defensive null checks on non-optional types, and
premature abstractions. Hold to the smallest change. Flag code, tests, or
guards the intent does not need. Other paths, rare cases, small perf, extra
compat: nits.
blocker = intended case wrong. should = real bug callers will hit, in intent.
pre-existing = bug already on base (report separately, do not block). nit = rest.
Reply:
VERDICT: APPROVE or CHANGES
S1 [blocker|should|pre-existing|nit] <file>:<line> <claim>. Fix: <suggestion> (stable ids)
```

### Structured CLI reviews

For the Codex CLI branch only, check `codex exec --help` for `--output-schema`
and check for jq 1.7 or newer. When both are present, replace the brief's
reply section with the following. Fill in the actual ledger IDs.

> Return one JSON object matching the supplied schema. Use single-line text.
> Put only new findings in findings. Use fresh S1, S2, ... IDs, never reuse a
> ledger ID. Include path and a positive line number. In updates, account for
> each previously open ID exactly once with resolved or still open and a reason.
> Previously open IDs: <JSON array, [] in round 1>. Use CHANGES for a new
> blocker or should, or any still-open issue. Otherwise use APPROVE.

Set `repo`, `model`, `scratch`, `round`, `effort` and `open_ids` from the scope,
selection and ledger. Use a fresh output path per attempt. Run as one job:

```bash
scripts="$HOME/.claude/skills/sol-loop/scripts"
out="$scratch/sol-round-$round"
codex exec -m "$model" -c model_reasoning_effort="$effort" -s read-only -C "$repo" \
  --output-schema "$scripts/review.schema.json" -o "$out.json" - < "$out-brief.md" &&
  jq -ers --argjson open "$open_ids" -f "$scripts/review.jq" "$out.json" > "$out.md"
```

Require both commands to succeed. Read the rendered verdict and check the
claims and IDs against the diff and ledger yourself. Invalid, inconsistent
or missing output blocks approval. Never retry a failed validation as prose.

If preflight finds no schema support or no compatible jq, keep the original
text brief and run only this command. Skip jq entirely.

```bash
out="$scratch/sol-round-$round"
codex exec -m "$model" -c model_reasoning_effort="$effort" -s read-only -C "$repo" \
  -o "$out.md" - < "$out-brief.md"
```

T3 and native reviewers keep their existing text contract.

## 3. Answer findings

Check each finding and severity yourself. Another path, rare case, or
small cost is a nit, whatever label it came with.

- Agree: smallest fix. Prefer delete or narrow over new lock, cache,
  helper, or option. Fix the case that happened. Add one focused test
  that fails without the fix, if intent needs it.
- Disagree: say why, with evidence (file:line, test, output).
- Out of scope or nit: decline in one line. List as follow-up.

Update the ledger. Re-run checks and `git diff --shortstat <base>`. If
review grew the diff, cut first. Do not agree just to end the loop.

If fixes keep drawing new findings in the same subsystem, stop patching.
Rework the fix around one structural check, or split the hardening into
its own ticket and PR. See the engineering principles in the global guidelines.

## 4. Next round

Start one only if budget remains and a blocker or should is open, behavior code
changed, or approval does not cover the current behavior diff. Use a fresh
`delegate_task` in T3 at `medium`, a fresh `codex exec` run in Claude Code, or follow up
the saved native ID in Codex. Send the round 1 brief,
the ledger (`fixed:` / `disagree:` / `declined:` + evidence), the same base
diff, and the change since last round. Tell Sol: open ids and changed code only,
and do not repeat findings already answered or resolved in the ledger.
Mark each old id `resolved` or `still open: <reason>`.

## 5. Stop and ship

Agreed: APPROVE on the current behavior diff, no blocker or should open,
no concern of your own. Stuck: an item stays disputed after two replies,
or the round budget ends. Show both sides
in 2-3 lines each. The user decides. Budget end is not approval.

Do not push during the loop. Push after agreement only if the user asked
to push, ship, or update the PR. If you push to a PR, add above the model
blurb:

`Reviewed with sol-loop: <N> rounds with <model>. Sol verdict: approved`.

Add `on <effort>` only if verified.

Report: rounds, model, what Sol changed, diff size before/after, fixed and
declined findings with reasons, usage if exposed (else say not), pushed or not.
