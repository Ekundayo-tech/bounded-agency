# Security policy

## Scope

This repository contains research documentation only: a proposal, design documents and diagrams for planned research. It contains no software, no services and no data from real systems, so there are no software versions to support or patch.

Security-relevant reports for this repository are of three kinds:

1. **Sensitive information published by mistake**, such as credentials, personal data or details of a real organisation's systems.
2. **Material that could give meaningful uplift to attackers** against real deployed systems, beyond what is already public.
3. **Weaknesses in the proposed design** that you would prefer not to discuss in public before they are addressed.

## How to report

Please **do not open a public issue** for these reports.

Use GitHub's private vulnerability reporting: open the repository's **Security** tab and choose **Report a vulnerability**. The report is visible only to the maintainer.

If that option is not available, open a public issue that asks for a private contact channel, without including any details of the concern.

Please include what you found, where (file and section), and why you think it is sensitive. Reports will be acknowledged as soon as practicable, and you will be told what action is taken.

## Responsible conduct in the research

The planned research uses only synthetic data and simulated systems. All adversarial testing will take place inside the research environment and will target no third-party systems. If a finding appears to give meaningful uplift against deployed real-world systems, the affected vendors will be notified before publication, following coordinated disclosure practice. Research outputs will be reviewed before release, as described in the [responsible-release policy](docs/limitations-and-risk-management.md#responsible-release).
