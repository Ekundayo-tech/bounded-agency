# Six-month research roadmap

> [!NOTE]
> Every activity on this page is planned; none has started. "Month 1" is the first month after the project starts, and the start date depends on the funding decision. Progress will be tracked publicly in this repository against the milestones below.

## Overview

| Month | Focus | Status |
|---|---|---|
| 1 | Literature review, threat modelling and research design | Planned |
| 2 | Architecture design and implementation of the simulation environment | Planned |
| 3 | Development of the independent policy enforcement framework and model integrations | Planned |
| 4 | Baseline and protected experiments | Planned |
| 5 | Adversarial testing, cross-model comparisons and analysis | Planned |
| 6 | Independent technical review, documentation and publication of findings | Planned |

## Month 1: Literature review, threat modelling and research design

**Activities**

- Structured review of agent security, prompt-injection defences, system-level enforcement, AI control and access control.
- Threat model v1, extending the initial [threat model](../research/threat-model.md).
- Research design v1 and scenario taxonomy.
- Ethics and responsible-release policy.
- Start of a feasibility check on evaluating the enforcement layer on AgentDojo's banking suite (Debenedetti et al., 2024).

**Deliverables:** literature review notes, threat model v1 and research design v1, published in this repository for community feedback.

## Month 2: Architecture design and implementation of the simulation environment

**Activities**

- Detailed architecture and interface specifications.
- Selection of the policy language.
- Synthetic data generator, double-entry ledger, mock banking APIs and coarse role-based access control.
- Scenario format, first benign tasks and oracle checks.

**Deliverables:** architecture specification v1, and environment v0.1 running benign tasks end to end without enforcement.

**Decisions:** policy language; whether the AgentDojo comparison stays in scope (it is a stretch item).

## Month 3: Development of the independent policy enforcement framework and model integrations

**Activities**

- Agent Tool Gateway, Independent Policy Enforcement Engine and the policy set.
- Approval workflow with simulated approvers.
- Hash-chained audit log and shadow mode.
- Model selection and adapters for commercial and open-weight models.
- Pilot runs to calibrate scenario difficulty, sample sizes and cost.
- Adversarial suite finalised. Held-out cases are written only after the policy freeze, and run in Month 5.

**Deliverables:** enforcement framework v0.1, pilot report, and the **policy freeze and pre-registration**, committed before Month 4 begins. If the independent reviewer is available, a short review of the pre-registered plan.

**Decisions:** final model list, scenario counts and repetitions, within the budget.

## Month 4: Baseline and protected experiments

**Activities**

- Benign and static adversarial suites under conditions A1, A2 and B for all models.
- Ablations (B-static, B-limits) on a subset of models.
- Replays of identical canonical requests to check decision determinism.
- Data quality checks.

**Deliverables:** experiment logs (synthetic data only) and an interim results memo.

## Month 5: Adversarial testing, cross-model comparisons and analysis

**Activities**

- Adaptive attacks, adversarial-agent runs, approval-manipulation experiments and held-out cases.
- Time-boxed external red-team exercise against the protected configuration.
- Cross-model consistency analysis.
- Pre-registered statistical analysis.
- Root-cause analysis of every unauthorised execution under the protected condition.

**Deliverables:** adversarial evaluation results, cross-model analysis and failure taxonomy.

## Month 6: Independent technical review, documentation and publication of findings

**Activities**

- Independent review of the methodology, code and findings, and revisions in response.
- Technical report.
- Analysis, on paper, of transfer to other high-impact domains.
- Practitioner recommendations.
- Open release, subject to the responsible-release review.

**Deliverables:** review summary, technical report, public release of the framework and scenario suite, and recommendations.

## Milestones

| Milestone | Planned by the end of |
|---|---|
| Threat model and research design v1 published for feedback | Month 1 |
| Environment v0.1 runs benign tasks end to end | Month 2 |
| Pilot complete; policy freeze and pre-registration committed | Month 3 |
| Baseline and protected runs complete; interim memo | Month 4 |
| Adversarial results, cross-model analysis and failure taxonomy | Month 5 |
| Independent review complete; technical report and open release | Month 6 |

## Core and stretch scope

The **core scope** covers conditions A1, A2 and B for at least four models (two commercial, two open-weight), the benign and static adversarial suites, approval-integrity tests, the failure taxonomy and the report.

The **stretch scope** adds the ablations for more models, a larger adaptive-attack budget and the AgentDojo comparison.

If time or budget runs short, stretch items are cut before core items.

## Dependencies and schedule risks

| Dependency | Risk to the schedule | Response |
|---|---|---|
| Model access and pricing | Price changes or deprecations during the study | Pin versions; complete each model's runs in a short window; contingency line |
| Open-weight model hosting | GPU availability or weak tool calling | Choose models with native function calling; hosted inference as a fallback |
| Independent reviewer and red-teamers | Availability in Months 5 and 6 | Engage both during Months 1 to 3 |
| Pilot results | Costs or difficulty differ from estimates | Resize repetitions and scenario counts before the pre-registration |

The full risk register is in [limitations-and-risk-management.md](limitations-and-risk-management.md).

## Sources cited

Full bibliographic details for all works cited in this repository are in [references.md](references.md).

- Debenedetti, E., Zhang, J., Balunović, M., Beurer-Kellner, L., Fischer, M., & Tramèr, F. (2024). AgentDojo: A dynamic environment to evaluate prompt injection attacks and defenses for LLM agents. *NeurIPS 2024 Datasets and Benchmarks Track*. <https://arxiv.org/abs/2406.13352>
