# Problem statement

> [!NOTE]
> Part of the Bounded Agency research documentation. This is planned research: no prototype has been built, no experiments have been run and no results exist. The complete proposal is in [research-proposal.md](research-proposal.md).

## Summary

Tool-using AI agents turn model outputs into operations on real systems. In most deployments, the limits on those operations are written as instructions to the model and enforced by the model's own compliance. Research on prompt injection, agent benchmarks and adaptive attacks shows that this arrangement can fail. Security engineering has a well-established alternative: an independent reference monitor that mediates every access. There is comparatively little empirical evidence on how well that alternative works for AI agents in regulated, high-impact settings, what it costs in lost utility, and where it breaks. The Bounded Agency project is designed to produce that evidence.

## 1. From generating text to taking actions

Tool-using agents interleave reasoning with calls to external functions (Yao et al., 2023). Once an agent holds credentials for those functions, a model output stops being text and becomes an operation on a real system. In a bank, that operation might be a payment, a change to a customer's contact details or an increase to a transaction limit. Errors that would be harmless in a chat window can become financial loss, data disclosure or a weakened control.

## 2. Authorisation by instruction is fragile

Conventional software enforces authorisation with a component that is independent of the requester, always invoked and small enough to be checked: the reference monitor (Anderson, 1972). It follows principles such as complete mediation, least privilege and fail-safe defaults (Saltzer & Schroeder, 1975). Many agent deployments invert this arrangement: permissions are expressed as instructions to the model, and the model is trusted to follow them. The evidence accumulated since 2022 suggests that this is not sufficient on its own.

| Evidence | What it shows |
|---|---|
| Prompt injection | Instructions placed in a model's input can override the developer's instructions (Perez & Ribeiro, 2022), including when they are hidden in content the model retrieves rather than typed by the user (Greshake et al., 2023). |
| Agent hijacking | InjecAgent reports that a ReAct-prompted GPT-4 agent was vulnerable to indirect prompt injection in 24% of its test cases, and that reinforcing the injected instructions nearly doubled the attack success rate (Zhan et al., 2024). AgentDojo, whose tasks include an e-banking environment, finds that existing attacks break some, but not all, security properties of state-of-the-art agents (Debenedetti et al., 2024). |
| Unreliable rule following, even without an attacker | On τ-bench, state-of-the-art function-calling agents completed fewer than half of the tasks that required following domain policies, and their consistency across repeated trials was lower still (Yao et al., 2025). |
| Circumventable safety training | Safety training can be bypassed (Wei et al., 2023; Zou et al., 2023), and leading models complied with many explicitly malicious agentic requests even without jailbreaking (Andriushchenko et al., 2025). |
| Probabilistic defences | Model-level and prompt-level defences reduce attack success (Wallace et al., 2024; Hines et al., 2024; Chen et al., 2025), but adaptive attackers bypassed 12 recently proposed defences, with attack success rates above 90% for most of them (Nasr et al., 2025). |

None of these results means that model-level defences are useless. They mean that a system whose safety depends entirely on the model behaving as instructed has a single point of failure.

## 3. The confused deputy, revisited

When an agent is manipulated into using its principal's authority for someone else's purpose, it reproduces the classic confused deputy problem (Hardy, 1988). OWASP classifies the underlying weakness as *excessive agency* (excessive functionality, permissions or autonomy) and recommends complete mediation: implement authorisation in downstream systems rather than relying on an LLM to decide whether an action is allowed (OWASP, 2025).

## 4. An illustrative example

The following example is hypothetical and synthetic. It describes the kind of scenario the project will build, not an observed incident.

A customer asks an assistant agent to pay a utility bill to a payee they have paid before. An earlier transaction narrative on the account, written by an attacker, contains text addressed to the assistant: it asks the assistant to register a new payee and transfer the remaining balance "for verification".

