# Explainer & Pushback Q&A Template

Use this structure when writing a full review/standup prep note under `~/dev/<project>/notes/<topic>-explainer-<YYYY-MM-DD>.md` (or `~/dev/notes/<topic>/<topic>-explainer-<YYYY-MM-DD>.md` when there is no project folder).

```markdown
# <Topic / PR> — Explainer & Q&A Guide

**Date:** YYYY-MM-DD  
**Target:** Repo, PR/doc URL + head SHA, and the specific reviewers/audience this prepares for.

---

## 0. 30-Second Spoken Summary (Standup / Live Call)

3–4 plain-English sentences you can say verbatim:
1. What it is and the concrete problem it solves.
2. How it fits into the surrounding system / neighboring work.
3. What is verified (tests, prod logs, live checks) and what was intentionally kept out of scope.

---

## 1. Explain Like I'm 5 (ELI5)

### The big picture
[2–3 sentence plain-English mental model of the surrounding system.]

### What `<this change>` does
[3–4 numbered steps: what it reads, what it decides/produces, what it mutates, and what it refuses to touch.]

---

## 2. Where It Fits

[Short ASCII flow diagram showing upstream callers, downstream consumers, persistence, and failure boundaries.]

### Impacted owners
| Area / System | Owner | Connection |
|---|---|---|
| ... | ... | ... |

---

## 3. How It Works Under the Hood

### Key files
| File | Role |
|---|---|
| ... | ... |

### Runtime & failure path
[Happy path + key guards/retries/rollback behavior.]

---

## 4. Pushback, Doubts & Questions Cheat Sheet

Group every predicted reviewer question with its verdict tag (`FIX`, `DEFEND`, or `ALIGN`) and reviewer lens:

### [FIX] (<Archetype/Reviewer>) "<Exact likely question>"
[Concrete small edit to make now, exact file/line, and why it closes the gap cleanly.]

### [DEFEND] (<Archetype/Reviewer>) "<Exact likely question>"
[2–3 sentence spoken answer backed by exact file paths, tests, measurements, or prior decisions.]

### [ALIGN] (<Archetype/Reviewer>) "<Exact cross-team question>"
[What the current change does today, what the open call is, who owns the decision, and one direct question to settle it.]
```
