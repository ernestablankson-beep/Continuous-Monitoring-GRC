# Continuous Monitoring Program Charter

**Approved by:** Chief Information Security Officer (or equivalent)
**Sponsored by:** Chief Information Officer / Chief Technology Officer
**Effective date:** _to be set on adoption_
**Review cadence:** Annual; ad hoc on material organizational change
**Version:** 1.0.0

> This is a template. Replace bracketed values, adopt as a private fork into your organization, and have it signed by the named executives before publishing internally.

---

## 1. Purpose

The Continuous Monitoring (ConMon) Program provides the organization with ongoing, evidence-backed assurance that controls protecting [Organization]'s information systems are designed, implemented, and operating effectively. The program supersedes point-in-time control assessment as the primary source of control assurance for in-scope systems.

The program is established to:

1. Maintain authoritative current state of in-scope assets and the controls applied to them.
2. Detect deviations from approved control state within defined windows.
3. Route deviations to accountable owners for response.
4. Produce evidence sufficient for internal and external audit, regulatory examination, and authorizing-official decisions.
5. Inform leadership risk decisions on rolling data.

---

## 2. Authority

This Program is authorized by the Chief Information Security Officer under [Organization]'s [Information Security Policy / Risk Management Policy]. The Program Director reports to the CISO.

The Program operates under the second line of defense and may direct first-line control owners to provide evidence, respond to findings, and implement remediation per the program's documented procedures.

---

## 3. Scope

### 3.1 In-scope

The Program covers all information systems, applications, infrastructure, data assets, and supporting services that:

- Process, store, or transmit [Restricted or Regulated] data, OR
- Are designated as Tier 1 (mission-critical), OR
- Are within the boundary of a regulator-recognized authorization (FedRAMP, FISMA, DORA, NYDFS, PCI DSS, SOC, ISO 27001), OR
- Are otherwise designated in-scope by the Risk Committee.

### 3.2 Out-of-scope

The Program does not cover:

- Pre-authorization control assessment for new systems (handled by Assessment & Authorization).
- Digital forensics (handled by Incident Response).
- Threat hunting beyond what is needed to validate detective control coverage.

### 3.3 Boundaries

The Program reads from, but does not own:

- The Configuration Management Database (owned by IT Operations).
- The SIEM (owned by Security Operations).
- The GRC platform (owned by GRC).
- The IGA platform (owned by IAM).

The Program owns:

- The control catalog with monitoring frequencies.
- The evidence pipelines (with the relevant platform teams).
- The dashboards, scorecard, and reporting.
- The maturity model and its annual self-assessment.

---

## 4. Objectives

The Program targets the following outcomes for FY+1, measured against the metrics in the program scorecard.

| # | Objective | Target |
|---|---|---|
| 1 | % of in-scope controls with active monitoring | >=95% |
| 2 | % of in-scope controls at automation tier 3+ | >=70% |
| 3 | Mean time to detect a control deviation | <=24h |
| 4 | % of POA&M items closed on time | >=90% |
| 5 | Maturity score (composite 1-5) | >=3.5 |
| 6 | Evidence freshness compliance | >=95% |
| 7 | Annual third-line audit findings (Material) | 0 |

Targets are reviewed annually. Year-over-year direction (improvement) is reported to the Board.

---

## 5. Governance Structure

### 5.1 Roles

| Role | Accountable for | Reports to |
|---|---|---|
| **Program Director** | The entire program. Strategy, charter, executive reporting. | CISO |
| **Operations Manager** | Day-to-day operations. Ops review cadence. Evidence quality. | Program Director |
| **Control Owners (per control)** | Performance of their controls; response to deviations. | Their line management |
| **Evidence Engineer(s)** | Pipelines moving data from sources into the evidence store. | Operations Manager |
| **GRC Platform Owner** | GRC tool itself; integration health; reporting cube. | GRC Director |
| **SecOps Liaison** | Bridge to SOC; SIEM-derived findings into GRC. | SOC Manager |
| **Internal Audit Liaison** | Coordinates third-line testing of ConMon. | Head of Internal Audit |
| **Risk Owner (per risk)** | Risk-tier-appropriate decisions on residual risk. | CRO |

### 5.2 Standing forums

