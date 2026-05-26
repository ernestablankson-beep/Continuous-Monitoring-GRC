# NIST Mapping

A crosswalk between the **Continuous Monitoring GRC Program** and:

- **NIST SP 800-137** (Information Security Continuous Monitoring for Federal Information Systems and Organizations)
- **NIST SP 800-137A** (Assessing ISCM Programs)
- **NIST SP 800-53 Rev. 5** (Security and Privacy Controls)
- **NIST Cybersecurity Framework (CSF) 2.0**

The mapping is the bridge between the program's artifacts and the standards a regulator, an auditor, or an authorizing official will use as their evaluation baseline.

---

## Table of Contents

- [How to read this mapping](#how-to-read-this-mapping)
- [1. SP 800-137 ISCM Process](#1-sp-800-137-iscm-process)
- [2. SP 800-137A program-assessment domains](#2-sp-800-137a-program-assessment-domains)
- [3. SP 800-53 Rev. 5 control family map](#3-sp-800-53-rev-5-control-family-map)
- [4. SP 800-53 anchor control: CA-7](#4-sp-800-53-anchor-control-ca-7)
- [5. CSF 2.0 alignment](#5-csf-20-alignment)
- [6. FedRAMP CONMON alignment](#6-fedramp-conmon-alignment)
- [References](#references)

---

## How to read this mapping

Throughout this document you will see references like `CA-7(a)`, `RA-5`, `DE.CM-01`, `SP 800-137A §3.1`. These are canonical identifiers from the source standards.

The mapping tables show:

- The **source standard reference** (canonical identifier).
- A **paraphrased intent** (so you don't have to flip back to the source).
- The **program artifact** in this repository that implements or evidences it.

Where the program intentionally exceeds the standard baseline, the table notes that with a `+` symbol. Where the program does not yet implement and a future release is planned, the table notes `-> vX.Y`.

---

## 1. SP 800-137 ISCM Process

NIST SP 800-137 defines a six-step process for an ISCM program. The program follows it directly.

| 800-137 Step | Intent | Program Artifact |
|---|---|---|
| **Define ISCM strategy** | Establish strategy, risk tolerance, and metrics that align to org-level risk management. | `docs/conmon-strategy.md` |
| **Establish ISCM program** | Develop the program, define roles, select tooling, integrate with org processes. | `docs/conmon-strategy.md` §5 + `templates/conmon-program-charter.md` + `diagrams/siem-grc-integration.html` |
| **Implement ISCM program** | Implement metrics, tools, data sources; document monitoring methodologies and frequencies. | `docs/control-monitoring-frequencies.md` + `templates/control-monitoring-plan-template.md` + `templates/conmon-workbook.xlsx` (Controls sheet) |
| **Analyze data and report findings** | Analyze collected information; correlate; identify deviations; report to stakeholders. | `dashboards/conmon-dashboard-spec.md` + `dashboards/conmon-dashboard-mockup.html` + `scripts/dashboard_data_processor.py` |
| **Respond to findings** | Mitigate, accept, transfer, or avoid risks identified through monitoring. | `docs/evidence-workflows.md` §4 + `docs/conmon-strategy.md` §8 (risk decisions) |
| **Review and update strategy & program** | Update strategy / metrics based on lessons learned; respond to org change. | `docs/conmon-strategy.md` §7 (annual review) + `docs/automation-maturity-model.md` (maturity refresh) |

---

## 2. SP 800-137A program-assessment domains

NIST SP 800-137A defines twelve ISCM capability areas used to assess ISCM program maturity. The program's automation maturity model integrates these.

| 800-137A Capability | Intent | Program Artifact |
|---|---|---|
| ISCM Program Governance | Program is governed at the org level; roles defined; resources allocated. | `docs/conmon-strategy.md` §5; `templates/conmon-program-charter.md` |
| ISCM Strategy | Documented strategy; aligned to org risk management. | `docs/conmon-strategy.md` |
| Performance Metrics | Defined; tied to risk tolerance; reported on cadence. | `docs/conmon-strategy.md` §9 + `templates/conmon-workbook.xlsx` (Metrics sheet) |
| Status Monitoring | Ongoing status of controls and systems. | `dashboards/conmon-dashboard-spec.md` + workbook (Scorecard) |
| Configuration Management | CM control state continuously monitored. | `docs/ca-7-examples.md` (CM-2 worked example) |
| Asset Management | Authoritative asset inventory continuously updated. | Catalog `CM-8` row; data plane in `diagrams/conmon-data-flow.html` |
| Network Management | Network state monitored. | Catalog `NET-001 / SC-7` rows |
| Vulnerability Management | Vuln data collected, analyzed, prioritized. | `docs/ca-7-examples.md` (CA-7 / RA-5 reference); workbook (Controls sheet) |
| Patch Management | Patch state monitored. | Catalog `CM-3` / `SI-2` rows |
| Event Management | Security events collected, analyzed, responded. | `docs/ca-7-examples.md` (AU-6 / SI-4 examples) |
| Incident Response Coordination | IR feeds ConMon; ConMon feeds IR. | `docs/conmon-strategy.md` §5 (SecOps Liaison) + `docs/evidence-workflows.md` §4.1 |
| Malware Detection | Anti-malware coverage monitored. | Catalog `SI-3` row |

---

## 3. SP 800-53 Rev. 5 control family map

Per-family default monitoring tier, primary anchor control, and program-artifact location.

| Family | Anchor Control(s) | Default Tier | Program Reference |
|---|---|---|---|
| **AC** Access Control | AC-2, AC-6 | F2 Daily | `docs/ca-7-examples.md` (AC-2); workbook Controls |
| **AT** Awareness and Training | AT-2 | F4 Monthly | Workbook Controls |
| **AU** Audit and Accountability | AU-2, AU-6, AU-9 | F1 Continuous | `docs/ca-7-examples.md` (AU-6) |
| **CA** Assessment, Authorization, Monitoring | **CA-7**, CA-2, CA-5 | F3 Weekly / F5 Quarterly | The entire program (CA-7); §4 below |
| **CM** Configuration Management | CM-2, CM-3, CM-8 | F2 Daily | `docs/ca-7-examples.md` (CM-2) |
| **CP** Contingency Planning | CP-2, CP-4 | F4 Monthly + F6 Annual | Workbook Controls |
| **IA** Identification and Authentication | IA-2 | F2 Daily | Workbook Controls |
| **IR** Incident Response | IR-4 | F3 Weekly + F4 Monthly | Workbook Controls |
| **MA** Maintenance | MA-6 | F5 Quarterly | Workbook Controls |
| **MP** Media Protection | MP-6 | F4 Monthly | Workbook Controls |
| **PE** Physical and Environmental | PE-6 | F4 Monthly | Workbook Controls |
| **PL** Planning | PL-1 | F6 Annual | Workbook Controls |
| **PM** Program Management | PM-14, PM-31 | F4 Monthly | Workbook Controls |
| **PS** Personnel Security | PS-4 | F4 Monthly | Workbook Controls |
| **RA** Risk Assessment | RA-3, RA-5 | F2 Daily | Workbook Controls |
| **SA** System and Services Acquisition | SA-9 | F5 Quarterly | Workbook Controls |
| **SC** System and Communications Protection | SC-7, SC-8 | F2 Daily | Workbook Controls |
| **SI** System and Information Integrity | SI-4, SI-7 | F1 Continuous | `docs/ca-7-examples.md` (SI-4) |
| **SR** Supply Chain Risk Management | SR-6 | F4 Monthly | Workbook Controls |

The full per-control catalog with frequencies, owners, telemetry sources, and NIST mapping is in `templates/conmon-workbook.xlsx` (sheet: *Controls*).

---

## 4. SP 800-53 anchor control: CA-7

CA-7 is the program's anchor. Per SP 800-53 Rev. 5, CA-7 has seven implementation requirements (a-g):

| 800-53 CA-7 | Intent | Program Artifact |
|---|---|---|
| **CA-7(a)** Establish metrics | Define metrics to be monitored. | `templates/conmon-workbook.xlsx` (Metrics); `docs/conmon-strategy.md` §9 |
| **CA-7(b)** Establish frequencies | Define monitoring and assessment frequencies. | `docs/control-monitoring-frequencies.md` |
| **CA-7(c)** Ongoing control assessments | Assess controls on an ongoing basis. | `docs/ca-7-examples.md`; per-control monitoring plans |
| **CA-7(d)** Ongoing monitoring | Monitor controls and metrics. | `dashboards/conmon-dashboard-spec.md` + dashboard mockup |
| **CA-7(e)** Correlation and analysis | Correlate and analyze monitoring information. | `docs/evidence-workflows.md` §3 (Stage 4); `scripts/dashboard_data_processor.py` |
| **CA-7(f)** Response actions | Take response actions to address findings. | `docs/conmon-strategy.md` §8; per-control monitoring plans |
| **CA-7(g)** Report status | Report security and privacy status. | `docs/conmon-strategy.md` §7 (reporting cadence); dashboard + deck |

CA-7 enhancements relevant to a mature program:

| Enhancement | Notes | Program Coverage |
|---|---|---|
| CA-7(1) Independent assessment | An independent assessor evaluates ISCM. | Annual third-line audit (`docs/conmon-strategy.md` §7) |
| CA-7(3) Trend analyses | Use trends to make adjustments. | Dashboard 12-month trends; council reviews |
| CA-7(4) Risk monitoring | Ongoing monitoring of risk. | `docs/conmon-strategy.md` §8 + risk-acceptance protocol |
| CA-7(5) Consistency analysis | Compare across systems / units. | Dashboard cross-unit views; council |
| CA-7(6) Automation support | Automation supports monitoring. | `docs/automation-maturity-model.md`; Python utilities |

---

## 5. CSF 2.0 alignment

NIST CSF 2.0 GOVERN and DETECT functions are most directly served by the program. Mapping at the subcategory level:

| CSF 2.0 Subcategory | Intent | Program Artifact |
|---|---|---|
| **GV.OV-01** Org-wide cyber risk strategy reviewed | Strategy reviewed and updated. | `docs/conmon-strategy.md` (annual review) |
| **GV.OV-02** Strategy reviewed for org-level adequacy | Adequacy reviewed. | ConMon council; quarterly executive review |
| **GV.OV-03** Org performance against cybersecurity risk strategy | Performance measured. | `templates/conmon-workbook.xlsx` Scorecard; dashboard |
| **GV.RM-01** Risk management objectives established | Objectives established. | `docs/conmon-strategy.md` §2 |
| **GV.RM-04** Strategic direction for risk responses | Direction for risk responses. | `docs/conmon-strategy.md` §8 |
| **ID.AM-01..08** Asset inventory | Authoritative inventory current. | `docs/evidence-workflows.md` §4.2; catalog CM-8 |
| **ID.RA-01** Vulnerabilities identified, validated, recorded | Continuous vuln management. | Workbook Controls (RA-5) |
| **DE.CM-01** Networks and network services monitored | Network monitoring continuous. | Workbook (SC-7 / NET-001) |
| **DE.CM-02** Physical environment monitored | Physical monitoring. | Workbook (PE-6) |
| **DE.CM-03** Personnel activity monitored | Personnel activity. | Workbook (AC-2(12)) |
| **DE.CM-06** External service provider activity monitored | Third-party. | Workbook (SR-6) |
| **DE.CM-09** Computing hardware and software monitored | Asset state. | Workbook (CM-2, CM-8) |
| **DE.AE-02** Adverse events analyzed | Event analysis. | `docs/ca-7-examples.md` (AU-6, SI-4) |
| **DE.AE-03** Information correlated from multiple sources | Correlation. | `docs/evidence-workflows.md` |
| **RS.CO-04** Coordination with stakeholders | Reporting. | `docs/conmon-strategy.md` §7 |
| **RS.MA-04** Findings tracked to closure | Finding lifecycle. | POA&M lifecycle; dashboard |
| **RC.IM-01..02** Recovery improvements integrated | Lessons learned. | Annual review (`docs/conmon-strategy.md` §10) |

---

## 6. FedRAMP CONMON alignment

For FedRAMP-authorized systems, the FedRAMP Continuous Monitoring Strategy & Guide imposes specific cadences and artifacts. The program supports them.

| FedRAMP Requirement | Cadence / Artifact | Program Coverage |
|---|---|---|
| Monthly POA&M submission | Within 3 business days of each month-end | POA&M lifecycle (`docs/conmon-strategy.md` §8.3); workbook (POA&M sheet) |
| Monthly Vulnerability Scan submission | Monthly | Catalog RA-5; evidence flow §4.2 |
| Annual Security Assessment Report (SAR) refresh | Annual | `docs/conmon-strategy.md` §6 Step 6 |
| Significant change request before deployment | Per change | Catalog CM-3 + change workflow §4.3 |
| Incident reporting per FedRAMP IR Form | Per incident | IR workflow + evidence retention §5 |
| Annual penetration testing | Annual | SI-4 / RA-5 program; results into evidence store |
| Annual contingency plan testing | Annual | Catalog CP-4 |

For non-FedRAMP adopters, the FedRAMP-specific cadences are good baselines to consider.

---

## References

- NIST SP 800-137, *Information Security Continuous Monitoring (ISCM)*, September 2011.
- NIST SP 800-137A, *Assessing ISCM Programs*, May 2020.
- NIST SP 800-53 Rev. 5, *Security and Privacy Controls*, September 2020.
- NIST SP 800-53A Rev. 5, *Assessing Security and Privacy Controls*, January 2022.
- NIST SP 800-39, *Managing Information Security Risk*.
- NIST Cybersecurity Framework 2.0, February 2024.
- FedRAMP Continuous Monitoring Strategy Guide, current version.
- FedRAMP POA&M Template Completion Guide, current version.
- OSCAL &mdash; <https://pages.nist.gov/OSCAL/>

---

*The mapping does not make the program; it proves the program. Maintain it as carefully as the rest of the artifacts.*
