# Tech Field Note Template

Use this structure for `field-notes/<area>/<topic>-<YYYY-MM-DD>.md`. Drop sections that have nothing real to say.

## Markdown Template

```markdown
# <Topic>: <short subtitle saying what it is>

Researched <YYYY-MM-DD> from [owner/repo](https://<forge>/owner/repo) at commit `<sha>` (<license>), forge metadata/issues/releases, official specs/docs, and third-party analyses. Versions, code findings, benchmark figures, and prices reflect what was observed on <YYYY-MM-DD>. Depth: source-only *(or state exactly what ran, and where)*. History boundary: `--depth 50` *(or how license/history was checked)*.

## Disambiguation *(when names collide)*

| Project | Maintainer | Site / Repo | License | What it is |
| --- | --- | --- | --- | --- |

## Origin, team, licensing and pricing

## Core architecture and key engineering decisions

## Ecosystem, package parity and platform coverage

## Benchmarks and critical reading

## Competitive comparison

## Claim-by-claim verification *(for talks, videos, or vendor launches)*

| Claim (quote + timestamp) | Claim date | Evidence checked | Evidence date | Result |
| --- | --- | --- | --- | --- |

Result is one of: holds, partly holds, does not hold, unverifiable as of <YYYY-MM-DD>.

## Source audit: security, telemetry, maintenance and open bugs (<YYYY-MM-DD>)

## Fit assessment (<YYYY-MM-DD>)

### Personal setups *(only where a real fit or constraint exists)*
### Enterprise setup *(only where a real fit or constraint exists)*
### Patterns worth borrowing without adopting
### Where to skip

## Practical verdict

**<Adopt now | Prototype with guardrails | Steal pattern only | Watch | Skip>.** One or two sentences on why, citing the claims above.

Would change if: <concrete release, fix, benchmark, or license change>.

## Sources
```

Verdict lines carry no unsourced percentages or multipliers. Mark any estimate as an estimate.

## Before committing

Run the shared publish gate in [../../source-research/references/field-notes-publish.md](../../source-research/references/field-notes-publish.md).
It runs `check-field-note <note.md>` plus the semantic identifying-combination check and the README index update.
