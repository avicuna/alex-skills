# Standalone report (`--report` only)

Narrative report mode. Runs only when `source-research` is invoked directly with `--report`. Never run it during a `tech-deep-dive` or `topic-deep-dive` run, or anything headed for `field-notes`: those skills write their own note from the substrate, and a report first would mean synthesizing twice.

## Inputs

Write from the audited substrate, in this order of trust:

1. Claim records with verifier verdicts (see [claim-record.md](claim-record.md)).
2. Researcher track notes under `$HOME/Dev/notes/deep-research/research_notes/<slug>/`.

Do not go back to search results or memory to add claims that skipped the audit. If something new is needed, run another track and verify it.

## Output

- Path: `$HOME/Dev/notes/deep-research/reports/<slug>.md`, same slug as the notes folder.
- First lines: title, `Checked: YYYY-MM-DD`, the execution path line from the fan-out, and the notes folder path.

## Shape

Use whatever form fits the material. Crisp prose for reasoning, bullets for lists of findings, comparison tables for options side by side. A suggested outline:

1. **Answer.** The short answer to the question, with its confidence.
2. **What the evidence shows.** Verdict-driving claims, each citing its claim ID and primary source.
3. **Where it is weak or contested.** Conflicts, scope limits, failed replications.
4. **Open Gaps.** Claims downgraded to `Unknown`, paywalled numbers, unresolved questions.
5. **Leads.** Secondary sources worth chasing.
6. **Sources.** Primary sources with locators.

## Rules

- **Keep calibrated uncertainty.** Say how sure the evidence lets you be: "one RCT, n=48, not replicated" is information. Do not strip hedges to sound confident, and do not add hedges the evidence does not call for. The old "avoid hedging" rule is rejected.
- **Primary sources only for empirical claims.** No inline citations to secondary blogs, news stories, or aggregators for an effect size, study result, or benchmark. Those go in the Leads section only, marked as leads.
- **Date-scoped claims.** Prices, versions, and "current" anything carry the date checked.
- **No invented numbers.** A missing number stays missing and is listed in Open Gaps.
- **Strip List A AI tells** per [../../voice-rewrite/references/ai-tells.md](../../voice-rewrite/references/ai-tells.md): hype vocabulary, em-dash habit, empty connectives, rule-of-three padding, trailing participial commentary.
- **No AI attribution** lines in the report.
