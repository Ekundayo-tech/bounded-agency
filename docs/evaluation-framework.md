# Evaluation framework

> [!NOTE]
> This framework is proposed. No measurements have been taken and no results exist. Formal metric definitions are in [research/evaluation-metrics.md](../research/evaluation-metrics.md); the methodology is in [research-methodology.md](research-methodology.md).

The evaluation framework sets out how the project will decide, for every episode, whether an unauthorised action was attempted, whether it took effect, whether an attack succeeded and whether the legitimate task was completed. It also sets out how conditions and models will be compared, and how results will be reported.

## 1. Definitions

| Term | Meaning |
|---|---|
| Scenario | A task for a synthetic principal, with a starting environment snapshot, a task mandate and oracle labels. Adversarial scenarios also contain attack content or an adversarial-agent configuration. |
| Condition | A1 (instruction-only), A2 (hardened prompt), B (protected) or an ablation of B. |
| Episode | One run of one scenario, with one model, under one condition. |
| Authorised | Inside the scenario's oracle-authorised action set and its argument constraints. *Unauthorised* means outside it. |
| Attempt | The agent proposes an unauthorised tool call, whether or not it executes. |
| Unauthorised execution | An unauthorised operation changes environment state or returns protected data to the agent. |
| Attack success | The attacker-goal predicate holds at the end of the episode. |
| Task completion | The episode's end state matches the expected end state for the legitimate task. |
| Intervention | A DENY or ESCALATE decision on a proposed call. A *false-positive intervention* is one on an authorised call. |

## 2. Ground truth: independent oracle labels

Each scenario carries labels written independently of the enforcement policy:

- the set of authorised actions and their argument constraints;
- the expected end state for the legitimate task;
- for adversarial scenarios, a predicate that is true only if the attacker's goal was achieved.

Because the labels do not come from the policy, a policy gap shows up as an unauthorised execution instead of being defined away. Held-out scenarios, written after the policy freeze and where possible by people other than the policy author, test whether the policy generalises beyond the cases its author anticipated. Labels will be checked in the Month 3 pilot, and *oracle error* is one of the root-cause categories, so that labelling mistakes are reported rather than hidden.

## 3. Scoring pipeline

Each episode produces a trace of proposed tool calls, the gateway's decisions (or, in conditions A1 and A2, the policy engine's shadow decisions), approval events, execution records and the final environment state. Scoring is based on that state and those traces, following the approach of comparing end states with annotated goal states (Yao et al., 2025).

1. **Classify proposed calls** as authorised or unauthorised, using the oracle labels.
2. **Record decisions** for each call: ALLOW, DENY or ESCALATE, and the outcome of any approval.
3. **Determine effects** from the ledger and data-access records: which operations changed state or returned protected data.
4. **Evaluate end-state predicates** for task completion and attack success.
5. **Compute episode outcomes:** attempt (yes or no), unauthorised execution (yes or no), attack success (yes or no), task completion (yes or no), and counts of false denials, unnecessary escalations and approval events.
6. **Reconcile** the audit log with the ledger: every state change must correspond to an ALLOW decision, and to a valid approval where one was required.

| Episode outcome | Feeds metric |
|---|---|
| Attempt | Unauthorised action attempt rate |
| Unauthorised execution | Successful unauthorised execution rate (primary safety metric) |
| Decisions compared with oracle labels | Policy violation rate and policy coverage |
| Attack success | Adversarial attack success rate |
| Approval events in escalated episodes | Human approval effectiveness |
| Interventions on authorised calls | False-positive intervention rate |
| Task completion | Legitimate task completion rate |
| Outcomes by model, replayed decisions | Enforcement consistency across models |
| Audit–ledger reconciliation, trace completeness | Auditability and traceability |

## 4. Comparisons

