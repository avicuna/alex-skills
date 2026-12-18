---
name: topic-deep-dive
description: "Research a non-code, scientific, strategic, or general topic from primary sources by composing source-research for parallel structured tracks, audit evidence on separate axes (publication status, study design, source provenance) before synthesis, verify the verdict-driving claims, apply findings against bounded local memory and field-notes context, and optionally publish a sanitized field-notes PR. Use when asked to deep dive a general or non-repo topic (learning science, psychology, health, finance, policy, management) or turn research into concrete personal takeaways and a field note."
---

# Topic Deep Dive

General-topic sibling of `tech-deep-dive` for subjects like cognitive science, psychology, health, personal finance, economics, management, law and policy, and history. Use `tech-deep-dive` when the subject is a repo, library, protocol, or developer tool whose source can be cloned and audited.

## Phase 1: Scope & Gather

1. **Frame the decision.** Write the concrete question the research must answer, plus a null or counter-hypothesis ("this has no effect against an active control"). Untangle folk labels from scientific constructs (e.g. "learning styles" vs dual coding vs spatial ability).
2. **Compose [../source-research/SKILL.md](../source-research/SKILL.md) in gather-only mode.** Structured tracks go to `$HOME/Dev/notes/deep-research/research_notes/<slug>/`, outside every git repo. No narrative report writer on this path; verification runs once in Phase 2 after auditing.
   - Typical tracks: mechanisms and models; effect sizes; moderators and failure modes; counter-evidence and replication critiques; current applied practice.
   - Fan-out and the researcher brief follow [../source-research/references/research-fanout.md](../source-research/references/research-fanout.md).
   - Announce the execution path before starting: parallel tracks (and via which tool) or sequential fallback.
3. **Talks and viral claims** (a podcast quote, a launch-day number) go through [../source-research/references/audit-claims.md](../source-research/references/audit-claims.md).

## Phase 2: Evidence Audit & Claim Verification (before synthesis)

Do not draft conclusions until this phase is done.

1. **Audit the structured notes** with [references/evidence-checklist.md](references/evidence-checklist.md):
   - Record three axes separately for every load-bearing study: publication status, study design, source provenance.
   - Keep the comparator, endpoint, follow-up length, and estimand (between-arm vs within-arm) attached to every effect size.
   - Scope absence claims ("no RCTs exist") to the exact date and the searches run.
2. **Claim records.** Write 5 to 10 records for the claims that drive the verdict and run the one-pass fresh-context primary-source verifier in [../source-research/references/claim-record.md](../source-research/references/claim-record.md). It is there to catch retraction reasons that drifted, secondary relays cited as if they were the primary, and causal jumps the study design cannot carry.
3. **Hybrid claims.** If the applied section names installable software, tools, or repos, either run a quick [../tech-deep-dive/references/audit-checklist.md](../tech-deep-dive/references/audit-checklist.md) pass on each, or label them `not audited` in the note.
4. Use `council` only for a contested interpretation that would flip the verdict.

## Phase 3: Bounded Local Context & Personal Application

Follow [../source-research/references/field-notes-publish.md](../source-research/references/field-notes-publish.md) for the bounded read (memory index, `field-notes` README, targeted `rg`) and the private vs public split. Then map findings into the buckets that apply, skipping any with nothing real in them:

- **Adopt or upgrade:** specific changes to habits, prompts, workflows, or decisions.
- **Stop or unlearn:** debunked myths, low-return routines, hidden traps.
- **Test and calibrate:** behavioral probes, short self-experiments, objective signals over self-report.
- **Private vs public:** what stays in local memory vs what gets sanitized and published.

Mark every extrapolation from study population to personal setup as an inference.

## Phase 4: Publish When Requested

Skip this phase unless asked to save or publish. Then:

1. Draft with [references/note-template.md](references/note-template.md).
2. Hand sanitization, `check-field-note <note.md>` (`--draft` while drafting), the semantic identifying-combination check, the README index line, and the branch + PR flow to [../source-research/references/field-notes-publish.md](../source-research/references/field-notes-publish.md).
3. **Optional visual summary.** When the synthesis compares effect sizes or decision paths, render a small theme-aware chart with whatever HTML preview tool is available. Label the evidence tier (publication status and design) on every plotted series. Skip it if nothing compares.
4. Mention `/preview <path>` once in chat.

## References

- [references/evidence-checklist.md](references/evidence-checklist.md): three-axis evidence audit, effect-size hygiene, moderators, consensus vs debate.
- [references/note-template.md](references/note-template.md): general-topic `field-notes` note structure.
- [../source-research/SKILL.md](../source-research/SKILL.md): shared research engine ([research-fanout.md](../source-research/references/research-fanout.md), [claim-record.md](../source-research/references/claim-record.md), [audit-claims.md](../source-research/references/audit-claims.md), [field-notes-publish.md](../source-research/references/field-notes-publish.md)).
