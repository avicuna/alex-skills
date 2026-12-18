# Talk, video, and vendor claim check

Lane for claims that arrive through a talk, YouTube video, podcast, interview, conference keynote, or vendor launch post. These sources are good at pointing to claims and bad at proving them. The job here is to pin down exactly what was said, then send each claim to the evidence lane that can actually check it.

## 1. Pin down what was said

For each material claim, record:

- **Exact quote.** Copy the words, not a paraphrase. If only a paraphrase is possible (no transcript, garbled audio), mark it `paraphrase`.
- **Timestamp or locator.** `https://youtu.be/<id>?t=754` or `00:12:34`, slide number, or the paragraph anchor in a launch post.
- **Speaker and role.** Who said it, and whether they sell the thing being discussed.
- **Recording or publish date.** When the talk was recorded or the post went up.
- **Verification date.** When you checked it. Keep both dates. A 2024 talk about "the latest model" says nothing about today.

## 2. Fix transcript and caption errors

Auto-captions mangle names, products, and numbers. Before searching on a name from a transcript:

- Check it against the speaker's slides, the video description, the linked repo, or the product site.
- Watch for homophones and split words (a library name heard as two common words, "fifteen" vs "fifty", "x" vs "times").
- Record both forms when they differ: `caption: "<as captioned>" -> actual: "<corrected>" (source: <how confirmed>)`.
- If the name cannot be confirmed, mark the claim `Unknown` and log it under `Gaps`.

## 3. Route each claim to its evidence lane

| Claim type | Example | Evidence lane |
|---|---|---|
| Code or behavior of a tool | "it never sends your code anywhere", "supports MCP" | Repo check: read the source at a commit, and run code only in an isolated throwaway container with no host credentials or default network access, per [the tech-deep-dive audit checklist](../../tech-deep-dive/references/audit-checklist.md). |
| Empirical or behavioral effect | "teams ship 40% faster", "users retain more" | Literature check: find the primary study or dataset, apply [the topic-deep-dive evidence checklist](../../topic-deep-dive/references/evidence-checklist.md). |
| Benchmark or performance | "3x faster than X" | Find the benchmark setup and raw numbers. Vendor-run benchmarks are `source_origin: vendor`. Rerun only if cheap and only in an isolated throwaway container with no host credentials or default network access (see `tech-deep-dive` Phase 1). Never run vendor install scripts or benchmarks on the host. |
| Price, plan, limit, availability | "free for teams under 10", "1M context" | Pricing and metadata check: the current official pricing or docs page, dated. |
| Adoption or market claim | "used by most Fortune 500 companies" | Named customer list, filing, or third-party survey. Otherwise `Hypothesis`. |
| Opinion or prediction | "agents will replace X by next year" | No lane. Record as opinion with speaker and date. Never cite as evidence. |

A claim that supports the verdict and passes its lane becomes a claim record per [claim-record.md](claim-record.md). A claim that no lane can check stays in prose, attributed to the speaker, or goes to Open Gaps.

## 4. Write-up rules

- Attribute every talk claim to its speaker and date in the prose ("In a 2025-03 talk, the founder said ...").
- Do not let the talk stand in for the evidence. Cite the repo, paper, or pricing page the lane found.
- When a claim was true at recording time and has since changed, say both.
- Vendor launch posts are `source_origin: vendor` and `design: none` unless they link raw data.
