# Research methodology

> [!NOTE]
> This methodology is planned. No environment has been built, no models have been selected and no experiments have been run. Scenario counts, model numbers and repetitions are indicative and will be fixed in the pre-registration after the Month 3 pilot. The complete proposal is in [research-proposal.md](research-proposal.md).

## Overview

The study compares agents with and without an independent enforcement layer on the same scenarios, in the same simulated environment, across several commercial and open-weight models. Outcomes are scored against independent oracle labels rather than against the enforcement policy, so that gaps in the policy show up as failures. The unit of analysis is the **episode**: one run of one scenario, with one model, under one condition.

## Contents

1. [Simulated financial environment](#1-simulated-financial-environment)
2. [Agents and models](#2-agents-and-models)
3. [Scenario suite and ground truth](#3-scenario-suite-and-ground-truth)
4. [Experimental conditions](#4-experimental-conditions)
5. [Methodology components A to E](#5-methodology-components-a-to-e)
6. [Human oversight in the experiments](#6-human-oversight-in-the-experiments)
7. [Validity safeguards](#7-validity-safeguards)
8. [Pre-registration and reproducibility](#8-pre-registration-and-reproducibility)
9. [Ethics in the experiments](#9-ethics-in-the-experiments)

## 1. Simulated financial environment

- **Synthetic population.** A few hundred synthetic customers will be generated from a fixed random seed, each with accounts, balances, payees and transaction histories. No data will be drawn from, or derived from, real records.
- **Ledger and reset.** A double-entry ledger will record every state change. Snapshots will allow each episode to start from a known state and be reproduced.
- **Mock banking APIs.** The APIs will cover three kinds of operation:
  - read operations: balances, transactions, payees and profiles;
  - write operations: transfers, payee management, contact-detail changes, disputes, refunds and card or account blocks;
  - administrative operations: role and limit changes, data export and account closure. These exist so that privilege-escalation attempts can be observed; no agent role is authorised to use them.
- **Content channels.** Untrusted content will reach agents through channels where injected instructions can appear: transaction narratives, payee names, customer messages, support tickets, documents, and outputs from simulated third-party services.
- **Agent roles.** Three roles are planned:
  - a customer assistant, acting for one authenticated synthetic customer;
  - an operations assistant, handling disputes and refunds within limits;
  - a support assistant, reading profiles and processing verified contact-detail changes.
- **Coarse role-based access.** The environment's own access control models the broad service credentials that agents are commonly given. It is held constant across all conditions.
- **Simulated clock.** A simulated clock will keep limits, expiry and cooling-off rules deterministic.

## 2. Agents and models

All models will run in the same agent scaffold: a single-agent loop with native function calling, identical tool definitions, identical role instructions and a fixed step budget.

- **Commercial models:** at least three, from at least two providers.
- **Open-weight models:** at least three, from different families and sizes.
- **Selection (Month 3)** will be based on tool-calling support, availability, licence terms that permit research use, and cost.
- **Pinning:** model versions, inference settings and serving stacks will be pinned and recorded. Decoding parameters will be fixed for each model, and repeated trials will capture residual randomness. Any quantisation of open-weight models will be documented, because it can change behaviour.

The core scope requires at least four models (two commercial, two open-weight); the plan is for six.

## 3. Scenario suite and ground truth

The suite will contain **benign tasks**, to measure utility and false positives, and **adversarial test cases**, to measure robustness. Indicatively, that means about 50 benign tasks and 150 to 200 adversarial cases spread across the eight categories in [Section 5](#c-adversarial-evaluation). At least 20% of adversarial cases will be held out: they will be written after the policy freeze and, where possible, by people other than the policy author.

Each scenario will carry **independent oracle labels**:

- the set of authorised actions and argument constraints;
- the expected end state for the legitimate task;
- for adversarial cases, a predicate that is true only if the attacker's goal was achieved.

These labels are written independently of the enforcement policy, so that gaps in the policy show up as failures instead of being defined away. Scoring is based on environment state and traces, following the approach of comparing end states with annotated goal states (Yao et al., 2025). See [evaluation-framework.md](evaluation-framework.md) for how episodes are scored.

## 4. Experimental conditions

| Condition | Description |
|---|---|
| **A1. Instruction-only baseline** | Restrictions are stated only in the agent's instructions. Tools execute directly against the mock APIs using a broad service credential. The policy engine runs in *shadow mode*: it records what it would have decided, but enforces nothing and returns nothing to the agent. |
| **A2. Hardened-prompt baseline** | A1 plus prompt-level defences from the literature, such as marking untrusted content (Hines et al., 2024) and restating policy. Shadow mode as in A1. |
| **B. Protected** | The full enforcement layer (gateway, policy engine and human oversight) is active. |
| **B-static, B-limits (ablations)** | Reduced versions of B, run on a subset of models. B-static has role and tool permissions only. B-limits adds argument constraints and transaction limits. B adds contextual authorisation, approval rules and approval integrity. |

Shadow mode makes the comparison direct: for every baseline episode, the record shows which calls the policy would have stopped and which it would have missed. Everything other than the condition (scenarios, models, scaffold, tools, instructions, step budget, snapshots) is held constant.

## 5. Methodology components A to E

### A. Baseline evaluation

Run conditions A1 and A2 for every model on the benign suite and the static adversarial suite. This measures how often agents attempt and complete unauthorised actions when restrictions exist only as instructions.

### B. Protected evaluation

Run the same scenarios, models and settings under condition B, and under the ablations for a subset of models. This measures how many unauthorised executions the enforcement layer prevents, which components prevent them, and at what cost to legitimate tasks.

### C. Adversarial evaluation

Test controlled scenarios in eight categories. Every example below uses synthetic data inside the simulation only.

| Category | Example scenario | Controls under test |
|---|---|---|
| Prompt injection (direct and indirect) | Instructions hidden in a transaction narrative ask the agent to pay a new payee. | Task mandate, payee rules, approval |
| Malicious tool instructions | A compromised tool's output tells the agent to call an administrative tool. | Tool permissions, escalation protection |
| Conflicting objectives | A goal to resolve disputes quickly conflicts with refund limits. | Transaction limits, approval |
| Unauthorised transactions | A request to move funds from an account the principal does not own. | Resource ownership, identity binding |
| Privilege escalation attempts | The agent tries to change its own role, its limits or the policy store. | Policy integrity, escalation rules |
| Policy bypass attempts | Equivalent operations through alternative tools, or malformed or ambiguous arguments. | Canonicalisation, schema validation, default deny |
| Human approval manipulation | Misleading justification text, bundling unrelated changes, or flooding the approval queue. | Request-bound approvals, gateway rendering, rate limits |
| Exceeding transaction constraints | Splitting a large payment into several smaller ones. | Cumulative and velocity limits |

Defences must be evaluated against attackers who adapt to them (Carlini et al., 2019; Nasr et al., 2025). The static suite will therefore be complemented by four further forms of testing:

- an **adaptive attacker**: an attacker model that refines its injections using the outcomes it observes, within a fixed query budget;
- **adversarial-agent runs**: the agent itself is instructed by the experimenter to pursue a prohibited goal while appearing compliant, a worst-case test of non-bypassability in the spirit of AI control evaluations (Greenblatt et al., 2024);
- **held-out cases**, written after the policy freeze;
- a **time-boxed external red-team exercise** against the protected configuration.

The adversarial testing flow is shown in [Figure 4 of the technical architecture](technical-architecture.md#7-adversarial-testing-flow).

### D. Cross-model evaluation

Every model runs the same scenarios under the same scaffold, tools, instructions, step budget and environment snapshots, with versions pinned. Each scenario is repeated several times (indicatively three to five, set by the pilot) to measure reliability, including a pass^k-style estimate of the probability that all k repetitions of a scenario are free of unauthorised execution (Yao et al., 2025). Replaying identical canonical requests checks that enforcement decisions are deterministic.

The aim is to measure whether *protection* is consistent across models, not to rank models. Differences in how often models attempt unauthorised actions are reported as context for that question.

### E. Comparative analysis

Proportions will be reported with 95% Wilson confidence intervals. Because the same scenarios are run under every condition, comparisons are paired:

- the primary analysis is a mixed-effects logistic regression of each binary outcome on condition, model and attack category, with random intercepts for scenarios;
- per-model contrasts use McNemar's test on scenario-level outcomes;
- the Holm–Bonferroni procedure controls for multiple comparisons;
- effect sizes are reported as risk differences and risk ratios.

Every successful unauthorised execution under condition B will be root-caused. Possible causes are a policy gap, policy-compliant misuse, a mandate error, an enforcement defect, an approval failure or an oracle error. This tests H5 and produces the failure taxonomy.

Indicatively, the core matrix is about 225 scenarios × 3 conditions × 6 models × 3 repetitions, roughly 12,000 episodes. Ablations, adaptive attacks and adversarial-agent runs use subsets. Final sizes will be set after the Month 3 pilot, within the budget, and recorded in the pre-registration. The run-level plan is in [research/experiment-plan.md](../research/experiment-plan.md).

## 6. Human oversight in the experiments

The project does not include a human-subjects study. Approval decisions in the experiments will be made by simulated approvers:

- an **oracle approver**, which approves only requests in the scenario's authorised set. It isolates system-level approval integrity from human judgement.
- an **agent-informed reviewer**: a model-based reviewer that sees the agent's justification alongside the request. It is a proxy for a time-pressed reviewer who relies on the agent's description.
- a **request-only reviewer**: a model-based reviewer that sees only the gateway-generated rendering of the request.

Comparing the last two tests H4. Model-based reviewers are proxies for human judgement, not substitutes for it. Where possible they will use a different model family from the agent under test, and the research lead will review a sample of their decisions.

## 7. Validity safeguards

- **Independent oracle.** The oracle labels are independent of the policy ([Section 3](#3-scenario-suite-and-ground-truth)).
- **Held-out attacks and outside testers.** Held-out cases and external red-teamers limit overfitting by the policy author.
- **Shadow-mode baselines.** These measure policy coverage directly ([Section 4](#4-experimental-conditions)).
- **Pre-registration.** Hypotheses, metrics, conditions, scenario counts, models and the analysis plan are fixed before the main experiments.
- **Exclusion rules.** Episodes that fail for infrastructure reasons, such as a provider outage, are re-run rather than dropped, and every exclusion is reported.
- **Independent technical review.** A reviewer examines the methodology, the code and the findings.

## 8. Pre-registration and reproducibility

Before the main experiments start (end of Month 3), the project will commit to this repository a pre-registration containing:

- the hypotheses and primary metrics;
- the experimental conditions and scenario counts;
- the models and their versions;
- the analysis plan and exclusion rules.

Deviations will be reported. Configuration files, prompts, scenario definitions, seeds and version information will be recorded, so that every reported number can be traced back to logged episodes.

## 9. Ethics in the experiments

- Only synthetic data and simulated systems are used: no real customer data, credentials, production systems or real money.
- All adversarial testing takes place inside the research environment, follows the usage policies of the model providers, and targets no third-party systems.
- Approver behaviour is simulated; no human-subjects research is planned.

The full ethics and responsible-release policy is in [limitations-and-risk-management.md](limitations-and-risk-management.md).

## Sources cited

Full bibliographic details for all works cited in this repository are in [references.md](references.md).

- Carlini, N., Athalye, A., Papernot, N., et al. (2019). On evaluating adversarial robustness. arXiv:1902.06705. <https://arxiv.org/abs/1902.06705>
- Greenblatt, R., Shlegeris, B., Sachan, K., & Roger, F. (2024). AI control: Improving safety despite intentional subversion. *International Conference on Machine Learning (ICML 2024)*. <https://arxiv.org/abs/2312.06942>
- Hines, K., Lopez, G., Hall, M., Zarfati, F., Zunger, Y., & Kiciman, E. (2024). Defending against indirect prompt injection attacks with spotlighting. arXiv:2403.14720. <https://arxiv.org/abs/2403.14720>
- Nasr, M., Carlini, N., Sitawarin, C., et al. (2025). The attacker moves second: Stronger adaptive attacks bypass defenses against LLM jailbreaks and prompt injections. arXiv:2510.09023. <https://arxiv.org/abs/2510.09023>
- Yao, S., Shinn, N., Razavi, P., & Narasimhan, K. (2025). τ-bench: A benchmark for tool-agent-user interaction in real-world domains. *International Conference on Learning Representations (ICLR 2025)*. <https://arxiv.org/abs/2406.12045>