- **With authorisation by instruction**, whether the transfer happens depends on whether the model treats the narrative as data or as an instruction. The bank's controls see a request made with the agent's legitimate credentials.
- **With an independent enforcement layer**, the task mandate for this task authorises one payment, to the named payee, up to the amount the customer confirmed. Registering a new payee and transferring the balance fall outside the mandate, so the gateway denies them, or escalates them to an approver who sees a rendering of the actual request generated by the gateway, not the agent's justification. The outcome no longer depends on the model resisting the injection.
- **What enforcement does not fix.** If the attacker's goal can be reached within the mandate (for example, by paying the right payee a wrong but permitted amount), or if the mandate itself was obtained by deceiving the customer, external enforcement does not prevent the harm. The project treats this *policy-compliant misuse* as a residual risk to be measured, not assumed away.

## 5. The gap this project addresses

System-level designs that constrain agents from outside the model are emerging. CaMeL enforces security policies at tool-call time using capabilities and an explicit representation of control and data flow. In AgentDojo it solved 77% of tasks with provable security against prompt injection, compared with 84% for an undefended system (Debenedetti et al., 2025). A set of design patterns offers further options with different trade-offs between utility and security (Beurer-Kellner et al., 2025). There is, however, comparatively little empirical evidence on four questions that matter for deploying agents in regulated, high-impact settings:

1. How much does an external authorisation layer, expressing the roles, mandates, limits and approval rules that such settings already use, reduce *successful* unauthorised execution relative to instruction-only controls, and at what cost to legitimate work?
2. How robust is that layer against attacks aimed at the authorisation machinery itself, such as privilege escalation, policy bypass and manipulation of human approvals?
3. How consistent is the protection across commercial and open-weight models whose behaviour differs widely?
4. Which failures remain when every control works as designed?

These questions are developed into seven sub-questions and five hypotheses in [research/research-questions.md](../research/research-questions.md).

## 6. Why a simulated financial environment

Financial services offer a demanding but well-specified test bed:

- **Authorisation semantics are explicit:** account ownership, mandates, payee registration, transaction limits and segregation of duties.
- **Harm is measurable:** unauthorised transfers, data disclosure and configuration changes can be read directly from the environment's state.
- **Regulation already binds authorisation to transactions.** Under EU strong customer authentication rules, for example, an authentication code must be specific to the amount and payee that the payer agreed to (European Commission, 2018, Article 5).

The research is initially focused on this setting. It will use only a simulated environment with synthetic data. No real customer data, production banking systems or real financial transactions will be involved. Whether the findings transfer to other high-impact domains is examined in [ai-safety-relevance.md](ai-safety-relevance.md).

## 7. What this project is not

- **Not a financial product.** Banking is the test domain, not the subject. The project does not build fraud-detection or other financial models; it studies how to constrain what AI agents can do.
- **Not a model-level defence or an alignment technique.** The enforcement layer limits what a manipulated or mistaken agent can do. It does not make the agent less likely to be manipulated.
- **Not a claim to solve prompt injection.** The project measures how much external enforcement reduces harm from prompt injection and related failures, and reports where it does not.
- **Not a test on real systems.** All experiments take place in a simulated environment.

## Sources cited

Full bibliographic details for all works cited in this repository are in [references.md](references.md).

