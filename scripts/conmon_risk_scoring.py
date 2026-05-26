"""
conmon_risk_scoring.py
======================

Compute composite risk and automation maturity scores from a control catalog CSV.

Inputs
------
A CSV with at least these columns:
  control_id, name, family, direction, unit,
  green_threshold, amber_threshold, red_threshold, critical_threshold,
  current_value, criticality,
  automation_collection, automation_evaluation, automation_routing,
  automation_response, automation_attestation

`direction` is one of: lower_is_better, higher_is_better, target_band.
`criticality` is one of: Critical, High, Medium, Low.
`automation_*` are integer scores 0-5 per the maturity model.

Outputs
-------
Console: a summary table and the composite scores.
Optional --json <path>: a machine-readable JSON of the same content.

Usage
-----
    python conmon_risk_scoring.py controls.csv
    python conmon_risk_scoring.py controls.csv --json out.json

Notes
-----
The script uses only the standard library so it runs anywhere with Python 3.9+.
"""

from __future__ import annotations

import argparse
import csv
import json
import sys
from dataclasses import dataclass, asdict
from pathlib import Path
from typing import Iterable

CRITICALITY_WEIGHT = {"Critical": 4, "High": 3, "Medium": 2, "Low": 1}
BAND_GREEN, BAND_AMBER, BAND_RED, BAND_CRITICAL = "Green", "Amber", "Red", "Critical"


@dataclass
class Control:
    """One row of the catalog with parsed numeric fields."""
    control_id: str
    name: str
    family: str
    direction: str
    unit: str
    green: float
    amber: float
    red: float
    critical: float
    value: float
    criticality: str
    automation_dims: tuple[int, int, int, int, int]  # collection, evaluation, routing, response, attestation

    @property
    def criticality_weight(self) -> int:
        return CRITICALITY_WEIGHT.get(self.criticality, 1)

    @property
    def automation_tier(self) -> int:
        """The binding tier is the minimum across the five dimensions."""
        return min(self.automation_dims)

    def band(self) -> str:
        """Map current_value to a band given direction and thresholds."""
        v = self.value
        if self.direction == "lower_is_better":
            if v <= self.green:
                return BAND_GREEN
            if v <= self.amber:
                return BAND_AMBER
            if v <= self.red:
                return BAND_RED
            return BAND_CRITICAL
        if self.direction == "higher_is_better":
            if v >= self.green:
                return BAND_GREEN
            if v >= self.amber:
                return BAND_AMBER
            if v >= self.red:
                return BAND_RED
            return BAND_CRITICAL
        # target_band: not used in the sample data, but handled gracefully
        spread = abs(self.green - self.amber) or 1
        deviation = min(abs(v - self.green), abs(v - self.amber))
        if deviation <= spread * 0.25:
            return BAND_GREEN
        if deviation <= spread * 0.5:
            return BAND_AMBER
        if deviation <= spread:
            return BAND_RED
        return BAND_CRITICAL

    def normalized_risk_0_100(self) -> float:
        """
        Map current_value to a 0-100 risk scale where 0 is inside-appetite
        and 100 is fully outside (at or beyond critical threshold).
        """
        if self.direction == "lower_is_better":
            denom = self.critical - self.green or 1
            return max(0.0, min(100.0, (self.value - self.green) / denom * 100))
        if self.direction == "higher_is_better":
            denom = self.green - self.critical or 1
            return max(0.0, min(100.0, (self.green - self.value) / denom * 100))
        # target_band fallback: distance from band center / spread
        center = (self.green + self.amber) / 2
        spread = abs(self.green - self.amber) or 1
        return max(0.0, min(100.0, abs(self.value - center) / spread * 50))


def parse_int(value: str, default: int = 0) -> int:
    try:
        return int(float(value))
    except (TypeError, ValueError):
        return default


