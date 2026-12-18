# Claim records and fresh-context verification

Claim records exist for the few claims a verdict stands on. They keep the evidence axes separate and give a fresh verifier a concrete list to check.

## Scope

Write records for the **5-10 verdict-driving claims** only, or for all of them when there are fewer. A claim is verdict-driving when the recommendation, rating, or "use it / skip it" call would change if it turned out false.

Routine background (dates, definitions, uncontested facts) stays in prose with an inline URL. Do not turn every sentence into a record.

## Record fields

| Field | Values | Meaning |
|---|---|---|
| `ID` | `C1`, `C2`, ... | Stable within the run. Cite it in the draft. |
| `status` | `Proven` \| `Derived` \| `Hypothesis` \| `Unknown` | `Proven`: directly shown by the cited source. `Derived`: follows from cited sources by stated reasoning. `Hypothesis`: plausible, not shown. `Unknown`: could not be checked. |
| `pub_status` | `peer-reviewed` \| `preprint` \| `retracted` \| `vendor/working-paper` \| `popular/unreviewed` | Where the source sits in publication, not how good the study is. |
| `design` | `meta-analysis` \| `RCT` \| `quasi-experiment` \| `observational` \| `benchmark/audit` \| `none` | How the evidence was produced. `benchmark/audit` covers code reads, perf runs, security audits. `none` covers opinion and announcements. |
| `provenance` | `primary-fulltext` \| `primary-abstract` \| `secondary-relay` \| `unverified` | How directly the cited source was read. Never collapse abstract-only into full-text. |
| `source_origin` | `independent` \| `vendor` \| `self-reported` \| `unknown` | Who produced or funded it. A vendor's own benchmark is `primary-fulltext` + `vendor`. |
| `scope` | free text | Population, setting, version, dates the claim holds for (e.g. "adults 18-30, lab setting, 1-week retention"; "v2.3.1, macOS"). |
| `locator` | URL + page/section/table/line/commit/timestamp | Exact enough that someone else lands on the same sentence. |
| `supports` | free text | The verdict sentence this claim holds up. |
| `overturned_if` | free text | What finding would flip it (e.g. "a preregistered replication with null effect", "telemetry call found in `src/net.ts`"). |

Keep `pub_status`, `design`, `provenance`, and `source_origin` independent. A peer-reviewed observational study by a vendor read in full text is `peer-reviewed` + `observational` + `primary-fulltext` + `vendor`. Do not collapse them into one ranking.

### Compact form

```markdown
| ID | Claim | status | pub_status | design | provenance | source_origin | scope | locator | supports | overturned_if |
|---|---|---|---|---|---|---|---|---|---|---|
| C1 | Spacing beats massing for 1-week recall | Proven | peer-reviewed | meta-analysis | primary-fulltext | independent | lab + classroom, verbal material | https://doi.org/... p.12 Table 3 | "Use spaced review" | large preregistered null replication |
```

## Fresh-context verifier (1 pass)

The author of a draft is the worst person to check it. Before the final artifact is written, one fresh context re-opens the sources.

**Who runs it.**

1. T3 Code: `delegate_task` to a different vendor than the host model (e.g. a Sol or Opus worker when the host is the other one).
2. Otherwise: a fresh native subagent (`Agent`, `Task`, `spawn_agent`) with no access to the drafting conversation.
3. No subagent tool: clear working context as far as the host tool allows, then re-open each source cold. Say in the output that the verifier was same-context.

**What it gets.** Only `ID`, the claim text, `scope`, `locator`, and the claimed `pub_status` and `design` (needed to check retractions and scope drift). Strip `supports` and `overturned_if` before handing the table over. Not the draft, not the reasoning, not the verdict.

**What it does.** For each record, re-open the URL, file, or commit at the locator and return one verdict:

- `Verified`: the source says this, within the stated scope.
- `Not found`: the locator does not contain it, or the source could not be opened.
- `Contradicted`: the source says something different or the opposite.
- `Scope drift`: the source says something narrower (different population, version, condition) than the claim.

It also checks `pub_status` against retraction notices for any `peer-reviewed` record.

**What happens next.** Before writing the final artifact:

- `Contradicted` or `Not found`: fix the claim from the source, downgrade it to `Unknown` and list it in Open Gaps, or cut it.
- `Scope drift`: narrow the claim's wording and `scope` to match the source.
- If a cut or downgrade removes support for a verdict sentence, change the verdict.

One pass. Do not loop the verifier to chase a clean sheet; record what is left in Open Gaps.

## Council review

Use `council` only for:

- An interpretation that is still unresolved after verification and would flip the verdict (two credible primaries disagree, or the evidence supports opposite readings).
- A high-cost adoption decision (org-wide rollout, paid commitment, irreversible migration).

Never for routine prose, formatting, wording, simple fact lookups, or claims the verifier already settled.
