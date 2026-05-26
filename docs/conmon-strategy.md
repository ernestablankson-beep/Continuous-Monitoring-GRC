# Continuous Monitoring (ConMon) Strategy

The strategic foundation of the program. What ConMon is, why we do it, how it differs from periodic assessment, and the operating model that makes it real.

Aligned to **NIST SP 800-137** (ISCM) and **NIST SP 800-53 Rev. 5 CA-7** (Continuous Monitoring), with cross-references to **NIST SP 800-39**, **NIST CSF 2.0**, and the **FedRAMP Continuous Monitoring Strategy Guide**.

---

## Table of Contents

1. [Definition and scope](#1-definition-and-scope)
2. [Why continuous monitoring](#2-why-continuous-monitoring)
3. [Six guiding principles](#3-six-guiding-principles)
4. [The ConMon operating model](#4-the-conmon-operating-model)
5. [Roles, RACI, and governance](#5-roles-raci-and-governance)
6. [The ISCM six-step process](#6-the-iscm-six-step-process)
7. [Operating rhythm](#7-operating-rhythm)
8. [Risk decisions in a continuous regime](#8-risk-decisions-in-a-continuous-regime)
9. [Measuring program effectiveness](#9-measuring-program-effectiveness)
10. [Common failure modes](#10-common-failure-modes)
11. [References](#11-references)

---

## 1. Definition and scope

**Continuous monitoring** is the maintenance of ongoing awareness of information security, vulnerabilities, and threats to support organizational risk-management decisions (NIST SP 800-137 §2.1). In the GRC context it has three dimensions:

| Dimension | What it means |
|---|---|
| **Asset awareness** | Authoritative, current inventory of systems, data, and dependencies. |
| **Control effectiveness** | Ongoing assessment that implemented controls are working as designed. |
| **Risk awareness** | Real-time understanding of the residual risk position, including emergent threats. |

The program described in this repository is **organization-wide**, covering all systems in the GRC scope. For FedRAMP/FISMA adopters, the program supports the agency's authorization boundary; for private-sector adopters, the scope aligns with the corporate risk register.

**Out of scope**: pre-authorization control assessment (handled by the Assessment & Authorization function), forensics (handled by IR), and threat hunting beyond what's needed to validate detective control coverage.

---

## 2. Why continuous monitoring

The program exists because three things have shifted permanently:

1. **The threat curve out-paces the assessment curve.** A control validated in Q1 may be defeated by Q2 if the threat landscape changes. Annual or even quarterly testing produces a lagging picture.
2. **The asset curve out-paces the inventory curve.** Cloud-native organizations spin assets up and down hourly. Point-in-time inventories age in hours, not months.
3. **Regulators have moved.** FedRAMP CONMON, FISMA, DORA (Article 6), NYDFS 500.1a, PCI DSS 4.0 §12.3.4, and OMB M-22-09 all expect continuous (or "ongoing") validation rather than periodic.

A continuous program produces three outputs that periodic assessment cannot:

- **Drift detection**: changes in posture between assessments are surfaced before they become findings.
- **Evidence currency**: at any point in time, the program can produce evidence within hours of the question.
- **Decision velocity**: leadership decisions on risk acceptance, system changes, and incident response use current data, not last-quarter data.

---

## 3. Six guiding principles

1. **Risk-based, not exhaustive.** Frequency, depth, and automation investment are proportional to control criticality and asset risk tier. We do not monitor everything equally.
2. **Telemetry over testing where possible.** Where a control produces machine-readable signal (logs, configs, scan output), telemetry replaces sampled testing. Telemetry plus periodic validation is the target operating model.
3. **Evidence at the point of execution.** Evidence is captured when the control runs, not collected during an audit. Pipelines push; auditors pull.
4. **Automation maturity is a measured outcome.** Manual controls migrate up the maturity ladder on a defined schedule. Maturity progression is a board-visible metric.
5. **One control catalog, many consumers.** GRC, security operations, internal audit, and external auditors read from the same source of truth.
6. **Continuous means continuous.** Quarterly or "ongoing" do not satisfy "continuous." Where a control cannot be observed continuously, we document the compensating cadence and the gap.

---

## 4. The ConMon operating model

The program is organized as three planes (also depicted in `diagrams/conmon-data-flow.html`):

```
+----------------------------------------------+
|  GOVERNANCE PLANE                            |
|  Strategy · Charter · Risk appetite · RACI · |
|  Maturity scoring · Executive reporting      |
+----------------------------------------------+
                    |
                    v
+----------------------------------------------+
|  CONTROL PLANE                               |
|  Control catalog (NIST 800-53 / CSF 2.0)     |
|  Frequencies · Owners · Evidence types       |
|  Automation tiers · POA&M linkage            |
+----------------------------------------------+
                    |
                    v
+----------------------------------------------+
|  DATA PLANE                                  |
|  SIEM · CSPM · EDR · IGA · VM · TPRM · ITSM  |
|  Evidence stored, hashed, retained, indexed  |
+----------------------------------------------+
```

Each plane has its own owner, cadence, and quality bar. A weakness in any one plane manifests as systemic risk: a strong control plane with a weak data plane produces theatre; a strong data plane with a weak control plane produces noise; either with weak governance produces drift.

---

## 5. Roles, RACI, and governance

### 5.1 Three lines

- **First line.** Control owners (technology owners, application owners, infrastructure leads). Accountable for control performance.
- **Second line.** GRC / ConMon program team, Privacy, Security Architecture. Accountable for the methodology, the catalog, the evidence framework, and challenge.
- **Third line.** Internal Audit. Independent assurance that the program is operating as designed.

### 5.2 Key roles

| Role | Accountable for |
|---|---|
| **ConMon Program Director** | The entire program. Charter, strategy, executive reporting. Director-level. |
| **ConMon Operations Manager** | Day-to-day operations. Weekly stand-ups. Aging-evidence triage. |
| **Control Owners** (per control) | Performance of their controls. Response to deviations. Evidence quality. |
| **Evidence Engineer(s)** | The pipelines that move data from sources into the evidence store. |
| **GRC Platform Owner** | The GRC tool itself; integration health; reporting cube. |
| **SecOps Liaison** | Bridge to SOC; ensures SIEM-derived findings flow into GRC. |
| **Internal Audit Liaison** | Coordinates third-line testing of ConMon. |
| **Risk Owner** (per risk) | Risk-tier-appropriate decisions on residual risk. |

### 5.3 Standing forums

- **ConMon weekly ops review** (Operations Manager + Control Owners). Stand-up; aging-evidence triage; automation health.
- **ConMon monthly council** (Program Director + second-line leads + selected first-line). Metrics scorecard; deviations; maturity progression.
- **Quarterly executive review** (CIO/CTO/CISO + selected business). Scorecard summary; risk decisions; investment asks.
- **Board cyber pack** (quarterly, via Audit/Risk Committee). ConMon program section: key metrics, deviations of note, maturity trajectory.

RACI matrices for the most common ConMon activities live in `templates/conmon-program-charter.md`.

---

## 6. The ISCM six-step process

NIST SP 800-137 defines a six-step ISCM process. The program adopts it directly.

### Step 1 &mdash; Define ISCM strategy

This document. Plus the risk appetite tie-in (`docs/conmon-strategy.md` -> appetite), plus the metric set (`docs/control-monitoring-frequencies.md` -> KPIs).

**Cadence**: Reviewed annually; refreshed on material organizational, regulatory, or threat-landscape change.

### Step 2 &mdash; Establish ISCM program

- Charter (`templates/conmon-program-charter.md`).
- Tooling (SIEM, GRC, CSPM, scanners, ticketing) and the integration architecture (`diagrams/siem-grc-integration.html`).
- Roles, RACI, governance forums (above).
- Initial maturity baseline.

**Cadence**: One-time stand-up. Material changes treated as a program revision.

### Step 3 &mdash; Implement ISCM program

- Control catalog populated.
- Per-control monitoring plans (`templates/control-monitoring-plan-template.md`).
- Evidence pipelines built.
- Dashboards live.
- POA&M / risk register integration.

**Cadence**: Iterative; each control wave is a release.

### Step 4 &mdash; Analyze data and report findings

- Daily automated review of new findings, deviations, exceptions.
- Weekly Ops review.
- Monthly council.
- Quarterly executive report.
- Continuous ATO support where applicable.

**Cadence**: Daily / weekly / monthly / quarterly per §7.

### Step 5 &mdash; Respond to findings

- Response per the control's documented response procedure.
- POA&M created for any finding not closable within the response window.
- Risk acceptance for any finding the organization chooses not to remediate.
- Escalation per the severity tier.

**Cadence**: Per finding, per defined SLA.

### Step 6 &mdash; Review and update the ISCM strategy and program

- Annual strategy refresh.
- Annual maturity self-assessment using SP 800-137A.
- Continuous lessons-learned feedback to the program (Step 1).

**Cadence**: Annual + on material change.

---

## 7. Operating rhythm

A weekly view of the program's heartbeat.

| Cadence | Activity | Owner | Output |
|---|---|---|---|
| **Daily** | Automated control telemetry refresh; new findings into GRC | Evidence Engineer + GRC | Updated dashboards |
| **Daily** | Triage of new high-severity findings | SOC Liaison + Control Owner | Acknowledged within 4h SLA |
| **Weekly** | ConMon Ops review (30 min) | Ops Manager | Aging-evidence list closed |
| **Weekly** | Automation health review | Evidence Engineer | Pipeline-fail tickets |
| **Monthly** | ConMon council (60 min) | Program Director | Council minutes + scorecard |
| **Monthly** | Metrics scorecard published | Ops Manager | Internal scorecard |
| **Monthly** | POA&M roll-up (FedRAMP/FISMA orgs) | Program Director + Risk | POA&M submission |
| **Quarterly** | Executive review | Program Director | Exec readout |
| **Quarterly** | Board pack section | Program Director + CISO | Board pack |
| **Quarterly** | Maturity self-assessment | Program Director | Updated maturity scorecard |
| **Annually** | Strategy refresh | Program Director | Strategy v(n+1) |
| **Annually** | Catalog re-baseline | Program Director | Catalog v(n+1) |
| **Annually** | Independent program audit | Internal Audit | Audit report + action plan |

---

## 8. Risk decisions in a continuous regime

In a continuous monitoring environment, risk decisions are made on rolling data. This changes what a decision looks like.

### 8.1 Decision points

| Trigger | Decision | Authority |
|---|---|---|
| New finding within appetite | Accept (with evidence retained) | Control Owner |
| New finding outside appetite, remediable | Treatment plan with target date | Control Owner + Risk Owner |
| New finding outside appetite, not remediable in window | Risk acceptance with compensating control | Risk Owner + Program Director |
| Sustained deviation across multiple controls of same family | Systemic-risk review | Program Director + CISO |
| Threshold breach (tier-dependent) | Escalation per tier table | Per tier |

### 8.2 Risk acceptance protocol

A risk acceptance is a deliberate decision, documented, time-bound:

- **Documented** &mdash; what the risk is, why we are accepting it, what we are putting in place as compensating control, what would trigger reconsideration.
- **Time-bound** &mdash; expires at a defined date (default 12 months); requires re-acceptance to extend.
- **Approved at appropriate authority** &mdash; control owner for low-risk; Program Director for medium; CISO + business owner for high; CIO/CRO/CEO for critical.
- **Visible** &mdash; appears in the GRC dashboard, the POA&M, and the quarterly board pack.
- **Auditable** &mdash; written record retained for the life of the risk plus the regulatory retention period.

### 8.3 POA&M lifecycle (for FedRAMP/FISMA orgs)

POA&Ms are not a separate tracker &mdash; they are a view onto the finding queue with the risk-acceptance overlay. A finding that is not closable within the standard SLA becomes a POA&M entry automatically. Closure of the POA&M closes the finding.

---

## 9. Measuring program effectiveness

The program's effectiveness is itself measured. The board-tier metrics:

| # | Metric | Target |
|---|---|---|
| 1 | % of cataloged controls with active monitoring | >=95% |
| 2 | % of monitored controls at automation tier 3+ | >=70% |
| 3 | Mean time to detect a control deviation | <=24h |
| 4 | Mean time to close a finding (by severity) | Per SLA table |
| 5 | % of POA&M items closed on time | >=90% |
| 6 | Open risk acceptances aging > 12 months | 0 |
| 7 | Automation maturity score (composite, 1-5) | >=3.5 trending up |
| 8 | Evidence freshness — % of evidence < SLA window | >=95% |

The full metric catalog is in `templates/conmon-workbook.xlsx` (Metrics sheet); the dashboard binds to it.

---

## 10. Common failure modes

Patterns we have seen break otherwise-credible programs:

**1. ConMon as "more frequent audit."** Program runs quarterly walk-throughs, calls them ConMon. Counter: telemetry-based assurance is the target, not faster sampling.

**2. Evidence backlog.** Pipelines pump evidence into a store nobody reads. Counter: dashboards binds to evidence freshness; backlog itself is a metric.

**3. Automation theatre.** A script "automates" a control but a human still checks the script output manually each week. Counter: automation maturity tier rewards machine decision, not just machine collection.

**4. Catalog drift.** GRC catalog, SIEM coverage, and CMDB inventory don't agree. Counter: single catalog, daily reconciliation, named owner.

**5. POA&M as graveyard.** POA&Ms open for years, no movement. Counter: aging metric on the scorecard; quarterly council reviews top-N aging.

**6. Risk-acceptance creep.** Risks accepted "temporarily" never re-litigated. Counter: 12-month default expiry; re-acceptance required; visible to board.

**7. Tool-led design.** Program shaped by what the GRC tool can do. Counter: program shaped by NIST 800-137 and the catalog; tool serves the program, not the reverse.

**8. Operational telemetry leaking to the board.** SIEM-style detail in board reports. Counter: tiered reporting; the board sees a small set of high-signal indicators.

**9. Control owner disengagement.** Owners treat ConMon as a GRC team chore. Counter: control performance shows up in owner OKRs and management reviews.

**10. No third-line view.** Internal Audit reviews controls but not the ConMon program itself. Counter: annual independent program audit; results visible to the board.

---

## 11. References

- NIST SP 800-137, *Information Security Continuous Monitoring (ISCM) for Federal Information Systems and Organizations*, September 2011.
- NIST SP 800-137A, *Assessing Information Security Continuous Monitoring (ISCM) Programs*, May 2020.
- NIST SP 800-53 Rev. 5, *Security and Privacy Controls for Information Systems and Organizations*, Sep 2020 — control CA-7 and family.
- NIST SP 800-53A Rev. 5, *Assessing Security and Privacy Controls*, Jan 2022.
- NIST SP 800-39, *Managing Information Security Risk*, March 2011.
- NIST Cybersecurity Framework 2.0, February 2024 — GOVERN, DETECT.
- FedRAMP Continuous Monitoring Strategy Guide, current version.
- FedRAMP POA&M Template Completion Guide.
- OMB M-22-09, *Moving the U.S. Government Toward Zero Trust Cybersecurity Principles*.
- DORA Regulation (EU) 2022/2554 — Articles 6, 9, 17.
- NYDFS 23 NYCRR Part 500 (amended) — sections on continuous monitoring expectations.

---

*The strategy is the contract between the program and the organization. Everything downstream — the catalog, the frequencies, the maturity model, the dashboards — derives from it.*
