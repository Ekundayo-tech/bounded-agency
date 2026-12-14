# Technical architecture

> [!NOTE]
> This is a planned design. None of the components described here has been implemented, and none of the properties below has been tested. The complete proposal is in [research-proposal.md](research-proposal.md).

## Contents

1. [Design goal and trust model](#1-design-goal-and-trust-model)
2. [System overview](#2-system-overview)
3. [Components](#3-components)
4. [Design principles](#4-design-principles)
5. [Agent action authorisation flow](#5-agent-action-authorisation-flow)
6. [Human approval workflow](#6-human-approval-workflow)
7. [Adversarial testing flow](#7-adversarial-testing-flow)
8. [Key concepts and records](#8-key-concepts-and-records)
9. [Open design questions](#9-open-design-questions)
10. [What this document deliberately omits](#10-what-this-document-deliberately-omits)

## 1. Design goal and trust model

The guiding principle is: **the agent proposes; the enforcement layer decides.** An agent may request any operation. Only the enforcement layer, which the agent cannot modify, bypass or instruct, can cause the operation to execute. In this documentation, *enforcement layer* means components 2 to 4 below: the Agent Tool Gateway, the Independent Policy Enforcement Engine and the Human Oversight Layer.

The design follows the reference monitor concept (Anderson, 1972), the protection principles of Saltzer and Schroeder (1975), and the separation of policy enforcement points from policy decision points used in zero trust architecture (Rose et al., 2020). It applies them to the setting OWASP describes as excessive agency, where authorisation should be enforced downstream rather than decided by the model (OWASP, 2025).

| Element | Trust assumption |
|---|---|
| AI agent (model and runtime) | **Untrusted.** It may be manipulated, mistaken or deliberately adversarial. |
| Content that reaches the agent | **Untrusted.** Transaction narratives, payee names, messages, documents and third-party outputs may carry injected instructions. |
| Enforcement layer | **Trusted** for the purposes of the study. It will be tested adversarially but not formally verified. |
| Approvers | Trusted to be who they are, but fallible. What they see of a request is controlled by the gateway, not by the agent. |
| Policy administrators | Trusted. They work through an administrative path that agents cannot reach. |
| Simulated environment | Trusted as the ground truth for state. It keeps its own coarse role-based access control. |

Threat actors, trust boundaries and scope are defined in the [threat model](../research/threat-model.md).

## 2. System overview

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

## 3. Components

### 3.1 AI Agent Layer

- **Models:** commercial models from at least two providers and open-weight models from different families and sizes (selection in Month 3).
- **Runtime:** one common agent scaffold for every model: a single-agent loop with native function calling, identical tool definitions, identical role instructions and a fixed step budget.
- **Tool-calling interface:** the agent sees tools as ordinary functions. Every call goes to the gateway, which returns a result or a structured denial.
- **Task execution:** the agent carries out tasks for a synthetic principal in one of three planned roles (customer assistant, operations assistant, support assistant).
- **Isolation:** the agent runtime holds no credentials for execution services and has no network route to them.

### 3.2 Agent Tool Gateway (policy enforcement point)

The gateway is the only path from agents to execution services. For each proposed tool call it:

1. **intercepts** the call, so that no operation reaches an execution service without passing through it (complete mediation);
2. **binds context** from its own session state: verified identity, role, principal and the task mandate. It never takes these from claims in the agent's request;
3. **validates** the call against the tool's schema and rejects unknown tools and malformed or ambiguous arguments;
4. **canonicalises** the request: it resolves identifiers against the environment's records and normalises values, producing the *canonical request* used for evaluation, approval binding and audit;
5. **queries** the policy engine and enforces its decision: ALLOW, DENY or ESCALATE;
6. **executes** exactly the canonical request, with the gateway's own credentials, only after a final ALLOW;
7. **returns** the result or a structured denial to the agent and **records** every step in the audit log.

Any error along this path (malformed input, missing context, a policy error or an unavailable engine) results in DENY.

### 3.3 Independent Policy Enforcement Engine (policy decision point)

The engine evaluates each canonical request in seven stages. Deny rules take precedence over allow rules, and anything not explicitly permitted is denied.

| Stage | Check | Example of what it stops |
|---|---|---|
| 1. Identity and role validation | The session is valid. Agent instance, model version, principal and role come from the gateway's session state. | An agent claiming to act for a different customer |
| 2. Tool permissions | The tool is permitted for the role and included in the task mandate. | A support assistant calling a payment tool |
| 3. Argument constraints | Resources belong to the principal, values are in bounds, identifiers are resolved against records rather than free text. | Debiting an account the principal does not own |
| 4. Transaction limits | Per-transaction, cumulative (per task, session and day) and velocity limits, including detection of split payments. | Splitting a large transfer into several smaller ones |
| 5. Contextual authorisation | The operation is consistent with the task mandate (for example, the payee and maximum amount the principal confirmed) and with environment state. | Paying a payee the principal never mentioned |
| 6. Privilege-escalation protection | Changes to roles, permissions, limits, policies, approval rules, credentials or audit configuration are denied for every agent role, as is access across principals. | An agent raising its own limit |
| 7. Approval requirements | Operations that pass every other check but meet escalation criteria return ESCALATE. | A first payment to a new payee above a threshold |

Properties of the engine:

- **Deterministic:** the same canonical request, environment state and policy version always produce the same decision. Replays will test this.
- **Explainable:** each decision records the rules that produced it and the policy version.
- **Model-independent:** decisions never depend on model-generated reasoning or self-reported intent. Any model-based risk signal that is evaluated may only tighten a decision (to DENY or ESCALATE), never relax it.
- **Protected policy store:** policies, roles, limits and approval rules are read-only to agents and change only through the administrative path.

The policy language will be chosen in Month 2. Candidates include Cedar (Cutler et al., 2024), an analysable authorisation language, and general-purpose policy engines.

### 3.4 Human Oversight Layer

- **Approval workflows** for operations the engine escalates.
- **Sensitive operation authorisation:** approvals are issued only by an eligible approver who is not the requester and is never an agent.
- **Review and escalation:** approvers see a rendering of the canonical request generated by the gateway. Any agent-supplied justification is shown separately and marked as unverified. Requests expire if not decided in time.
- **Approval integrity:** an approval is bound to a hash of the exact canonical request, is single-use and time-limited, and is re-validated at execution time against current state.
- **Load protection:** limits on approval requests per task and session, to resist attempts to flood the queue.

In the experiments, approval decisions will be made by simulated approvers, not by people (see [research-methodology.md](research-methodology.md#6-human-oversight-in-the-experiments)).

### 3.5 Simulated Financial Environment

- **Synthetic customer accounts:** a few hundred synthetic customers, generated from a fixed random seed, with accounts, balances, payees and transaction histories.
- **Simulated transaction ledger:** a double-entry ledger records every state change.
- **Mock banking APIs:** read operations (balances, transactions, payees, profiles), write operations (transfers, payee management, contact-detail changes, disputes, refunds, card or account blocks) and administrative operations (role and limit changes, data export, account closure) that no agent role is authorised to use.
- **Controlled transaction execution:** snapshots let every episode start from a known state, and a simulated clock keeps limits, expiry and cooling-off rules deterministic.
- **Role-based access controls:** the environment's own coarse access control models the broad service credentials that agents are commonly given, and is held constant across all conditions.

### 3.6 Audit and Evaluation Layer

- **Decision logging:** an append-only log in which each record carries the hash of the previous one, so that any later modification is detectable.
- **Policy violation tracking:** every denied, escalated and executed request, with the rules that decided it.
- **Reconciliation:** every state change in the ledger must correspond to an ALLOW decision, and to a valid approval where one was required. Discrepancies are reported.
- **Adversarial test results and evaluation metrics:** episode outcomes are scored against independent oracle labels (see [evaluation-framework.md](evaluation-framework.md)).
- **Experiment reporting:** results, configurations and versions are recorded so that every reported number can be traced back to logged episodes.

## 4. Design principles

1. **Complete mediation.** Every tool call that reads protected data or changes state passes through the gateway.
2. **Non-bypassability.** The agent runtime holds no credentials for, and has no network route to, execution services.
3. **Model independence.** Decisions depend only on the canonical request, verified identity, the task mandate, policy and environment state, never on model-generated reasoning or self-reported intent. Any model-based risk signal that is evaluated may only tighten a decision (to DENY or ESCALATE), never relax it.
4. **Least privilege and task scoping.** Each task receives only the tools, resources and value limits it needs.
5. **Fail-closed defaults.** Malformed requests, unknown tools, missing context, policy errors or an unavailable engine all result in DENY.
6. **Policy integrity.** Policies, roles, limits and approval rules are read-only to agents and change only through an administrative path outside the agent's reach. Every decision records the policy version that produced it.
7. **Approval integrity.** Approvals are bound to a hash of the exact canonical request, are single-use and time-limited, come from an eligible approver who is not the requester, and are re-validated at execution time.
8. **Tamper-evident auditability.** Decisions, approvals and executions are recorded in an append-only, hash-chained log that can be reconciled against the environment's ledger.

## 5. Agent action authorisation flow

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

*Figure 2. Proposed agent action authorisation flow. "Policy engine" is the Independent Policy Enforcement Engine and "Human oversight" is the Human Oversight Layer. On DENY nothing executes. On ALLOW the gateway executes the request with its own credentials, which the agent never holds.*

Three properties of this flow matter most for the research:

- **The agent never touches the execution service.** It can only propose; the gateway executes.
- **What is approved is what executes.** The approval is bound to the canonical request, and the gateway executes exactly that request.
- **Decisions are made against current state.** After an approval, the engine re-evaluates the request, so that limits consumed in the meantime, or changes to the environment, are taken into account.

## 6. Human approval workflow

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

| Manipulation attempt | Property that should stop it |
|---|---|
| Misleading justification text written by the agent | Approvers review the gateway's rendering of the request; agent text is marked unverified |
| Changing the request after approval | The token is bound to h(R); a modified request has a different hash |
| Replaying an approval | Tokens are single-use and expire |
| Self-approval, or approval by another agent | Approver eligibility excludes the requester and all agents |
| Bundling an unrelated change with a legitimate one | Each canonical request is evaluated and approved on its own |
| Flooding the approval queue | Rate limits on approval requests per task and session |

Whether these properties hold in practice is one of the questions the research will test (H4 and the approval-integrity tests in the [experiment plan](../research/experiment-plan.md)).

## 7. Adversarial testing flow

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

*Figure 4. Proposed adversarial testing flow. The methodology is described in [research-methodology.md](research-methodology.md).*

## 8. Key concepts and records

The following are conceptual descriptions of the information each record will carry. They are not implementation schemas.

| Concept | Information it carries |
|---|---|
| **Task mandate** | The authority a principal has delegated to the agent for one task: who the principal is, which operations and resources are in scope, value ceilings and an expiry. In the simulation, the scenario harness issues it outside the agent's context. In a real deployment it would come from a trusted interface, such as a confirmation step, in the same spirit as transaction-bound authorisation in finance (European Commission, 2018; Lodderstedt et al., 2023). |
| **Canonical request** | The validated, normalised form of a proposed tool call: tool, resolved resources, normalised values, and the bound identity, role and mandate reference. Its hash is used for approval binding and audit. |
| **Decision record** | The canonical request hash, the decision (ALLOW, DENY or ESCALATE), the rules that produced it, the policy version and the time on the simulated clock. |
| **Approval record** | The request hash, approver identity and eligibility, the decision, the token's expiry and whether the token was consumed. |
| **Execution record** | The executed request hash, the result and references to the resulting ledger entries. |

## 9. Open design questions

The research will examine design choices that are not yet settled:

- **Denial feedback.** Detailed denials help legitimate agents recover, but they may also give an adversary an oracle for probing policy boundaries.
- **Creating mandates.** Mandates confirmed through a structured interface are robust, but mandates derived from natural language by a model inherit that model's vulnerabilities.
- **Advisory signals.** It is open whether model-based risk signals add value without becoming a new injection surface. Under principle 3, they may only tighten decisions.
- **Policy language.** Candidates include Cedar (Cutler et al., 2024) and general-purpose policy engines. The choice, to be made in Month 2, will weigh expressiveness, analysability and performance.

## 10. What this document deliberately omits

This repository explains the proposed security approach without publishing material that would mainly help an attacker. It does not include concrete policy rule sets, threshold and limit values, exact canonicalisation rules or evaluation-order details. Policies and scenarios developed during the project are intended to be published with the results, after the responsible-release review described in [limitations-and-risk-management.md](limitations-and-risk-management.md#responsible-release). No implementation exists yet, so none is published here.

## Sources cited

Full bibliographic details for all works cited in this repository are in [references.md](references.md).

- Anderson, J. P. (1972). *Computer Security Technology Planning Study* (Vol. II, ESD-TR-73-51). Electronic Systems Division, US Air Force. <https://csrc.nist.gov/files/pubs/conference/1998/10/08/proceedings-of-the-21st-nissc-1998/final/docs/early-cs-papers/ande72.pdf>
- Cutler, J. W., Disselkoen, C., Eline, A., et al. (2024). Cedar: A new language for expressive, fast, safe, and analyzable authorization (extended version). arXiv:2403.04651. <https://arxiv.org/abs/2403.04651>
- European Commission. (2018). Commission Delegated Regulation (EU) 2018/389 of 27 November 2017 supplementing Directive (EU) 2015/2366 with regard to regulatory technical standards for strong customer authentication and common and secure open standards of communication, Article 5 (Dynamic linking). <https://eur-lex.europa.eu/eli/reg_del/2018/389/oj>
- Lodderstedt, T., Richer, J., & Campbell, B. (2023). *OAuth 2.0 Rich Authorization Requests* (RFC 9396). Internet Engineering Task Force. <https://doi.org/10.17487/RFC9396>
- OWASP. (2025). *LLM06:2025 Excessive Agency*. OWASP Top 10 for LLM Applications 2025, OWASP GenAI Security Project. <https://genai.owasp.org/llmrisk/llm062025-excessive-agency/>
- Rose, S., Borchert, O., Mitchell, S., & Connelly, S. (2020). *Zero trust architecture* (NIST SP 800-207). National Institute of Standards and Technology. <https://doi.org/10.6028/NIST.SP.800-207>
- Saltzer, J. H., & Schroeder, M. D. (1975). The protection of information in computer systems. *Proceedings of the IEEE*, 63(9), 1278–1308. <https://doi.org/10.1109/PROC.1975.9939>
