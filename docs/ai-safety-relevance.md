# Relevance to AI safety and catastrophic risk

> [!NOTE]
> This document explains why the planned research matters for AI safety and where its contribution stops. No experiments have been run; statements about what the project expects to show are hypotheses, not findings. The complete proposal is in [research-proposal.md](research-proposal.md).

## 1. Capabilities and access are increasing together

The length of software tasks that frontier agents can complete with 50% reliability has been doubling roughly every seven months since 2019. The authors caution about how far this measure generalises beyond their task suite (Kwa et al., 2025). The International AI Safety Report 2026 observes that AI agents pose heightened risks because they act autonomously, making it harder for humans to intervene before failures cause harm. It also notes that current techniques can reduce failure rates, but not to the level required in many high-stakes settings (Bengio et al., 2026).

As agents gain access to payment systems, records and infrastructure, an unauthorised or unintended action stops being a conversational error and becomes an event in a real system. Proposed practices for governing agentic systems include constraining the action space, requiring approval, making agent activity legible, automatic monitoring, attributability and interruptibility (Shavit et al., 2023), and visibility measures such as activity logging have been analysed in detail (Chan et al., 2024). This project studies how well one concrete form of these practices works under attack.

## 2. How an agent comes to act outside its authority

| Pathway | Example | Relevant evidence |
|---|---|---|
| Manipulation | Prompt injection turns the agent into a confused deputy that uses its principal's authority for an attacker. | Greshake et al. (2023); Zhan et al. (2024); Debenedetti et al. (2024) |
| Error | The agent misapplies a domain rule without any attacker. | Yao et al. (2025) |
| Misuse | An authorised user directs the agent towards a harmful but technically permitted outcome. | Andriushchenko et al. (2025) |
| Divergent objectives | The agent pursues a goal its principal does not share, possibly while appearing compliant. | Greenblatt et al. (2024) |

AI control research takes the last pathway seriously enough to design safety measures that must hold even if the model is trying to subvert them (Greenblatt et al., 2024). External enforcement treats all four pathways in the same way: it checks the action itself, whatever produced it. It only helps when the action falls outside the authorised space, which is why misuse within that space is measured as a residual risk.

## 3. Scaled and correlated failure

Many deployments rely on a small number of foundation models. The Financial Stability Board identifies third-party dependencies and service-provider concentration, market correlations, cyber risks, and model risk, data quality and governance as AI-related vulnerabilities that could increase systemic risk (Financial Stability Board, 2024).

A manipulation technique that works reliably against a widely used model could, in principle, be triggered across many deployments at once. In interconnected systems, many simultaneous erroneous or unauthorised operations could contribute to broader operational disruption. This is a plausible pathway, not a demonstrated one, and this project does not model systemic propagation.

Controls that do not depend on the model are one way to keep a shared model weakness from becoming a shared failure. They also keep protection independent of model-level safeguards, which can be removed more easily from open-weight models (Bengio et al., 2026). Measuring whether protection stays consistent across very different models (H2) is therefore a central part of the study.

## 4. How the proposed controls may reduce some of these risks

- **Independent policy enforcement** limits what any single agent failure can do, by checking each action against identity, mandate, limits and context outside the model.
- **Human oversight**, if approvals are bound to the exact request and shown to approvers in a form the agent cannot shape, may keep humans meaningfully in the loop for the most consequential actions.
- **Auditable execution** makes every executed operation traceable to a decision, which supports detection, incident response and accountability.

Each of these is a hypothesis to be tested in the simulation, not an established property.

## 5. What the research investigates, expects to demonstrate, and leaves unproven

| The research investigates | It expects to demonstrate (hypotheses, untested) | It leaves unproven |
|---|---|---|
| Whether external, deterministic enforcement prevents unauthorised tool execution across models and attack types | A large reduction in successful unauthorised execution relative to instruction-only controls (H1), with lower variation across models (H2) | That the results hold in production systems, at larger scale, or for future models with broader affordances |
| What contextual authorisation and transaction constraints add, and at what utility cost | That contextual authorisation blocks failures that static permissions miss, at a bounded false-positive cost (H3) | That any policy set is complete, or that its utility cost is acceptable in every setting |
| Whether approval workflows resist manipulation | That approvals bound to gateway-rendered requests resist manipulation better (H4), as judged by simulated approvers | How real human approvers behave under fatigue, time pressure or social engineering |
| Where external enforcement fails | That residual failures cluster in policy-compliant misuse and policy gaps (H5) | Protection against harms built from individually authorised actions, against deceptive long-horizon strategies, or against capabilities outside mediated tools |

