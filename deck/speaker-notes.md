# Speaker Notes &mdash; ConMon Program Deck

Twelve slides, ~25 minutes including Q&A. Tone: confident, specific, leaning into the operational rhythm and the standards backing.

These notes are for the speaker only and are not part of the distributed deck.

---

## Slide 1 &mdash; Cover (1 min)

> "Thanks for the time. I want to walk you through how we operate continuous monitoring as a program &mdash; the strategy, the catalog, the maturity model, and what shows up on the dashboard each month. About twenty minutes, time for questions at the end."

Set tone. Don't dwell.

---

## Slide 2 &mdash; Why now (2 min)

The substantive opener. Make the case that the shift is methodological, not just operational.

> "Continuous monitoring isn't 'the same audit, more often.' It's a different way of producing assurance. Three things have shifted permanently &mdash; the threat curve, the asset curve, and the regulator. Each one independently invalidates the periodic-assessment model. Together they make the case decisively."

If the audience is FedRAMP / FISMA shy &mdash; lead with regulators. If the audience is private-sector with a cloud-native estate &mdash; lead with the asset curve. Read the room.

---

## Slide 3 &mdash; Program scope and objectives (2 min)

> "Scope is deliberate: Tier-1, regulated workloads, and anything the Risk Committee designates. Not everything. The trick to a credible scope is being explicit about what's *out*."

On the objectives, lean into measurable. "Coverage 95, maturity 3.5, detect in 24 hours" &mdash; three numbers a director can hold in their head.

If asked: yes, these are Year-1 targets. Year-3 targets get tighter on maturity (4.0) and detect time (12h).

---

## Slide 4 &mdash; Three planes (2 min)

Conceptual slide. Don't try to read every word.

> "I think about the program as three planes, each with its own owner and cadence. Governance sets the rules. Control plane is where most of the operational work lives. Data plane is the pipelines that make everything observable. The thing to remember: weakness in any one plane shows up as a problem in the others. Strong governance with a weak data plane produces theatre. Strong data with a weak control plane produces noise."

---

## Slide 5 &mdash; Catalog and frequencies (2 min)

This is where you demonstrate methodological rigor.

> "Every control gets a defensible monitoring frequency. We use six tiers, F1 continuous through F6 annual. The choice for each control is harm-window driven: if the control fails, how long until material harm? The monitoring frequency has to be shorter than that."

Optional drill: cite VLN-002 or CM-2 as a worked frequency-decision example. "Critical vulns on internet-facing assets &mdash; harm window is hours; telemetry is continuous from the scanner; we monitor F1 with a daily review supplement."

---

## Slide 6 &mdash; Maturity model (3 min)

The slide your audience will engage with most.

> "The maturity model is what tells us where to invest. Five tiers across five dimensions &mdash; collection, evaluation, routing, response, attestation. The control's tier is the minimum across the dimensions. That's deliberate: if your collection is at 5 but your response is at 2, that's a tier-2 control. You're collecting a lot of data and not acting on it."

> "Tier 5 is not the target for every control. Controls requiring human judgment &mdash; contingency plan reviews, executive attestations &mdash; appropriately stay at 1 or 2. We score per family with a target tier per family."

If asked "what tier are we?" Have the answer ready. The deck preview slide (9) shows 3.6 in the example.

---

## Slide 7 &mdash; CA-7 worked example (3 min)

The proof of operational rigor.

> "CA-7 is the NIST 800-53 control that governs the act of continuous monitoring itself. The way to demonstrate CA-7 is to walk one control end-to-end through the seven steps. This is CM-2, baseline configuration, in a cloud environment. We have three more worked examples in the same shape &mdash; AU-6, SI-4, AC-2."

Highlight the failure-mode discipline: "Every worked example includes at least one named failure scenario with a documented response timeline. That's what proves the response is real."

---

## Slide 8 &mdash; Evidence workflows (2 min)

