"""
csv_control_analysis.py
=======================

Generic CSV analysis for a controls catalog: aging, distribution, by-owner
roll-ups, and a top-N report.

Inputs
------
Controls CSV (see `controls_sample.csv`). Required columns: control_id, name,
owner, findings_open, findings_aged, evidence_freshness_days,
evidence_sla_days.

Outputs
-------
Console: requested view(s). Pass --json for a JSON dump.

Usage
-----
    python csv_control_analysis.py controls.csv --by-owner
    python csv_control_analysis.py controls.csv --top 5
    python csv_control_analysis.py controls.csv --stale     # evidence past SLA
    python csv_control_analysis.py controls.csv --json out.json

Notes
-----
A common day-2 use of the catalog is "show me controls owned by X with
aged findings or stale evidence" -- this script is that view.
"""

from __future__ import annotations

import argparse
import csv
import json
import sys
from collections import defaultdict
from pathlib import Path
from typing import Any


def parse_int(s: str) -> int:
    try:
        return int(float(s))
    except (TypeError, ValueError):
        return 0


def load_rows(path: Path) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    with path.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        for row in reader:
            row["findings_open"] = parse_int(row.get("findings_open", "0"))
            row["findings_aged"] = parse_int(row.get("findings_aged", "0"))
            row["evidence_freshness_days"] = parse_int(row.get("evidence_freshness_days", "0"))
            row["evidence_sla_days"] = parse_int(row.get("evidence_sla_days", "0"))
            out.append(row)
    return out


def by_owner(rows: list[dict]) -> dict[str, dict]:
    agg: dict[str, dict] = defaultdict(lambda: {"controls": 0, "findings_open": 0, "findings_aged": 0})
    for r in rows:
        a = agg[r.get("owner") or "(unassigned)"]
        a["controls"] += 1
        a["findings_open"] += r["findings_open"]
        a["findings_aged"] += r["findings_aged"]
    return dict(sorted(agg.items(), key=lambda kv: (-kv[1]["findings_aged"], -kv[1]["findings_open"])))


def top_n(rows: list[dict], n: int) -> list[dict]:
    return sorted(rows, key=lambda r: (-r["findings_aged"], -r["findings_open"]))[:n]


def stale_evidence(rows: list[dict]) -> list[dict]:
    return [r for r in rows
            if r["evidence_sla_days"] and r["evidence_freshness_days"] > r["evidence_sla_days"]]


def render_owner_table(agg: dict[str, dict]) -> None:
    print(f"{'Owner':<24} {'Controls':>9} {'Open':>6} {'Aged':>6}")
    print("-" * 50)
    for owner, vals in agg.items():
        print(f"{owner:<24} {vals['controls']:>9} {vals['findings_open']:>6} {vals['findings_aged']:>6}")


def render_top_n(rows: list[dict]) -> None:
    print(f"{'Control':<12} {'Owner':<24} {'Open':>6} {'Aged':>6}  Name")
    print("-" * 80)
    for r in rows:
        print(f"{r['control_id']:<12} {r['owner']:<24} {r['findings_open']:>6} {r['findings_aged']:>6}  {r['name']}")


def render_stale(rows: list[dict]) -> None:
    if not rows:
        print("No stale evidence.")
        return
    print(f"{'Control':<12} {'Owner':<24} {'Stale (d)':>10} {'SLA (d)':>8}")
    print("-" * 60)
    for r in rows:
        print(f"{r['control_id']:<12} {r['owner']:<24} {r['evidence_freshness_days']:>10} {r['evidence_sla_days']:>8}")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[2])
    parser.add_argument("catalog", type=Path, help="Path to controls CSV")
    parser.add_argument("--by-owner", action="store_true", help="Roll up by owner")
    parser.add_argument("--top", type=int, default=0, help="Top N controls by aged + open findings")
    parser.add_argument("--stale", action="store_true", help="Controls with evidence beyond SLA")
    parser.add_argument("--json", type=Path, default=None, help="Optional path to write JSON")
    args = parser.parse_args(argv)

    if not args.catalog.exists():
        print(f"Catalog not found: {args.catalog}", file=sys.stderr)
        return 2

    rows = load_rows(args.catalog)
    if not rows:
        print("Empty catalog.", file=sys.stderr)
        return 3

    report: dict[str, Any] = {}

    if args.by_owner:
        agg = by_owner(rows)
        print("By owner:")
        render_owner_table(agg)
        print()
        report["by_owner"] = agg

    if args.top:
        top = top_n(rows, args.top)
        print(f"Top {args.top} controls by aged+open findings:")
        render_top_n(top)
        print()
        report["top_n"] = [
            {k: r[k] for k in ("control_id", "name", "owner", "findings_open", "findings_aged")}
            for r in top
        ]

    if args.stale:
        stale = stale_evidence(rows)
        print("Stale evidence:")
        render_stale(stale)
        print()
        report["stale_evidence"] = [
            {k: r[k] for k in ("control_id", "owner", "evidence_freshness_days", "evidence_sla_days")}
            for r in stale
        ]

    if not (args.by_owner or args.top or args.stale):
        # default: by-owner summary
        agg = by_owner(rows)
        print("By owner (default view):")
        render_owner_table(agg)
        report["by_owner"] = agg

    if args.json:
        args.json.write_text(json.dumps(report, indent=2), encoding="utf-8")
        print(f"JSON written to {args.json}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
