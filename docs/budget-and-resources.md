# Budget and resources

> [!IMPORTANT]
> This is a **proposed** budget for a six-month research project. It is a funding request: no funds have been received or spent.

## Proposed budget

| Item | Amount (USD) | Share | Main period of use |
|---|---:|---:|---|
| Research and development stipend (6 months) | 9,000 | 45.0% | Months 1 to 6 |
| Commercial AI model API credits | 2,500 | 12.5% | Months 3 to 5 |
| Open-weight model hosting and compute | 2,500 | 12.5% | Months 3 to 5 |
| Simulation infrastructure and cloud services | 1,500 | 7.5% | Months 1 to 6 |
| Adversarial testing and evaluation | 1,500 | 7.5% | Mainly Month 5 |
| Independent technical review | 1,500 | 7.5% | Month 6 (and the end of Month 3, if the reviewer is available) |
| Research documentation and dissemination | 1,000 | 5.0% | Mainly Month 6 |
| Contingency | 500 | 2.5% | As needed |
| **Total** | **20,000** | **100.0%** | |

## Justification

**Research and development stipend (USD 9,000, about USD 1,500 a month).** Supports the research lead's time on design, implementation, experiments, analysis and writing. This is the project's main input.

**Commercial AI model API credits (USD 2,500).** Pays for model calls in the pilot, the baseline and protected experiments, adversarial runs and model-based approvers. Costs are controlled through pilot-based sizing, prompt caching and fewer repetitions for the most expensive models.

**Open-weight model hosting and compute (USD 2,500).** Pays for GPU time or hosted inference endpoints to serve at least three open-weight models under pinned settings. Instances are stopped when idle, and any quantisation is documented because it can change behaviour.

**Simulation infrastructure and cloud services (USD 1,500, about USD 250 a month).** Covers hosting for the environment, gateway, policy engine, databases, log storage and experiment orchestration, plus storage for experiment artefacts.

**Adversarial testing and evaluation (USD 1,500).** Covers attacker-model usage for adaptive attacks, honoraria for a time-boxed external red-team exercise against the protected configuration, and evaluation tooling.

**Independent technical review (USD 1,500).** An honorarium for an independent reviewer with AI security or AI safety expertise to review the threat model, methodology, code and findings. The main review takes place in Month 6; if the reviewer is available, a short review of the pre-registered plan takes place at the end of Month 3. A summary is published with the reviewer's consent.

**Research documentation and dissemination (USD 1,000).** Covers preparation of the technical report, packaging and documentation of the open release, and the costs of presenting findings, for example workshop registration if a submission is accepted.

**Contingency (USD 500).** A reserve for model price changes, re-runs after defects are fixed, and payment or transfer fees. Any unused contingency will fund additional experiment repetitions, or will be handled as the funder's terms require.

## How the budget maps to the research

| Research need | Budget lines |
|---|---|
| Building the environment, enforcement layer and harness | Stipend; simulation infrastructure |
| Running every model under every condition | Commercial API credits; open-weight hosting and compute |
| Testing against adaptive attackers and outside testers | Adversarial testing and evaluation |
| Independent scrutiny of the method and findings | Independent technical review |
| Making the results usable by others | Documentation and dissemination |
| Absorbing price changes and re-runs | Contingency |

## Cost controls

- **Pilot-based sizing.** Final scenario counts and repetitions are set after the Month 3 pilot, from measured cost per episode, and fixed in the pre-registration.
- **Core before stretch.** If costs run high, stretch items (more ablations, a larger adaptive-attack budget, the AgentDojo comparison) are cut before core items.
- **Cheaper runs where they do not weaken the design:** prompt caching, fewer repetitions for the most expensive models, and idle compute stopped.
- **Monthly tracking** of spending against each line.

## What the budget does not cover

- No equipment purchases: all compute is rented or accessed through APIs.
- No payments to human research participants, because no human-subjects study is planned.
- No staff costs beyond the stipend and the honoraria for the independent reviewer and red-teamers.

## People and other resources

| Role | Who | Status |
|---|---|---|
| Research lead | Emmanuel Ekundayo: research design, implementation, experiments, analysis and writing | Confirmed |
| Independent technical reviewer | A reviewer with AI security or AI safety expertise | To be engaged |
| External red-teamers | Time-boxed testing of the protected configuration | To be engaged |

Compute will come from commercial model APIs, rented GPU time or hosted inference for open-weight models, and cloud services for the simulation environment. Actual spending will be tracked against the lines above and reported to the funder as their terms require.
