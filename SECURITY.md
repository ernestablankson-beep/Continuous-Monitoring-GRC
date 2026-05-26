# Security Policy

This repository ships documentation, methodology, templates, structured data, and small Python utilities for a continuous monitoring (ConMon) GRC program. Defects in the artifacts can have real downstream consequences when adopted into a regulated environment, so we treat security reports seriously.

## What we consider a security defect

- **Misleading methodology.** Guidance in `docs/conmon-strategy.md`, `docs/control-monitoring-frequencies.md`, or `docs/automation-maturity-model.md` that, if followed, would produce a continuous-monitoring program that systematically understates risk or fails to satisfy a binding regulator (FedRAMP, FISMA, DORA, NYDFS, PCI DSS, SOX) where the document claims alignment.
- **CA-7 example errors.** A worked control example whose frequency, evidence type, or response would not satisfy the relevant SP 800-53 control or its assessment objectives.
- **NIST mapping errors.** A claimed alignment in `docs/nist-mapping.md` that misstates a 800-53 / CSF 2.0 / 800-137 requirement.
- **Python utility defects with control impact.** A bug in a script (e.g., `conmon_risk_scoring.py`, `nist_control_mapper.py`) that would cause a reasonable adopter to under-score risk or miss a mapped control.
- **Confidentiality defects in templates.** A template whose defaults would capture more sensitive information than the audience needs, or route confidential data to an artifact intended for broader distribution.
- **Outdated regulatory references.** Citations to superseded standards or rules where the current wording would now conflict with binding text.

## Out of scope

Typos, formatting, suggestions for additional content, vulnerabilities in third-party tools you use alongside this program, and incidents in your own environment. For your own incidents, follow your internal incident response procedure.

## How to report

Do not open a public issue. Use either:

1. **GitHub Private Security Advisory** — Repository -> **Security** -> **Advisories** -> **New draft security advisory**.
2. **Email** the maintainer at the address linked on the maintainer's GitHub profile.

Include the affected artifact (file + line/section), the defect type, the reproduction, the downstream impact, and (optionally) a suggested fix.

## Response SLAs

| Step | SLA |
|---|---|
| Acknowledge receipt | 3 business days |
| Triage and severity assessment | 7 business days |
| Plan and communicate remediation | 14 business days |
| Ship the fix in a tagged release | 30-90 days |
| Publish a security advisory | concurrent with the fix |

## Coordinated disclosure

We work with reporters on a disclosure timeline (typically 30-60 days from fix availability) so adopters can update their internal programs before public disclosure. Credit given in the security advisory and CHANGELOG unless reporter prefers anonymity.

## Reporting cyber incidents in your own organization

This policy covers defects in the framework. For incidents in your own environment, use your organization's incident response process. If a framework defect contributed to or failed to surface the issue, that is a security defect — report it through the channels above.
