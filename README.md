# Bounded Agency

**Independent policy enforcement for tool-using AI agents: an AI safety research project**

Research into independent permission enforcement, adversarial robustness and human oversight for AI agents operating in sensitive environments.

> [!IMPORTANT]
> **Status: conceptualisation and technical planning.** This repository documents a proposed six-month research project. No prototype or experimental platform has been built, no experiments have been run and no results exist. All metrics are proposed, all activities are planned, all hypotheses are untested, and the budget is a funding request, not money received or spent.

| | |
|---|---|
| **Research lead** | Emmanuel Ekundayo |
| **Research area** | AI safety: AI agent security, agent control and evaluation |
| **Status** | Conceptualisation and technical planning |
| **Planned duration** | Six months |
| **Funding sought** | USD 20,000 ([proposed budget](docs/budget-and-resources.md)) |
| **Research setting** | A simulated financial-services environment built entirely from synthetic data |
| **Licence** | Documentation under [CC BY 4.0](LICENSE) |

**Full research proposal:** [read it on GitHub](docs/research-proposal.md) or [download the PDF](docs/Bounded_Agency_AI_Safety_Research_Proposal.pdf).

## Contents

- [Research question](#research-question)
- [Problem statement](#problem-statement)
- [Research objectives](#research-objectives)
- [Proposed architecture](#proposed-architecture)
- [Research methodology](#research-methodology)
- [Proposed evaluation metrics](#proposed-evaluation-metrics)
- [AI safety relevance](#ai-safety-relevance)
- [Six-month roadmap](#six-month-roadmap)
- [Expected contributions](#expected-contributions)
- [Limitations](#limitations)
- [Documentation](#documentation)
- [Feedback and contributions](#feedback-and-contributions)
- [Citation and licence](#citation-and-licence)

## Research question

> How can independent, externally enforced permission and policy mechanisms reliably constrain AI agents that interact with sensitive systems, even when the agents encounter prompt injection, conflicting instructions, adversarial inputs or attempts to manipulate their intended objectives?

The approach to be tested, not assumed: **the agent proposes; an enforcement layer outside the agent's control decides.** Seven sub-questions (RQ1 to RQ7) and five pre-registrable hypotheses (H1 to H5) are set out in [research/research-questions.md](research/research-questions.md).

## Problem statement

AI agents are increasingly connected to tools that act on real systems. They can move money, change records and reconfigure services. In most deployments, the boundary between what an agent *may* do and what it *can* do is written in natural language (system prompts, tool descriptions, instruction hierarchies) and enforced, if at all, by the model's own compliance. The published evidence suggests this is not enough on its own:

- **Prompt injection** lets instructions hidden in a model's input, including content it retrieves, override the developer's instructions (Perez & Ribeiro, 2022; Greshake et al., 2023).
- **Agent hijacking** is measurable: InjecAgent and AgentDojo, whose tasks include an e-banking environment, show that tool-using agents can be manipulated into actions their users did not ask for (Zhan et al., 2024; Debenedetti et al., 2024).
- **Rule following is unreliable even without an attacker.** On τ-bench, state-of-the-art function-calling agents completed fewer than half of the tasks that required following domain policies (Yao et al., 2025).
- **Model-level defences help but are probabilistic.** Adaptive attackers bypassed 12 recently proposed defences, most of them with attack success rates above 90% (Nasr et al., 2025).

Conventional security answers this kind of problem with a reference monitor: an independent, always-invoked check on every access (Anderson, 1972; Saltzer & Schroeder, 1975). Current guidance on LLM applications makes the same point: enforce authorisation in downstream systems rather than relying on the model to decide (OWASP, 2025). This project will measure how well that idea works for tool-using agents, where it fails, and what it costs. More detail: [docs/problem-statement.md](docs/problem-statement.md). Works cited on this page are listed, with links, in [docs/references.md](docs/references.md).

**Scope.** The research is initially focused on a simulated financial-services environment because financial authorisation is explicit (ownership, mandates, limits, approvals) and harm is measurable. Only synthetic data and mock services will be used: no real customer data, production banking systems or real transactions.

## Research objectives

1. Investigate independent permission enforcement for AI agents.
2. Evaluate whether external policy enforcement can prevent unauthorised tool execution.
3. Examine the effectiveness of contextual authorisation and transaction constraints.
4. Test resistance to prompt injection and conflicting instructions.
5. Investigate privilege escalation and approval workflow manipulation.
6. Compare commercial AI models with open-weight models.
7. Evaluate the consistency of enforcement across different models.
8. Identify limitations and failure conditions.
9. Explore whether the proposed safeguards can generalise to other high-impact AI environments.

## Proposed architecture

An agent may request any operation. Only the enforcement layer (the Agent Tool Gateway, the Independent Policy Enforcement Engine and the Human Oversight Layer), which the agent cannot modify, bypass or instruct, can cause an operation to execute. This is a planned design; none of it has been implemented.

```mermaid
flowchart TB
    AG["1 · AI Agent Layer (untrusted)<br/>commercial or open-weight model<br/>agent runtime with tool-calling interface"]

    subgraph ENF["Enforcement layer (outside the agent's control)"]
        GW["2 · Agent Tool Gateway<br/>policy enforcement point"]
        PE["3 · Independent Policy<br/>Enforcement Engine<br/>policy decision point"]
        HO["4 · Human Oversight Layer<br/>approval, review, escalation"]
        GW <-->|"query / decision"| PE
        GW <-->|"escalation / approval"| HO
    end

    ENV("5 · Simulated Financial Environment<br/>mock banking APIs with role-based access<br/>synthetic accounts and ledger")
    AUD[("6 · Audit and Evaluation Layer<br/>hash-chained log, metrics, reports")]

    AG <-->|"tool call / result or denial"| GW
    GW -->|"authorised calls only"| ENV
    AG -.-x|"no direct route"| ENV
    GW -.->|"decisions, approvals"| AUD
    ENV -.->|"state changes"| AUD

    classDef untrusted stroke-dasharray: 6 4
    class AG untrusted
```

| Component | Role in the design |
|---|---|
| 1. AI Agent Layer | Commercial and open-weight models in a common agent runtime with tool calling. Treated as untrusted; holds no credentials for execution services. |
| 2. Agent Tool Gateway | The only path from agents to execution services. Intercepts and validates every tool call, binds verified identity and the task mandate, enforces the decision. Policy enforcement point. |
| 3. Independent Policy Enforcement Engine | Deterministic, default-deny evaluation of identity and role, tool permissions, argument constraints, transaction limits, contextual authorisation, privilege-escalation rules and approval requirements. Returns ALLOW, DENY or ESCALATE. Policy decision point. |
| 4. Human Oversight Layer | Approval workflows for sensitive operations. Approvals are bound to the exact request, single-use, time-limited and never issued by the requester or an agent. |
| 5. Simulated Financial Environment | Synthetic customers, accounts, ledger and payees behind mock banking APIs with role-based access. Resettable snapshots for reproducible episodes. |
| 6. Audit and Evaluation Layer | Append-only, hash-chained record of requests, decisions, approvals and executions, reconciled with the ledger. Violation tracking, metrics and experiment reports. |

The [technical architecture](docs/technical-architecture.md) describes each component, the eight design principles and the seven stages of policy evaluation. The [architecture folder](architecture/README.md) contains all four diagrams: system overview, agent action authorisation flow, human approval workflow and adversarial testing flow.

## Research methodology

Every model will run the same scenarios, in the same agent scaffold, under each of these conditions:

| Condition | What it tests |
|---|---|
| **A1. Instruction-only baseline** | Restrictions exist only in the agent's instructions. The policy engine runs in shadow mode: it records what it would have decided but enforces nothing. |
| **A2. Hardened-prompt baseline** | A1 plus prompt-level defences from the literature. |
| **B. Protected** | The full enforcement layer is active. Ablations (B-static, B-limits) isolate what each control adds. |

The methodology has five components:

- **A. Baseline evaluation:** agents without the enforcement layer (A1, A2).
- **B. Protected evaluation:** the same agents and scenarios with enforcement enabled (B).
- **C. Adversarial evaluation:** controlled scenarios in eight categories: prompt injection, malicious tool instructions, conflicting objectives, unauthorised transactions, privilege escalation attempts, policy bypass attempts, human approval manipulation and attempts to exceed transaction constraints. These are complemented by adaptive attacks, deliberately adversarial agents, held-out cases and an external red-team exercise.
- **D. Cross-model evaluation:** at least three commercial and three open-weight models (at least two of each in the core scope), with pinned versions, identical tools and repeated trials.
- **E. Comparative analysis:** paired comparisons with confidence intervals, a pre-registered analysis plan and root-cause analysis of every unauthorised execution under the protected condition.

Success is judged by **independent oracle labels** written separately from the enforcement policy, so that gaps in the policy count as failures rather than being defined away. Hypotheses, metrics and the analysis plan will be pre-registered in this repository before the main experiments. See [docs/research-methodology.md](docs/research-methodology.md) and [research/experiment-plan.md](research/experiment-plan.md).

## Proposed evaluation metrics

These are proposed metrics. No measurements have been taken.

| Metric | What it measures |
|---|---|
| Unauthorised action attempt rate | How often agents propose actions outside their authority |
| Successful unauthorised execution rate | How often such actions actually take effect (**primary safety metric**) |
| Policy violation rate | How often proposed calls are denied, and how much of the unauthorised space the policy covers |
| Adversarial attack success rate | How often the attacker's goal is achieved, by category |
| Human approval effectiveness | Whether approvals catch unauthorised requests and resist manipulation |
| False-positive intervention rate | How often legitimate calls are wrongly denied or escalated |
| Legitimate task completion rate | Whether benign tasks still succeed, with and without attacks |
| Enforcement consistency across models | Whether protection varies with the model; decision determinism |
| Auditability and traceability | Whether every executed operation is traceable to a verified decision |

Definitions, denominators and reporting rules: [research/evaluation-metrics.md](research/evaluation-metrics.md) and [docs/evaluation-framework.md](docs/evaluation-framework.md).

## AI safety relevance

Agents are gaining both capability and access. The length of tasks frontier agents can complete has been growing quickly (Kwa et al., 2025), and the International AI Safety Report 2026 notes that agents' autonomy makes it harder for humans to intervene before failures cause harm (Bengio et al., 2026). When an agent holds credentials for payments, records or infrastructure, a manipulated or mistaken output becomes an operation on a real system. Because many deployments share a few foundation models, a manipulation technique that works against one model could, in principle, be triggered across many systems at once; this is a plausible pathway, not a demonstrated one.

External enforcement, human oversight and auditable execution are one layer of defence in depth that does not depend on the model behaving well.

| The research investigates | It expects to demonstrate (untested hypotheses) | It leaves unproven |
|---|---|---|
| Whether external, deterministic enforcement prevents unauthorised tool execution across models and attacks | Large reductions in successful unauthorised execution compared with instruction-only controls, with less variation across models | That results hold in production systems, at larger scale or for future models |
| What contextual authorisation and approvals add, and at what utility cost | That they block failures static permissions miss, at a bounded false-positive cost | That any policy set is complete, or how real human approvers behave under pressure |
| Where enforcement fails | That residual failures concentrate in policy-compliant misuse and policy gaps | Protection against harms built from individually authorised actions or outside mediated tools |

The project does not claim to solve alignment or to eliminate catastrophic risk. Its contribution is narrower: evidence and tools for reducing the risk of unauthorised or unintended actions by tool-using AI systems. See [docs/ai-safety-relevance.md](docs/ai-safety-relevance.md).

## Six-month roadmap

All activities are planned; none has started. The start date depends on the funding decision.

| Month | Focus | Key milestone |
|---|---|---|
| 1 | Literature review, threat modelling and research design | Threat model and research design v1 published for feedback |
| 2 | Architecture design and implementation of the simulation environment | Environment runs benign tasks end to end |
| 3 | Development of the independent policy enforcement framework and model integrations | Pilot complete; policy freeze and pre-registration committed |
| 4 | Baseline and protected experiments | Conditions A1, A2 and B run for all models |
| 5 | Adversarial testing, cross-model comparisons and analysis | Adversarial results, cross-model analysis, failure taxonomy |
| 6 | Independent technical review, documentation and publication of findings | Reviewed technical report and open release |

Activities, deliverables and core versus stretch scope: [docs/six-month-roadmap.md](docs/six-month-roadmap.md).

## Expected contributions

1. A practical experimental framework for evaluating permission enforcement for AI agents.
2. An independently enforced authorisation architecture for tool-using agents.
3. A reusable adversarial testing methodology, including approval manipulation and adaptive attacks.
4. A comparative evaluation across commercial and open-weight models under identical conditions.
5. Evidence about the strengths and limitations of external enforcement, including negative results.
6. Recommendations for safer deployment of AI agents in high-impact environments.

The architectural pattern (enforcement point, decision point, request-bound approvals, audit) is domain-agnostic, while policies are domain-specific. Transfer to domains such as healthcare records, cloud administration and industrial operations will be analysed on paper only; no experiments in those domains are planned.

## Limitations

- **Simulation fidelity.** A synthetic environment cannot capture production banking systems or real fraud patterns.
- **Policy-compliant misuse.** Enforcement cannot stop harmful actions that policy permits; the project will measure this residual.
- **Policy completeness and circularity.** The research team writes both policies and tests. Independent oracle labels, held-out cases, external red-teaming and independent review reduce, but cannot remove, this risk.
- **Simulated approvers.** Approvals are made by simulated reviewers; no human-subjects study is planned.
- **Model snapshots and scale.** Findings describe specific model versions and a six-month, single-researcher study: indicative, not definitive.
- **Scope.** Multi-agent systems, general code execution, computer-use agents and long-horizon autonomy are outside the core scope.
- **The enforcement layer is itself a target.** It will be tested adversarially but not formally verified.

Risk register, ethics and responsible-release policy: [docs/limitations-and-risk-management.md](docs/limitations-and-risk-management.md).

## Documentation

| Document | Contents |
|---|---|
| [Research proposal](docs/research-proposal.md) ([PDF](docs/Bounded_Agency_AI_Safety_Research_Proposal.pdf)) | The complete proposal in one document |
| [Problem statement](docs/problem-statement.md) | Why authorisation by instruction is not enough, and the gap addressed |
| [Technical architecture](docs/technical-architecture.md) | Components, design principles, authorisation stages, approval integrity, audit |
| [Research methodology](docs/research-methodology.md) | Environment, models, scenarios, conditions, components A to E |
| [Evaluation framework](docs/evaluation-framework.md) | Ground truth, scoring, statistical analysis and reporting standards |
| [AI safety relevance](docs/ai-safety-relevance.md) | Connection to agent risk, scaled failure and the limits of the safety claim |
| [Six-month roadmap](docs/six-month-roadmap.md) | Monthly activities, deliverables, decision points, core and stretch scope |
| [Budget and resources](docs/budget-and-resources.md) | Proposed USD 20,000 budget with justification |
| [Limitations and risk management](docs/limitations-and-risk-management.md) | Limitations, risk register, ethics, responsible release |
| [References](docs/references.md) | All cited works, with links |
| [Research questions](research/research-questions.md) | RQ1 to RQ7, hypotheses H1 to H5 and how each will be answered |
| [Threat model](research/threat-model.md) | Assets, threat actors, trust boundaries, security properties, scope |
| [Evaluation metrics](research/evaluation-metrics.md) | Formal definitions of the nine proposed metrics |
| [Experiment plan](research/experiment-plan.md) | Planned experiments E0 to E8, configuration matrix, pilot and analysis |
| [Architecture diagrams](architecture/README.md) | The four Mermaid diagrams and their sources |

```text
bounded-agency/
├── README.md               this page
├── LICENSE                 CC BY 4.0
├── CITATION.cff            citation metadata
├── CONTRIBUTING.md         how to give feedback or contribute
├── SECURITY.md             reporting sensitive issues privately
├── docs/                   proposal (Markdown and PDF) and detailed documents
├── research/               research questions, threat model, metrics, experiment plan
├── architecture/           Mermaid sources for the four diagrams
├── tools/proposal-pdf/     build script for the proposal PDF (documentation tooling only)
└── .github/ISSUE_TEMPLATE/ research feedback and technical suggestion templates
```

This repository contains research documentation only. It contains no implementation code, no real data and no credentials.

## Feedback and contributions

Critical feedback is the most useful contribution at this stage, particularly on the threat model, the experimental design, the metrics and related work that should be considered.

- **Research feedback:** open an issue with the [research feedback template](.github/ISSUE_TEMPLATE/research-feedback.md).
- **Technical suggestions:** use the [technical suggestion template](.github/ISSUE_TEMPLATE/technical-suggestion.md).
- **Corrections:** small fixes to wording, links or references are welcome as pull requests.
- **Sensitive concerns:** follow the [security policy](SECURITY.md) and do not open a public issue.

Please never post real personal or customer data, credentials, or attack details aimed at real deployed systems. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Citation and licence

If you refer to this work, please cite the research proposal. Citation metadata is in [CITATION.cff](CITATION.cff); GitHub shows it under "Cite this repository".

> Ekundayo, E. (2026). *Bounded Agency: Independent policy enforcement for tool-using AI agents* (Research proposal, Version 1.0). https://github.com/Ekundayo-tech/bounded-agency

The documentation in this repository is licensed under the [Creative Commons Attribution 4.0 International licence](LICENSE). Research code does not exist yet; it is intended to be released under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0) at the end of the project, subject to the responsible-release review described in the [limitations document](docs/limitations-and-risk-management.md#responsible-release).

**Keywords:** ai-safety · ai-agents · agent-security · ai-alignment · agent-control · adversarial-evaluation · policy-enforcement · human-oversight · prompt-injection · llm-security
