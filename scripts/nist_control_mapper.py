"""
nist_control_mapper.py
======================

Map catalog controls to NIST 800-53 / CSF 2.0 subcategories and report coverage / gaps.

Inputs
------
A controls CSV (same shape as `controls_sample.csv`) with a `nist_csf` column
containing one or more CSF 2.0 subcategories, semicolon-separated (e.g.,
`PR.AA-01;DE.CM-01`). The control's own ID is assumed to be a NIST 800-53
identifier.

Outputs
-------
Console: coverage by CSF function, gap list (subcategories in the program's
target set not yet covered), and 800-53 family roll-up.

Usage
-----
    python nist_control_mapper.py controls.csv
    python nist_control_mapper.py controls.csv --target csf      # report CSF coverage
    python nist_control_mapper.py controls.csv --target 80053    # report 800-53 family coverage

Notes
-----
This is a deliberately small mapper. For a production deployment, the canonical
mapping lives in OSCAL component-definitions; this script demonstrates the
shape of the problem and the output a reviewer would consume.
"""

from __future__ import annotations

import argparse
import csv
import sys
from collections import Counter, defaultdict
from pathlib import Path


# A representative set of CSF 2.0 subcategories the program targets coverage for.
# Real programs maintain this list in the catalog or in OSCAL profiles.
CSF_TARGET_SUBCATEGORIES = {
    # GOVERN
    "GV.OV-01", "GV.OV-02", "GV.OV-03",
    "GV.RM-01", "GV.RM-04",
    "GV.SC-01", "GV.SC-04", "GV.SC-05", "GV.SC-06",
    # IDENTIFY
    "ID.AM-01", "ID.AM-02", "ID.RA-01", "ID.RA-02",
    # PROTECT
    "PR.AA-01", "PR.AA-03", "PR.AA-05",
    "PR.DS-01", "PR.DS-02", "PR.DS-06",
    "PR.PS-01", "PR.PS-02", "PR.PS-04", "PR.PS-06",
    "PR.IR-01",
    "PR.AT-01",
    # DETECT
    "DE.CM-01", "DE.CM-02", "DE.CM-03", "DE.CM-06", "DE.CM-09",
    "DE.AE-02", "DE.AE-03",
    # RESPOND
    "RS.MA-04", "RS.MI-01", "RS.MI-02", "RS.CO-04",
    # RECOVER
    "RC.RP-01", "RC.RP-02",
}


def csf_function(sub: str) -> str:
    """Return GOVERN/IDENTIFY/PROTECT/DETECT/RESPOND/RECOVER for a subcat."""
    prefix = sub.split(".", 1)[0]
    return {
        "GV": "GOVERN",
        "ID": "IDENTIFY",
        "PR": "PROTECT",
        "DE": "DETECT",
        "RS": "RESPOND",
        "RC": "RECOVER",
    }.get(prefix, "UNKNOWN")


def family_from_800_53(control_id: str) -> str:
    """Two-letter family prefix from an 800-53 control ID like 'AC-2' or 'IA-2(1)'."""
    head = control_id.split("-", 1)[0]
    return head[:2].upper()


def parse_csf_cell(cell: str) -> list[str]:
    """Split a 'PR.AA-01;DE.CM-01' cell into ['PR.AA-01', 'DE.CM-01']."""
    if not cell:
        return []
    return [token.strip() for token in cell.split(";") if token.strip()]


def load_mappings(path: Path):
    rows = []
    with path.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        for row in reader:
            rows.append(
                {
                    "control_id": row["control_id"].strip(),
                    "name": row.get("name", "").strip(),
                    "family": row.get("family", "").strip(),
                    "csf_subs": parse_csf_cell(row.get("nist_csf", "")),
                }
            )
    return rows


def report_csf_coverage(rows: list[dict]) -> int:
    covered: set[str] = set()
    function_counts: Counter[str] = Counter()
    for row in rows:
        for sub in row["csf_subs"]:
            covered.add(sub)
            function_counts[csf_function(sub)] += 1

    target = CSF_TARGET_SUBCATEGORIES
    coverage_pct = (len(covered & target) / len(target) * 100) if target else 0
    gaps = sorted(target - covered)

    print("CSF 2.0 coverage report")
    print(f"  Target subcategories: {len(target)}")
    print(f"  Subcategories covered by catalog: {len(covered & target)}")
    print(f"  Coverage: {coverage_pct:.1f}%")
    print()
    print("Mapped subcategories by function:")
    for fn in ("GOVERN", "IDENTIFY", "PROTECT", "DETECT", "RESPOND", "RECOVER"):
        print(f"  {fn:<10} {function_counts.get(fn, 0)} mapping(s)")
    print()
    if gaps:
        print(f"Gap subcategories ({len(gaps)}):")
        for g in gaps:
            print(f"  {g}")
        return 1 if coverage_pct < 80 else 0
    print("No gaps against current target set.")
    return 0


def report_800_53_families(rows: list[dict]) -> int:
    by_family: dict[str, list[str]] = defaultdict(list)
    for row in rows:
        by_family[row["family"] or family_from_800_53(row["control_id"])].append(row["control_id"])
    print("NIST 800-53 family roll-up")
    for family in sorted(by_family.keys()):
        ids = by_family[family]
        print(f"  {family:<4} ({len(ids):3d})  {', '.join(sorted(ids))}")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[2])
    parser.add_argument("catalog", type=Path, help="Path to controls CSV")
    parser.add_argument("--target", choices=("csf", "80053"), default="csf",
                        help="Which standard to report against (default: csf)")
    args = parser.parse_args(argv)

    if not args.catalog.exists():
        print(f"Catalog not found: {args.catalog}", file=sys.stderr)
        return 2

    rows = load_mappings(args.catalog)
    if args.target == "csf":
        return report_csf_coverage(rows)
    return report_800_53_families(rows)


if __name__ == "__main__":
    raise SystemExit(main())
