---
name: tech-deep-dive
description: "Research a tool, framework, GitHub repo, protocol, or technology from primary sources (shallow-cloning repos, auditing code, security, telemetry, benchmarks, and pricing), assess concrete fit against personal and work setups using local memory and field-notes context, and publish a sanitized note + PR in field-notes. Use when asked to do a deep dive on a repo/tool/topic, evaluate whether a new technology fits your setups, or add a researched technology breakdown to field-notes."
---

# Tech Deep Dive

End-to-end research workflow for evaluating any GitHub repo, framework, protocol, or technical topic from primary sources, auditing real code and trade-offs instead of marketing copy, checking fit against actual personal and work setups, and optionally shipping a sanitized `field-notes` PR.

## Phase 1: Disambiguate & Gather Primary Sources (Batch in Parallel)

Never rely on web summaries alone when primary code or specs are reachable.

1. **Disambiguate collisions up front:** check for same-name or similar-name projects, standards groups, or forks. Build a short disambiguation table if any overlap exists.
2. **Shallow-clone public repos locally:** if a GitHub/Git repo URL is given or discovered, run `git clone --depth 50 <url> /tmp/<slug>-research` plus `gh repo view`, `gh release list`, and `gh issue list --limit 30` in one shell call. Inspect actual `package.json` / `Package.swift` / `Cargo.toml` versions, formal specs, docs, pricing files, benchmark data files, and recent commits.
3. **Run targeted web searches in parallel:**
   - Company background, founders, funding, timeline, and open-core / commercial pricing model.
   - Independent critiques, Hacker News / Reddit / blog teardowns, and third-party benchmark reviews.
   - Direct competitors and adjacent protocol layers (transport vs payload vs execution model).

## Phase 2: Code, Security, Telemetry & Benchmark Audit

Go past the README. Use [references/audit-checklist.md](references/audit-checklist.md) and check at least:

1. **Package & platform parity:** verify actual dependency versions in every workspace package manifest (catch platforms stuck on older major/minor cores even when the README claims cross-platform support).
2. **Security sinks in source:** grep the runtime for `window.open`, `dangerouslySetInnerHTML`, `iframe`/`sandbox`, `eval`/`Function`, URL scheme checks, prototype/property indexing (`__proto__`/`constructor`), and data-exfiltration paths (e.g., read-only private data combined with outbound image/URL/iframe requests).
3. **Default telemetry & install scripts:** inspect `postinstall` hooks, CLI analytics, and phone-home endpoints; note exact opt-out env vars (`*_TELEMETRY_DISABLED`, `DO_NOT_TRACK`).
4. **Benchmark skepticism:** inspect raw benchmark files when committed; separate vendor-selected catalogs, structural validity vs task success, prompt-cacheable input tokens vs uncached output tokens, and synthetic vs wall-clock latency.
5. **Open bugs & sharp edges:** pull the top 20–30 open issues and recent releases to surface real failure modes, breaking upgrades, and CLI/test footguns.
6. **Clean up:** delete `/tmp/<slug>-research` once verification is complete.

## Phase 3: Full-Context Fit Assessment (Read Everything First)

**Do not judge fit from memory or a partial sample of notes.** Before recommending or ruling out a tool for personal or work setups, read ALL relevant local context in one parallel batch:

1. **Shared memory & tracker:** read your local `MEMORY.md` (pulling relevant project memories on demand) and active work tracker (`~/dev/notes/now.md`, if present).
2. **Full `field-notes` scan:** read `~/dev/field-notes/README.md` first, then read **every** existing note in `~/dev/field-notes/` whose domain touches the candidate (homelab, local-first apps, macOS/Swift apps, token economics, property laws / bug-proofing, knowledge architecture, CI / security / sandboxed iframes, production agents, local LLM hardware limits, prior competing tool evaluations).
3. **Map findings explicitly into four buckets:**
   - **Personal fits** (named personal projects, hardware/RAM/toolchain limits, concrete integration path).
   - **Work / enterprise fits** (hardening checklist: internal LLM gateway, proxy/telemetry opt-outs, security patches, observability against silent failures, prompt-cache stability, property laws to guard invariants).
   - **Patterns worth stealing** even without adopting the tool.
   - **Explicit skips** (where existing deterministic, static, or local-first setups are better).

## Phase 4: Save to `field-notes` & Open a PR (When Requested)

1. **Update or create:** search `~/dev/field-notes/` for an existing note on the topic first. If none exists, create `<area>/<topic>-<YYYY-MM-DD>.md` following [references/note-template.md](references/note-template.md) and `~/dev/field-notes/AGENTS.md`.
2. **Update the index in the same commit:** add one summary line to `~/dev/field-notes/README.md` under the matching area heading.
3. **Provenance & honesty:** state exact date observed, commit SHA (if cloned), and whether packages were inspected in source only or installed/run locally. Mark estimates or guesses as guesses.
4. **Mandatory sanitization gate before committing to `field-notes`:**
   - Verify **zero** employer names, internal hostnames/URLs, internal tool/team/coworker names, ticket IDs, secrets, or personal data.
   - Phrase work recommendations as a generic "locked-down enterprise engineering setup" (corporate SSO, outbound proxy, internal LLM gateway, read-only BI/warehouse queries, internal HTML hub, deterministic agent/chat workflows).
   - Strip List A AI tells (no em-dash spam, banned hype words, or unrequested AI attribution).
5. **Ship the PR:** create a `docs/<topic>` branch, commit note + `README.md` together, and open the PR (`gh pr create` or T3 Code `pull_request_create`).

## References

- [references/audit-checklist.md](references/audit-checklist.md): concrete source-code, security, telemetry, and benchmark verification checklist.
- [references/note-template.md](references/note-template.md): `field-notes` markdown template and pre-commit sanitization gate.
