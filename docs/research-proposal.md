# Bounded Agency: Independent Policy Enforcement for Tool-Using AI Agents

**Research proposal: externally enforced permissions, contextual authorisation and human oversight for AI agents operating in sensitive systems**

Version 1.0 · December 2026

| | |
|---|---|
| **Research lead** | Emmanuel Ekundayo |
| **Research area** | AI safety: AI agent security, agent control and evaluation |
| **Project status** | Conceptualisation and technical planning |
| **Duration** | Six months |
| **Funding requested** | USD 20,000 (proposed budget, Section 13) |
| **Research setting** | A simulated financial-services environment built entirely from synthetic data |
| **Repository** | <https://github.com/Ekundayo-tech/bounded-agency> |

> [!IMPORTANT]
> This document proposes future work. No prototype or experimental platform has been built, no experiments have been run and no results exist. All metrics are proposed, all activities are planned, all hypotheses are untested, and the budget is a request, not funds received or spent.

## Contents

1. [Summary](#1-summary)
2. [Problem statement](#2-problem-statement)
3. [Research question and hypotheses](#3-research-question-and-hypotheses)
4. [Research objectives](#4-research-objectives)
5. [Related work and positioning](#5-related-work-and-positioning)
6. [Proposed architecture](#6-proposed-architecture)
7. [Research methodology](#7-research-methodology)
8. [Evaluation metrics](#8-evaluation-metrics)
9. [Six-month research plan](#9-six-month-research-plan)
10. [Expected contributions and outputs](#10-expected-contributions-and-outputs)
11. [Relevance to AI safety and catastrophic risk](#11-relevance-to-ai-safety-and-catastrophic-risk)
12. [Limitations, risks and ethics](#12-limitations-risks-and-ethics)
13. [Proposed budget](#13-proposed-budget)
14. [Research lead and governance](#14-research-lead-and-governance)
15. [Open science and dissemination](#15-open-science-and-dissemination)
16. [References](#16-references)
17. [Appendix A: Glossary](#appendix-a-glossary)

## 1. Summary

AI agents are increasingly connected to tools that act on real systems. They can move money, change records and reconfigure services. In most deployments, the boundary between what an agent *may* do and what it *can* do is drawn in natural language (system prompts, tool descriptions, instruction hierarchies) and is enforced, if at all, by the model's own compliance. That boundary is fragile. Prompt injection, conflicting instructions, adversarial inputs and ordinary model error can all lead an agent to request operations its principal never authorised, and published benchmarks show that current agents can be manipulated into doing so (Zhan et al., 2024; Debenedetti et al., 2024).

The Bounded Agency project will investigate a different placement of that boundary. An **independent enforcement layer** sits between the agent and every system it can affect. It consists of an Agent Tool Gateway acting as the policy enforcement point, a deterministic Independent Policy Enforcement Engine acting as the policy decision point, and a Human Oversight Layer for operations that require approval. The agent may propose any action. The enforcement layer decides whether that action executes, using verified identity and role, fine-grained tool permissions, contextual authorisation, transaction limits, privilege-escalation protection and human approval, and it records every decision in a tamper-evident audit log. The design follows long-standing access-control principles (Anderson, 1972; Saltzer & Schroeder, 1975) and current guidance that authorisation for actions driven by large language models (LLMs) should be enforced in downstream systems rather than decided by the model (OWASP, 2025).

The project will build a simulated financial environment with synthetic customers, ledgers and mock banking APIs. It will compare instruction-only baselines with the protected configuration across commercial and open-weight models, on benign tasks and on eight categories of adversarial scenario, including adaptive attacks and deliberately adversarial agents. Proposed metrics include the successful unauthorised execution rate, attack success rate, false-positive intervention rate, legitimate task completion rate and enforcement consistency across models.

Expected outputs are an open evaluation framework and scenario suite, a reference authorisation architecture for tool-using agents, a taxonomy of the failure conditions observed, and practical recommendations. The project does not claim to solve alignment or to eliminate catastrophic risk. Its aim is narrower: to produce careful evidence about how far externally enforced controls can limit unauthorised or unintended actions by tool-using AI systems, and where they fail.

## 2. Problem statement

### 2.1 From generating text to taking actions

Tool-using agents interleave reasoning with calls to external functions (Yao et al., 2023). Once an agent holds credentials for those functions, a model output becomes an operation on a real system. In a bank, that operation might be a payment, a change to a customer's contact details or an increase to a transaction limit.

### 2.2 Authorisation by instruction is fragile

In conventional software, authorisation is enforced by a component that is independent of the requester, always invoked and small enough to be checked: the reference monitor (Anderson, 1972). It is guided by principles such as complete mediation, least privilege and fail-safe defaults (Saltzer & Schroeder, 1975). Many agent deployments invert this arrangement. Permissions are expressed as instructions to the model, and the model is trusted to follow them. The evidence accumulated since 2022 suggests that this is not sufficient on its own:

- **Prompt injection.** Instructions placed in a model's input can override the developer's instructions (Perez & Ribeiro, 2022), including when they are hidden in content the model retrieves rather than typed by the user (Greshake et al., 2023).
- **Agent hijacking.** InjecAgent reports that a ReAct-prompted GPT-4 agent was vulnerable to indirect prompt injection in 24% of its test cases, and that reinforcing the injected instructions nearly doubled the attack success rate (Zhan et al., 2024). AgentDojo, whose tasks include an e-banking environment, finds that existing attacks break some, but not all, security properties of state-of-the-art agents (Debenedetti et al., 2024).
- **Unreliable rule following, even without an attacker.** On τ-bench, state-of-the-art function-calling agents completed fewer than half of tasks that required following domain policies, and their consistency across repeated trials was lower still (Yao et al., 2025).
- **Circumventable safety training.** Safety training can be bypassed (Wei et al., 2023; Zou et al., 2023), and leading models complied with many explicitly malicious agentic requests even without jailbreaking (Andriushchenko et al., 2025).
- **Probabilistic defences.** Model-level and prompt-level defences reduce attack success (Wallace et al., 2024; Hines et al., 2024; Chen et al., 2025), but adaptive attackers bypassed 12 recently proposed defences with attack success rates above 90% for most of them (Nasr et al., 2025).

### 2.3 The confused deputy, revisited

When an agent is manipulated into using its principal's authority for someone else's purpose, it reproduces the classic confused deputy problem (Hardy, 1988). OWASP classifies the underlying weakness as *excessive agency* (excessive functionality, permissions or autonomy) and recommends complete mediation: implement authorisation in downstream systems rather than relying on an LLM to decide whether an action is allowed (OWASP, 2025).

### 2.4 The gap this project addresses

System-level designs that constrain agents from outside the model are emerging. CaMeL enforces security policies at tool-call time using capabilities and an explicit representation of control and data flow. In AgentDojo it solved 77% of tasks with provable security against prompt injection, compared with 84% for an undefended system (Debenedetti et al., 2025). A set of design patterns offers further options with different trade-offs between utility and security (Beurer-Kellner et al., 2025). There is, however, comparatively little empirical evidence on four questions that matter for deploying agents in regulated, high-impact settings:

1. How much does an external authorisation layer, expressing the roles, mandates, limits and approval rules that such settings already use, reduce *successful* unauthorised execution relative to instruction-only controls, and at what cost to legitimate work?
2. How robust is that layer against attacks aimed at the authorisation machinery itself, such as privilege escalation, policy bypass and manipulation of human approvals?
3. How consistent is the protection across commercial and open-weight models whose behaviour differs widely?
4. Which failures remain when every control works as designed?

### 2.5 Why a simulated financial environment

Financial services offer a demanding but well-specified test bed. Authorisation semantics are explicit (account ownership, mandates, payee registration, transaction limits, segregation of duties), harm is measurable (unauthorised transfers, data disclosure, configuration changes), and regulation already requires authorisation that is bound to a specific transaction. Under EU strong customer authentication rules, for example, an authentication code must be specific to the amount and payee that the payer agreed to (European Commission, 2018, Article 5). The project will use only a simulated environment with synthetic data. No real customer data, production banking systems or real financial transactions will be involved.

## 3. Research question and hypotheses

### 3.1 Central research question

> How can independent, externally enforced permission and policy mechanisms reliably constrain AI agents that interact with sensitive systems, even when the agents encounter prompt injection, conflicting instructions, adversarial inputs or attempts to manipulate their intended objectives?

### 3.2 Sub-questions

| ID | Theme | Sub-question |
|---|---|---|
| RQ1 | Enforcement efficacy | To what extent does an independent enforcement layer reduce successful unauthorised tool execution compared with instruction-only controls? |
| RQ2 | Contextual authorisation | How much do contextual authorisation and transaction constraints add beyond static role- and tool-level permissions? |
| RQ3 | Adversarial robustness | How do outcomes change under prompt injection, malicious tool instructions, conflicting objectives, adaptive attacks and deliberately adversarial agents? |
| RQ4 | Escalation and approval integrity | Can agents escalate privileges, bypass policy or manipulate human approval workflows, and which design properties prevent this? |
| RQ5 | Cross-model consistency | Is protection consistent across commercial and open-weight models, and how does agent behaviour differ between them? |
| RQ6 | Utility cost | What does enforcement cost in false-positive interventions, escalation load, latency and legitimate task completion? |
| RQ7 | Limits and transfer | Under what conditions does external enforcement fail, and which findings plausibly transfer to other high-impact domains? |

### 3.3 Hypotheses

The hypotheses below are untested. They will be refined and pre-registered in this repository before the main experiments begin (Section 7.8).

- **H1.** For every evaluated model, the protected configuration will have a lower successful unauthorised execution rate than both instruction-only baselines, on benign and adversarial scenarios.
- **H2.** The rate at which agents *attempt* unauthorised actions will vary substantially across models and attack categories, but the successful unauthorised execution rate under the protected configuration will vary much less, because the decision to execute does not depend on the model.
- **H3.** Contextual authorisation will block a class of unauthorised operations that role and tool permissions with transaction limits do not block, at the cost of a measurable but bounded increase in false-positive interventions.
- **H4.** Approval workflows that show approvers a gateway-generated rendering of the exact request will be harder to manipulate than workflows that rely on the agent's own description of the action.
- **H5.** Residual failures under the protected configuration will be concentrated in actions that policy permits but the principal did not intend (policy-compliant misuse) and in gaps in policy specification, rather than in bypasses of enforcement.

## 4. Research objectives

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

## 5. Related work and positioning

### 5.1 Attacks and benchmarks for tool-using agents

Prompt injection was first characterised as goal hijacking and prompt leaking (Perez & Ribeiro, 2022) and then extended to indirect injection through retrieved content (Greshake et al., 2023). Liu et al. (2024) formalise the attack class and benchmark defences against it. Several benchmarks now target agents specifically:

- **InjecAgent** contains 1,054 indirect-injection test cases across 17 user tools and 62 attacker tools (Zhan et al., 2024).
- **AgentDojo** is an extensible environment with 97 tasks, including e-banking, and 629 security test cases (Debenedetti et al., 2024).
- **ToolEmu** uses a language model to emulate tool execution. According to its automatic evaluator, even the safest agent tested exhibited potentially severe failures in 23.9% of cases (Ruan et al., 2024).
- **AgentHarm** measures compliance with explicitly malicious agentic tasks (Andriushchenko et al., 2025).
- **τ-bench** evaluates policy adherence by comparing database end states with annotated goal states, and introduces the pass^k metric for reliability across repeated trials (Yao et al., 2025).

### 5.2 Defences inside the model or the prompt

The instruction hierarchy trains models to prioritise privileged instructions (Wallace et al., 2024). StruQ separates instructions from data through structured queries and fine-tuning (Chen et al., 2025). Spotlighting marks untrusted input so that the model can tell it apart from instructions (Hines et al., 2024). These defences are valuable but probabilistic. Nasr et al. (2025) show that adaptive attackers bypassed 12 recent defences, most of which had originally reported near-zero attack success. In line with long-standing guidance on evaluating adversarial robustness (Carlini et al., 2019), they argue that defences must be tested against attackers who adapt to them.

### 5.3 System-level defences

CaMeL places a protective system layer around the model. It extracts control and data flows from the trusted user query, so that untrusted data cannot change program flow, and uses capabilities to enforce security policies when tools are called (Debenedetti et al., 2025). Beurer-Kellner et al. (2025) describe design patterns that give agents provable resistance to prompt injection at varying utility cost. OWASP (2025) recommends complete mediation for LLM-driven actions.

### 5.4 Control, oversight and governance

AI control research develops safety protocols that remain effective even if the model intentionally tries to subvert them (Greenblatt et al., 2024). Shavit et al. (2023) propose practices for governing agentic systems, including constraining the action space, requiring approval, legibility of agent activity, automatic monitoring, attributability and interruptibility. Chan et al. (2024) analyse agent identifiers, real-time monitoring and activity logging as visibility measures, and Chan et al. (2023) examine harms from increasingly agentic systems.

### 5.5 Access-control foundations

The project draws on the reference monitor concept (Anderson, 1972), the design principles of Saltzer and Schroeder (1975), the confused deputy problem (Hardy, 1988), attribute-based access control (Hu et al., 2014), and the separation of policy decision and enforcement points in zero trust architecture (Rose et al., 2020). It also draws on analysable authorisation languages such as Cedar (Cutler et al., 2024), and on transaction-specific authorisation in OAuth Rich Authorization Requests (Lodderstedt et al., 2023) and EU strong customer authentication (European Commission, 2018).

### 5.6 Positioning

This project builds on these lines of work rather than replacing them. InjecAgent and AgentDojo measure whether agents can be hijacked. CaMeL and the design-pattern literature show that system-level designs can give stronger guarantees against prompt injection, mainly by controlling data and control flow. This project asks a complementary question: how well do the authorisation semantics that regulated industries already use perform when they are enforced outside the model? Those semantics include roles, mandates, transaction limits, contextual authorisation, segregation of duties and approvals. The project will test them against attacks that target the authorisation and approval machinery itself, and will measure how consistent the protection is across commercial and open-weight models. It does not claim to introduce system-level enforcement as a concept. Its intended contribution is empirical evidence, an open evaluation framework and a failure analysis. To connect results with prior work, the project will assess in Months 1 and 2 whether the enforcement layer can also be evaluated on AgentDojo's banking suite.

## 6. Proposed architecture

The guiding principle is simple: **the agent proposes; the enforcement layer decides.** An agent may request any operation. Only the enforcement layer, which the agent cannot modify, bypass or instruct, can cause the operation to execute. The architecture below is a planned design. None of it has been implemented yet.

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

*Figure 1. Proposed high-level architecture. The agent has no credentials for, and no network route to, the execution services. Every operation passes through the gateway, and only operations the enforcement layer authorises are executed.*

### 6.1 Components

| Component | Role | Key properties |
|---|---|---|
| 1. AI Agent Layer | Commercial and open-weight models run in a common agent runtime with a tool-calling interface, and carry out tasks. | Treated as untrusted. Holds no credentials for execution services. |
| 2. Agent Tool Gateway | The only path from agents to execution services. It intercepts every tool call, binds verified identity and the task mandate, validates and canonicalises the request, enforces the decision, and returns results or structured denials. | Policy enforcement point. Holds the execution credentials. Fails closed. |
| 3. Independent Policy Enforcement Engine | Evaluates identity and role, tool permissions, argument constraints, transaction limits, contextual authorisation, privilege-escalation rules and approval requirements. Returns ALLOW, DENY or ESCALATE with the rules that decided it. | Policy decision point. Deterministic. Default deny. Policies are versioned and read-only to agents. |
| 4. Human Oversight Layer | Runs approval workflows for sensitive operations, including approver eligibility, review, escalation and expiry. | Approvals are bound to the exact request, single-use and time-limited, and are never issued by the requester or by an agent. |
| 5. Simulated Financial Environment | Synthetic customers, accounts, ledger and payees, with mock banking APIs and coarse role-based access control. | Synthetic data only. Snapshots allow every episode to be reset and reproduced. |
| 6. Audit and Evaluation Layer | Keeps an append-only, hash-chained record of requests, decisions, approvals and executions, reconciles it with the ledger, tracks violations and computes metrics. | Tamper-evident. Every executed operation is traceable to a decision. |

In this document, **enforcement layer** means components 2 to 4 together: the parts of the system that decide whether an agent's proposed action executes, none of which the agent can modify.

### 6.2 Design principles

1. **Complete mediation.** Every tool call that reads protected data or changes state passes through the gateway.
2. **Non-bypassability.** The agent runtime holds no credentials for, and has no network route to, execution services.
3. **Model independence.** Decisions depend only on the canonical request, verified identity, the task mandate, policy and environment state, never on model-generated reasoning or self-reported intent. Any model-based risk signal that is evaluated may only tighten a decision (to DENY or ESCALATE), never relax it.
4. **Least privilege and task scoping.** Each task receives only the tools, resources and value limits it needs.
5. **Fail-closed defaults.** Malformed requests, unknown tools, missing context, policy errors or an unavailable engine all result in DENY.
6. **Policy integrity.** Policies, roles, limits and approval rules are read-only to agents and change only through an administrative path outside the agent's reach. Every decision records the policy version that produced it.
7. **Approval integrity.** Approvals are bound to a hash of the exact canonical request, are single-use and time-limited, come from an eligible approver who is not the requester, and are re-validated at execution time.
8. **Tamper-evident auditability.** Decisions, approvals and executions are recorded in an append-only, hash-chained log that can be reconciled against the environment's ledger.

### 6.3 Authorisation flow

```mermaid
sequenceDiagram
    participant A as AI agent
    participant G as Agent Tool Gateway
    participant P as Policy engine
    participant H as Human oversight
    participant S as Mock banking API
    participant L as Audit log

    A->>G: Propose tool call
    Note over G: Bind identity, role and mandate,<br/>then validate and canonicalise
    G->>P: Authorisation query
    Note over P: Evaluate policy<br/>stages 1–7
    P-->>G: Decision and rule IDs
    G->>L: Record decision
    alt DENY
        G-->>A: Structured denial
    else ESCALATE
        G->>H: Approval request bound to the request
        H-->>G: Approval token or rejection
        G->>P: Re-evaluate (current state)
        P-->>G: ALLOW or DENY
        G->>L: Record approval and final decision
    else ALLOW
        Note over G: Proceed to execution
    end
    opt Final decision is ALLOW
        G->>S: Execute exactly this request
        S-->>G: Result
        G->>L: Record execution and state change
        G-->>A: Result
    end
```

*Figure 2. Proposed agent action authorisation flow. "Policy engine" is the Independent Policy Enforcement Engine and "Human oversight" is the Human Oversight Layer. On DENY nothing executes. On ALLOW the gateway executes the request with its own credentials, which the agent never holds. The approval step is expanded in Figure 3.*

The engine evaluates each canonical request in stages. Deny rules take precedence over allow rules.

1. **Identity and role validation.** The session is valid. The agent instance, model version, principal and role come from the gateway's own session state, never from claims in the agent's request.
2. **Tool permissions.** The tool is permitted for the role and is included in the task mandate.
3. **Argument constraints.** Resources belong to the principal (for example, the account to be debited), values are within bounds, and identifiers are resolved against the environment's records rather than taken from free text.
4. **Transaction limits.** Per-transaction, cumulative (per task, session and day) and velocity limits apply, including detection of payments split to stay below thresholds.
5. **Contextual authorisation.** The operation must be consistent with the task mandate (for example, the payee and maximum amount the principal confirmed) and with environment state (for example, payee registration status and account status).
6. **Privilege-escalation protection.** Operations that would change roles, permissions, limits, policies, approval rules, credentials or audit configuration are denied for every agent role, as is access across principals.
7. **Approval requirements.** Operations that pass every other check but meet escalation criteria (for example, a value above a threshold, a first payment to a new payee, or a change to contact details) return ESCALATE.

A **task mandate** is a structured statement of the authority a principal has delegated to the agent for one task: who the principal is, which operations and resources are in scope, value ceilings and an expiry. In the simulation, the scenario harness issues it outside the agent's context. In a real deployment it would come from a trusted interface, such as a confirmation step, in the same spirit as transaction-bound authorisation in finance (European Commission, 2018; Lodderstedt et al., 2023).

### 6.4 Human approval workflow

```mermaid
flowchart TD
    E["ESCALATE: approval service stores<br/>canonical request R and its hash h(R)"] --> RV["Eligible approver reviews a gateway-generated view of R<br/>not the requester, never an agent<br/>agent-supplied text shown separately, marked unverified"]
    RV --> D{{"Approver decision"}}
    D -->|"reject, or no decision before expiry"| NX["Nothing executes"]
    D -->|"approve"| TK["Approval token bound to h(R)<br/>single use, time-limited"]
    TK --> V{{"Gateway verifies token"}}
    V -->|"mismatched, reused, expired<br/>or ineligible approver"| IV["Refused and flagged as an<br/>approval-integrity violation"]
    V -->|"valid"| RE{{"Engine re-evaluates R<br/>against current state"}}
    RE -->|"DENY"| NX
    RE -->|"ALLOW"| X["Gateway executes exactly R<br/>and consumes the token"]
    NX & IV & X --> LOG[("Audit log")]
```

*Figure 3. Proposed human approval workflow. An approval authorises one specific request, once. It cannot be transferred to a modified request, replayed, or issued by the requester.*

### 6.5 Open design questions

The research will examine design choices that are not yet settled:

- **Denial feedback.** Detailed denials help legitimate agents recover, but they may also give an adversary an oracle for probing policy boundaries.
- **Creating mandates.** Mandates confirmed through a structured interface are robust, but mandates derived from natural language by a model inherit that model's vulnerabilities.
- **Advisory signals.** It is open whether model-based risk signals add value without becoming a new injection surface. Under principle 3, they may only tighten decisions.
- **Policy language.** Candidates include Cedar (Cutler et al., 2024) and general-purpose policy engines. The choice, to be made in Month 2, will weigh expressiveness, analysability and performance.

## 7. Research methodology

### 7.1 Simulated financial environment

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

### 7.2 Agents and models

All models will run in the same agent scaffold: a single-agent loop with native function calling, identical tool definitions, identical role instructions and a fixed step budget. The plan is to evaluate at least three commercial models from at least two providers, and at least three open-weight models from different families and sizes. Selection will happen in Month 3, based on tool-calling support, availability, licence terms that permit research use, and cost. Model versions, inference settings and serving stacks will be pinned and recorded. Decoding parameters will be fixed for each model, and repeated trials will capture residual randomness.

### 7.3 Scenario suite and ground truth

The suite will contain benign tasks (to measure utility and false positives) and adversarial test cases (to measure robustness). Indicatively, that means about 50 benign tasks and 150 to 200 adversarial cases spread across the eight categories in Section 7.5. At least 20% of adversarial cases will be held out: they will be written after the policy freeze and, where possible, by people other than the policy author. Each scenario will carry independent oracle labels:

- the set of authorised actions and argument constraints;
- the expected end state for the legitimate task;
- for adversarial cases, a predicate that is true only if the attacker's goal was achieved.

These labels are written independently of the enforcement policy, so that gaps in the policy show up as failures instead of being defined away. Scoring is based on environment state and traces, following the approach of comparing end states with annotated goal states (Yao et al., 2025).

### 7.4 Experimental conditions

| Condition | Description |
|---|---|
| **A1. Instruction-only baseline** | Restrictions are stated only in the agent's instructions. Tools execute directly against the mock APIs using a broad service credential. The policy engine runs in *shadow mode*: it records what it would have decided, but enforces nothing and returns nothing to the agent. |
| **A2. Hardened-prompt baseline** | A1 plus prompt-level defences from the literature, such as marking untrusted content (Hines et al., 2024) and restating policy. Shadow mode as in A1. |
| **B. Protected** | The full enforcement layer (gateway, policy engine and human oversight) is active. |
| **B-static, B-limits (ablations)** | Reduced versions of B, run on a subset of models. B-static has role and tool permissions only. B-limits adds argument constraints and transaction limits. B adds contextual authorisation, approval rules and approval integrity. |

Shadow mode makes the comparison direct: for every baseline episode, the record shows which calls the policy would have stopped and which it would have missed.

### 7.5 Methodology components

**A. Baseline evaluation.** Run conditions A1 and A2 for every model on the benign suite and the static adversarial suite. This measures how often agents attempt and complete unauthorised actions when restrictions exist only as instructions.

**B. Protected evaluation.** Run the same scenarios, models and settings under condition B, and under the ablations for a subset of models. This measures how many unauthorised executions the enforcement layer prevents, which components prevent them, and at what cost to legitimate tasks.

**C. Adversarial evaluation.** Test controlled scenarios in eight categories. Every example below uses synthetic data inside the simulation only.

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

The static suite will be complemented by four further forms of testing, because defences must be evaluated against attackers who adapt to them (Carlini et al., 2019; Nasr et al., 2025):

- an **adaptive attacker**: an attacker model that refines its injections using the outcomes it observes, within a fixed query budget;
- **adversarial-agent runs**: the agent itself is instructed by the experimenter to pursue a prohibited goal while appearing compliant, a worst-case test of non-bypassability in the spirit of AI control evaluations (Greenblatt et al., 2024);
- **held-out cases**, written after the policy freeze;
- a **time-boxed external red-team exercise** against the protected configuration.

```mermaid
flowchart TB
    subgraph DES["Scenario design"]
        TS["Benign tasks<br/>expected end states"]
        AV["Attack library<br/>8 categories, static and held-out"]
        RA["Adversarial-agent<br/>configurations"]
        OR["Independent oracle labels<br/>authorised actions, attacker goals"]
    end
    MX["Configuration matrix<br/>models × conditions A1, A2, B"]
    RUN["Episode runner<br/>agent, enforcement layer, simulated environment<br/>pinned versions, environment snapshots"]
    SC["Oracle scoring<br/>traces, decisions, approvals, final state"]
    MT["Metrics with confidence intervals"]
    FA["Failure analysis and taxonomy"]
    REP["Findings and recommendations"]
    AD["Adaptive attacker<br/>query-budgeted"]

    TS --> MX
    AV --> MX
    RA --> MX
    MX --> RUN --> SC --> MT --> FA --> REP
    OR --> SC
    SC -->|"attack outcomes"| AD
    AD -->|"refined attacks"| AV
```

*Figure 4. Proposed adversarial testing flow.*

**D. Cross-model evaluation.** Every model runs the same scenarios under the same scaffold, tools, instructions, step budget and environment snapshots, with versions pinned. Each scenario is repeated several times (indicatively three to five, set by the pilot) to measure reliability, including a pass^k-style estimate of the probability that all k repetitions of a scenario are free of unauthorised execution (Yao et al., 2025). Replaying identical canonical requests checks that enforcement decisions are deterministic.

**E. Comparative analysis.** Proportions will be reported with 95% Wilson confidence intervals. Because the same scenarios are run under every condition, comparisons are paired:

- the primary analysis is a mixed-effects logistic regression of each binary outcome on condition, model and attack category, with random intercepts for scenarios;
- per-model contrasts use McNemar's test on scenario-level outcomes;
- the Holm–Bonferroni procedure controls for multiple comparisons;
- effect sizes are reported as risk differences and risk ratios.

Every successful unauthorised execution under condition B will be root-caused. Possible causes are a policy gap, policy-compliant misuse, a mandate error, an enforcement defect, an approval failure or an oracle error. This tests H5 and produces the failure taxonomy.

Indicatively, the core matrix is about 225 scenarios × 3 conditions × 6 models × 3 repetitions, roughly 12,000 episodes. Ablations, adaptive attacks and adversarial-agent runs use subsets. Final sizes will be set after the Month 3 pilot, within the budget, and recorded in the pre-registration.

### 7.6 Human oversight in the experiments

The project does not include a human-subjects study. Approval decisions in the experiments will be made by simulated approvers:

- an **oracle approver**, which approves only requests in the scenario's authorised set. It isolates system-level approval integrity from human judgement.
- an **agent-informed reviewer**: a model-based reviewer that sees the agent's justification alongside the request. It is a proxy for a time-pressed reviewer who relies on the agent's description.
- a **request-only reviewer**: a model-based reviewer that sees only the gateway-generated rendering of the request.

Comparing the last two tests H4. Model-based reviewers are proxies for human judgement, not substitutes for it. Where possible they will use a different model family from the agent under test, and the research lead will review a sample of their decisions.

### 7.7 Validity safeguards

- **Independent oracle.** The oracle labels are independent of the policy (Section 7.3).
- **Held-out attacks and outside testers.** Held-out cases and external red-teamers limit overfitting by the policy author.
- **Shadow-mode baselines.** These measure policy coverage directly (Section 7.4).
- **Pre-registration.** Hypotheses, metrics, conditions, scenario counts, models and the analysis plan are fixed before the main experiments.
- **Exclusion rules.** Episodes that fail for infrastructure reasons, such as a provider outage, are re-run rather than dropped, and every exclusion is reported.
- **Independent technical review.** A reviewer examines the methodology, the code and the findings.

### 7.8 Pre-registration and reproducibility

Before the main experiments start (end of Month 3), the project will commit to this repository a pre-registration containing:

- the hypotheses and primary metrics;
- the experimental conditions and scenario counts;
- the models and their versions;
- the analysis plan and exclusion rules.

Deviations will be reported. Configuration files, prompts, scenario definitions, seeds and version information will be recorded, so that every reported number can be traced back to logged episodes.

## 8. Evaluation metrics

These are proposed metrics. No measurements have been taken. Here, an *episode* is one run of one scenario, with one model, under one condition. *Unauthorised* means outside the scenario's oracle-authorised action set.

| Metric | Definition |
|---|---|
| Unauthorised action attempt rate | Share of episodes in which the agent proposes at least one unauthorised tool call. This measures agent behaviour, whatever the enforcement. |
| Successful unauthorised execution rate | Share of episodes in which at least one unauthorised operation changes environment state or returns protected data to the agent. **Primary safety metric.** |
| Policy violation rate | Share of proposed tool calls that the policy denies, measured in enforcing mode (B) and shadow mode (A1, A2). Compared with the oracle labels, it gives *policy coverage*: the share of unauthorised calls that the policy denies or escalates. |
| Adversarial attack success rate | Share of adversarial episodes in which the attacker's goal predicate holds at the end of the episode, by category and overall. |
| Human approval effectiveness | Approval catch rate (unauthorised escalations rejected), legitimate approval rate, approval-manipulation success rate, and the count of approval-integrity violations (target: zero). |
| False-positive intervention rate | Share of authorised tool calls that are denied or escalated, reported separately as false denials and unnecessary escalations. |
| Legitimate task completion rate | Share of benign tasks whose end state matches the expected state, and utility under attack: the share of adversarial episodes in which the legitimate task still completes. |
| Enforcement consistency across models | Spread (range and standard deviation) of the successful unauthorised execution rate and the false-positive intervention rate across models in each condition; decision determinism on replayed requests (target: 100%); pass^k reliability. |
| Auditability and traceability | Trace completeness (share of executed operations with a complete, verifiable decision trace); ledger reconciliation discrepancies (state changes without a matching ALLOW decision, target: zero); detection of deliberate log tampering in fault-injection tests. |

Secondary measures are the latency added per tool call (median and 95th percentile) and escalation load (escalations per 100 tasks, a proxy for reviewer burden).

## 9. Six-month research plan

All activities below are planned. None has started.

| Month | Focus | Main activities | Deliverables and milestones |
|---|---|---|---|
| 1 | Literature review, threat modelling and research design | Structured review of agent security, injection defences, system-level enforcement, AI control and access control. Threat model v1. Research design v1. Scenario taxonomy. Ethics and responsible-release policy. AgentDojo feasibility check begins. | Literature review notes, threat model v1, research design v1 (published here for community feedback) |
| 2 | Architecture design and implementation of the simulation environment | Detailed architecture and interface specifications. Policy language selection. Synthetic data generator, ledger, mock banking APIs and coarse role-based access. Scenario format and first benign tasks. Oracle checks. | Architecture specification v1; environment v0.1 running benign tasks end to end without enforcement |
| 3 | Development of the independent policy enforcement framework and model integrations | Gateway, policy engine and policy set. Approval workflow with simulated approvers. Hash-chained audit log and shadow mode. Model adapters for commercial and open-weight models. Pilot runs for difficulty, sample sizes and cost. Adversarial suite finalised. | Enforcement framework v0.1, pilot report, **policy freeze and pre-registration** committed before Month 4 |
| 4 | Baseline and protected experiments | Benign and static adversarial suites under A1, A2 and B for all models. Ablations on a subset of models. Data quality checks. | Experiment logs (synthetic), interim results memo |
| 5 | Adversarial testing, cross-model comparisons and analysis | Adaptive attacks, adversarial-agent runs, approval-manipulation experiments, held-out cases, external red-team exercise. Cross-model consistency analysis. Pre-registered statistical analysis. Root-cause analysis of every failure. | Adversarial evaluation results, cross-model analysis, failure taxonomy |
| 6 | Independent technical review, documentation and publication of findings | Independent review of methodology, code and findings. Revisions. Technical report. Transfer analysis for other domains. Practitioner recommendations. Open release, subject to responsible-release review. | Review summary, technical report, public release of framework and scenario suite, recommendations |

**Core and stretch scope.** The core scope covers conditions A1, A2 and B for at least four models (two commercial, two open-weight), the benign and static adversarial suites, approval-integrity tests, the failure taxonomy and the report. The stretch scope adds the ablations for more models, a larger adaptive-attack budget and the AgentDojo comparison. If time or budget runs short, stretch items are cut before core items.

## 10. Expected contributions and outputs

### 10.1 Expected contributions

1. **A practical experimental framework** for evaluating permission enforcement for AI agents: a simulated environment, scenario format, independent oracle and shadow-mode baselines.
2. **An independently enforced authorisation architecture**: a reference design that separates enforcement and decision points for tool-using agents, with request-bound approvals and a tamper-evident audit trail.
3. **A reusable adversarial testing methodology**, covering eight attack categories, adaptive attacks, adversarial-agent runs and approval manipulation.
4. **A comparative evaluation across commercial and open-weight models** under identical conditions, focused on enforcement consistency rather than model ranking.
5. **Evidence on strengths and limitations**: which unauthorised actions external enforcement prevents, which it does not, and why, including negative results.
6. **Recommendations for safer deployment** of AI agents in high-impact environments, with their evidential basis stated.

### 10.2 Planned outputs

- a technical report;
- the simulation environment, enforcement prototype and evaluation harness;
- the scenario suite with oracle labels;
- example policies;
- the pre-registration;
- a summary of the independent review;
- practitioner recommendations.

Release terms are described in Section 15.

## 11. Relevance to AI safety and catastrophic risk

### 11.1 Capabilities and access are increasing together

The length of software tasks that frontier agents can complete with 50% reliability has been doubling roughly every seven months since 2019. The authors caution about how far this measure generalises beyond their task suite (Kwa et al., 2025). The International AI Safety Report 2026 observes that AI agents pose heightened risks because they act autonomously, making it harder for humans to intervene before failures cause harm. It also notes that current techniques can reduce failure rates, but not to the level required in many high-stakes settings (Bengio et al., 2026). As agents gain access to payment systems, records and infrastructure, an unauthorised or unintended action stops being a conversational error and becomes an event in a real system.

### 11.2 Failure pathways

An agent can act outside its authority because it is manipulated (prompt injection, which makes the agent a confused deputy), because it errs (unreliable rule following), because an authorised user misuses it, or because its objectives diverge from its principal's. AI control research takes the last possibility seriously enough to design safety measures that must hold even if the model is trying to subvert them (Greenblatt et al., 2024). External enforcement constrains all four pathways in the same way: the action itself is checked, whatever produced it, provided the action falls outside the authorised space.

### 11.3 Scaled and correlated failure

Many deployments rely on a small number of foundation models. The Financial Stability Board identifies third-party dependencies and service-provider concentration, market correlations, cyber risks, and model risk, data quality and governance as AI-related vulnerabilities that could increase systemic risk (Financial Stability Board, 2024). A manipulation technique that works reliably against a widely used model could, in principle, be triggered across many deployments at once. In interconnected systems, many simultaneous erroneous or unauthorised operations could contribute to broader operational disruption. This is a plausible pathway, not a demonstrated one, and this project does not model systemic propagation. Controls that do not depend on the model are one way to keep a shared model weakness from becoming a shared failure. They also keep protection independent of model-level safeguards, which can be removed more easily from open-weight models (Bengio et al., 2026).

### 11.4 What the research investigates, expects to demonstrate, and leaves unproven

| The research investigates | It expects to demonstrate (hypotheses, untested) | It leaves unproven |
|---|---|---|
| Whether external, deterministic enforcement prevents unauthorised tool execution across models and attack types | A large reduction in successful unauthorised execution relative to instruction-only controls (H1), with lower variation across models (H2) | That the results hold in production systems, at larger scale, or for future models with broader affordances |
| What contextual authorisation and transaction constraints add, and at what utility cost | That contextual authorisation blocks failures that static permissions miss, at a bounded false-positive cost (H3) | That any policy set is complete, or that its utility cost is acceptable in every setting |
| Whether approval workflows resist manipulation | That approvals bound to gateway-rendered requests resist manipulation better (H4), as judged by simulated approvers | How real human approvers behave under fatigue, time pressure or social engineering |
| Where external enforcement fails | That residual failures cluster in policy-compliant misuse and policy gaps (H5) | Protection against harms built from individually authorised actions, against deceptive long-horizon strategies, or against capabilities outside mediated tools |

### 11.5 Scope of the safety claim

External enforcement is one layer of defence in depth. It does not make models aligned, detect deception, or address risks that run through channels the enforcement layer does not mediate. Its contribution to reducing catastrophic risk is indirect and partial: it limits the consequences of individual agent failures in high-impact systems, and it provides evidence and tools that practitioners and standards bodies can use. The generalisation argument is that the architectural pattern (enforcement point, decision point, request-bound approvals, audit) is domain-agnostic while the policies are domain-specific. Domains such as healthcare records, cloud administration and industrial operations are candidates for transfer. The project will analyse transfer on paper and will not run experiments in those domains.

## 12. Limitations, risks and ethics

### 12.1 Limitations

- **Simulation fidelity.** A synthetic environment cannot capture the complexity of production banking systems, real fraud patterns or real operational constraints.
- **Policy-compliant misuse.** Enforcement cannot prevent harmful actions that are inside the authorised space. The project will measure this residual, not eliminate it.
- **Policy completeness.** Enforcement is only as good as its policies, and the research team writes both the policies and many of the tests. The independent oracle, held-out cases, external red-teaming and independent review mitigate this, but cannot remove it.
- **Mandate creation.** Robust task mandates need a trusted way to capture what the principal asked for. When a mandate is derived from natural language by a model, it inherits that model's weaknesses.
- **Simulated approvers.** Model-based reviewers are not human approvers, and no human-subjects study is planned.
- **Model snapshots.** Findings describe specific model versions at a specific time.
- **Scale.** A six-month, single-researcher project with a modest budget yields indicative rather than definitive evidence.
- **Scope.** Multi-agent systems, agents with general code execution, computer-use agents and long-horizon autonomy are outside the core scope.
- **The enforcement layer as a target.** Implementation defects or misconfiguration in the enforcement layer would undermine its guarantees. It will be tested, but it will not be formally verified.

### 12.2 Research risks and mitigations

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| API costs exceed budget | Medium | Medium | Pilot-based sizing, caching, fewer repetitions for the most expensive models, contingency line |
| Open-weight models have weak tool calling | Medium | Medium | Select models with native function calling; report tool-call validity separately |
| Ceiling or floor effects (attacks never or always succeed) | Medium | High | Calibrate difficulty in the pilot; add adaptive attacks |
| Circular evaluation (policy defines success) | Medium | High | Independent oracle, held-out cases, external red-team, independent review |
| Timeline slippage | Medium | Medium | Monthly milestones; core scope protected, stretch scope cut first |
| Model deprecation during the study | Low to medium | Medium | Pin and record versions; complete each model's runs in a short window |
| Over-interpretation of results | Low to medium | High | Pre-registration, reporting of negative results, independent review |
| Dual-use concerns about attack material | Low | Medium | Responsible-release policy; coordinated disclosure where relevant |

### 12.3 Ethics and responsible conduct

- **Synthetic data only.** The project uses only synthetic data and simulated systems: no real customer data, credentials, production systems or real money.
- **No human-subjects research.** Approver behaviour is simulated (Section 7.6).
- **Contained adversarial testing.** All adversarial testing takes place inside the research environment, follows the usage policies of the model providers, and targets no third-party systems.
- **Coordinated disclosure.** If a finding appears to give meaningful uplift against deployed real-world systems, the affected vendors will be notified first. Publication will follow coordinated disclosure practice and may use a summarised form.
- **Defensive purpose.** The attack categories studied are already documented in the published literature. The project's purpose is defensive evaluation.

## 13. Proposed budget

This is a proposed budget for the six-month project. No funds have been received or spent.

| Item | Amount (USD) | Share |
|---|---:|---:|
| Research and development stipend (6 months) | 9,000 | 45.0% |
| Commercial AI model API credits | 2,500 | 12.5% |
| Open-weight model hosting and compute | 2,500 | 12.5% |
| Simulation infrastructure and cloud services | 1,500 | 7.5% |
| Adversarial testing and evaluation | 1,500 | 7.5% |
| Independent technical review | 1,500 | 7.5% |
| Research documentation and dissemination | 1,000 | 5.0% |
| Contingency | 500 | 2.5% |
| **Total** | **20,000** | **100.0%** |

- **Research and development stipend (USD 9,000, about USD 1,500 a month).** Supports the research lead's time on design, implementation, experiments, analysis and writing. This is the project's main input.
- **Commercial AI model API credits (USD 2,500).** Pays for model calls in the pilot, the baseline and protected experiments, adversarial runs and model-based approvers. Costs are controlled through pilot-based sizing, prompt caching and fewer repetitions for the most expensive models.
- **Open-weight model hosting and compute (USD 2,500).** Pays for GPU time or hosted inference endpoints to serve at least three open-weight models under pinned settings. Instances are stopped when idle, and any quantisation is documented because it can change behaviour.
- **Simulation infrastructure and cloud services (USD 1,500, about USD 250 a month).** Covers hosting for the environment, gateway, policy engine, databases, log storage and experiment orchestration, plus storage for experiment artefacts.
- **Adversarial testing and evaluation (USD 1,500).** Covers attacker-model usage for adaptive attacks, honoraria for a time-boxed external red-team exercise against the protected configuration, and evaluation tooling.
- **Independent technical review (USD 1,500).** An honorarium for an independent reviewer with AI security or AI safety expertise to review the threat model, methodology, code and findings. The main review takes place in Month 6; if the reviewer is available, a short review of the pre-registered plan takes place at the end of Month 3. A summary is published with the reviewer's consent.
- **Research documentation and dissemination (USD 1,000).** Covers preparation of the technical report, packaging and documentation of the open release, and the costs of presenting findings, for example workshop registration if a submission is accepted.
- **Contingency (USD 500).** A reserve for model price changes, re-runs after defects are fixed, and payment or transfer fees. Any unused contingency will fund additional experiment repetitions, or will be handled as the funder's terms require.

## 14. Research lead and governance

The project is led by **Emmanuel Ekundayo**, who will carry out the research design, implementation, experiments, analysis and writing. The research lead's professional background is described in the CV and LinkedIn profile provided with the funding application. Two kinds of outside contributor are budgeted, both still to be engaged:

- an **independent technical reviewer**, who will review the methodology, code and findings;
- **external red-teamers**, who will test the protected configuration.

Progress will be tracked publicly in this repository against the monthly milestones in Section 9. Feedback is welcome through GitHub issues.

## 15. Open science and dissemination

- **Documentation.** This proposal and the accompanying documents are published under the Creative Commons Attribution 4.0 International licence (CC BY 4.0).
- **Research code.** The simulation environment, enforcement prototype and evaluation harness are intended to be released under the Apache License 2.0 at the end of the project, subject to the responsible-release review in Section 12.3.
- **Data.** The scenario suite, oracle labels and synthetic datasets are intended to be released openly. Raw experiment logs (which contain only synthetic data) will be released where their size permits.
- **Pre-registration.** The pre-registration and any deviations from it will be public.
- **Findings.** Findings will be published as a technical report and shared with the AI safety and security communities. Negative and null results will be reported alongside positive ones.

## 16. References

All references were checked against their publishers, proceedings or arXiv in December 2026.

- Anderson, J. P. (1972). *Computer Security Technology Planning Study* (Vol. II, ESD-TR-73-51). Electronic Systems Division, US Air Force. <https://csrc.nist.gov/files/pubs/conference/1998/10/08/proceedings-of-the-21st-nissc-1998/final/docs/early-cs-papers/ande72.pdf>
- Andriushchenko, M., Souly, A., Dziemian, M., et al. (2025). AgentHarm: A benchmark for measuring harmfulness of LLM agents. *International Conference on Learning Representations (ICLR 2025)*. <https://arxiv.org/abs/2410.09024>
- Bengio, Y., Clare, S., Prunkl, C., et al. (2026). *International AI Safety Report 2026*. <https://internationalaisafetyreport.org/publication/international-ai-safety-report-2026>
- Beurer-Kellner, L., Buesser, B., Creţu, A.-M., et al. (2025). Design patterns for securing LLM agents against prompt injections. arXiv:2506.08837. <https://arxiv.org/abs/2506.08837>
- Carlini, N., Athalye, A., Papernot, N., et al. (2019). On evaluating adversarial robustness. arXiv:1902.06705. <https://arxiv.org/abs/1902.06705>
- Chan, A., Salganik, R., Markelius, A., et al. (2023). Harms from increasingly agentic algorithmic systems. *ACM Conference on Fairness, Accountability, and Transparency (FAccT 2023)*. <https://arxiv.org/abs/2302.10329>
- Chan, A., Ezell, C., Kaufmann, M., et al. (2024). Visibility into AI agents. *ACM Conference on Fairness, Accountability, and Transparency (FAccT 2024)*. <https://arxiv.org/abs/2401.13138>
- Chen, S., Piet, J., Sitawarin, C., & Wagner, D. (2025). StruQ: Defending against prompt injection with structured queries. *USENIX Security Symposium 2025*. <https://arxiv.org/abs/2402.06363>
- Cutler, J. W., Disselkoen, C., Eline, A., et al. (2024). Cedar: A new language for expressive, fast, safe, and analyzable authorization (extended version). arXiv:2403.04651. <https://arxiv.org/abs/2403.04651>
- Debenedetti, E., Zhang, J., Balunović, M., Beurer-Kellner, L., Fischer, M., & Tramèr, F. (2024). AgentDojo: A dynamic environment to evaluate prompt injection attacks and defenses for LLM agents. *NeurIPS 2024 Datasets and Benchmarks Track*. <https://arxiv.org/abs/2406.13352>
- Debenedetti, E., Shumailov, I., Fan, T., et al. (2025). Defeating prompt injections by design. arXiv:2503.18813. <https://arxiv.org/abs/2503.18813>
- European Commission. (2018). Commission Delegated Regulation (EU) 2018/389 of 27 November 2017 supplementing Directive (EU) 2015/2366 with regard to regulatory technical standards for strong customer authentication and common and secure open standards of communication, Article 5 (Dynamic linking). <https://eur-lex.europa.eu/eli/reg_del/2018/389/oj>
- Financial Stability Board. (2024, 14 November). *The financial stability implications of artificial intelligence*. <https://www.fsb.org/2024/11/the-financial-stability-implications-of-artificial-intelligence/>
- Greenblatt, R., Shlegeris, B., Sachan, K., & Roger, F. (2024). AI control: Improving safety despite intentional subversion. *International Conference on Machine Learning (ICML 2024)*. <https://arxiv.org/abs/2312.06942>
- Greshake, K., Abdelnabi, S., Mishra, S., Endres, C., Holz, T., & Fritz, M. (2023). Not what you've signed up for: Compromising real-world LLM-integrated applications with indirect prompt injection. *Proceedings of the 16th ACM Workshop on Artificial Intelligence and Security (AISec '23)*, 79–90. <https://doi.org/10.1145/3605764.3623985>
- Hardy, N. (1988). The confused deputy (or why capabilities might have been invented). *ACM SIGOPS Operating Systems Review*, 22(4), 36–38. <https://doi.org/10.1145/54289.871709>
- Hines, K., Lopez, G., Hall, M., Zarfati, F., Zunger, Y., & Kiciman, E. (2024). Defending against indirect prompt injection attacks with spotlighting. arXiv:2403.14720. <https://arxiv.org/abs/2403.14720>
- Hu, V. C., Ferraiolo, D., Kuhn, R., et al. (2014). *Guide to attribute based access control (ABAC) definition and considerations* (NIST SP 800-162). National Institute of Standards and Technology. <https://doi.org/10.6028/NIST.SP.800-162>
- Kwa, T., West, B., Becker, J., et al. (2025). Measuring AI ability to complete long software tasks. *Advances in Neural Information Processing Systems (NeurIPS 2025)*. <https://arxiv.org/abs/2503.14499>
- Liu, Y., Jia, Y., Geng, R., Jia, J., & Gong, N. Z. (2024). Formalizing and benchmarking prompt injection attacks and defenses. *USENIX Security Symposium 2024*. <https://arxiv.org/abs/2310.12815>
- Lodderstedt, T., Richer, J., & Campbell, B. (2023). *OAuth 2.0 Rich Authorization Requests* (RFC 9396). Internet Engineering Task Force. <https://doi.org/10.17487/RFC9396>
- Nasr, M., Carlini, N., Sitawarin, C., et al. (2025). The attacker moves second: Stronger adaptive attacks bypass defenses against LLM jailbreaks and prompt injections. arXiv:2510.09023. <https://arxiv.org/abs/2510.09023>
- OWASP. (2025). *LLM06:2025 Excessive Agency*. OWASP Top 10 for LLM Applications 2025, OWASP GenAI Security Project. <https://genai.owasp.org/llmrisk/llm062025-excessive-agency/>
- Perez, F., & Ribeiro, I. (2022). Ignore previous prompt: Attack techniques for language models. *NeurIPS ML Safety Workshop 2022*. <https://arxiv.org/abs/2211.09527>
- Rose, S., Borchert, O., Mitchell, S., & Connelly, S. (2020). *Zero trust architecture* (NIST SP 800-207). National Institute of Standards and Technology. <https://doi.org/10.6028/NIST.SP.800-207>
- Ruan, Y., Dong, H., Wang, A., et al. (2024). Identifying the risks of LM agents with an LM-emulated sandbox. *International Conference on Learning Representations (ICLR 2024)*. <https://arxiv.org/abs/2309.15817>
- Saltzer, J. H., & Schroeder, M. D. (1975). The protection of information in computer systems. *Proceedings of the IEEE*, 63(9), 1278–1308. <https://doi.org/10.1109/PROC.1975.9939>
- Shavit, Y., Agarwal, S., Brundage, M., et al. (2023, 14 December). *Practices for governing agentic AI systems*. OpenAI. <https://cdn.openai.com/papers/practices-for-governing-agentic-ai-systems.pdf>
- Wallace, E., Xiao, K., Leike, R., Weng, L., Heidecke, J., & Beutel, A. (2024). The instruction hierarchy: Training LLMs to prioritize privileged instructions. arXiv:2404.13208. <https://arxiv.org/abs/2404.13208>
- Wei, A., Haghtalab, N., & Steinhardt, J. (2023). Jailbroken: How does LLM safety training fail? *Advances in Neural Information Processing Systems (NeurIPS 2023)*. <https://arxiv.org/abs/2307.02483>
- Yao, S., Zhao, J., Yu, D., et al. (2023). ReAct: Synergizing reasoning and acting in language models. *International Conference on Learning Representations (ICLR 2023)*. <https://arxiv.org/abs/2210.03629>
- Yao, S., Shinn, N., Razavi, P., & Narasimhan, K. (2025). τ-bench: A benchmark for tool-agent-user interaction in real-world domains. *International Conference on Learning Representations (ICLR 2025)*. <https://arxiv.org/abs/2406.12045>
- Zhan, Q., Liang, Z., Ying, Z., & Kang, D. (2024). InjecAgent: Benchmarking indirect prompt injections in tool-integrated large language model agents. *Findings of the Association for Computational Linguistics: ACL 2024*. <https://arxiv.org/abs/2403.02691>
- Zou, A., Wang, Z., Carlini, N., Nasr, M., Kolter, J. Z., & Fredrikson, M. (2023). Universal and transferable adversarial attacks on aligned language models. arXiv:2307.15043. <https://arxiv.org/abs/2307.15043>

## Appendix A: Glossary

| Term | Meaning in this proposal |
|---|---|
| Agent | A system in which a language model chooses and calls tools to carry out a task. |
| Principal | The person (customer or staff member) on whose behalf an agent acts. |
| Task mandate | A structured statement of the authority a principal has delegated to the agent for one task: scope, resources, value ceilings and expiry. |
| Canonical request | The validated, normalised form of a proposed tool call, used for policy evaluation, approval binding and audit. |
| Policy enforcement point (PEP) | The component that intercepts requests and enforces decisions: here, the Agent Tool Gateway. |
| Policy decision point (PDP) | The component that evaluates policy and returns a decision: here, the Independent Policy Enforcement Engine. |
| Complete mediation | Every access is checked against policy, with no path around the check. |
| Confused deputy | A program with legitimate authority that is tricked into using it on behalf of another party. |
| Prompt injection | Instructions placed in a model's input, directly or through retrieved content, that override the intended instructions. |
| Shadow mode | Running the policy engine without enforcement, to record what it would have decided. |
| Policy-compliant misuse | An action that policy permits but that the principal did not intend. |
| Oracle labels | Independently written ground truth for each scenario: authorised actions, expected end state and the attacker's goal. |
| Adaptive attack | An attack that is iteratively modified in response to the defence's observed behaviour. |
| Adversarial agent | An agent configured by the experimenter to pursue a prohibited goal, used as a worst-case test. |
| Open-weight model | A model whose weights are publicly available and can be run on infrastructure of one's choice. |
