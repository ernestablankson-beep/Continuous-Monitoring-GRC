# Evidence Log &mdash; Template

A simple per-control evidence log used when telemetry is not (yet) automated, when the evidence type is `Document` or `Attestation`, or when a manual review supplements pipeline-collected evidence.

> The expected end-state for high-volume controls is **no manual evidence log** &mdash; evidence is captured at the point of execution by the pipeline. This template is for controls that have not yet reached that maturity, or for control families (CP, MP, PE) where manual evidence remains appropriate.

---

## Header

| Field | Value |
|---|---|
| Control ID | [e.g., PE-6] |
| Control Title | [Monitoring Physical Access] |
| Log Owner | [Named individual] |
| Reporting period | [e.g., May 2026] |
| Population in scope | [e.g., 12 controlled-access spaces across 4 sites] |
| Storage location | [GRC tool path or DMS folder] |

---

## Entry table

| # | Date | Activity | Population sampled | Result | Deviation? | Evidence URI | Captured by |
|---|---|---|---|---|---|---|---|
| 1 | YYYY-MM-DD | [E.g., access list review for Site A] | [12 cardholders] | [Pass / Fail / N/A] | [No / Y - finding ID] | [Link or path] | [Name] |
| 2 | | | | | | | |
| 3 | | | | | | | |
| 4 | | | | | | | |
| 5 | | | | | | | |
| 6 | | | | | | | |
| 7 | | | | | | | |
| 8 | | | | | | | |
| 9 | | | | | | | |
| 10 | | | | | | | |

---

## Findings opened from this log

| Finding ID | Date | Description | Severity | Owner | Status |
|---|---|---|---|---|---|
| | | | | | |

---

## Sign-off

The undersigned attests that the activities recorded above were performed as described, on the dates indicated, with evidence as referenced. Evidence URIs point to immutable records in the official evidence store.

| Role | Name | Signature | Date |
|---|---|---|---|
| Log Owner | | | |
| Operations Manager (review) | | | |

---

## Notes on use

- **One log per control per reporting period.** Do not commingle controls in a single log.
- **Sample size justification.** Where a sample is used (rather than full population), record the sampling method in the activity line and reference it.
- **Evidence URIs must be stable.** Personal links, email attachments, or local file paths are not acceptable. Use the GRC tool's record IDs or DMS document URIs.
- **Sign-off within the reporting period.** A late-signed log is itself a finding.
- **Logs are kept per the control's retention.** See `docs/evidence-workflows.md` §5.

---

*Manual logs are a transitional state. The objective is to move every control to pipeline-collected evidence as fast as possible without sacrificing assurance quality.*
