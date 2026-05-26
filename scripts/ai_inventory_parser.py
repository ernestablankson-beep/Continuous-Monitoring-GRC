"""
ai_inventory_parser.py
======================

Parse an AI asset inventory (CSV or JSON), validate against an expected schema,
and produce a ConMon coverage report: which AI assets are in scope for the
program and which NIST CSF subcategories they pull in.

Inputs
------
CSV (`ai_inventory_sample.csv` shape) or JSON list of objects with these fields:
  asset_id, name, category, subtype, risk_tier, deployment_stage,
  business_domain, data_sensitivity, owner, nist_csf_relevant, conmon_in_scope

Outputs
-------
Console summary + per-tier breakdown + CSF subcategories pulled in by in-scope
assets. Optional --json for machine-readable output.

Usage
-----
    python ai_inventory_parser.py inventory.csv
    python ai_inventory_parser.py inventory.json --json out.json

Notes
-----
The companion repository AI-Asset-Governance-Framework defines the canonical
taxonomy; this parser validates against a relaxed superset and surfaces
inconsistencies as warnings, not failures.
"""

from __future__ import annotations

import argparse
import csv
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any


EXPECTED_FIELDS = {
    "asset_id", "name", "category", "subtype", "risk_tier",
    "deployment_stage", "business_domain", "data_sensitivity",
    "owner", "nist_csf_relevant", "conmon_in_scope",
}
VALID_TIERS = {"Critical", "High", "Medium", "Low"}
VALID_STAGES = {"Ideation", "Exploration", "Development", "Pre-production", "Production", "Retired"}


def _truthy(value: Any) -> bool:
    """Normalize a CSV cell or JSON value to a Python bool."""
    if isinstance(value, bool):
        return value
    if value is None:
        return False
    return str(value).strip().lower() in {"1", "true", "yes", "y", "t"}


def load_inventory(path: Path) -> list[dict]:
    if path.suffix.lower() == ".json":
        return json.loads(path.read_text(encoding="utf-8"))
    rows: list[dict] = []
    with path.open(newline="", encoding="utf-8") as handle:
        for row in csv.DictReader(handle):
            rows.append(row)
    return rows


def validate(rows: list[dict]) -> list[str]:
    warnings: list[str] = []
    if not rows:
        warnings.append("Inventory is empty.")
        return warnings
    missing = EXPECTED_FIELDS - set(rows[0].keys())
    if missing:
        warnings.append(f"Missing expected fields in first row: {sorted(missing)}")
    for r in rows:
        if r.get("risk_tier") not in VALID_TIERS:
            warnings.append(f"  {r.get('asset_id')}: unknown risk_tier '{r.get('risk_tier')}'")
        if r.get("deployment_stage") not in VALID_STAGES:
            warnings.append(f"  {r.get('asset_id')}: unknown deployment_stage '{r.get('deployment_stage')}'")
        if not r.get("owner"):
            warnings.append(f"  {r.get('asset_id')}: missing owner")
    return warnings


def coverage_report(rows: list[dict]) -> dict[str, Any]:
    in_scope = [r for r in rows if _truthy(r.get("conmon_in_scope"))]
    by_tier = Counter(r.get("risk_tier") for r in in_scope)
    by_stage = Counter(r.get("deployment_stage") for r in in_scope)
    by_domain = Counter(r.get("business_domain") for r in in_scope)

    csf_subs: Counter[str] = Counter()
    csf_by_function: dict[str, set] = defaultdict(set)
    for r in in_scope:
        for sub in str(r.get("nist_csf_relevant", "")).split(";"):
            sub = sub.strip()
            if not sub:
                continue
            csf_subs[sub] += 1
            prefix = sub.split(".", 1)[0]
            csf_by_function[prefix].add(sub)

    return {
        "total_inventory": len(rows),
        "in_scope": len(in_scope),
        "out_of_scope": len(rows) - len(in_scope),
        "by_tier": dict(by_tier),
        "by_stage": dict(by_stage),
        "by_domain": dict(by_domain),
        "csf_subcategories_pulled": dict(csf_subs.most_common()),
        "csf_by_function": {k: sorted(v) for k, v in csf_by_function.items()},
    }


def print_report(report: dict, warnings: list[str]) -> None:
    print(f"{'Total inventory':<32} {report['total_inventory']}")
    print(f"{'In scope of ConMon':<32} {report['in_scope']}")
    print(f"{'Out of scope':<32} {report['out_of_scope']}")
    print()
    print("By risk tier:")
    for tier in ("Critical", "High", "Medium", "Low"):
        print(f"  {tier:<10} {report['by_tier'].get(tier, 0)}")
    print()
    print("By deployment stage:")
    for stage, n in sorted(report["by_stage"].items(), key=lambda kv: kv[0]):
        print(f"  {stage:<16} {n}")
    print()
    print("By business domain:")
    for dom, n in sorted(report["by_domain"].items(), key=lambda kv: (-kv[1], kv[0])):
        print(f"  {dom:<18} {n}")
    print()
    print("CSF subcategories pulled in by in-scope assets:")
    for sub, n in report["csf_subcategories_pulled"].items():
        print(f"  {sub:<14} {n}")
    if warnings:
        print()
        print("Warnings:")
        for w in warnings:
            print(f"  {w}")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[2])
    parser.add_argument("inventory", type=Path, help="Path to inventory CSV or JSON")
    parser.add_argument("--json", type=Path, default=None, help="Optional path to write JSON")
    args = parser.parse_args(argv)

    if not args.inventory.exists():
        print(f"Inventory not found: {args.inventory}", file=sys.stderr)
        return 2

    rows = load_inventory(args.inventory)
    warnings = validate(rows)
    report = coverage_report(rows)
    print_report(report, warnings)

    if args.json:
        args.json.write_text(json.dumps({"report": report, "warnings": warnings}, indent=2), encoding="utf-8")
        print(f"\nJSON written to {args.json}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
