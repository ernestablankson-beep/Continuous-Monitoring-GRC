# Control Monitoring Frequencies

How often each control is monitored, why, and how to defend it to an auditor.

A monitoring frequency is not "as often as the tool refreshes." It is the **deliberate cadence at which the control is observed and its effectiveness is re-affirmed**, derived from control criticality, harm-window of failure, and the velocity of change in the underlying environment.

Aligned to **NIST SP 800-137 §3** (defining metrics, monitoring, and assessment frequencies) and **NIST SP 800-53A Rev. 5** (assessment objectives).

---

## Table of Contents

1. [Principles for setting frequency](#1-principles-for-setting-frequency)
2. [The frequency tier model](#2-the-frequency-tier-model)
3. [The decision rubric](#3-the-decision-rubric)
4. [Frequency by control family](#4-frequency-by-control-family)
5. [Worked frequency catalog (selected controls)](#5-worked-frequency-catalog-selected-controls)
6. [Frequency review cadence](#6-frequency-review-cadence)
7. [Common failure modes](#7-common-failure-modes)

---

## 1. Principles for setting frequency

Five principles drive every frequency decision:

1. **Harm-window-driven.** If a control fails, how long does it take for material harm to materialize? The monitoring frequency MUST be shorter than the harm-window. A control whose failure causes harm within hours cannot be monitored quarterly.
2. **Change-velocity-driven.** A control over a fast-changing surface (cloud configs, IAM policy) needs faster monitoring than a control over a stable surface (physical access).
3. **Telemetry-availability-driven.** Where the control emits continuous signal, frequency follows the signal; where the control emits no signal, frequency is the cheapest defensible sampling cadence.
4. **Risk-tier-driven.** Critical and High tier controls get faster monitoring than Medium and Low.
5. **Defensible, not maximal.** A frequency must be justifiable to an auditor against the harm-window and the underlying telemetry. "We could check it hourly, so we do" is not a defense if it does not change a decision.

---

## 2. The frequency tier model

The program uses six monitoring frequency tiers. The tier is recorded on every control in the catalog.

| Tier | Frequency | Typical pattern | Example controls |
|---|---|---|---|
| **F1 &mdash; Continuous** | Streaming / near-real-time (<5 min lag) | Telemetry pipeline + automated rule | SI-4 (System Monitoring), AU-2 (Log generation), DE.CM-01 |
| **F2 &mdash; Daily** | Every 24h or less | Scheduled scan + dashboard refresh | CM-8 (Asset inventory), RA-5 (Vuln scanning), AC-2 (Account mgmt) |
| **F3 &mdash; Weekly** | Every 7 days | Aggregation + review | CA-7 program-level review, AU-6 (Audit review), CM-3 change review |
| **F4 &mdash; Monthly** | Every calendar month | Sampling + walk-through | CP-2 (Contingency planning review), IR-3 (IR testing rotation), PE-6 (Physical access review) |
| **F5 &mdash; Quarterly** | Every 90 days | Assessment with documentation | CA-2 (Security assessments), MA-6 (Maintenance), SA-9 (External services review) |
| **F6 &mdash; Annual** | Every 12 months | Full re-assessment | PL-1 (Policy review), PE-3 (Physical access policy), training-cycle controls |

Frequencies tighter than F1 (e.g., per-event) are not modeled as a separate tier — they are F1 with a per-event sub-cadence noted in the control monitoring plan.

---

## 3. The decision rubric

A new or refreshed control gets its frequency assigned via the rubric. The control monitoring plan template (`templates/control-monitoring-plan-template.md`) captures the answers.

### 3.1 Three inputs

| Input | Question | Scale |
|---|---|---|
| **Harm window** | If this control fails, how long until material harm? | <1h, <24h, <7d, <30d, <90d, >90d |
| **Change velocity** | How often does the underlying state change? | Continuous, daily, weekly, monthly, quarterly, annual |
| **Telemetry maturity** | What signal does the control emit? | Streaming, scheduled, on-demand, manual only |

### 3.2 The frequency table

Apply the inputs jointly. The shorter cadence wins.

| Harm window | Change velocity | Telemetry | Frequency |
|---|---|---|---|
| <1h | Continuous | Streaming | F1 Continuous |
| <24h | Continuous | Streaming | F1 Continuous |
| <24h | Daily | Scheduled | F2 Daily |
| <7d | Daily | Scheduled | F2 Daily |
| <7d | Weekly | Scheduled | F3 Weekly |
| <30d | Weekly | On-demand | F3 Weekly |
| <30d | Monthly | On-demand | F4 Monthly |
| <90d | Monthly | On-demand | F4 Monthly |
| <90d | Quarterly | Manual | F5 Quarterly |
| >90d | Annual | Manual | F6 Annual |

### 3.3 Tier overrides

The score-implied frequency can be overridden in two situations:

- **Up-tighten** (more frequent than rubric suggests) &mdash; mandated by regulation (e.g., PCI DSS log review daily regardless of harm window), by appetite (board has asked for tighter posture on a specific risk family), or by recent incident (post-incident remediation).
- **Loosen** (less frequent than rubric suggests) &mdash; rare; requires Program Director approval and documented compensating control.

All overrides are recorded with rationale in the control monitoring plan and reviewed annually.

---

## 4. Frequency by control family

Default tier by NIST 800-53 family. Individual controls within a family may deviate; this is the starting point.

| Family | Default tier | Rationale |
|---|---|---|
| **AC** Access Control | F2 Daily | High harm-window; high change velocity; strong telemetry available |
| **AT** Awareness and Training | F4 Monthly | Slow change; low harm-window for individual lapses |
| **AU** Audit and Accountability | F1 Continuous | Detective core; failure of audit pipeline blinds the program |
| **CA** Assessment, Authorization, and Monitoring | F3 Weekly | Meta-controls; weekly governance heartbeat |
| **CM** Configuration Management | F2 Daily | High change velocity in cloud / IaC; drift is the dominant failure |
| **CP** Contingency Planning | F4 Monthly + annual full-test | Slow change; periodic exercise dominant |
| **IA** Identification and Authentication | F2 Daily | Same as AC |
| **IR** Incident Response | F3 Weekly + annual full-test | Capability check; readiness drift between exercises |
| **MA** Maintenance | F5 Quarterly | Lower change velocity; vendor-paced |
| **MP** Media Protection | F4 Monthly | Slow change; episodic events |
| **PE** Physical and Environmental | F4 Monthly + annual reviews | Slow change; physical events |
| **PL** Planning | F6 Annual | Policy / plan refresh cadence |
| **PM** Program Management | F4 Monthly | Program telemetry tracked at scorecard cadence |
| **PS** Personnel Security | F4 Monthly | Joiner/mover/leaver checks |
| **RA** Risk Assessment | F2 Daily (RA-5 scanning) / F4 Monthly (RA-3 risk assessment) | Mixed |
| **SA** System and Services Acquisition | F5 Quarterly | Episodic |
| **SC** System and Communications Protection | F2 Daily (e.g., crypto, boundary) | Telemetry available; high consequence of misconfig |
| **SI** System and Information Integrity | F1 Continuous | Detection / monitoring core |
| **SR** Supply Chain Risk Management | F4 Monthly | Vendor risk re-assessment cadence |

---

## 5. Worked frequency catalog (selected controls)

Twenty representative controls with their assigned frequency, telemetry source, and rationale. The full catalog is in `templates/conmon-workbook.xlsx` (Controls sheet).

| Control ID | Title | Tier | Frequency | Telemetry Source | Rationale (one line) |
|---|---|---|---|---|---|
| AC-2 | Account Management | F2 Daily | IdP audit logs + IGA reconciliation | Daily account add/change/disable + weekly orphan reconciliation |
| AC-2(12) | Account Monitoring / Atypical Usage | F1 Continuous | SIEM rules over IdP / EDR | Atypical session detection must be immediate |
| AC-6 | Least Privilege | F2 Daily | IGA + CIEM | Permission drift in cloud is fast; daily is justifiable |
| AU-2 | Event Logging | F1 Continuous | Log pipeline health checks | Failure to log blinds many downstream controls |
| AU-6 | Audit Review, Analysis, Reporting | F1 Continuous (SIEM) + F3 Weekly (review of detector tuning) | SIEM | Detection is real-time; tuning review is weekly |
| AU-9 | Protection of Audit Information | F2 Daily | Log retention pipeline + immutability check | Tamper detection on log store |
| CA-2 | Control Assessments | F5 Quarterly (rotating sample) + F6 Annual (full SAR refresh) | GRC | Periodic; supports authorization |
| CA-5 | Plan of Action and Milestones | F2 Daily (auto-aging) + F4 Monthly (council review) | GRC POA&M | Aging is automated; council is monthly |
| CA-7 | Continuous Monitoring | F1 Continuous (program telemetry) + F4 Monthly (council review) | Program scorecard | The control governing the program itself |
| CM-2 | Baseline Configuration | F1 Continuous (CSPM, IaC scan) + F3 Weekly (drift report) | CSPM / IaC scanner | Drift in cloud is fast |
| CM-3 | Configuration Change Control | F2 Daily (CAB throughput) + F4 Monthly (sampling) | ITSM / change pipeline | Velocity is high |
| CM-8 | System Component Inventory | F2 Daily (CMDB sync) | CMDB + cloud APIs | Cloud assets churn hourly; daily is the floor |
| CP-4 | Contingency Plan Testing | F4 Monthly (functional) + F6 Annual (full DR) | Test schedule | Periodic exercise model |
| IA-2(1) | MFA on Privileged Accounts | F2 Daily | IdP | Per-account coverage check |
| IR-4 | Incident Handling | F3 Weekly (IR readiness check) + F4 Monthly (tabletop) | IR program | Capability check rather than control state |
| PE-6 | Monitoring Physical Access | F4 Monthly (sample review) + F1 Continuous (alarms) | PACS / SIEM | Mixed cadence; PACS alerts are real-time |
| RA-5 | Vulnerability Monitoring and Scanning | F2 Daily (auth + ext scans) + F1 Continuous (KEV alerts) | Vuln management tool | Daily on internal; alerts on KEV |
| SI-4 | System Monitoring | F1 Continuous | SIEM | Continuous detection is the control |
| SI-7 | Software, Firmware, Information Integrity | F2 Daily (integrity checks) + F1 Continuous (kernel attestation where supported) | EDR / FIM | Integrity drift detection |
| SR-6 | Supplier Assessments and Reviews | F4 Monthly (delta reviews) + F6 Annual (full re-assessment) | TPRM | Vendor change cadence |

---

## 6. Frequency review cadence

Frequencies are reviewed:

- **Annually** &mdash; full catalog review at the ConMon Council. Frequencies that have not been exercised (e.g., sustained Green) are candidates for loosening; frequencies that produced surprises are candidates for tightening.
- **On incident** &mdash; post-incident review evaluates whether monitoring frequency would have detected earlier. If yes, the relevant control's frequency is reviewed.
- **On regulatory change** &mdash; any new binding cadence requirement triggers immediate review of the affected controls.
- **On material technology change** &mdash; new platform, new cloud region, new business line. Affected controls re-rubric'd.

Every frequency change is logged in the workbook's *Changelog* sheet.

---

## 7. Common failure modes

**1. One-size-fits-all monitoring.** "Everything is daily" or "everything is monthly." Counter: rubric-driven per-control frequency.

**2. Frequency as a proxy for coverage.** A control checked daily but not exercised meaningfully. Counter: telemetry-availability column ensures we know what the daily check actually does.

**3. Tool refresh rate as frequency.** "The scanner refreshes every 6 hours, therefore frequency = 6 hours." That's the data freshness, not the monitoring frequency &mdash; which is the cadence at which a human (or automated rule) acts on it.

**4. Drifting frequencies.** Frequencies set once and never revisited; environment changes; frequency no longer defensible. Counter: annual review (§6).

**5. Frequencies tighter than the harm window can possibly require, with no resource basis.** Theatre. Counter: defensibility test in §1.

**6. Frequencies looser than regulator expects.** Regulator finding. Counter: known regulatory ceilings recorded in the catalog and respected.

**7. Different frequencies for the same control across business units, with no rationale.** Audit finding. Counter: single per-control frequency unless explicit BU rationale is documented.

---

*Frequencies are the operational expression of the program's risk appetite. Set them deliberately, defend them per-control, and review them annually.*
