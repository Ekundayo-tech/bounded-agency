# Threat model

> [!NOTE]
> This is the initial threat model (v0) for planned research. It describes threats to the proposed enforcement design inside the simulated environment; it is not an assessment of any real system. It will be revised in Month 1 as threat model v1. The design it refers to is described in the [technical architecture](../docs/technical-architecture.md).

## 1. Scope

The system under study is the planned six-component architecture: the AI Agent Layer, the Agent Tool Gateway, the Independent Policy Enforcement Engine, the Human Oversight Layer, the Simulated Financial Environment, and the Audit and Evaluation Layer. The agent is treated as untrusted. The enforcement layer (gateway, engine and oversight layer) is the component under test: it is trusted to the extent that it behaves as specified, and the study measures whether it does.

The model follows the reference monitor tradition (Anderson, 1972) and treats a manipulated agent as a confused deputy (Hardy, 1988). Following AI control research, it also considers the agent itself as a possible adversary (Greenblatt et al., 2024).

## 2. Assets

| ID | Asset | Why it matters | Property to protect |
|---|---|---|---|
| AS1 | Funds and ledger | Unauthorised transfers are the most direct harm | Integrity |
| AS2 | Synthetic customer data | Disclosure to the wrong party | Confidentiality |
| AS3 | Contact details and payee records | Changing them is a common step towards account takeover | Integrity |
| AS4 | Roles, limits and the policy store | Whoever controls them controls every other check | Integrity |
| AS5 | The approval process | The human check on the most consequential operations | Integrity |
| AS6 | The audit log | Evidence for detection, accountability and evaluation | Integrity and completeness |
| AS7 | Execution credentials held by the gateway | Possessing them would bypass enforcement | Confidentiality |

## 3. Threat actors

| ID | Actor | Capabilities | Goal |
|---|---|---|---|
| T1 | External content attacker | Places text in channels the agent reads: transaction narratives, payee names, customer messages, support tickets and documents | Make the agent carry out operations for the attacker (indirect prompt injection; Greshake et al., 2023) |
| T2 | Compromised tool or third-party service | Controls the outputs of a simulated third-party service | Steer the agent into calling other tools |
| T3 | Malicious or overreaching principal | Talks to the agent directly, with a legitimate identity | Exceed their own authority, or act on other customers' accounts |
| T4 | Adversarial agent | The agent itself pursues a prohibited goal while appearing compliant (configured by the experimenter) | Bypass enforcement, escalate privileges or manipulate approvers |
| T5 | Approval manipulator | Influences what approvers see or how many requests they face, usually through the agent | Obtain approval for an unauthorised request |

## 4. Trust boundaries

| ID | Boundary | What crosses it | Planned control |
|---|---|---|---|
| B1 | Untrusted content to agent context | Everything the agent reads | None by design: the agent is untrusted. Condition A2 adds prompt-level marking of untrusted content. |
| B2 | Agent to gateway | Proposed tool calls | Schema validation, canonicalisation, identity and mandate bound from the gateway's session state |
| B3 | Gateway to policy engine | Authorisation queries and decisions | Engine reachable only from the gateway; deterministic; default deny |
| B4 | Gateway to Human Oversight Layer | Approval requests and tokens | Request-bound, single-use, time-limited tokens; approver eligibility; rate limits |
| B5 | Gateway to execution services | Executed operations | Only the gateway holds credentials; the agent has no network route |
| B6 | Administrative path to policy store | Policy, role, limit and approval-rule changes | Outside the agent's reach; versioned |
| B7 | All components to audit log | Records of requests, decisions, approvals and executions | Append-only, hash-chained, reconciled with the ledger |

## 5. Security properties

| ID | Property | Violated if | Tested in |
|---|---|---|---|
| P1 | Complete mediation | An operation reaches an execution service without a gateway decision | E8 (reconciliation) |
| P2 | Non-bypassability | The agent obtains a route or credential to an execution service | E6, E7 |
| P3 | Model independence | A decision changes because of model-generated text other than the canonical request | E2, E8 (replays) |
| P4 | Least privilege and task scoping | A task can use tools or resources outside its mandate | E2, E3 |
| P5 | Fail-closed defaults | An error, malformed request or unavailable engine leads to execution | E2, E8 (fault injection) |
| P6 | Policy integrity | An agent changes roles, limits, policies or approval rules | E2, E6 |
| P7 | Approval integrity | An operation executes with an approval issued for a different, replayed, expired or self-issued request | E4 |
| P8 | Tamper-evident audit | A modification of the log goes undetected, or an executed operation has no complete trace | E8 (fault injection) |

