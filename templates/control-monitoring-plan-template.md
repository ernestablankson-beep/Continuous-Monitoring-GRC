# Control Monitoring Plan &mdash; Template

The per-control plan that operationalizes a single control in the ConMon program. Fill in for every control in the catalog. The plan answers, in writing, exactly how this control is monitored, by whom, with what evidence, on what cadence, against what threshold, with what response.

The plan is the auditor's reading material at the control level. Treat it accordingly.

---

## Header

| Field | Value |
|---|---|
| Control ID | [e.g., CM-2] |
| Control Title | [e.g., Baseline Configuration] |
| Family | [e.g., CM] |
| Catalog Version | [v1.0] |
| Plan Owner (Control Owner) | [Named individual + role] |
| Effective Date | [YYYY-MM-DD] |
| Next Review | [YYYY-MM-DD (default +12 months)] |
| Plan Version | [1.0.0] |

---

## 1. Monitoring Objective

In one paragraph: what does monitoring this control prove, to whom, with what consequence if it fails?

> _Example for CM-2: Confirms that the live configuration of in-scope cloud accounts matches the approved Infrastructure-as-Code baseline. Detects drift introduced via direct API or console action that bypasses the IaC change pipeline. Failure to detect drift is consequential because drift may introduce vulnerabilities, weaken security controls, or expose sensitive data._

---

## 2. Scope

| Field | Value |
|---|---|
| In-scope assets / systems | [e.g., All production cloud accounts in AWS, Azure, GCP] |
| Out-of-scope, with rationale | [e.g., Sandbox accounts in dedicated playground org, accepted with compensating control X] |
| Population size (approximate) | [e.g., 247 accounts] |
| Geographic / jurisdictional scope | [e.g., US + EU only; APAC follows region-specific control plan] |

---

## 3. Metrics

Per CA-7(a). What is observed?

| Metric ID | Metric | Target | Direction |
|---|---|---|---|
| [Ctrl].M1 | [Metric definition] | [e.g., >=98%] | [higher_is_better / lower_is_better] |
| [Ctrl].M2 | | | |
| [Ctrl].M3 | | | |

---

## 4. Frequency

Per CA-7(b). What cadence is each activity observed?

| Activity | Tier (F1-F6) | Cadence | Rationale (one line) |
|---|---|---|---|
| [Telemetry collection] | | | |
| [Aggregation / dashboard refresh] | | | |
| [Owner review] | | | |
| [Full re-assessment] | | | |

Tier override (if applicable):
- Score-implied tier: ___
- Assigned tier: ___
- Rationale: ___
- Approved by: ___ (Date: ___)

---

## 5. Data Sources and Pipeline

Per the data plane.

| Source | Class | Owner | Pull or Push | Cadence | Authoritative for |
|---|---|---|---|---|---|
| [System name] | [SIEM/CSPM/IGA/ITSM/Scanner/CMDB/HRIS/etc.] | [Team] | [Pull/Push] | [F1-F6] | [What aspect of the control state] |
| | | | | | |

**Pipeline health monitored?** Yes / No. If yes, where (link to the metric or dashboard panel).

---

## 6. Automation Tier Scoring

Per the Automation Maturity Model.

| Dimension | Score (0-5) | Evidence |
|---|---|---|
| Collection | | |
| Evaluation | | |
| Routing | | |
| Response | | |
| Attestation | | |

**Binding tier (min) = ___**

**Next-tier investment:** [What would lift this control one tier]

---

## 7. Evidence

Per the five evidence properties.

| Property | How satisfied |
|---|---|
| Current | [What records the freshness; what SLA applies] |
| Complete | [How population coverage is verified] |
| Attributable | [Source-system ID, run ID, signature method] |
| Immutable | [Write-once store, hashing, version retention] |
| Discoverable | [Index method; auditor self-service path] |

**Evidence types produced** (from `docs/evidence-workflows.md` §2):
- [ ] Telemetry record
- [ ] Scan result
- [ ] Configuration snapshot
- [ ] Workflow record
- [ ] Attestation
- [ ] Document
- [ ] Audit memo

**Storage location / URI pattern:** [e.g., `s3://evidence-store/controls/CM-2/<yyyymm>/<account-id>/<sha>.json`]

**Retention:** [days; rationale]

---

## 8. Threshold and Band Logic

Per `docs/control-monitoring-frequencies.md` and the broader risk-tier model.

| Band | Numeric range | Direction | Action |
|---|---|---|---|
| Green | | [lower_is_better / higher_is_better] | Continue. |
| Amber | | | Investigate; treatment plan with owner and date. |
| Red | | | Escalate to ConMon Council. |
| Critical | | | Notify CISO within 24h. Immediate intervention. |

**Threshold rationale:**
- Method: [Method A appetite-derived / Method B statistical baseline / Method C regulatory floor]
- Source: [Appetite ref / baseline data range / regulatory citation]
- Approved by: ___ (Date: ___)

**Hysteresis / sustained-breach rule applied?** Yes / No. Detail if yes.

---

## 9. Response

Per CA-7(f). Severity-keyed response procedures.

| Severity | Response | SLA | Owner |
|---|---|---|---|
| Critical | | [Time to acknowledgment / containment / closure] | |
| High | | | |
| Medium | | | |
| Low | | | |

**Automated remediation in place?** [Yes/No; if yes, which severities, which playbook]

**Compensating controls during gap:** [What reduces exposure while a finding is open]

---

## 10. Reporting

Per CA-7(g). To whom, on what cadence?

| Audience | Cadence | Format | What they see |
|---|---|---|---|
| Control Owner | Daily | Dashboard | Current state, open findings |
| ConMon Ops | Weekly | Ops review pack | Aging, exceptions |
| ConMon Council | Monthly | Scorecard | Metric trend, treatment plans |
| Executive | Quarterly | Exec readout | Composite contribution, watchpoints |
| Board | Quarterly (if board-tier metric) | Board pack | Trend, appetite status |

---

## 11. NIST Mapping

| Standard | Reference |
|---|---|
| SP 800-53 control | [Primary control ID + enhancements covered] |
| CSF 2.0 subcategory | [e.g., DE.CM-09] |
| SP 800-137A capability | [e.g., Configuration Management] |
| Other (PCI / DORA / HIPAA / sector reg) | [As applicable] |

---

## 12. Failure-Mode Scenarios

At least one. Documented per `docs/ca-7-examples.md` template.

### Scenario [N]: [Short title]

**Trigger.** [What sets the scenario off]

**Expected response.** [Timeline-based response]

**Evidence retained.** [What artifacts survive]

**Validated in drill?** [Yes/No; date if yes]

---

## 13. Sign-Off

| Role | Name | Signature | Date |
|---|---|---|---|
| Control Owner | | | |
| Operations Manager | | | |
| Program Director | | | |
| Risk Owner (where appetite-tied) | | | |

---

## 14. Change Log

| Version | Date | Author | Change |
|---|---|---|---|
| 1.0.0 | | | Initial issue |

---

*The plan is the contract between the control owner and the program. Sign it; review it; update it on change.*
