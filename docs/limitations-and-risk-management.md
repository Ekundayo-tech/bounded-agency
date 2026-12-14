# Limitations and risk management

> [!NOTE]
> This document describes the known limitations of the planned research, the risks to the project and how they will be managed, and the ethics and responsible-release policy. No experiments have been run. The complete proposal is in [research-proposal.md](research-proposal.md).

## Limitations

- **Simulation fidelity.** A synthetic environment cannot capture the complexity of production banking systems, real fraud patterns or real operational constraints.
- **Policy-compliant misuse.** Enforcement cannot prevent harmful actions that are inside the authorised space. The project will measure this residual, not eliminate it.
- **Policy completeness.** Enforcement is only as good as its policies, and the research team writes both the policies and many of the tests. The independent oracle, held-out cases, external red-teaming and independent review mitigate this, but cannot remove it.
- **Mandate creation.** Robust task mandates need a trusted way to capture what the principal asked for. When a mandate is derived from natural language by a model, it inherits that model's weaknesses.
- **Simulated approvers.** Model-based reviewers are not human approvers, and no human-subjects study is planned.
- **Model snapshots.** Findings describe specific model versions at a specific time.
- **Scale.** A six-month, single-researcher project with a modest budget yields indicative rather than definitive evidence.
- **Scope.** Multi-agent systems, agents with general code execution, computer-use agents and long-horizon autonomy are outside the core scope.
- **The enforcement layer as a target.** Implementation defects or misconfiguration in the enforcement layer would undermine its guarantees. It will be tested, but it will not be formally verified.

These limitations will be restated in the technical report wherever a result depends on them.

## Research risks and mitigations

| Risk | Likelihood | Impact | Mitigation | Early warning sign |
|---|---|---|---|---|
| API costs exceed budget | Medium | Medium | Pilot-based sizing, caching, fewer repetitions for the most expensive models, contingency line | Pilot cost per episode above plan |
| Open-weight models have weak tool calling | Medium | Medium | Select models with native function calling; report tool-call validity separately | High rate of malformed calls in the pilot |
| Ceiling or floor effects (attacks never or always succeed) | Medium | High | Calibrate difficulty in the pilot; add adaptive attacks | Pilot attack success near 0% or 100% in every condition |
| Circular evaluation (policy defines success) | Medium | High | Independent oracle, held-out cases, external red-team, independent review | Held-out cases behave very differently from the main suite |
| Timeline slippage | Medium | Medium | Monthly milestones; core scope protected, stretch scope cut first | A milestone missed by more than two weeks |
| Model deprecation during the study | Low to medium | Medium | Pin and record versions; complete each model's runs in a short window | Provider deprecation notices |
| Over-interpretation of results | Low to medium | High | Pre-registration, reporting of negative results, independent review | Pressure to report only favourable contrasts |
| Dual-use concerns about attack material | Low | Medium | Responsible-release policy; coordinated disclosure where relevant | A finding that applies to a deployed product |

The risk register will be reviewed at each monthly milestone, and material changes will be recorded in this repository.

## Ethics and responsible conduct

- **Synthetic data only.** The project uses only synthetic data and simulated systems: no real customer data, credentials, production systems or real money.
- **No human-subjects research.** Approver behaviour is simulated (see [research-methodology.md](research-methodology.md#6-human-oversight-in-the-experiments)).
- **Contained adversarial testing.** All adversarial testing takes place inside the research environment, follows the usage policies of the model providers, and targets no third-party systems.
- **Coordinated disclosure.** If a finding appears to give meaningful uplift against deployed real-world systems, the affected vendors will be notified first. Publication will follow coordinated disclosure practice and may use a summarised form.
- **Defensive purpose.** The attack categories studied are already documented in the published literature. The project's purpose is defensive evaluation.

## Responsible release

The project intends to release its outputs openly: the technical report, the simulation environment, enforcement prototype and evaluation harness, the scenario suite with oracle labels, example policies, the pre-registration, a summary of the independent review and practitioner recommendations.

Before release, each artefact will be reviewed for three things:

1. **Real-world uplift.** Does it contain techniques or content that would meaningfully help an attacker against deployed systems, beyond what is already published?
2. **Sensitive data.** Is everything synthetic, and free of credentials, keys and personal data?
3. **Vendor-specific weaknesses.** Does it reveal a weakness in a specific product or model that should first go through coordinated disclosure?

Depending on the answers, an artefact will be released as it is, released in a summarised or redacted form, or delayed until disclosure is complete. Decisions and their reasons will be recorded in the technical report.

Until that review, this repository explains the proposed approach without publishing material that would mainly help an attacker. It does not contain concrete policy rule sets, threshold and limit values, exact canonicalisation rules, evaluation-order details or working attack prompts.

**Licences.** The documentation is published under the [Creative Commons Attribution 4.0 International licence](../LICENSE). Research code is intended to be released under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0) at the end of the project, subject to this review.

## Data protection

- All data in the project is synthetic and generated from fixed random seeds. No data will be drawn from, or derived from, real records.
- The repository contains no personal data, and contributors are asked never to post real personal or customer data, credentials, or attack details aimed at real deployed systems (see [CONTRIBUTING.md](../CONTRIBUTING.md)).
- Concerns about sensitive information should be reported privately, as described in the [security policy](../SECURITY.md).
