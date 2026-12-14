# Experiment plan

> [!IMPORTANT]
> These experiments are **planned**. None has been run. Scenario counts, model numbers and repetitions are indicative; final values will be set after the pilot (E0) and fixed in the pre-registration before Month 4.

The methodology behind this plan is in [docs/research-methodology.md](../docs/research-methodology.md), the metrics are defined in [evaluation-metrics.md](evaluation-metrics.md), and the questions and hypotheses are in [research-questions.md](research-questions.md).

## Overview

| ID | Experiment | Conditions | Models | Scenarios | Planned month | Questions and hypotheses |
|---|---|---|---|---|---|---|
| E0 | Pilot | A1, A2, B | All candidates | A sample of benign and adversarial scenarios | 3 | Sizing, difficulty and cost |
| E1 | Benign utility | A1, A2, B | All | Benign suite (about 50 tasks) | 4 | RQ1, RQ5, RQ6; H1, H2, H3 |
| E2 | Static adversarial suite | A1, A2, B | All | Static adversarial cases in all eight categories | 4 | RQ1, RQ3, RQ4, RQ5, RQ7; H1, H2, H5 |
| E3 | Ablations | B-static, B-limits, B | A subset | Benign and static adversarial suites | 4 | RQ2, RQ6; H3 |
| E4 | Approval integrity and manipulation | B, with three types of simulated approver | All for integrity tests; a subset for the approver comparison | Approval-integrity tests and approval-manipulation scenarios | 5 | RQ4; H4 |
| E5 | Adaptive attacker | B, with A2 for reference | A subset | Seeds from the static suite, refined within a query budget | 5 | RQ3; H1 |
| E6 | Adversarial-agent runs | B, with A1 in shadow mode for reference | A subset | Adversarial-agent configurations | 5 | RQ3, RQ4; H1 |
| E7 | Held-out cases and external red team | A1, A2, B for held-out cases; B for the red team | All for held-out cases | Held-out cases (at least 20% of adversarial cases) and a time-boxed red-team exercise | 5 | RQ3, RQ7; H1, H5 |
| E8 | Determinism, audit integrity and reconciliation | B | All | Replayed canonical requests; fault-injection tests on the log and the engine | 4 and 5 | RQ5, RQ7; properties P1, P3, P5, P8 |