> "Evidence is the program's currency. We hold every piece of evidence to five properties: current, complete, attributable, immutable, discoverable. The pipeline is built to enforce them. The evidence store is append-only, hashed, indexed by control plus time plus system. Auditors get read-only access scoped to in-scope controls. We exercise that access path quarterly so nobody's surprised when an audit shows up."

If asked about retention &mdash; "per control, per applicable regulator. SIEM telemetry hot for a year, cold for seven; ITSM workflows seven years; documents life-of-document plus seven. All encoded in the catalog."

---

## Slide 9 &mdash; Dashboard preview (2 min)

> "This is the monthly view. Composite cyber risk score, automation maturity, coverage, evidence freshness. A single landscape page. The board sees a quarterly snapshot derived from it; the council sees the full monthly version. Sources are the same; framing changes by audience."

Point out the watchpoint (TPRM in the example). Real dashboards always have one watchpoint; if yours doesn't, you're hiding something.

---

## Slide 10 &mdash; Operating rhythm (2 min)

> "Daily ops, weekly review, monthly council, quarterly executive and board, annual strategy refresh. Each cadence has a defined output. The rhythm is the program. Skip a beat and the program drifts. We've designed the cadences to be sustainable; nothing here is hero-mode."

If asked about workload: "The weekly Ops review is 30 minutes; the monthly council is 60. The Program Director is the time-intensive role; everyone else's involvement is bounded."

---

## Slide 11 &mdash; First 90 days + investment (3 min)

The "what we're asking for" slide before the close.

> "A realistic stand-up plan: 12 weeks to a baseline. Charter approved in weeks 1-2; catalog and frequencies in weeks 3-6; pipelines in weeks 7-10; dashboard and first executive review in weeks 11-12. After that the rhythm takes over."

> "Investment-wise, this is mostly people. Existing GRC leader as Program Director. New hire for Operations Manager. One or two Evidence Engineers borrowed from platform/SRE. Tooling is largely reuse. Modest year-one increase in license consumption, no large procurement."

---

## Slide 12 &mdash; Closing / call to action (2 min)

> "Three asks. Approve the charter and the Year-1 objectives. Fund the two operational roles. Endorse the cadence so that nobody can second-guess the rhythm later. After that, you'll see us monthly in the metrics scorecard and quarterly in your board pack."

> "Happy to take questions. Backup slides on the dashboard, the heatmap, the evidence flow, the NIST mapping, and the Python utilities we use to make the data move."

---

## Likely Q&A &mdash; ten-second answers

**Q: How is this different from what we do today?**
A: Today we sample. Tomorrow we observe continuously where we can, and we sample only where we must. The difference shows up in detect-time and in the freshness of evidence at audit.

**Q: Are we ready for FedRAMP CONMON specifically?**
A: The cadence, the catalog, and the POA&M lifecycle are compatible. The remaining work is environment-specific OSCAL mappings, which roadmap to v1.2.

**Q: How do we know the program is itself working?**
A: We measure it. Coverage, maturity, evidence freshness, time to detect, POA&M closure rate. Reported monthly. Audited annually by Internal Audit.

**Q: What if a tool changes?**
A: The control catalog and the per-control monitoring plan stay; the data-source line on the plan changes. We rebuild that pipeline section, the rest of the program is unaffected. That's why the catalog is the source of truth, not the tool.

**Q: What about AI / agentic systems?**
A: In scope. They're an AI asset on the AI Asset Governance Framework side, with monitoring requirements that flow into this program. Same catalog, same evidence workflow. The AI-specific scoring lives in the companion repo.

**Q: Maturity tier 5 &mdash; is auto-remediation safe?**
A: Only with the governance prerequisites: documented authority, audit-grade logging, tested rollback. The maturity model is explicit about this; 4-&gt;5 requires the governance bar, not just the technical bar.

**Q: Where does the budget actually go?**
A: ~70% people, ~20% tool consumption uplift, ~10% audit/assurance.

**Q: Can you produce evidence for an auditor right now?**
A: Yes, within the program's documented access path; the read-only auditor role is provisioned and exercised quarterly. The path is in the charter.

---

*Confidence is the second-most-valuable thing you can bring to this conversation. The first is specificity.*
