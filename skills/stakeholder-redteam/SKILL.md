---
name: stakeholder-redteam
description: Predicts doubts, skeptical pushback, and live review or standup questions from technical and leadership reviewer archetypes (Systems & Data-Flow Architect, Pragmatic Scope Lead, Production Risk & Ownership Manager, Staff Code & Security Reviewer, or any reviewer's past comments) on any PR, ticket, RFC, spike, or demo; triages each doubt into FIX / DEFEND / ALIGN; and builds a 30-second spoken opener plus an optional ELI5 Q&A cheat sheet. Use when prepping any PR, doc, ticket, or standup for tough questions, stress-testing work against skeptical reviewers, or building a review defense across any project.
---

# Stakeholder Red-Team (Skeptical Reviewer Prep)

Stress-test a PR, branch, ticket, spike, RFC, or demo against the exact doubts and skeptical questions reviewers ask in code review, design walkthroughs, or standups, then separate real gaps (`FIX`) from things that are already right (`DEFEND`) and open team calls (`ALIGN`).

Works across **any** repository, language, or team.

## 1. Ground Everything in Live State First

Never predict or defend from memory or a title alone. Inspect the real artifact and its surroundings before running any lens:

- **Target work:** read the PR diff, changed files, and test results (`git diff origin/main...HEAD` or `gh pr view`), the ticket, or the RFC/design doc.
- **Surrounding context:** check recent commits, neighboring PRs, repo instructions (`AGENTS.md` / `CLAUDE.md`), and any open design threads that touch the same files or contracts.
- **Reviewer grounding (when a specific reviewer or team is named):** if the user names a specific reviewer or team for this session, inspect their recent PR review comments or design-doc feedback (if reachable) so the probes mirror their real recurring concerns rather than generic checklists.

## 2. Select Reviewer Lenses

Read [references/reviewer-archetypes.md](references/reviewer-archetypes.md) and pick the **2–3 lenses** that match the actual audience:

| Archetype | Typical audience | Core skepticism |
|---|---|---|
| **Systems & Data-Flow Architect** | Tech leads, platform architects | Invocation model, source of truth, state/drift, schema/contract fit, maintenance burden, ownership boundaries |
| **Pragmatic Scope & Deliverable Lead** | Delivery leads, product leads, EMs | YAGNI/bloat vs. immediate value, runnable deliverable vs. prose, sequencing, downstream sign-off, live clarity, messy real-world edge cases |
| **Production Risk & Ownership Manager** | Engineering managers, SRE/on-call owners | Blast radius & rollback, raw prod evidence vs. assumptions, team scope boundary, prioritization/ROI, silent failures, customer/financial impact |
| **Staff Code & Security Reviewer** | Staff engineers, AppSec, automated review bots | Auth/RBAC/isolation, concurrency/idempotency/races, untrusted input, backwards compatibility, test proof (fails without fix), diff minimalism |

Skip probes that genuinely do not apply. Focus on the **4–8 sharpest doubts** a skeptical listener in the room would actually raise, and verify each one against the live code/doc before assigning a verdict.

## 3. Triage Every Doubt (`FIX` / `DEFEND` / `ALIGN`)

| Tag | Meaning | Action |
|---|---|---|
| **`FIX`** | Real gap, bug, missing test/validation, unstated boundary, contract mismatch, or unnecessary bloat | Propose a small, scoped edit to code, tests, PR description, or doc. Apply directly if the user asks. |
| **`DEFEND`** | Implementation is already right per code, data, or settled rules; the doubt comes from a mental-model mismatch or missing context | Write a **2–3 sentence spoken answer** backed by exact file paths, line numbers, test counts, logs, or prior decisions. |
| **`ALIGN`** | Genuinely unsettled cross-team or architectural call where reasonable people disagree | Name the decision owner(s), state the current default, and draft one direct question to settle it. |

## 4. Produce the Deliverable

Choose the output shape that fits the request:

- **Default (review / standup prep):**
  1. **30-second spoken opener** — 3–4 plain-English sentences covering what it is, how it fits, what is proven, and what was intentionally kept out of scope.
  2. **Triage table (`FIX` / `DEFEND` / `ALIGN`)** — ordered by highest risk of derailing the review or standup.
  3. **Concrete fixes** — exact file/line edits for any `FIX` items (or apply now if asked).
  4. **Spoken defenses & alignment asks** — short, direct Q&A answers for `DEFEND` items and single-question asks for `ALIGN` items.
- **Full explainer / Q&A prep doc (when asked for a walkthrough or prep note):**
  - Follow [references/explainer-template.md](references/explainer-template.md) and save it locally outside tracked source control (e.g., an ignored `<repo>/notes/` folder).

## Rules

- **Verify before claiming:** every file path, schema field, test count, log row, and PR state cited in a defense must come from reading live state in the current session.
- **Subtract before adding:** never recommend bloating a diff with new flags, tables, or abstractions just to pre-empt a hypothetical objection. Prefer clean scoping plus a crisp `DEFEND` or `ALIGN` answer.
- **Separate private prep from outward messages:** keep private prep notes direct; if drafting an outward chat message, PR reply, or doc comment from any `ALIGN` / `DEFEND` item, review tone and show the draft before posting.
