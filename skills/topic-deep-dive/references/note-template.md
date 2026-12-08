# General-Topic Field Note Template & Sanitization Gate

Use this structure when writing `~/dev/field-notes/<area>/<topic>-<YYYY-MM-DD>.md`.

## Markdown Template

```markdown
# <Topic>: <concise subtitle covering core finding>

Researched <YYYY-MM-DD> across <N> primary-source tracks covering peer-reviewed meta-analyses, randomized trials, and recent <year> studies. Peer-reviewed findings are separated from preprints, working papers, and simulations throughout; inferences and extrapolations to personal workflows are labeled explicitly.

## Core mechanisms and models

## Evidence summary and boundary conditions

| Approach / Factor | Mechanism | Empirical effect size (`g` / `d` / `r`) | Where it weakens, fails, or reverses |
| --- | --- | --- | --- |

## Why outcomes diverge across people or contexts

## Myths vs. underlying real mechanisms *(when folk beliefs collide with evidence)*

## Validated diagnostics vs. weak proxies *(when self-assessment or measurement matters)*

## Applied workflow and setup upgrades (<YYYY-MM-DD>)

- What already holds up in current setups
- Hidden traps or myths to stop
- Concrete upgrades to adopt
- Behavioral checks to verify it works

## Practical verdict and open gaps

## Sources
```

## Pre-Commit Sanitization Gate (Mandatory for `field-notes`)

Verify both the new/updated note and `README.md` before committing:

1. **Zero internal names or URLs:** no employer names, internal org/team names, internal hostnames/domains, internal repo paths, or ticket IDs.
2. **Zero personal data or secrets:** no coworkers' names, personal account IDs, emails, private doc URLs, tokens, or local paths containing usernames.
3. **Index updated in the same commit:** one concise bullet line added under the matching area heading in `~/dev/field-notes/README.md`.
4. **Provenance & epistemic honesty:** exact date researched, peer-reviewed vs. preprint/working-paper labels intact, paywalled/missing numbers logged as gaps, and extrapolations marked as inferences or guesses.
5. **Clean prose:** strip List A AI tells (no em-dash `—` spam or hype words like "delve/underscore/showcase/leverage/crucial/comprehensive/seamless/robust").
