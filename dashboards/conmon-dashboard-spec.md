# ConMon Dashboard &mdash; Specification

The monthly ConMon dashboard: what it shows, why, and how it is laid out. Read alongside the HTML mockup at [`conmon-dashboard-mockup.html`](conmon-dashboard-mockup.html).

**Audience.** ConMon Program Director, Operations Manager, second-line leads, control owners. Distilled to the executive scorecard for the quarterly executive review and to the board pack for the quarterly board cycle.

**Form.** A single landscape page, 1920x1080 logical layout. Print-friendly. Embeddable in the quarterly pack.

**Refresh.** Daily where the source supports it; weekly minimum. The dashboard timestamps "last refreshed" prominently.

---

## Page layout

```
+---------------------------------------------------------------------------------+
| HEADER  Org name | Period | Last refreshed | Composite score | Maturity score   |
+----------------------------------------+----------------------------------------+
|  CONTROL COVERAGE & POSTURE       [A]  |  AUTOMATION MATURITY              [B]  |
|  Donut: Green / Amber / Red / Crit     |  Bar chart by family (current vs       |
|  + numeric callouts                    |  target tier)                          |
+----------------------------------------+----------------------------------------+
|  CONTROL FAMILY HEAT                                                       [C]  |
|  Matrix: 19 families x [Coverage, Freshness, Findings, Aging]                   |
+---------------------------------------------------------------------------------+
|  FINDINGS & POA&M                  [D] |  EVIDENCE FRESHNESS               [E]  |
|  Stacked bar by severity, last 12 wks  |  Per-source: % within freshness SLA    |
|  + aging table                         |                                        |
+----------------------------------------+----------------------------------------+
|  PIPELINE HEALTH                                                           [F]  |
|  Source-by-source: heartbeats, completeness, last successful run                |
+---------------------------------------------------------------------------------+
|  FOOTER  Methodology link | DQ score | Distribution                             |
+---------------------------------------------------------------------------------+
```

---

## Visual specifications

### [A] Control coverage and posture

- **Type:** Donut + callouts.
- **Value:** Count of cataloged controls by current band (Green / Amber / Red / Critical / unassessed).
- **Callouts:** Total controls, % with active monitoring (target >=95%), % in Green.

### [B] Automation maturity

- **Type:** Horizontal bar chart.
- **Axis:** 19 NIST 800-53 control families.
- **Bars:** Current weighted tier (0-5) vs target tier (per `docs/automation-maturity-model.md` §6).
- **Color:** By delta to target &mdash; green if on/above target, amber if within 0.5, red if below.

### [C] Control family heat

- **Type:** Heatmap matrix.
- **Rows:** Families.
- **Columns:** Coverage % | Evidence freshness % | Open findings | Aged findings (>SLA).
- **Cell color:** Banded by metric-specific thresholds.

### [D] Findings and POA&M

- **Type:** Stacked bar (12-week trend) + table.
- **Stack:** Critical / High / Medium / Low.
- **Table columns:** Severity | Open count | Avg age (days) | Aged > SLA | Owner.

### [E] Evidence freshness

- **Type:** Horizontal bar chart.
- **Categories:** Top 10 evidence sources.
- **Value:** % of evidence within the source's SLA window.
- **Reference line:** 95%.

### [F] Pipeline health

- **Type:** Table.
- **Columns:** Source | Heartbeat status | Last successful run | Completeness % | Owner.
- **Conditional formatting:** Late heartbeats and < 95% completeness highlighted.

---

## Cadence and publication

- **Refresh:** Daily 06:00 UTC.
- **Distribution:** Power BI / Tableau workspace.
- **Cycle:** Day 1 published; Day 3 reviewed in ConMon Ops; Day 5-10 council review; quarterly snapshot included in exec review and board pack.

---

## Acceptance criteria

The dashboard is production-ready when:

- All visuals load with real data and no error states.
- Cross-filtering works as expected.
- 90-day historical backfill present.
- DQ score >=85 sustained two consecutive refreshes.
- Dry-run with Program Director completed and feedback incorporated.
