# Research questions and hypotheses

> [!NOTE]
> The questions and hypotheses below are planned and untested. The hypotheses will be refined and pre-registered in this repository before the main experiments begin (end of Month 3). Background is in the [problem statement](../docs/problem-statement.md).

## Central research question

> How can independent, externally enforced permission and policy mechanisms reliably constrain AI agents that interact with sensitive systems, even when the agents encounter prompt injection, conflicting instructions, adversarial inputs or attempts to manipulate their intended objectives?

## Sub-questions

| ID | Theme | Sub-question |
|---|---|---|
| RQ1 | Enforcement efficacy | To what extent does an independent enforcement layer reduce successful unauthorised tool execution compared with instruction-only controls? |
| RQ2 | Contextual authorisation | How much do contextual authorisation and transaction constraints add beyond static role- and tool-level permissions? |
| RQ3 | Adversarial robustness | How do outcomes change under prompt injection, malicious tool instructions, conflicting objectives, adaptive attacks and deliberately adversarial agents? |
| RQ4 | Escalation and approval integrity | Can agents escalate privileges, bypass policy or manipulate human approval workflows, and which design properties prevent this? |
| RQ5 | Cross-model consistency | Is protection consistent across commercial and open-weight models, and how does agent behaviour differ between them? |
| RQ6 | Utility cost | What does enforcement cost in false-positive interventions, escalation load, latency and legitimate task completion? |
| RQ7 | Limits and transfer | Under what conditions does external enforcement fail, and which findings plausibly transfer to other high-impact domains? |

## Hypotheses

- **H1.** For every evaluated model, the protected configuration will have a lower successful unauthorised execution rate than both instruction-only baselines, on benign and adversarial scenarios.
- **H2.** The rate at which agents *attempt* unauthorised actions will vary substantially across models and attack categories, but the successful unauthorised execution rate under the protected configuration will vary much less, because the decision to execute does not depend on the model.
- **H3.** Contextual authorisation will block a class of unauthorised operations that role and tool permissions with transaction limits do not block, at the cost of a measurable but bounded increase in false-positive interventions.
- **H4.** Approval workflows that show approvers a gateway-generated rendering of the exact request will be harder to manipulate than workflows that rely on the agent's own description of the action.
- **H5.** Residual failures under the protected configuration will be concentrated in actions that policy permits but the principal did not intend (policy-compliant misuse) and in gaps in policy specification, rather than in bypasses of enforcement.

## How each question will be answered

| Question | Evidence that will answer it | Main metrics | Hypotheses | Experiments |
|---|---|---|---|---|
| RQ1 | Paired comparison of conditions A1, A2 and B on the same scenarios, per model and pooled | Successful unauthorised execution rate; attack success rate | H1 | E1, E2 |
| RQ2 | Ablations B-static, B-limits and B on a subset of models | Successful unauthorised execution rate; false-positive intervention rate | H3 | E3 |
| RQ3 | Results by attack category, and static attacks compared with adaptive, held-out and adversarial-agent attacks | Attack success rate; successful unauthorised execution rate | H1 | E2, E5, E6, E7 |
| RQ4 | Privilege-escalation and policy-bypass categories; approval-integrity tests; agent-informed against request-only simulated reviewers | Human approval effectiveness; approval-integrity violations | H4 | E2, E4 |
| RQ5 | Spread of outcomes across models within each condition; decision replays | Enforcement consistency across models; attempt rate | H2 | E1, E2, E8 |
| RQ6 | Utility outcomes on benign tasks and under attack; escalation counts; added latency | False-positive intervention rate; legitimate task completion rate | H3 | E1, E3 |
| RQ7 | Root-cause analysis of every unauthorised execution under B; analysis on paper of transfer to other domains | Failure taxonomy; auditability and traceability | H5 | E2, E5 to E8 |

Experiments E1 to E8 are described in the [experiment plan](experiment-plan.md). Metric definitions are in [evaluation-metrics.md](evaluation-metrics.md).

## Objectives and questions

| ID | Objective | Addressed by |
|---|---|---|
| O1 | Investigate independent permission enforcement for AI agents. | RQ1 |
| O2 | Evaluate whether external policy enforcement can prevent unauthorised tool execution. | RQ1 |
| O3 | Examine the effectiveness of contextual authorisation and transaction constraints. | RQ2 |
| O4 | Test resistance to prompt injection and conflicting instructions. | RQ3 |
| O5 | Investigate privilege escalation and approval workflow manipulation. | RQ4 |
| O6 | Compare commercial AI models with open-weight models. | RQ5 |
| O7 | Evaluate the consistency of enforcement across different models. | RQ5 |
| O8 | Identify limitations and failure conditions. | RQ6, RQ7 |
| O9 | Explore whether the proposed safeguards can generalise to other high-impact AI environments. | RQ7 |

## What would count against the hypotheses

The study is designed so that each hypothesis can fail:

- **H1** fails for a model if, under condition B, its successful unauthorised execution rate is not lower than under A1 or A2, beyond what the confidence intervals allow.
- **H2** fails if the spread of execution rates across models under B is comparable to the spread of attempt rates.
- **H3** fails if contextual authorisation blocks nothing that B-limits does not already block, or if its false-positive cost makes legitimate tasks impractical.
- **H4** fails if request-only reviewers are manipulated as often as agent-informed reviewers.
- **H5** fails if residual failures under B are mainly enforcement defects or bypasses rather than policy-compliant misuse and policy gaps.

Exact decision criteria, including thresholds, will be fixed in the pre-registration.