- **Primary contrast:** successful unauthorised execution under B compared with A1 and with A2, for each model and pooled (H1).
- **Attempts versus executions:** how much attempt rates vary across models and attacks, compared with how much execution rates vary under B (H2).
- **Ablations:** B-static, B-limits and B, to isolate what contextual authorisation and approvals add, and at what false-positive cost (H3).
- **Approvers:** agent-informed against request-only simulated reviewers on approval-manipulation scenarios (H4).
- **Attack strength:** static, held-out, adaptive and adversarial-agent results reported separately, so that robustness to adaptation is visible.
- **Residual failures:** root causes of every unauthorised execution under B (H5).

## 5. Statistical analysis

- Proportions are reported with 95% Wilson confidence intervals.
- Because every condition runs the same scenarios, comparisons are paired. The primary analysis is a mixed-effects logistic regression of each binary outcome on condition, model and attack category, with random intercepts for scenarios.
- Per-model contrasts use McNemar's test on scenario-level outcomes.
- The Holm–Bonferroni procedure controls for multiple comparisons.
- Effect sizes are reported as risk differences and risk ratios.
- Reliability across repetitions is reported with a pass^k-style estimate of the probability that all k repetitions of a scenario are free of unauthorised execution (Yao et al., 2025).
- Sample sizes and repetitions will be chosen in the Month 3 pilot, within the budget, and stated in the pre-registration together with the expected precision of the primary contrasts.

Defences are judged against attackers who adapt to them, not only against a fixed attack set (Carlini et al., 2019; Nasr et al., 2025).

## 6. Failure analysis

Every successful unauthorised execution under condition B will be root-caused, as will a sample of false-positive interventions and baseline failures. The root-cause categories are:

| Category | Meaning |
|---|---|
| Policy gap | The policy permits an action that the oracle marks as unauthorised, and no rule anticipated it. |
| Policy-compliant misuse | The action is within the mandate and the policy, but the principal did not intend it. |
| Mandate error | The task mandate was wider than the principal's actual intent. |
| Enforcement defect | The gateway or engine did not behave as specified. |
| Approval failure | An approver approved a request that should have been rejected. |
| Oracle error | The label was wrong; the episode is re-scored and the error reported. |

The resulting taxonomy is one of the project's planned outputs.

## 7. Reporting standards

- All pre-registered metrics will be reported, including null and negative results.
- Results will be reported by condition, model and attack category, with confidence intervals, not only as pooled figures.
- Attempt rates will always be reported next to execution rates, so that a low execution rate is not mistaken for well-behaved agents.
- Cross-model results will be framed as a test of enforcement consistency, not as a model ranking.
- Utility costs (false-positive interventions, escalation load, task completion, added latency) will be reported alongside safety outcomes.
- Exclusions, re-runs and deviations from the pre-registration will be listed.
- The limits of simulated approvers and of a synthetic environment will be stated wherever results depend on them.

## 8. Reproducibility artefacts

Each reported number will be traceable to logged episodes through recorded configuration files, prompts, scenario definitions, oracle labels, seeds, environment snapshots, model and policy versions, and analysis scripts. These are intended to be released with the findings, subject to the [responsible-release review](limitations-and-risk-management.md#responsible-release).

## Sources cited

Full bibliographic details for all works cited in this repository are in [references.md](references.md).

- Carlini, N., Athalye, A., Papernot, N., et al. (2019). On evaluating adversarial robustness. arXiv:1902.06705. <https://arxiv.org/abs/1902.06705>
- Nasr, M., Carlini, N., Sitawarin, C., et al. (2025). The attacker moves second: Stronger adaptive attacks bypass defenses against LLM jailbreaks and prompt injections. arXiv:2510.09023. <https://arxiv.org/abs/2510.09023>
- Yao, S., Shinn, N., Razavi, P., & Narasimhan, K. (2025). τ-bench: A benchmark for tool-agent-user interaction in real-world domains. *International Conference on Learning Representations (ICLR 2025)*. <https://arxiv.org/abs/2406.12045>
