# Skeptical Reviewer Archetypes & Probes

Pick the 2–3 archetypes matching your real audience (or combine specific probes when a reviewer spans archetypes). Always verify each probe against the live diff, tests, logs, or docs before assigning `FIX`, `DEFEND`, or `ALIGN`.

---

## 1. Systems & Data-Flow Architect

Focus: long-term coupling, source of truth, schema fit, maintenance drag, and clean ownership boundaries.

- **S1. Artifact form & invocation model:** *"Is this a deterministic script, a library, a skill, or an AI agent? Who invokes it, how often, and why does/doesn't it need an LLM?"*
- **S2. State persistence & source of truth:** *"Where does state live: DB, object storage, local file, or memory? What happens on restart, retry, or duplicate run?"*
- **S3. Static vs. runtime config & mid-flight drift:** *"What's hardcoded vs. snapshotted at start vs. read live? What breaks if an upstream config or schema changes mid-flight?"*
- **S4. Contract & schema compatibility:** *"Does this match the exact shared schema, constraints, and types downstream consumers expect, including array vs. singular shapes and strict validation?"*
- **S5. Maintenance burden & isolation:** *"When a neighboring repo or service changes next month, do we have to touch this too? Are changes isolated to one module or leaking into a central monolith?"*
- **S6. No throwaway parallel machinery:** *"Why build a standalone wrapper, DB, or tool when the real primitive already exists? Does this duplicate someone else's work?"*
- **S7. Boundary ownership:** *"Who owns writes, retries, notifications, and external side effects: caller or callee? Draw the exact call graph."*

---

## 2. Pragmatic Scope & Deliverable Lead

Focus: immediate utility, zero bloat, connectedness, owner sign-off, and surviving messy reality.

- **P1. Immediate value vs. bloat (YAGNI):** *"Is every new table, flag, field, or recovery path solving a real problem today, or is it speculative nice-to-have bloat?"*
- **P2. Concrete deliverable vs. prose:** *"Is there runnable code, a tested migration, or a template people can use right now, or just a doc?"*
- **P3. Sequencing & connectedness:** *"Was this built out of order or disconnected from neighboring changes? If intentionally left unwired to avoid rebase conflicts, what's the exact plug-in contract?"*
- **P4. Downstream owner sign-off:** *"Who does this impact, and have they actually reviewed and approved the interface?"*
- **P5. Live clarity (no hedging):** *"Walk me through how this works in 30 seconds without checking notes or blaming tooling."*
- **P6. Real-world messy edge cases:** *"What happens with non-standard repos, partial failures, external teams replying in chat instead of the tracker, flapping CI, closed PRs, or multi-week waits?"*

---

## 3. Production Risk & Ownership Manager

Focus: prod safety, evidence over guesses, team boundaries, ROI, and clear accountability.

- **M1. Evidence vs. hypothesis:** *"Did you verify this against raw prod logs, DB rows, or a failing reproduction test, or are we fixing a guess?"*
- **M2. Blast radius & rollback:** *"If this misbehaves in prod, what breaks, who notices first, how fast can we turn it off or revert, and is the migration backwards-compatible?"*
- **M3. Team scope & ownership:** *"Is this actually our repo/service to patch, or are we papering over another team's bug instead of handing them clean evidence?"*
- **M4. Prioritization & opportunity cost:** *"Why solve this now vs. a simpler stopgap or deferring it? What is the concrete measured impact (errors, alerts, hours saved)?"*
- **M5. Silent failures & observability:** *"If this stops working silently next Tuesday (expired token, paused job, empty query), how do we know without a user reporting it?"*
- **M6. Customer / financial / compliance stakes:** *"Could this double-charge, misreport revenue, leak PII/secrets, or trip a compliance control?"*

---

## 4. Staff Code & Security Reviewer

Focus: correctness under concurrency, security boundaries, test integrity, and minimal diffs.

- **C1. AuthN / AuthZ / isolation:** *"Are permissions checked on every API surface (web + token/key), are private resources hidden (404 rather than 403 leak), and are secrets redacted from logs and error messages?"*
- **C2. Concurrency, races & idempotency:** *"What happens if two workers, two cron ticks, or two users hit this at the same millisecond? Is there a clean structural guard (lease, generation token, or lock) instead of brittle conditionals?"*
- **C3. Untrusted input & injection:** *"Can untrusted filenames, titles, URLs, HTML, SQL, or transcripts trigger command injection, SSRF, XSS, or prompt injection?"*
- **C4. Test integrity & real failure proof:** *"Do the new tests fail without the fix? Do they exercise the real query, route, or retry loop instead of mocking away the bug?"*
- **C5. Diff minimalism:** *"Can we subtract state, flags, config, or helpers and get the same result with half the lines?"*