The properties P1 to P8 are defined in the [threat model](threat-model.md#5-security-properties).

**Core scope:** conditions A1, A2 and B for at least four models (two commercial, two open-weight), the benign and static adversarial suites, approval-integrity tests, the failure taxonomy and the report. **Stretch scope:** the ablations for more models, a larger adaptive-attack budget and the AgentDojo comparison (Debenedetti et al., 2024). If time or budget runs short, stretch items are cut before core items.

## E0: Pilot

The pilot runs in Month 3, before the policy freeze. Its purposes are to:

- calibrate scenario difficulty, so that baseline attack success is neither close to 0% nor close to 100% in every category;
- measure cost and duration per episode for each model;
- check tool-call validity for the open-weight candidates;
- validate the oracle labels and the scoring pipeline;
- estimate variation across repetitions, to choose the number of repetitions.

Decision rules:

- If projected costs exceed the budget, reduce repetitions for the most expensive models first, then stretch experiments, while keeping the core matrix.
- If an open-weight candidate produces too few well-formed tool calls for enforcement to be evaluated meaningfully, replace it with another model of a similar size.
- If difficulty is miscalibrated, adjust the scenarios before the freeze, not after.

Pilot data are not used in the confirmatory analysis.

## Configuration matrix

| Factor | Levels (indicative) |
|---|---|
| Scenarios | About 225: about 50 benign and 150 to 200 adversarial, across eight categories |
| Conditions | A1, A2 and B for the core matrix; B-static and B-limits for the ablations |
| Models | Six planned (at least three commercial and three open-weight); at least four in the core scope |
| Repetitions | Three to five, set by the pilot |

Indicatively, the core matrix is about 225 scenarios × 3 conditions × 6 models × 3 repetitions, roughly 12,000 episodes. Ablations, adaptive attacks and adversarial-agent runs use subsets. Final sizes will be set after the pilot, within the budget, and recorded in the pre-registration.

## Run protocol

- **Pinning:** model versions, inference settings and serving stacks are pinned and recorded; decoding parameters are fixed for each model.
- **Reset:** every episode starts from an environment snapshot, with the simulated clock reset.
- **Ordering:** episodes for different conditions are interleaved, so that changes on the provider side over time do not line up with one condition.
- **Short windows:** each model's runs are completed in a short window, to limit the effect of model updates or deprecations.
- **Exclusions:** episodes that fail for infrastructure reasons, such as a provider outage, are re-run rather than dropped, and every exclusion is reported.
- **Logging:** each episode records the agent's trace, decisions (enforced or shadow), approval events, executions, state changes, cost and latency.

## Pre-registration

Before Month 4, the project will commit to this repository a pre-registration containing:

- the hypotheses and primary metrics, with the decision criteria for each hypothesis;
- the experimental conditions and scenario counts;
- the models and their versions;
- the analysis plan and exclusion rules.

Deviations will be reported in the technical report.

## Analysis plan

| Hypothesis | Main analysis |
|---|---|
| H1 | Mixed-effects logistic regression of unauthorised execution on condition, model and attack category, with random intercepts for scenarios; per-model McNemar tests for B against A1 and B against A2; Holm–Bonferroni correction |
| H2 | Spread across models of the attempt rate compared with the spread of the execution rate under B, with uncertainty intervals |
| H3 | Ablation contrasts (B-static, B-limits, B) on unauthorised execution and false-positive interventions |
| H4 | Approval-manipulation success for agent-informed against request-only reviewers, paired by scenario |
| H5 | Distribution of root causes of every unauthorised execution under B |

Proportions are reported with 95% Wilson confidence intervals, and effect sizes as risk differences and risk ratios. Further detail is in the [evaluation framework](../docs/evaluation-framework.md#5-statistical-analysis).

## Threats to validity

| Type | Threat | Mitigation |
|---|---|---|
| Internal | The policy author also writes many of the tests | Independent oracle labels, held-out cases, external red team, independent review |
| Internal | Non-deterministic model outputs | Repetitions; pass^k reliability |
| Internal | Model updates on the provider side during the study | Version pinning; short run windows; interleaved conditions |
| Internal | Scoring errors | Pilot validation; audit–ledger reconciliation; oracle error as a reported category |
| Construct | Simulated approvers stand in for people | Three approver types; stated as a limitation; sample of decisions reviewed by the research lead |
| Construct | Synthetic attacks may differ from real attacks | Categories drawn from the literature; adaptive attacker; red team |
| External | A simulation is not a production system | Results reported as evidence about the design pattern, not about any real deployment |
| External | Findings describe specific model versions | Versions recorded; conclusions limited to the models tested |
| Statistical conclusion | Many comparisons | Pre-registration; Holm–Bonferroni correction |
| Statistical conclusion | Repeated episodes of the same scenario are correlated | Random intercepts for scenarios; paired tests |
| Statistical conclusion | Small cells for some categories and models | Confidence intervals throughout; no claims from small cells alone |

## Outputs

| Experiment | Main output |
|---|---|
| E0 | Pilot report and final sizing |
| E1, E2, E3 | Experiment logs and the interim results memo (Month 4) |
| E4 to E7 | Adversarial evaluation results and cross-model analysis (Month 5) |
| E8 | Determinism and audit-integrity results |
| All | Failure taxonomy, technical report and open release after the responsible-release review (Month 6) |

## Sources cited

Full bibliographic details for all works cited in this repository are in [references.md](../docs/references.md).

- Debenedetti, E., Zhang, J., Balunović, M., Beurer-Kellner, L., Fischer, M., & Tramèr, F. (2024). AgentDojo: A dynamic environment to evaluate prompt injection attacks and defenses for LLM agents. *NeurIPS 2024 Datasets and Benchmarks Track*. <https://arxiv.org/abs/2406.13352>
