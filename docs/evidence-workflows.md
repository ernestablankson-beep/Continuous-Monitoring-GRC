# Evidence Workflows

How evidence flows from the source where the control runs into the evidence store where the GRC tool reads from, and from there into the dashboards and the auditor's hands.

A continuous monitoring program is, at its operational core, an **evidence pipeline**. If the evidence isn't current, complete, attributable, immutable, and discoverable, the program isn't continuous &mdash; it's just well-meaning.

Aligned to **NIST SP 800-137 §3.3** (gathering security-related information), **NIST SP 800-53 AU family**, and **OSCAL** assessment-results conventions.

---

## Table of Contents

1. [Five evidence properties](#1-five-evidence-properties)
2. [Evidence types](#2-evidence-types)
3. [The end-to-end evidence flow](#3-the-end-to-end-evidence-flow)
4. [Workflow patterns by source class](#4-workflow-patterns-by-source-class)
5. [Evidence retention and immutability](#5-evidence-retention-and-immutability)
6. [Common failure modes](#6-common-failure-modes)
7. [References](#7-references)

---

## 1. Five evidence properties

Every piece of evidence in the program is held to five properties. Evidence missing any of them is incomplete.

| Property | What it means | How we enforce |
|---|---|---|
| **Current** | Evidence reflects the state at a known time, within the SLA window for the control | Freshness timestamp on every record; dashboard flags stale evidence |
| **Complete** | Evidence covers the population the control applies to, with documented exclusions | Population check at ingest; coverage column on every control record |
| **Attributable** | We know who or what generated the evidence | Source-system ID + run ID on every record; signed where possible |
| **Immutable** | Once captured, evidence cannot be modified without leaving a record | Write-once store (or hashed + signed records); change history retained |
| **Discoverable** | Auditors and reviewers can find the evidence for a given control, at a given time, in a documented retention window | Indexed by control + time + system; auditor self-service |

The Python utility `scripts/evidence_collector.py` shows the property-check logic in code.

---

## 2. Evidence types

The program recognizes seven evidence types. Each is generated, stored, and consumed differently.

| Type | Description | Typical source | Storage |
|---|---|---|---|
| **Telemetry record** | Streamed event evidencing a control state | SIEM, CSPM, EDR, IGA, CMDB | Time-series store; immutable |
| **Scan result** | Periodic scan output (vuln, config, secret) | Scanners (Tenable, Wiz, Snyk) | Scan archive; immutable |
| **Configuration snapshot** | Point-in-time config dump | CSPM / IaC source / CMDB | Versioned config store |
| **Workflow record** | Ticket / change / approval | ITSM (ServiceNow, Jira) | ITSM with retention policy |
| **Attestation** | Signed statement of control state at a time | Owner sign-off; SOAR auto-attest | Evidence store; signed |
| **Document** | PDF / DOCX (policy, plan, exception) | DMS, GRC | DMS with retention |
| **Audit memo** | Note from human reviewer | GRC | GRC; immutable after submission |

Each is captured in the catalog (the `evidence_type` column).

---

## 3. The end-to-end evidence flow

The canonical flow, source to auditor:

```
+----------------------+   +-----------------+   +----------------+   +---------------+   +--------+
|  Source of control   |-->|  Evidence       |-->|  Evidence      |-->|  GRC platform |-->|Auditor |
|  state               |   |  pipeline       |   |  store         |   |  / dashboards |   |access  |
+----------------------+   +-----------------+   +----------------+   +---------------+   +--------+

  SIEM / EDR / CSPM /     Collector +          Immutable,            Catalog rows         Read-only
  IGA / CMDB / ITSM /     normalizer +         hashed,               bound to records;    role with
  IaC pipelines /         enricher              indexed by control,  freshness flag       evidence
  HRIS / DMS                                    time, system                              search
```

### 3.1 Stage details

#### Stage 1 &mdash; Source

The system where the control state lives. Every cataloged control has at least one source; many have two or more (collection + corroboration). Sources are versioned in the catalog.

#### Stage 2 &mdash; Pipeline (collector / normalizer / enricher)

- **Collector** &mdash; the integration that reads from the source. May be push (source sends) or pull (collector queries). Run-record retained.
- **Normalizer** &mdash; transforms source-specific schema into the program's common schema (control ID, asset ID, timestamp, state, payload).
- **Enricher** &mdash; adds context (owner, business unit, criticality) from CMDB / HRIS / catalog.

Pipeline health is itself a monitored control (it shows up in the dashboard's *Pipeline Health* section).

#### Stage 3 &mdash; Evidence store

Where normalized + enriched evidence lives. Properties:

- **Immutable** &mdash; append-only; modifications create new versions, never overwrite.
- **Hashed** &mdash; every record has a SHA-256 (or stronger) hash; hashes are recorded in the GRC tool.
- **Indexed by control + time + system** &mdash; the auditor can ask "show me CM-2 evidence for production cloud account X, March 2026" and get a complete answer.
- **Retained** per retention policy (see §5).

#### Stage 4 &mdash; GRC platform

Reads from the evidence store. Each control row in the catalog has:

- The freshness of the most recent evidence.
- A pointer to the evidence (URI or query).
- The current band (Green / Amber / Red / Critical).
- The owner.
- Any open POA&Ms or risk acceptances.

#### Stage 5 &mdash; Dashboards + Auditor

Dashboards consume the GRC catalog state and render the operating view (dashboards/conmon-dashboard-mockup.html).

Auditors get read-only access scoped to in-scope controls + evidence. The access path is documented and exercised quarterly.

---

## 4. Workflow patterns by source class

Specific workflows for the most common source classes. These are the templates from which per-control monitoring plans are built.

### 4.1 SIEM-derived evidence

**Pattern.** SIEM rule fires -> alert routed -> finding created in GRC -> evidence record references the alert.

**Steps.**

1. Detection rule executes against streaming logs.
2. Alert metadata enriched with control mapping (rules are tagged with the control they observe).
3. SOAR playbook (or SIEM forwarder) creates a finding record in GRC, including alert ID, rule ID, asset, owner, severity.
4. Owner triages; outcome (true positive, false positive, benign) recorded in GRC.
5. True positives become POA&M entries (if not closable in window) or are closed with remediation evidence.

**Pipeline health monitored.** Alert volume per rule; mean triage time; backlog age.

### 4.2 CSPM / scanner evidence (CSPM, vuln scan, secret scan)

**Pattern.** Scheduled scan -> findings batch -> normalized into GRC.

**Steps.**

1. Scanner runs on its cadence; outputs JSON / API.
2. Collector pulls scan; normalizer dedupes against prior scan (new / existing / closed transitions).
3. New findings created in GRC, existing findings aged, closed findings closed with proof of remediation.
4. Critical-severity new findings page on-call.
5. Findings aged beyond SLA escalate per the severity table.

**Pipeline health monitored.** Scan completion rate; coverage of expected population; time since last successful scan per source.

### 4.3 ITSM workflow evidence (change, access requests, exceptions)

**Pattern.** ITSM record -> webhook on closure -> evidence record in GRC.

**Steps.**

1. ITSM ticket created and worked.
2. On closure (resolved / approved / denied), webhook fires.
3. Collector parses the ticket; relevant fields (requestor, approver, justification, change window) extracted.
4. Evidence record written to evidence store, linked to control.
5. GRC catalog reflects the activity.

**Pipeline health monitored.** Webhook delivery success rate; orphaned tickets (closed without webhook).

### 4.4 Attestation (manual + signed)

**Pattern.** Owner reviews scope and produces a signed statement.

**Steps.**

1. GRC issues attestation task to owner on cadence.
2. Owner reviews evidence (provided in the task), confirms or flags discrepancy.
3. Owner signs (e.g., using GRC e-signature, or out-of-band PGP).
4. Attestation stored with signature, evidence references, timestamp.
5. Late attestations trigger automatic reminder + escalation per SLA.

**Pipeline health monitored.** % attestations on time; % attestations with discrepancy flagged.

### 4.5 Document evidence (policy, plan, exception, risk acceptance)

**Pattern.** Versioned document in DMS; metadata in GRC.

**Steps.**

1. Document drafted / reviewed / approved in DMS.
2. On approval, metadata (title, version, effective date, owner, review-by date) syncs to GRC.
3. GRC tracks review-by date; reminder issued at T-30; overdue reviews escalated.

**Pipeline health monitored.** % documents within review cycle; aged review backlog.

### 4.6 Pipeline / IaC evidence

**Pattern.** Pre-deploy gate fails / passes; signed attestation written.

**Steps.**

1. IaC scan runs on PR; result (pass / fail with findings) written to pipeline log.
2. On merge to protected branch, signed attestation pushed to evidence store (control passed at SHA X).
3. CSPM observes deployed state; attestation matches deployed state -> success.
4. If CSPM detects state that doesn't match attested config, drift detection fires.

**Pipeline health monitored.** % builds with attestations pushed; orphaned attestations (no matching deploy).

---

## 5. Evidence retention and immutability

| Evidence type | Default retention | Driver |
|---|---|---|
| Telemetry record (SIEM, EDR, CSPM) | 1 year hot, 7 year cold | Forensic + regulatory baseline |
| Scan result | 3 years | Vuln management + audit |
| Configuration snapshot | 7 years | Forensic; change reconstruction |
| Workflow record (change, access) | 7 years | SOX / FedRAMP |
| Attestation | Life of system + 3 years | Compliance defense |
| Document (policy, plan, exception) | Life of document + 7 years | Regulatory + legal |
| Audit memo | Life of system + 3 years | Compliance defense |

Specific retention may be tighter (e.g., HIPAA 6 years; PCI 1 year; GDPR principle of minimization). The retention policy is encoded per control in the catalog (`retention_days` column).

**Immutability.** Evidence is **append-only**. To "delete," a tombstone record is added; the original remains. Modifications create a new version with a pointer to the prior. Tamper detection via hash verification quarterly.

---

## 6. Common failure modes

**1. Evidence pipeline failure goes undetected.** Source stops sending; nobody notices for weeks. Counter: pipeline-health metrics in the dashboard; alerting on missing heartbeats.

**2. Evidence current but unmapped.** Logs flowing into SIEM but not tagged to a control. Counter: detection rules tagged with control ID; coverage assessment quarterly.

**3. Evidence stored but not discoverable.** Auditor asks for control X March 2026, takes a week to find. Counter: indexed by control + time + system; auditor-self-service interface.

**4. Manual evidence collected and forgotten.** Screenshot in someone's email. Counter: any manual evidence MUST be uploaded to GRC the same business day; SLA tracked.

**5. Attestation drift.** Owner signs same template every quarter without actually reviewing. Counter: rotating attestation questions; periodic third-line sampling.

**6. Evidence retention shorter than required.** "We have logs for 90 days" but compliance regime requires 12 months. Counter: retention is per-control in the catalog; reviewed annually against regulatory baselines.

**7. Evidence lacking attribution.** A document with no version, no approver, no date. Counter: ingest gate rejects evidence missing required metadata.

**8. Pipeline depends on a single integration with no backup.** Vendor change breaks the program. Counter: documented alternates; pipeline diversity for the highest-leverage sources.

**9. Different teams use different evidence stores.** Auditor has to query 5 systems. Counter: one evidence store; teams write *into* it, read *from* it.

**10. Hot-cold migration loses data.** Records moved to cold archive can't be found. Counter: migration tested; cold-tier retrieval exercised quarterly.

---

## 7. References

- NIST SP 800-137 §3.3, *Gathering security-related information*.
- NIST SP 800-53 Rev. 5, control families **AU** (Audit and Accountability) and **CA** (Assessment, Authorization, and Monitoring).
- NIST SP 800-92, *Guide to Computer Security Log Management*.
- NIST SP 800-53A Rev. 5, assessment objectives and evidence types.
- OSCAL Assessment Results model, <https://pages.nist.gov/OSCAL/concepts/layer/assessment/assessment-results/>
- ISO/IEC 27037:2012, *Guidelines for identification, collection, acquisition and preservation of digital evidence*.
- SR 11-7 Section V — evidence retention expectations for model risk programs (cross-cutting principle).

---

*Evidence is the program's currency. Mint it cleanly, store it durably, and make it findable.*
