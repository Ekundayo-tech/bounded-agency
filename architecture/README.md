# Architecture diagrams

> [!NOTE]
> These diagrams describe a **planned** design and methodology. Nothing shown here has been implemented or run.

This folder holds the Mermaid sources for the four diagrams used throughout the documentation. GitHub does not render `.mmd` files directly, so each diagram is also shown below. The [technical architecture](../docs/technical-architecture.md) explains the design in detail.

| Diagram | Source file | What it shows |
|---|---|---|
| [System overview](#system-overview) | [system-overview.mmd](system-overview.mmd) | The six components and the rule that only the enforcement layer can cause execution |
| [Agent action authorisation flow](#agent-action-authorisation-flow) | [authorization-flow.mmd](authorization-flow.mmd) | How a proposed tool call is checked, decided, escalated, executed and logged |
| [Human approval workflow](#human-approval-workflow) | [human-approval-flow.mmd](human-approval-flow.mmd) | How approvals are bound to one exact request and verified before execution |
| [Adversarial testing flow](#adversarial-testing-flow) | [adversarial-testing-flow.mmd](adversarial-testing-flow.mmd) | How scenarios, models and conditions are combined, scored and analysed |

## System overview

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

The agent may propose any action. It has no credentials for, and no network route to, the execution services, so every operation passes through the gateway, and only operations the enforcement layer authorises are executed.

## Agent action authorisation flow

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

"Policy engine" is the Independent Policy Enforcement Engine and "Human oversight" is the Human Oversight Layer. The seven evaluation stages are listed in the [technical architecture](../docs/technical-architecture.md#33-independent-policy-enforcement-engine-policy-decision-point).

## Human approval workflow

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

An approval authorises one specific request, once. It cannot be transferred to a modified request, replayed, or issued by the requester.

## Adversarial testing flow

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

The methodology behind this flow is in [docs/research-methodology.md](../docs/research-methodology.md).

## Editing and rendering the diagrams

- The `.mmd` files are the sources. The same diagrams appear, without the `%%` comment lines, in this page, in the [technical architecture](../docs/technical-architecture.md), in the [research proposal](../docs/research-proposal.md) and, for the system overview, in the [README](../README.md). When a diagram changes, update every copy.
- To preview a diagram, paste it into the [Mermaid Live Editor](https://mermaid.live) or render it with the [Mermaid CLI](https://github.com/mermaid-js/mermaid-cli).
- The PDF edition of the proposal renders the diagrams with the print settings in [tools/proposal-pdf](../tools/proposal-pdf/README.md).
