# Continuous Monitoring GRC Program

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Status](https://img.shields.io/badge/Status-Active-brightgreen.svg)]()
[![Aligned](https://img.shields.io/badge/Aligned-NIST%20SP%20800--137%20%E2%80%A2%20CA--7%20%E2%80%A2%20OSCAL-success.svg)]()

An end-to-end **Continuous Monitoring (ConMon) program** for GRC, security, and compliance teams who need to move from point-in-time control assessments to ongoing, evidence-backed assurance. Aligned to **NIST SP 800-137**, **NIST SP 800-53 control CA-7**, **NIST CSF 2.0**, and **OSCAL**.

The repository ships everything a director needs to stand up or modernize a ConMon program in one quarter: strategy, control monitoring catalog with frequencies, automation maturity model, worked CA-7 examples, evidence workflows, SIEM/GRC integration architecture, NIST mappings, Excel templates, a Power BI / web dashboard, a slide deck, PDF deliverables, and a small library of Python utilities for risk scoring, NIST mapping, evidence parsing, and dashboard data prep.

It is also designed to read well in a director-level interview portfolio.

---

## Table of Contents

- [Why this exists](#why-this-exists)
- [Who it is for](#who-it-is-for)
- [What's in the box](#whats-in-the-box)
- [Repository layout](#repository-layout)
- [Quick start](#quick-start)
- [Architecture at a glance](#architecture-at-a-glance)
- [The ConMon operating rhythm](#the-conmon-operating-rhythm)
- [Frameworks this program aligns to](#frameworks-this-program-aligns-to)
- [Use cases](#use-cases)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [License](#license)
- [References](#references)

---

## Why this exists

Point-in-time assessments age badly. A control that was effective at the audit window in March may have silently drifted by September; a misconfiguration introduced in July is reportable in October, three months after the harm window opened. Regulators (FedRAMP, FISMA, DORA, NYDFS, PCI DSS 4.0) have moved on the same observation: continuous monitoring is now expected, not aspirational.

The shift is methodological, not just operational. A continuous monitoring program is **not** "the same audit, more often." It is a different way of producing assurance:

- **Control telemetry replaces sampled testing** where the control produces machine-readable signal.
- **Evidence pipelines replace evidence collection campaigns** &mdash; evidence is captured at the point of control execution.
- **Risk decisions are taken on rolling data**, not on a quarterly snapshot.
- **Automation maturity is itself a measured outcome**, not a project deliverable.

This repository is an opinionated, end-to-end implementation of that shift.

---

## Who it is for

- **Directors of GRC, Security, or Risk** standing up a ConMon program or refreshing a stale one.
- **CISOs and Deputy CISOs** preparing for FedRAMP, FISMA, DORA, NYDFS 500.1a, ISO 27001 transition reviews, or SOX IT general controls modernization.
- **SecOps and SIEM leads** wiring detection telemetry into compliance evidence flows.
- **Auditors (first / second / third line)** validating that a continuous monitoring program is genuinely continuous, not just frequently sampled.
- **Practitioners** interviewing for director-level GRC roles &mdash; the artifacts are explicitly designed to be walked through.

---

## What's in the box

| Capability | Artifact |
|---|---|
| ConMon strategy | [`docs/conmon-strategy.md`](docs/conmon-strategy.md) |
| Control monitoring frequencies | [`docs/control-monitoring-frequencies.md`](docs/control-monitoring-frequencies.md) |
| Automation maturity model | [`docs/automation-maturity-model.md`](docs/automation-maturity-model.md) |
| Worked CA-7 examples | [`docs/ca-7-examples.md`](docs/ca-7-examples.md) |
| Evidence workflows | [`docs/evidence-workflows.md`](docs/evidence-workflows.md) |
| NIST control mapping | [`docs/nist-mapping.md`](docs/nist-mapping.md) |
| Governance charter (program-level) | [`templates/conmon-program-charter.md`](templates/conmon-program-charter.md) |
| Control monitoring plan template | [`templates/control-monitoring-plan-template.md`](templates/control-monitoring-plan-template.md) |
| Evidence log template | [`templates/evidence-log-template.md`](templates/evidence-log-template.md) |
| Interactive dashboard mockup | [`dashboards/conmon-dashboard-mockup.html`](dashboards/conmon-dashboard-mockup.html) |
| Dashboard spec | [`dashboards/conmon-dashboard-spec.md`](dashboards/conmon-dashboard-spec.md) |
| SIEM / GRC integration architecture | [`diagrams/siem-grc-integration.html`](diagrams/siem-grc-integration.html) |
| ConMon data-flow diagram | [`diagrams/conmon-data-flow.html`](diagrams/conmon-data-flow.html) |
| CA-7 process flow | [`diagrams/ca-7-process-flow.html`](diagrams/ca-7-process-flow.html) |
| Excel ConMon workbook (multi-sheet) | [`templates/conmon-workbook.xlsx`](templates/conmon-workbook.xlsx) |
| Python: risk scoring | [`scripts/conmon_risk_scoring.py`](scripts/conmon_risk_scoring.py) |
| Python: NIST control mapper | [`scripts/nist_control_mapper.py`](scripts/nist_control_mapper.py) |
| Python: CSV control analysis | [`scripts/csv_control_analysis.py`](scripts/csv_control_analysis.py) |
| Python: AI inventory parser | [`scripts/ai_inventory_parser.py`](scripts/ai_inventory_parser.py) |
| Python: evidence collector | [`scripts/evidence_collector.py`](scripts/evidence_collector.py) |
| Python: dashboard data processor | [`scripts/dashboard_data_processor.py`](scripts/dashboard_data_processor.py) |
| Program slide deck (HTML) | [`deck/conmon-program-deck.html`](deck/conmon-program-deck.html) |
| Speaker notes | [`deck/speaker-notes.md`](deck/speaker-notes.md) |
| PDF deliverables | [`pdfs/`](pdfs/) |

---

## Repository layout

```
Continuous-Monitoring-GRC/
|-- README.md
|-- CONTRIBUTING.md
|-- LICENSE                                       # Apache 2.0
|-- SECURITY.md
|-- .gitignore
|-- docs/
|   |-- conmon-strategy.md
|   |-- control-monitoring-frequencies.md
|   |-- automation-maturity-model.md
|   |-- ca-7-examples.md
|   |-- evidence-workflows.md
|   `-- nist-mapping.md
|-- dashboards/
|   |-- conmon-dashboard-spec.md
|   `-- conmon-dashboard-mockup.html
|-- diagrams/
|   |-- siem-grc-integration.html
|   |-- conmon-data-flow.html
|   `-- ca-7-process-flow.html
|-- templates/
|   |-- conmon-program-charter.md
|   |-- control-monitoring-plan-template.md
|   |-- evidence-log-template.md
|   |-- conmon-workbook.xlsx
|   `-- build-workbook.ps1
|-- scripts/
|   |-- README.md
|   |-- requirements.txt
|   |-- conmon_risk_scoring.py
|   |-- nist_control_mapper.py
|   |-- csv_control_analysis.py
|   |-- ai_inventory_parser.py
|   |-- evidence_collector.py
|   |-- dashboard_data_processor.py
|   `-- sample_data/
|       |-- controls_sample.csv
|       |-- evidence_sample.csv
|       `-- ai_inventory_sample.csv
|-- deck/
|   |-- conmon-program-deck.html
|   `-- speaker-notes.md
`-- pdfs/
    |-- README.md
    |-- conmon-strategy.pdf
    |-- ca-7-examples.pdf
    |-- conmon-dashboard-mockup.pdf
    |-- siem-grc-integration.pdf
    `-- conmon-program-deck.pdf
```

---

## Quick start

The program is documentation-and-templates, with a small Python utility library. There is no service to install.

1. **Read the strategy.** [`docs/conmon-strategy.md`](docs/conmon-strategy.md) -> [`docs/automation-maturity-model.md`](docs/automation-maturity-model.md). Forty-five minutes total.
2. **Inventory your controls.** Use the catalog in [`templates/conmon-workbook.xlsx`](templates/conmon-workbook.xlsx) (Controls sheet). Adopt or prune to your environment.
3. **Set frequencies.** Apply [`docs/control-monitoring-frequencies.md`](docs/control-monitoring-frequencies.md) to set per-control monitoring cadence. Sheet in the workbook tracks the result.
4. **Walk CA-7 examples.** [`docs/ca-7-examples.md`](docs/ca-7-examples.md) shows three controls (CM-2, AU-6, SI-4) end-to-end through the ConMon lifecycle.
5. **Wire evidence flows.** Adopt the workflows in [`docs/evidence-workflows.md`](docs/evidence-workflows.md). The Python utilities in [`scripts/`](scripts/) are starting points for automation.
6. **Stand up the dashboard.** Use [`dashboards/conmon-dashboard-spec.md`](dashboards/conmon-dashboard-spec.md) to drive your Power BI / Tableau / Grafana build. The HTML mockup shows the target.
7. **Brief leadership.** Use the slide deck at [`deck/conmon-program-deck.html`](deck/conmon-program-deck.html) (export to PDF) as the executive narrative.

A reasonable first 90 days: weeks 1-2 charter and strategy approval, weeks 3-6 control catalog and frequencies, weeks 7-10 evidence workflow build, weeks 11-12 first dashboard cut and executive review.

---

## Architecture at a glance

The program is organized as three planes:

```
+-----------------------------------------------------------+
|  GOVERNANCE PLANE                                         |
|    Strategy, policy, charter, RACI, risk appetite, board  |
|    reporting cadence.                                     |
+-----------------------------------------------------------+
                            |
                            v
+-----------------------------------------------------------+
|  CONTROL PLANE                                            |
|    Control catalog with frequencies, owners, evidence     |
|    types, automation tier, NIST mapping.                  |
|    Mapped to NIST 800-53 / CSF 2.0; consumable by GRC.    |
+-----------------------------------------------------------+
                            |
                            v
+-----------------------------------------------------------+
|  DATA PLANE                                               |
|    Telemetry pipelines: SIEM -> GRC, CMDB -> GRC,         |
|    pipeline scans -> GRC, ticket events -> GRC.           |
|    Evidence stored, hashed, retained.                     |
+-----------------------------------------------------------+
```

Detailed diagrams in [`diagrams/`](diagrams/).

---

## The ConMon operating rhythm

A continuous monitoring program is a rhythm, not a project. The cadence:

- **Daily** &mdash; automated control telemetry refreshes; exceptions routed to control owners; SIEM-derived findings created as GRC issues.
- **Weekly** &mdash; ConMon ops review (control owner stand-up); aging evidence flagged; automation failures triaged.
- **Monthly** &mdash; ConMon program council; metrics scorecard; deviations and risk acceptance; automation maturity progression.
- **Quarterly** &mdash; ATO/POA&M refresh (for FedRAMP/FISMA orgs); board cyber pack; control coverage and effectiveness summary; appetite check.
- **Annually** &mdash; full SAR refresh, strategy review, control catalog re-baseline, maturity model self-assessment.

See [`docs/conmon-strategy.md`](docs/conmon-strategy.md) for the full rhythm and roles.

---

## Frameworks this program aligns to

- **NIST SP 800-137** &mdash; *Information Security Continuous Monitoring (ISCM) for Federal Information Systems and Organizations*. The strategy and the maturity model follow the 800-137 ISCM process directly.
- **NIST SP 800-53 Rev. 5** &mdash; control catalog reference. CA-7 (Continuous Monitoring) is the anchor control, supported by CA-2, CA-5, RA-5, SI-4, AU-6, CM-3, CM-8, IR-4, PM-4, and PM-31.
- **NIST CSF 2.0** &mdash; GOVERN, IDENTIFY, PROTECT, DETECT, RESPOND, RECOVER alignment is in [`docs/nist-mapping.md`](docs/nist-mapping.md).
- **NIST SP 800-137A** &mdash; *Assessing ISCM Programs* &mdash; informs the maturity scoring rubric.
- **OSCAL** (Open Security Controls Assessment Language) &mdash; the control catalog and evidence schema are OSCAL-friendly; the workbook columns are named to map cleanly to OSCAL `component-definition` and `assessment-results`.
- **FedRAMP Continuous Monitoring Strategy & Guide** &mdash; cadence and POA&M handling align to the FedRAMP CONMON guide.
- **DORA (EU Reg. 2022/2554)** &mdash; ICT risk management cadence and incident reporting timelines reflected in the dashboard and evidence flows.

---

## Use cases

**Standing up a ConMon program from zero.** Fork, adapt the charter and frequencies to your environment, wire evidence pipelines using the Python utilities as a starting point. Defensible v1 inside one quarter.

**FedRAMP / FISMA continuous monitoring.** The CA-7 examples and the OSCAL-friendly catalog drop into a FedRAMP-style monthly POA&M cycle. The maturity model aligns to NIST SP 800-137A scoring.

**Modernizing SOX IT general controls.** Replace quarterly walk-throughs of ITGCs with continuous evidence pipelines. The control monitoring frequencies and evidence workflows are framed to satisfy external auditor expectations.

**DORA ICT-risk monitoring.** The dashboard surfaces tier-1 service availability, incident timelines, and third-party dependency posture in DORA-aligned form.

**Director-level interview portfolio.** Walk through the strategy doc, the CA-7 examples, a Python script, and the slide deck during a panel interview &mdash; you have a complete narrative on how you'd design and operate a continuous monitoring function.

---

## Roadmap

This is v1.0. Planned next slices:

- **v1.1** &mdash; ISO/IEC 27001:2022 Annex A crosswalk; PCI DSS 4.0 continuous validation crosswalk.
- **v1.2** &mdash; OSCAL JSON exports from the workbook; round-trip with `trestle` and the NIST OSCAL toolchain.
- **v1.3** &mdash; Reference SOAR playbooks (Splunk SOAR, Sentinel Logic Apps, Tines) for the highest-volume CA-7 controls.
- **v1.4** &mdash; STIG / CIS benchmark coverage matrix tied to control catalog.
- **v2.0** &mdash; Reference web app that consumes the workbook and the evidence pipelines, for organizations without an existing GRC platform.

---

## Contributing

Contributions welcome &mdash; corrections, additional control mappings, integration recipes for specific GRC / SIEM platforms, sector-specific variants, translations. See [`CONTRIBUTING.md`](CONTRIBUTING.md).

---

## License

Apache License 2.0. See [`LICENSE`](LICENSE).

---

## References

**Primary standards**

- NIST SP 800-137, *Information Security Continuous Monitoring (ISCM) for Federal Information Systems and Organizations*, September 2011.
- NIST SP 800-137A, *Assessing Information Security Continuous Monitoring (ISCM) Programs*, May 2020.
- NIST SP 800-53 Rev. 5, *Security and Privacy Controls for Information Systems and Organizations*, September 2020.
- NIST SP 800-53A Rev. 5, *Assessing Security and Privacy Controls*, January 2022.
- NIST SP 800-39, *Managing Information Security Risk*, March 2011.
- NIST Cybersecurity Framework 2.0, February 2024.

**Programs and toolchains**

- FedRAMP Continuous Monitoring Strategy Guide, current version.
- FedRAMP POA&M Template Completion Guide.
- OSCAL &mdash; <https://pages.nist.gov/OSCAL/>
- `trestle` &mdash; <https://oscal-compass.github.io/compliance-trestle/>

**Adjacent**

- ISO/IEC 27001:2022, *Information security management systems*.
- ISO/IEC 27004:2016, *Monitoring, measurement, analysis and evaluation*.
- PCI DSS 4.0, *Targeted Risk Analysis and Continuous Validation* sections.
- DORA &mdash; *Digital Operational Resilience Act* (Regulation (EU) 2022/2554).
- NYDFS 23 NYCRR Part 500 (amended).

---

*Maintained by Ernest Blankson. Issues and pull requests are welcome.*
