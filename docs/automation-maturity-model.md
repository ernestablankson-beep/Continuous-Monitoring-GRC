# Automation Maturity Model

A five-tier maturity model for the **per-control automation level** in a continuous monitoring program. The model is the basis for measuring program automation maturity, driving investment priorities, and reporting progress to the board.

Inspired by **NIST SP 800-137A** (assessing ISCM programs), the **CMMI** continuous representation, and **OSCAL** assessment-tooling patterns. Adapted for ConMon-specific use.

---

## Table of Contents

1. [Why a maturity model](#1-why-a-maturity-model)
2. [The five tiers](#2-the-five-tiers)
3. [Capability dimensions inside each tier](#3-capability-dimensions-inside-each-tier)
4. [Scoring a control](#4-scoring-a-control)
5. [Aggregating to a program score](#5-aggregating-to-a-program-score)
6. [Maturity by control family — current vs target](#6-maturity-by-control-family--current-vs-target)
7. [Investment priorities by tier transition](#7-investment-priorities-by-tier-transition)
8. [Anti-patterns](#8-anti-patterns)

---

## 1. Why a maturity model

Without a maturity model, "automation" becomes binary (automated vs not), which masks the real progression:

- A control whose telemetry is collected automatically but reviewed manually is **less mature** than a control whose telemetry is collected, evaluated, and routed automatically.
- A control whose deviations are automatically detected but acted on manually is **less mature** than one where the response is also automated.
- A control whose entire lifecycle (collect, evaluate, route, act, attest, archive) is automated is the **target** state for high-volume, low-judgment controls.

The model gives us a vocabulary to talk about where each control sits today, where we want it tomorrow, and what investment moves it.

---

## 2. The five tiers

| Tier | Name | What happens | Example |
|---|---|---|---|
| **0** | **Ad-hoc** | Control runs, evidence is generated only when someone asks. No defined frequency. | A new control just stood up, no telemetry yet. |
| **1** | **Manual + Periodic** | Control is monitored on a defined cadence by a human. Evidence is a screenshot, an export, or a meeting note. | Quarterly walk-through of a privileged-access process; tester captures evidence into the GRC tool. |
| **2** | **Collected** | Telemetry is collected automatically into a structured store. Evaluation, routing, and response are still human. | EDR data lands in the SIEM; SOC analyst reviews findings each shift. |
| **3** | **Evaluated** | Telemetry is collected AND automatically evaluated against the control rule. Deviations are flagged and routed; response is human. | CSPM identifies a public bucket and creates a ticket assigned to the cloud owner. |
| **4** | **Actioned** | Collection + evaluation + automated response for routine deviations. Human review for exceptions or high-impact actions. | SOAR playbook revokes a leaked credential and notifies the user; analyst confirms the action. |
| **5** | **Self-attesting** | The control runs, attests its own state into the evidence store, and the GRC artifact is produced without human touch. Humans handle only edge cases and periodic methodology review. | IaC pipeline blocks non-compliant merges; pass/fail signed and pushed to the evidence store; GRC reads the signed attestation. |

Tier 5 is the target for high-volume, well-defined, low-judgment controls. Tier 5 is NOT the target for every control &mdash; controls requiring human judgment (e.g., contingency plan review) appropriately remain at Tier 1 or 2.

---

## 3. Capability dimensions inside each tier

Each tier is assessed across five dimensions. A control's tier is the lowest tier across the five &mdash; you cannot claim Tier 4 if your evidence retention is at Tier 1.

| Dimension | Question |
|---|---|
| **Collection** | Is data gathered automatically, on what schedule, with what completeness? |
| **Evaluation** | Is data automatically compared to the control rule? Are deviations identified without human review? |
| **Routing** | Are deviations automatically routed to the right owner with sufficient context to act? |
| **Response** | Are routine deviations automatically remediated? Are exceptions escalated? |
| **Attestation** | Is control state (pass/fail with evidence) automatically recorded in the GRC evidence store, hashed, retained? |

The control monitoring plan (`templates/control-monitoring-plan-template.md`) records all five dimensions for each control.

---

## 4. Scoring a control

A standard procedure for scoring an individual control's maturity tier. Done once at onboarding and at every annual review.

### 4.1 Score each dimension on the 0-5 scale

| Score | Meaning |
|---|---|
| 0 | Ad-hoc / not done |
| 1 | Manual + periodic |
| 2 | Collected automatically; human everything else |
| 3 | Collected + evaluated; human routes and acts |
| 4 | Collected + evaluated + routed; auto-action on routine deviations |
| 5 | Self-attesting end-to-end |

### 4.2 The control's tier is the minimum of the dimension scores

```
control_tier = min(collection, evaluation, routing, response, attestation)
```

A control with Collection=4, Evaluation=4, Routing=3, Response=2, Attestation=2 is **Tier 2** &mdash; the lowest-scoring dimension is the binding constraint.

### 4.3 Record both the binding tier and the dimension breakdown

The dimension breakdown shows where the next investment lifts the tier.

### 4.4 Worked example

Control: **AC-2 (Account Management) &mdash; account lifecycle for cloud IAM**.

| Dimension | Score | Evidence |
|---|---|---|
| Collection | 4 | IGA syncs IAM users / roles every 15 min into evidence store |
| Evaluation | 4 | IGA rules flag joiners without manager approval; orphans flagged daily |
| Routing | 3 | Flagged accounts open ServiceNow ticket auto-assigned to owning manager |
| Response | 2 | Ticket worked by manager manually; no auto-disable |
| Attestation | 3 | Closure of ticket auto-writes evidence record; some manual closure notes still required |

**Tier = min(4,4,3,2,3) = 2**.

The investment to lift this control to Tier 3 is on the Response dimension: auto-disable on orphan + manager-approval workflow. Tier 4 would auto-disable on policy breach (e.g., stale account >90 days) with manager notification.

---

## 5. Aggregating to a program score

The program score is the **weighted mean** of control tiers, weighted by control criticality.

```
program_score = sum(tier_i * weight_i) / sum(weight_i)
```

Where `weight_i` is the control's risk weighting:

| Control criticality | Weight |
|---|---|
| Critical | 4 |
| High | 3 |
| Medium | 2 |
| Low | 1 |

Score is reported to one decimal place. Target: **3.5 by Y2, 4.0 by Y3**, sustained or trending up.

The Python utility `scripts/conmon_risk_scoring.py` computes this from the catalog CSV.

---

## 6. Maturity by control family - current vs target

Sector-typical maturity expectations. The "Target" column is the level a mature ConMon program would land at for that family.

| 800-53 Family | Typical Tier (today) | Target Tier | Notes |
|---|---|---|---|
| AC | 3 | 4 | IGA + CIEM + SOAR is the path to 4 |
| AT | 1 | 2 | Awareness telemetry is shallow; LMS + phishing platform |
| AU | 3 | 5 | Logging pipeline + SIEM detection + auto-creation of GRC findings |
| CA | 2 | 4 | The ConMon program itself |
| CM | 3 | 5 | IaC + CSPM + drift auto-remediation |
| CP | 1 | 2 | Periodic exercise dominant; not a Tier-5 candidate |
| IA | 4 | 5 | Mature stack: IdP + MFA + risk-based authn + auto-revocation |
| IR | 2 | 3 | SOAR uplift; IR-specific telemetry |
| MA | 1 | 2 | Vendor-paced |
| MP | 1 | 2 | Episodic |
| PE | 2 | 3 | PACS + monitoring; manual reviews still dominant |
| PL | 1 | 2 | Policy mgmt platform; review cadence tracked automatically |
| PM | 2 | 3 | Program telemetry into dashboards |
| PS | 2 | 3 | HRIS integration + joiner-mover-leaver automation |
| RA | 4 | 5 | Vuln management toolchain is the most mature in most orgs |
| SA | 2 | 3 | Procurement integration; intake automation |
| SC | 3 | 4 | Crypto inventory + cert lifecycle + boundary controls |
| SI | 4 | 5 | SIEM + EDR + integrity + log pipelines |
| SR | 2 | 3 | TPRM tooling + continuous vendor monitoring |

Use the per-family target as the planning baseline; individual controls within a family may deviate.

---

## 7. Investment priorities by tier transition

What investment moves a control up a tier. This is the planning input for the annual ConMon roadmap.

| Transition | Typical investment | Typical cost (relative) |
|---|---|---|
| 0 -> 1 | Define cadence; assign owner; create evidence template | Low |
| 1 -> 2 | Connect data source to evidence store; turn on collection | Low-medium |
| 2 -> 3 | Encode the control rule; turn on automated evaluation; route to ticketing | Medium |
| 3 -> 4 | Build SOAR playbook for routine deviations; approve auto-remediation | Medium-high |
| 4 -> 5 | Sign attestations; round-trip into GRC without human touch; OSCAL component definitions | High |

The "high" investments (3->4 and 4->5) require both technical platform work AND governance &mdash; auto-remediation needs a clear authority model, audit-grade logging, and a documented rollback. Don't pursue Tier 5 without the governance prerequisites.

---

## 8. Anti-patterns

**1. "Tier 5 everything"** &mdash; ignoring that some controls require human judgment. Counter: control families have target tiers (§6); not every control should aspire to 5.

**2. Reported tier > evidenced tier** &mdash; team claims Tier 4 because the dashboard says so, but Response is actually manual. Counter: dimension-minimum scoring (§4.2).

**3. Tier moves backwards quietly** &mdash; an integration breaks and the control drops from 4 to 2; no one notices until audit. Counter: pipeline health monitoring is itself a Tier-1 control, monitored at F2 Daily.

**4. Maturity scoring as compliance theatre** &mdash; scores set to look good in board reports. Counter: independent (third-line) sample of scoring twice a year.

**5. Conflating frequency and maturity** &mdash; "we monitor it daily, so it's Tier 4." Frequency and maturity are independent dimensions. A control can be monitored continuously at Tier 1 (human checks daily report).

**6. Big-bang automation projects** &mdash; trying to lift many controls multiple tiers at once. Counter: roadmap moves one tier at a time, control by control, with named owners and dates.

**7. Tier 5 without governance** &mdash; auto-remediation with no documented authority, no logging, no rollback. Counter: Tier 4+ requires governance prerequisites; checklist in `templates/control-monitoring-plan-template.md`.

---

*Maturity is a measure of decision velocity, not effort. A Tier-5 control gives leadership decisions on rolling, machine-verified data with no human bottleneck. That is the point.*