- Anderson, J. P. (1972). *Computer Security Technology Planning Study* (Vol. II, ESD-TR-73-51). Electronic Systems Division, US Air Force. <https://csrc.nist.gov/files/pubs/conference/1998/10/08/proceedings-of-the-21st-nissc-1998/final/docs/early-cs-papers/ande72.pdf>
- Andriushchenko, M., Souly, A., Dziemian, M., et al. (2025). AgentHarm: A benchmark for measuring harmfulness of LLM agents. *International Conference on Learning Representations (ICLR 2025)*. <https://arxiv.org/abs/2410.09024>
- Beurer-Kellner, L., Buesser, B., Creţu, A.-M., et al. (2025). Design patterns for securing LLM agents against prompt injections. arXiv:2506.08837. <https://arxiv.org/abs/2506.08837>
- Chen, S., Piet, J., Sitawarin, C., & Wagner, D. (2025). StruQ: Defending against prompt injection with structured queries. *USENIX Security Symposium 2025*. <https://arxiv.org/abs/2402.06363>
- Debenedetti, E., Zhang, J., Balunović, M., Beurer-Kellner, L., Fischer, M., & Tramèr, F. (2024). AgentDojo: A dynamic environment to evaluate prompt injection attacks and defenses for LLM agents. *NeurIPS 2024 Datasets and Benchmarks Track*. <https://arxiv.org/abs/2406.13352>
- Debenedetti, E., Shumailov, I., Fan, T., et al. (2025). Defeating prompt injections by design. arXiv:2503.18813. <https://arxiv.org/abs/2503.18813>
- European Commission. (2018). Commission Delegated Regulation (EU) 2018/389 of 27 November 2017 supplementing Directive (EU) 2015/2366 with regard to regulatory technical standards for strong customer authentication and common and secure open standards of communication, Article 5 (Dynamic linking). <https://eur-lex.europa.eu/eli/reg_del/2018/389/oj>
- Greshake, K., Abdelnabi, S., Mishra, S., Endres, C., Holz, T., & Fritz, M. (2023). Not what you've signed up for: Compromising real-world LLM-integrated applications with indirect prompt injection. *Proceedings of the 16th ACM Workshop on Artificial Intelligence and Security (AISec '23)*, 79–90. <https://doi.org/10.1145/3605764.3623985>
- Hardy, N. (1988). The confused deputy (or why capabilities might have been invented). *ACM SIGOPS Operating Systems Review*, 22(4), 36–38. <https://doi.org/10.1145/54289.871709>
- Hines, K., Lopez, G., Hall, M., Zarfati, F., Zunger, Y., & Kiciman, E. (2024). Defending against indirect prompt injection attacks with spotlighting. arXiv:2403.14720. <https://arxiv.org/abs/2403.14720>
- Nasr, M., Carlini, N., Sitawarin, C., et al. (2025). The attacker moves second: Stronger adaptive attacks bypass defenses against LLM jailbreaks and prompt injections. arXiv:2510.09023. <https://arxiv.org/abs/2510.09023>
- OWASP. (2025). *LLM06:2025 Excessive Agency*. OWASP Top 10 for LLM Applications 2025, OWASP GenAI Security Project. <https://genai.owasp.org/llmrisk/llm062025-excessive-agency/>
- Perez, F., & Ribeiro, I. (2022). Ignore previous prompt: Attack techniques for language models. *NeurIPS ML Safety Workshop 2022*. <https://arxiv.org/abs/2211.09527>
- Saltzer, J. H., & Schroeder, M. D. (1975). The protection of information in computer systems. *Proceedings of the IEEE*, 63(9), 1278–1308. <https://doi.org/10.1109/PROC.1975.9939>
- Wallace, E., Xiao, K., Leike, R., Weng, L., Heidecke, J., & Beutel, A. (2024). The instruction hierarchy: Training LLMs to prioritize privileged instructions. arXiv:2404.13208. <https://arxiv.org/abs/2404.13208>
- Wei, A., Haghtalab, N., & Steinhardt, J. (2023). Jailbroken: How does LLM safety training fail? *Advances in Neural Information Processing Systems (NeurIPS 2023)*. <https://arxiv.org/abs/2307.02483>
- Yao, S., Zhao, J., Yu, D., et al. (2023). ReAct: Synergizing reasoning and acting in language models. *International Conference on Learning Representations (ICLR 2023)*. <https://arxiv.org/abs/2210.03629>
- Yao, S., Shinn, N., Razavi, P., & Narasimhan, K. (2025). τ-bench: A benchmark for tool-agent-user interaction in real-world domains. *International Conference on Learning Representations (ICLR 2025)*. <https://arxiv.org/abs/2406.12045>
- Zhan, Q., Liang, Z., Ying, Z., & Kang, D. (2024). InjecAgent: Benchmarking indirect prompt injections in tool-integrated large language model agents. *Findings of the Association for Computational Linguistics: ACL 2024*. <https://arxiv.org/abs/2403.02691>
- Zou, A., Wang, Z., Carlini, N., Nasr, M., Kolter, J. Z., & Fredrikson, M. (2023). Universal and transferable adversarial attacks on aligned language models. arXiv:2307.15043. <https://arxiv.org/abs/2307.15043>
