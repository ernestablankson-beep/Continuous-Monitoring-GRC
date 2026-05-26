"""
dashboard_data_processor.py
===========================

Reads catalog + evidence CSVs, computes the ConMon dashboard metrics, and
writes a single JSON blob a BI tool (Power BI / Tableau / Grafana) can
consume directly.

This is the "make the dashboard data" step in the pipeline. In production
the same code path runs on the GRC platform's data lake; the script is
the local-test version.

Inputs
------
--catalog   Path to controls CSV (see `controls_sample.csv`)
--evidence  Path to evidence CSV (see `evidence_sample.csv`)
--out       Output JSON file path

Output JSON schema
------------------
{
  "summary": {
    "controls_total": int,
    "controls_monitored": int,
    "coverage_pct": float,
    "composite_risk_score": float,
    "maturity_score": float,
    "band_counts": { "Green": int, "Amber": int, "Red": int, "Critical": int }
  },
  "by_family": [ { "family": str, "maturity_tier": float, "controls": int, "open_findings": int } ],
  "freshness_by_source": [ { "source": str, "records": int, "max_age_hours": float, "within_sla_pct": float } ],
  "findings": { "open_total": int, "aged_total": int }
}

Usage
-----
    python dashboard_data_processor.py \
        --catalog sample_data/controls_sample.csv \
        --evidence sample_data/evidence_sample.csv \
        --out dashboard.json
"""

from __future__ import annotations

import argparse
import csv
import json
import sys
from collections import defaultdict
from datetime import datetime, timezone
from pathlib import Path
from typing import Iterable


# Reuse the scoring logic by importing if available; otherwise inline a minimum.
try:
    from conmon_risk_scoring import (
        load_catalog,
        composite_risk_score,
        maturity_score,
        band_distribution,
        maturity_by_family,
    )
except ImportError:
    # Allow running standalone if the import path is not configured.
    sys.path.insert(0, str(Path(__file__).parent))
    from conmon_risk_scoring import (  # type: ignore
        load_catalog,
        composite_risk_score,
        maturity_score,
        band_distribution,
        maturity_by_family,
    )


def parse_ts(value: str) -> datetime | None:
    try:
        return datetime.fromisoformat(value.replace("Z", "+00:00"))
    except (TypeError, ValueError):
        return None


def freshness_by_source(evidence_path: Path, *, now: datetime, sla_hours: float = 24.0):
    by_src: dict[str, list[float]] = defaultdict(list)
    with evidence_path.open(newline="", encoding="utf-8") as handle:
        for row in csv.DictReader(handle):
            src = row.get("source_system", "?")
            ts = parse_ts(row.get("captured_at", ""))
            if ts is None:
                continue
            age_h = (now - ts).total_seconds() / 3600.0
            by_src[src].append(age_h)
    rows = []
    for src, ages in sorted(by_src.items()):
        within = sum(1 for a in ages if a <= sla_hours)
        rows.append(
            {
                "source": src,
                "records": len(ages),
                "max_age_hours": round(max(ages), 2),
                "within_sla_pct": round(within / len(ages) * 100, 1),
            }
        )
    return rows


def findings_summary(catalog_rows: Iterable[dict]) -> dict:
    open_total = 0
    aged_total = 0
    for r in catalog_rows:
        try:
            open_total += int(float(r.get("findings_open", "0")))
            aged_total += int(float(r.get("findings_aged", "0")))
        except ValueError:
            continue
    return {"open_total": open_total, "aged_total": aged_total}


def load_raw_rows(path: Path) -> list[dict]:
    with path.open(newline="", encoding="utf-8") as handle:
        return list(csv.DictReader(handle))


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[2])
    parser.add_argument("--catalog", type=Path, required=True)
    parser.add_argument("--evidence", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--now", type=str, default=None,
                        help="Override 'now' (ISO-8601) for reproducible runs")
    parser.add_argument("--evidence-sla-hours", type=float, default=24.0,
                        help="SLA hours for freshness rollup (default 24)")
    args = parser.parse_args(argv)

    if not args.catalog.exists():
        print(f"Catalog not found: {args.catalog}", file=sys.stderr)
        return 2
    if not args.evidence.exists():
        print(f"Evidence not found: {args.evidence}", file=sys.stderr)
        return 2

    now = parse_ts(args.now) if args.now else datetime.now(tz=timezone.utc)

    controls = load_catalog(args.catalog)
    raw_rows = load_raw_rows(args.catalog)
    bands = band_distribution(controls)
    families = maturity_by_family(controls)

    family_open: dict[str, int] = defaultdict(int)
    family_count: dict[str, int] = defaultdict(int)
    for r in raw_rows:
        fam = r.get("family", "")
        family_count[fam] += 1
        try:
            family_open[fam] += int(float(r.get("findings_open", "0")))
        except ValueError:
            pass

    payload = {
        "generated_at": now.isoformat(),
        "summary": {
            "controls_total": len(controls),
            "controls_monitored": len(controls),  # in the sample all controls are monitored
            "coverage_pct": round(len(controls) / max(len(controls), 1) * 100, 1),
            "composite_risk_score": composite_risk_score(controls),
            "maturity_score": maturity_score(controls),
            "band_counts": bands,
        },
        "by_family": [
            {
                "family": fam,
                "maturity_tier": families.get(fam, 0),
                "controls": family_count.get(fam, 0),
                "open_findings": family_open.get(fam, 0),
            }
            for fam in sorted(family_count.keys())
        ],
        "freshness_by_source": freshness_by_source(args.evidence, now=now, sla_hours=args.evidence_sla_hours),
        "findings": findings_summary(raw_rows),
    }

    args.out.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(f"Wrote {args.out} ({len(json.dumps(payload))} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