def parse_float(value: str, default: float = 0.0) -> float:
    try:
        return float(value)
    except (TypeError, ValueError):
        return default


def load_catalog(path: Path) -> list[Control]:
    controls: list[Control] = []
    with path.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        for row in reader:
            controls.append(
                Control(
                    control_id=row["control_id"].strip(),
                    name=row.get("name", "").strip(),
                    family=row.get("family", "").strip(),
                    direction=row.get("direction", "higher_is_better").strip(),
                    unit=row.get("unit", "").strip(),
                    green=parse_float(row.get("green_threshold", "0")),
                    amber=parse_float(row.get("amber_threshold", "0")),
                    red=parse_float(row.get("red_threshold", "0")),
                    critical=parse_float(row.get("critical_threshold", "0")),
                    value=parse_float(row.get("current_value", "0")),
                    criticality=row.get("criticality", "Low").strip(),
                    automation_dims=(
                        parse_int(row.get("automation_collection", "0")),
                        parse_int(row.get("automation_evaluation", "0")),
                        parse_int(row.get("automation_routing", "0")),
                        parse_int(row.get("automation_response", "0")),
                        parse_int(row.get("automation_attestation", "0")),
                    ),
                )
            )
    return controls


def composite_risk_score(controls: Iterable[Control]) -> float:
    """Criticality-weighted mean of per-control normalized risk."""
    total_w = 0
    total = 0.0
    for c in controls:
        w = c.criticality_weight
        total += c.normalized_risk_0_100() * w
        total_w += w
    return round(total / total_w, 1) if total_w else 0.0


def maturity_score(controls: Iterable[Control]) -> float:
    """Criticality-weighted mean automation tier (0-5)."""
    total_w = 0
    total = 0.0
    for c in controls:
        w = c.criticality_weight
        total += c.automation_tier * w
        total_w += w
    return round(total / total_w, 2) if total_w else 0.0


def band_distribution(controls: Iterable[Control]) -> dict[str, int]:
    out = {BAND_GREEN: 0, BAND_AMBER: 0, BAND_RED: 0, BAND_CRITICAL: 0}
    for c in controls:
        out[c.band()] += 1
    return out


def maturity_by_family(controls: Iterable[Control]) -> dict[str, float]:
    by_family: dict[str, list[float]] = {}
    for c in controls:
        by_family.setdefault(c.family, []).append(c.automation_tier)
    return {f: round(sum(v) / len(v), 2) for f, v in sorted(by_family.items())}


def print_report(controls: list[Control]) -> dict:
    composite = composite_risk_score(controls)
    maturity = maturity_score(controls)
    bands = band_distribution(controls)
    families = maturity_by_family(controls)
    print(f"{'Controls evaluated':<32} {len(controls)}")
    print(f"{'Composite risk score (0-100)':<32} {composite}")
    print(f"{'Automation maturity (0-5)':<32} {maturity}")
    print()
    print("Band distribution:")
    for band, n in bands.items():
        print(f"  {band:<10} {n}")
    print()
    print("Maturity by family:")
    for fam, tier in families.items():
        print(f"  {fam:<6} {tier}")
    return {
        "controls_evaluated": len(controls),
        "composite_risk_score": composite,
        "automation_maturity": maturity,
        "band_distribution": bands,
        "maturity_by_family": families,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[2])
    parser.add_argument("catalog", type=Path, help="Path to controls CSV")
    parser.add_argument("--json", type=Path, default=None, help="Optional path to write JSON report")
    args = parser.parse_args(argv)

    if not args.catalog.exists():
        print(f"Catalog not found: {args.catalog}", file=sys.stderr)
        return 2

    controls = load_catalog(args.catalog)
    if not controls:
        print("No controls loaded.", file=sys.stderr)
        return 3

    report = print_report(controls)

    if args.json:
        args.json.write_text(json.dumps(report, indent=2), encoding="utf-8")
        print(f"\nJSON written to {args.json}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
