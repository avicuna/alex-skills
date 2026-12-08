# Evidence Quality & Skepticism Audit Checklist

Run these checks across the gathered Phase 1 research notes before drawing conclusions or writing recommendations.

## 1. Evidence Hierarchy & Publication Status

- Classify every load-bearing claim by tier:
  1. **Meta-analyses / systematic reviews of RCTs** (note `k`, `N`, heterogeneity `I^2`, and publication-bias checks).
  2. **Pre-registered randomized controlled trials (RCTs)** (note control arm, blinding/attrition, and delayed vs. immediate test).
  3. **Quasi-experiments, longitudinal cohorts, and observational field data** (note selection bias and confounders).
  4. **Cross-sectional surveys and self-reports** (flag introspection/recall bias; never treat perception as causal outcome).
  5. **Preprints, working papers, simulations, and company reports** (label explicitly as non-peer-reviewed and check for independent critiques or reanalyses).
  6. **Popular summaries, blogs, and expert opinions** (trace back to the primary source or downgrade to unverified).
- Never blend peer-reviewed RCTs, un-peer-reviewed preprints, and simulation claims into one undifferentiated paragraph.

## 2. Effect-Size & Denominator Hygiene

- **Control-group strength:** compare effects against passive/no-activity controls vs. active best-practice controls (huge lab effects often shrink sharply against realistic active controls).
- **Lab-to-field shrinkage:** distinguish 20-minute lab tasks and immediate recall from multi-week field outcomes and delayed transfer.
- **Outcome vs. proxy:** check whether the metric measures durable competence/health/financial outcomes or an immediate proxy (assisted task performance, self-rated satisfaction, short-term fluency).
- **Heterogeneity & outliers:** check `I^2`, prediction intervals, and whether a pooled average hides opposite effects across subgroups.
- **Viral claim verification:** when a headline number circulates widely (e.g., "47% drop", "2x faster"), verify the exact number in the primary paper's methods/results table and check published critiques.

## 3. Moderators & Boundary Conditions

- Explicitly ask: **"Under what conditions does this effect weaken, vanish, or reverse?"**
- Check key moderators: baseline expertise / prior state, dose / timing / frequency, feedback presence, domain/task structure, adherence / voluntary uptake, and implementation fidelity.
- Distinguish **ordinal interactions** (helps Group A more than Group B) from **crossover interactions** (helps Group A and actively harms Group B).

## 4. Consensus, Active Debate & Debunked Myths

- Separate **replicated consensus**, **genuinely contested areas** (cite both camps fairly), and **debunked myths** (explain *why* the myth feels intuitively true so the underlying real signal isn't lost).
- Check psychometric and measurement validity for any test, quiz, or diagnostic tool (internal consistency, test-retest stability, construct validity, predictive validity).

## 5. Incentives, Funding & Open Gaps

- Note vendor-funded evaluations, developer-maintained benchmarks, or lack of independent head-to-head controls.
- Record paywalled data, missing longitudinal trials, or understudied populations honestly under **Open gaps** instead of extrapolating silently.