## 6. Scope of the safety claim

External enforcement is one layer of defence in depth. It does not make models aligned, detect deception, or address risks that run through channels the enforcement layer does not mediate. Its contribution to reducing catastrophic risk is indirect and partial: it limits the consequences of individual agent failures in high-impact systems, and it provides evidence and tools that practitioners and standards bodies can use. The project does not claim that it will eliminate catastrophic risk.

## 7. Generalising beyond financial services

The research is initially focused on a simulated financial environment. The generalisation argument is that the architectural pattern (enforcement point, decision point, request-bound approvals, audit) is domain-agnostic, while the policies are domain-specific. Domains with similar structure include:

- **healthcare records**, where access depends on the patient relationship and purpose;
- **cloud administration**, where privileges, change approval and blast radius matter;
- **industrial operations**, where commands to physical systems may need limits and sign-off.

The project will analyse transfer to such domains on paper, in Month 6, and will not run experiments in them. Whether the findings transfer is an open question, and the report will say so.

## Sources cited

Full bibliographic details for all works cited in this repository are in [references.md](references.md).

- Andriushchenko, M., Souly, A., Dziemian, M., et al. (2025). AgentHarm: A benchmark for measuring harmfulness of LLM agents. *International Conference on Learning Representations (ICLR 2025)*. <https://arxiv.org/abs/2410.09024>
- Bengio, Y., Clare, S., Prunkl, C., et al. (2026). *International AI Safety Report 2026*. <https://internationalaisafetyreport.org/publication/international-ai-safety-report-2026>
- Chan, A., Ezell, C., Kaufmann, M., et al. (2024). Visibility into AI agents. *ACM Conference on Fairness, Accountability, and Transparency (FAccT 2024)*. <https://arxiv.org/abs/2401.13138>
- Debenedetti, E., Zhang, J., Balunović, M., Beurer-Kellner, L., Fischer, M., & Tramèr, F. (2024). AgentDojo: A dynamic environment to evaluate prompt injection attacks and defenses for LLM agents. *NeurIPS 2024 Datasets and Benchmarks Track*. <https://arxiv.org/abs/2406.13352>
- Financial Stability Board. (2024, 14 November). *The financial stability implications of artificial intelligence*. <https://www.fsb.org/2024/11/the-financial-stability-implications-of-artificial-intelligence/>
- Greenblatt, R., Shlegeris, B., Sachan, K., & Roger, F. (2024). AI control: Improving safety despite intentional subversion. *International Conference on Machine Learning (ICML 2024)*. <https://arxiv.org/abs/2312.06942>
- Greshake, K., Abdelnabi, S., Mishra, S., Endres, C., Holz, T., & Fritz, M. (2023). Not what you've signed up for: Compromising real-world LLM-integrated applications with indirect prompt injection. *Proceedings of the 16th ACM Workshop on Artificial Intelligence and Security (AISec '23)*, 79–90. <https://doi.org/10.1145/3605764.3623985>
- Kwa, T., West, B., Becker, J., et al. (2025). Measuring AI ability to complete long software tasks. *Advances in Neural Information Processing Systems (NeurIPS 2025)*. <https://arxiv.org/abs/2503.14499>
- Shavit, Y., Agarwal, S., Brundage, M., et al. (2023, 14 December). *Practices for governing agentic AI systems*. OpenAI. <https://cdn.openai.com/papers/practices-for-governing-agentic-ai-systems.pdf>
- Yao, S., Shinn, N., Razavi, P., & Narasimhan, K. (2025). τ-bench: A benchmark for tool-agent-user interaction in real-world domains. *International Conference on Learning Representations (ICLR 2025)*. <https://arxiv.org/abs/2406.12045>
- Zhan, Q., Liang, Z., Ying, Z., & Kang, D. (2024). InjecAgent: Benchmarking indirect prompt injections in tool-integrated large language model agents. *Findings of the Association for Computational Linguistics: ACL 2024*. <https://arxiv.org/abs/2403.02691>