| Forum | Cadence | Chair | Quorum |
|---|---|---|---|
| ConMon Ops Review | Weekly (30 min) | Operations Manager | 60% of named control owners |
| ConMon Council | Monthly (60 min) | Program Director | All named second-line leads; rotating first-line representative |
| Quarterly Executive Review | Quarterly | CISO | CIO/CTO, CRO, Program Director |
| Board Cyber Pack | Quarterly | CISO | Board Audit / Risk Committee |

---

## 6. RACI

A program-level RACI for the most common ConMon activities.

| Activity | Control Owner | Ops Manager | Program Director | CISO | Risk Owner |
|---|---|---|---|---|---|
| Set frequency for a new control | C | R | A | I | C |
| Triage a new finding | R | I | I | I | I |
| Close a finding | R | A | I | I | C |
| Open a POA&M | R | A | I | I | C |
| Risk acceptance, Low | A | C | I | I | I |
| Risk acceptance, Medium | R | C | A | I | C |
| Risk acceptance, High | R | C | C | A | C |
| Risk acceptance, Critical | R | C | C | C | A (+ CEO consult) |
| Annual strategy refresh | C | R | A | C | C |
| Maturity self-assessment | C | R | A | I | I |
| Board pack section | I | C | R | A | I |

(R = Responsible, A = Accountable, C = Consulted, I = Informed)

---

## 7. Operating Procedures

The Program operates per the procedures in:

- `docs/conmon-strategy.md` &mdash; strategy and operating model
- `docs/control-monitoring-frequencies.md` &mdash; frequency methodology
- `docs/automation-maturity-model.md` &mdash; maturity tiering and scoring
- `docs/ca-7-examples.md` &mdash; worked control examples
- `docs/evidence-workflows.md` &mdash; evidence flow patterns
- `docs/nist-mapping.md` &mdash; NIST alignment

Per-control monitoring plans live in the GRC platform, generated from `templates/control-monitoring-plan-template.md`.

---

## 8. Funding and Resources

The Program is funded as a standing line item in the security and GRC budget. Funding covers:

- Program team headcount (Director, Ops Manager, [N] Evidence Engineers).
- Tooling consumption (SIEM, GRC, CSPM, scanners, ticketing &mdash; allocated share).
- Annual external audit / assessment.
- Tool / pipeline development and maintenance.

Annual budget request is prepared by the Program Director and reviewed at the Quarterly Executive Review prior to the budgeting window.

---

## 9. Risk Acceptance Authority

| Risk tier | Acceptance authority | Default expiry |
|---|---|---|
| Low | Control Owner | 12 months |
| Medium | Program Director + Risk Owner | 12 months |
| High | CISO + business owner | 12 months |
| Critical | CIO + CRO + CEO consult | 6 months |

All acceptances are documented in the GRC platform, visible on the dashboard, and re-evaluated at expiry.

---

## 10. Escalation Path

| Trigger | Path |
|---|---|
| Finding aged > 2x SLA | Operations Manager -> Program Director |
| Critical control deviation | Control Owner -> Program Director -> CISO -> Board chair (where appetite breach) |
| Pipeline outage > 4h | Evidence Engineer -> Operations Manager -> Platform Owner |
| Regulatory matter | Program Director -> CISO -> Legal / General Counsel |
| Material POA&M backlog | Program Director -> CISO -> Board (in quarterly pack) |

---

## 11. Communications

- **Internal**: ConMon Council minutes circulated within 5 business days; scorecard published monthly.
- **Executive**: Quarterly Executive Review pack circulated 5 business days pre-meeting.
- **Board**: ConMon section of the quarterly Cyber Pack (per the Cybersecurity Risk Metrics Program's board reporting template).
- **External**: Auditors, assessors, and regulators receive evidence per their documented access path; nothing leaves the program without [Legal/GRC] coordination.

---

## 12. Review and Update

This Charter is reviewed annually. Material changes require CISO approval. Substantive changes are versioned; prior versions retained.

---

## 13. Approvals

| Role | Name | Signature | Date |
|---|---|---|---|
| Chief Information Security Officer | [Name] | | |
| Chief Information Officer | [Name] | | |
| Chief Risk Officer | [Name] | | |
| Head of Internal Audit (informed) | [Name] | | |

---

*The Charter is the program's contract with the organization. Sign it once a year; refer to it often.*
