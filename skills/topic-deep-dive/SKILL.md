---
name: topic-deep-dive
description: "Research any non-code, scientific, strategic, or general topic from primary sources (composing /deep-research for parallel multi-angle investigation), audit evidence quality, effect sizes, replication, and boundary conditions, apply findings against local memory and field-notes context, and optionally publish a sanitized field-notes PR. Use when asked to do a deep dive on a general/non-repo topic (e.g. learning science, psychology, health, finance, policy, management) or turn deep research into concrete personal takeaways and a field note."
---

# Topic Deep Dive

General-topic sibling of `tech-deep-dive` for non-code subjects (cognitive science, psychology, health, personal finance, economics, management, law/policy, productivity, history). Composes `/deep-research` for parallel multi-angle literature gathering, adds an evidence-skepticism audit, connects findings to actual local context and habits, and optionally ships a sanitized `field-notes` PR.

Use `tech-deep-dive` instead whenever the subject is a GitHub repo, library, framework, protocol, or developer tool whose source code, packages, security sinks, or telemetry can be cloned and audited.

## Phase 1: Scope & Multi-Angle Research (Compose `/deep-research`)

1. **Disambiguate scope & frames up front:** clarify overloaded terms, folk labels vs. scientific constructs (e.g., "learning styles" vs. dual coding vs. spatial visualization), and the concrete decision or question the research must answer.
2. **Keep tracked repos clean:** route all raw scratch notes and full narrative reports **outside** any git repository, under `~/dev/notes/deep-research/` (`research_notes/<title>/` and `reports/<title>.md`). Never let `/deep-research` dump `research_notes/` or `reports/` into `~/dev/field-notes` or another repo root.
3. **Run `/deep-research` when available:**
   - Read `~/.claude/skills/synced/*/deep-research/SKILL.md` (when present) and follow its coordinator workflow using `~/dev/notes/deep-research` as the working root.
   - Decompose the topic MECE into 3-5 parallel researcher tracks covering: (a) core mechanisms & models, (b) empirical effect sizes / quantitative data, (c) moderators, boundary conditions & failure modes ("when does X work vs. fail?"), (d) myths, counter-evidence & replication critiques, and (e) current applied workflows or recent developments.
   - Instruct every researcher to label **peer-reviewed vs. preprint vs. working paper vs. industry/pop claim**, record sample sizes and confidence intervals, and log missing/paywalled numbers under `Gaps` rather than estimating them.
4. **Fallback on harnesses without `/deep-research` (e.g., Codex):** run the same 3-5 parallel tracks via native subagents or batched web searches, writing structured notes (`Takeaway`, `Cited Findings` with inline URLs, `Inferences`, `Gaps`) into `~/dev/notes/deep-research/research_notes/<title>/`.

## Phase 2: Evidence Quality & Skepticism Audit

Before synthesizing or recommending action, audit the gathered notes using [references/evidence-checklist.md](references/evidence-checklist.md):

1. **Evidence tiering:** separate meta-analyses and pre-registered RCTs from quasi-experiments, cross-sectional surveys, un-peer-reviewed preprints, simulations, and pop summaries.
2. **Effect-size & denominator hygiene:** check control groups (no-activity vs. active baseline), lab-to-field shrinkage, heterogeneity (`I^2`), publication bias adjustments, and viral misquotes of primary papers.
3. **Moderators & boundary conditions:** extract the variables that flip outcomes (e.g., expertise reversal, feedback presence, timing/dose, domain structure) instead of reporting flat averages.
4. **Consensus vs. active debate vs. debunked myth:** steelman credible counter-studies and explicitly flag unresolved empirical gaps.

## Phase 3: Local Context & Personal Application (Read Everything First)

**Do not give generic advice when local context exists.** Batch-read relevant local files in one parallel turn:

1. **Shared memory & tracker:** read your local `MEMORY.md` (pulling relevant user/project memories on demand) and `~/dev/notes/now.md` when relevant.
2. **Relevant `field-notes`:** read `~/dev/field-notes/README.md` and any existing notes in `~/dev/field-notes/` touching the topic or related workflows.
3. **Map findings into four concrete buckets:**
   - **What to adopt or upgrade:** specific changes to existing habits, prompts, workflows, or decisions.
   - **What to stop or unlearn:** debunked myths, low-ROI routines, or hidden traps in current setups.
   - **How to test and calibrate:** behavioral probes, short self-experiments, or objective signals instead of self-report vibes.
   - **Private vs. public split:** note what belongs only in private local memory (`memory/*.md`) vs. what gets sanitized and published to `field-notes`.

## Phase 4: Save to `field-notes` & Visual Summary (When Requested)

1. **Update or create:** search `~/dev/field-notes/` for an existing note covering the topic first. If none exists, create `<area>/<topic>-<YYYY-MM-DD>.md` following [references/note-template.md](references/note-template.md) and `~/dev/field-notes/AGENTS.md`.
2. **Update the index in the same commit:** add one summary line to `~/dev/field-notes/README.md` under the matching area heading (creating a clean area folder like `learning/` if needed).
3. **Mandatory sanitization & prose gate:** zero employer names, internal URLs/tools/teams/coworkers, ticket IDs, secrets, or personal data; strip List A AI tells (no em-dash spam or hype words); state date researched and mark inferences/guesses explicitly.
4. **Visuals when data compares options:** if the synthesis compares effect sizes, crossover interactions, or decision loops (and `html_preview`/`html_render` are available), render a clean, theme-aware comparison chart inline after previewing it.
5. **Ship cleanly:** commit on a `docs/<topic>` branch (opening a PR when asked).

## References

- [references/evidence-checklist.md](references/evidence-checklist.md): evidence hierarchy, effect-size sanity checks, replication/moderator audit, and bias guardrails.
- [references/note-template.md](references/note-template.md): general-topic `field-notes` markdown template and pre-commit sanitization gate.
