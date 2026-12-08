# Field Note Template & Sanitization Gate

Use this structure when writing `~/dev/field-notes/<area>/<topic>-<YYYY-MM-DD>.md`.

## Markdown Template

```markdown
# <Topic>: <concise subtitle covering what it is>

Researched <YYYY-MM-DD> from [owner/repo](https://github.com/owner/repo) at commit `<sha>` (<license>), GitHub metadata/issues/releases, official specs/docs, and third-party analyses. All versions, code findings, benchmark figures, and prices below reflect what was observed on <YYYY-MM-DD>; packages were inspected in source rather than installed or executed locally *(or state exactly what was run)*.

## Disambiguation *(include whenever name collisions exist)*

| Project | Maintainer | Site / Repo | License | What it is |
| --- | --- | --- | --- | --- |

## Origin, team, licensing and pricing

## Core architecture & key engineering decisions

## Ecosystem, package parity and platform coverage

## Benchmarks and critical reading

## Competitive comparison

## Source audit: security, telemetry and open bugs (<YYYY-MM-DD>)

## Fit assessment and setup recommendations (<YYYY-MM-DD>)

Evaluated against personal projects, homelab hardware, and a locked-down enterprise engineering setup (corporate SSO, outbound proxy, internal LLM gateway, read-only BI/warehouse queries, internal HTML hub, and deterministic agent workflows).

### Personal setups
### Locked-down enterprise engineering setup
- Strong fits
- Required enterprise hardening checklist
- Patterns worth borrowing without adopting
- Where to skip

## Practical verdict

## Sources
```

## Pre-Commit Sanitization Gate (Mandatory for `field-notes`)

Run a quick check over the new/updated note and `README.md` before committing:

1. **Zero internal names or URLs:** no employer names, internal org/team names, internal hostnames/domains, internal repo paths, or ticket IDs.
2. **Zero personal data or secrets:** no coworkers' names, emails, tokens, keys, account IDs, or private local paths containing usernames/secrets.
3. **Index updated in the same commit:** one concise bullet line added under the right heading in `~/dev/field-notes/README.md`.
4. **Provenance explicit:** date, commit SHA (when cloned), whether anything was executed locally, and guesses explicitly marked as guesses.
5. **Clean prose:** no List A AI tells (em-dash spam, hype words like "delve/underscore/showcase/leverage/comprehensive/seamless/robust").
