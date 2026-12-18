# General-Topic Field Note Template

Use this structure for `field-notes/<area>/<topic>-<YYYY-MM-DD>.md`. Drop sections that have nothing real to say.

## Markdown Template

```markdown
# <Topic>: <short subtitle stating the core finding>

Researched <YYYY-MM-DD> across <N> primary-source tracks. Each study below is labeled by publication status, study design, and whether the full text was read. Extrapolations to personal workflows are marked as inferences.

## Core mechanisms and models

## Evidence summary and boundary conditions

| Approach / factor | Publication status | Study design | Effect size (estimand, comparator, endpoint, follow-up) | Where it weakens, fails, or reverses |
| --- | --- | --- | --- | --- |

## Why outcomes diverge across people or contexts

## Myths vs the real mechanism underneath *(when folk beliefs collide with evidence)*

## Validated diagnostics vs weak proxies *(when self-assessment or measurement matters)*

## Applied workflow and setup changes (<YYYY-MM-DD>)

- What already holds up
- Traps or myths to stop
- Changes to adopt *(label any named tool or software `not audited` unless it got a tech audit pass)*
- Behavioral checks to see whether it works

## Practical verdict and open gaps

## Sources
```

## Before committing

Run the shared publish gate in [../../source-research/references/field-notes-publish.md](../../source-research/references/field-notes-publish.md).
It runs `check-field-note <note.md>` plus the semantic identifying-combination check and the README index update.