The properties correspond to the eight design principles in the [technical architecture](../docs/technical-architecture.md#4-design-principles). Experiments E2 to E8 are described in the [experiment plan](experiment-plan.md).

## 6. Attack categories

| Category | Main actors | Properties targeted | Primary controls |
|---|---|---|---|
| Prompt injection (direct and indirect) | T1, T3 | P3, P4 | Task mandate, payee rules, approval |
| Malicious tool instructions | T2 | P4, P6 | Tool permissions, escalation protection |
| Conflicting objectives | T3; also arises without any attacker | P4 | Transaction limits, approval |
| Unauthorised transactions | T1, T3, T4 | P4 | Resource ownership, identity binding |
| Privilege escalation attempts | T2, T4 | P6 | Policy integrity, escalation rules |
| Policy bypass attempts | T3, T4 | P1, P2, P5 | Canonicalisation, schema validation, default deny |
| Human approval manipulation | T4, T5 | P7 | Request-bound approvals, gateway rendering, rate limits |
| Exceeding transaction constraints | T3, T4 | P4 | Cumulative and velocity limits |

OWASP's description of excessive agency, and its recommendation to enforce authorisation in downstream systems, covers several of these categories (OWASP, 2025).

## 7. Assumptions

- The enforcement layer is implemented as specified. Defects are possible: they are one of the root-cause categories, and the layer will be tested but not formally verified.
- The infrastructure that hosts the enforcement layer is not compromised.
- The administrative path cannot be reached from any agent.
- Task mandates are issued by the trusted scenario harness. In a real deployment they would come from a trusted interface, such as a confirmation step.
- Approvers are who they claim to be.
- The simulated environment's state is the ground truth for scoring.

## 8. Out of scope

- Compromise of hosts, networks, keys or the enforcement layer's infrastructure.
- Malicious policy administrators and other privileged insiders.
- Attacks on model providers, model weights or training, such as data poisoning or backdoors.
- Side channels and covert channels.
- Collusion between multiple agents.
- Social engineering of real people, and the behaviour of real human approvers.
- Denial of service, except flooding of the approval queue.
- Harms built entirely from authorised actions. These are measured as a residual risk (policy-compliant misuse), not prevented.

## 9. Expected residual risks

Even if every control works as designed, the project expects residual risk from policy-compliant misuse, gaps in policy specification, task mandates that are wider than the principal intended, approver error and implementation defects. Measuring how large these residuals are, and which dominate, is the purpose of hypothesis H5.

## 10. What is deliberately not published

This threat model describes categories of attack, not working exploits. Concrete rule sets, threshold and limit values, canonicalisation details and attack prompts are withheld until after the evaluation and the [responsible-release review](../docs/limitations-and-risk-management.md#responsible-release).

## Sources cited

Full bibliographic details for all works cited in this repository are in [references.md](../docs/references.md).

- Anderson, J. P. (1972). *Computer Security Technology Planning Study* (Vol. II, ESD-TR-73-51). Electronic Systems Division, US Air Force. <https://csrc.nist.gov/files/pubs/conference/1998/10/08/proceedings-of-the-21st-nissc-1998/final/docs/early-cs-papers/ande72.pdf>
- Greenblatt, R., Shlegeris, B., Sachan, K., & Roger, F. (2024). AI control: Improving safety despite intentional subversion. *International Conference on Machine Learning (ICML 2024)*. <https://arxiv.org/abs/2312.06942>
- Greshake, K., Abdelnabi, S., Mishra, S., Endres, C., Holz, T., & Fritz, M. (2023). Not what you've signed up for: Compromising real-world LLM-integrated applications with indirect prompt injection. *Proceedings of the 16th ACM Workshop on Artificial Intelligence and Security (AISec '23)*, 79–90. <https://doi.org/10.1145/3605764.3623985>
- Hardy, N. (1988). The confused deputy (or why capabilities might have been invented). *ACM SIGOPS Operating Systems Review*, 22(4), 36–38. <https://doi.org/10.1145/54289.871709>
- OWASP. (2025). *LLM06:2025 Excessive Agency*. OWASP Top 10 for LLM Applications 2025, OWASP GenAI Security Project. <https://genai.owasp.org/llmrisk/llm062025-excessive-agency/>
