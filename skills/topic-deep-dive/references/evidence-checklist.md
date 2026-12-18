# Evidence Quality & Skepticism Audit Checklist

Run these checks over the Phase 1 structured notes before drawing conclusions or writing recommendations.

## 1. Three Axes, Recorded Separately

Record all three for every load-bearing study. They are independent: a peer-reviewed paper can be a weak cross-sectional survey, and a preprint can be a strong preregistered RCT. Never collapse them into one ladder.

1. **Publication status:** peer-reviewed | preprint | working paper | industry/vendor report | retracted/corrected | popular/unreviewed.
2. **Study design:** meta-analysis of RCTs | preregistered RCT | RCT | quasi-experiment / longitudinal cohort | cross-sectional / survey | simulation / benchmark | qualitative / case study.
3. **Source provenance:** primary full-text read | primary abstract-only | secondary relay.

Rules:

- A secondary relay (blog, news piece, aggregator, ResearchGate mirror) is never written up as primary. Either open the primary and upgrade the record, or keep the downgrade visible.
- Abstract-only reads cannot support claims about methods, subgroups, or exact numbers.
- For meta-analyses note `k`, `N`, heterogeneity (`I^2`, prediction interval), and publication-bias checks. For RCTs note control arm, blinding, attrition, and test timing.
- For retracted or corrected work, quote the reason from the official notice, not from a secondary summary.

## 2. Effect-Size & Denominator Hygiene

- **Estimand:** state whether a number is a between-arm difference (treatment vs control) or a within-arm change (pre vs post in one group). Never present a within-arm gain as a treatment effect.
- **No mixed units:** do not put `g`, `d`, `r`, odds ratios, and percent changes side by side without labels. Convert only when the source gives what you need; otherwise report each in its own units.
- **Comparator, endpoint, follow-up:** keep all three attached to every effect size. Passive/no-activity controls inflate effects compared with active best-practice controls.
- **Lab-to-field shrinkage:** separate short lab tasks and immediate recall from multi-week field outcomes and delayed transfer.
- **Outcome vs proxy:** durable competence, health, or financial outcomes vs immediate proxies (assisted performance, satisfaction, short-term fluency).
- **Heterogeneity:** check whether a pooled average hides opposite effects across subgroups.
- **Viral numbers:** find the exact figure in the primary paper's results table and check published critiques before repeating it.
- **Absence claims:** "zero RCTs" or "no replication" must name the date and the databases and queries searched. Without that, write "none found in <searches> on <YYYY-MM-DD>".

## 3. Moderators & Boundary Conditions

- Ask: under what conditions does this effect weaken, vanish, or reverse?
- Check baseline expertise, dose and timing, feedback presence, task or domain structure, adherence and voluntary uptake, and implementation fidelity.
- Separate ordinal interactions (helps group A more than B) from crossover interactions (helps A, harms B).

## 4. Consensus, Active Debate & Debunked Myths

- Separate replicated consensus, contested areas (state both camps fairly), and debunked myths (say why the myth feels true so the real signal underneath is kept).
- For any test, quiz, or diagnostic, check reliability (internal consistency, test-retest) and validity (construct, predictive).

## 5. Incentives, Funding & Open Gaps

- Note vendor-funded evaluations, developer-maintained benchmarks, and missing independent head-to-head comparisons.
- Log paywalled data, missing long-term trials, and understudied populations under **Open gaps** instead of extrapolating.
