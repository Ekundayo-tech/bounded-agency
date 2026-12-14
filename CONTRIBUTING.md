# Contributing

Thank you for your interest in Bounded Agency. The project is at the conceptualisation and technical planning stage: this repository contains research documentation only, no experiments have been run and no implementation exists yet. The most useful contributions at this stage are critical feedback and pointers to relevant work.

## Contributions that help most now

- **Critique of the research design:** weaknesses in the research questions, hypotheses, threat model, experimental conditions, metrics or analysis plan.
- **Related work:** papers, standards or systems that the proposal should consider, especially on agent security, prompt-injection defences, system-level enforcement, AI control and access control.
- **Threats and scenarios:** attack categories or failure modes the design does not yet cover, described at the level of mechanisms, with synthetic examples.
- **Corrections:** errors in wording, links, references or internal consistency.

## How to contribute

1. **Open an issue** using one of the templates:
   - [Research feedback](.github/ISSUE_TEMPLATE/research-feedback.md) for comments on the questions, methodology, metrics, framing or related work;
   - [Technical suggestion](.github/ISSUE_TEMPLATE/technical-suggestion.md) for proposals about the architecture, environment, scenarios or evaluation.
2. **Pull requests** are welcome for small corrections (typos, broken links, reference details). For larger changes, please open an issue first so the change can be discussed.
3. **Diagrams:** if you change a diagram, edit the source in [architecture/](architecture/README.md) and update every copy listed there.
4. **The proposal PDF** is generated from [docs/research-proposal.md](docs/research-proposal.md). If you change the proposal, the maintainer will rebuild the PDF; see [tools/proposal-pdf](tools/proposal-pdf/README.md).

## Standards for contributions

- **Be accurate about status.** Describe planned work as planned. Do not present proposals, expectations or hypotheses as results.
- **Cite real, verifiable sources** with links. Do not add citations you have not checked.
- **Keep it synthetic.** Never post real personal or customer data, credentials, API keys or internal details of any organisation's systems.
- **No operational attack material.** Discuss attacks at the level of categories and mechanisms. Do not post working exploits or attack prompts aimed at real deployed systems. If you believe you have found something sensitive, follow the [security policy](SECURITY.md) instead of opening a public issue.

## Conduct

Please be respectful and constructive. Critique ideas, not people. Disagreement about methods is welcome; personal attacks, harassment and discriminatory language are not. Contributions that do not meet these expectations may be edited or removed.

## Licence

By contributing, you agree that your contributions to the documentation are licensed under the [Creative Commons Attribution 4.0 International licence](LICENSE), the same licence that covers the rest of the documentation in this repository. Research code does not exist yet; when it is released, it will be licensed under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0), and code contributions will be accepted under the same licence.
