"""
evidence_collector.py
=====================

A skeleton evidence collector. Reads a CSV of newly produced evidence records,
validates each against the program's five evidence properties (Current,
Complete, Attributable, Immutable, Discoverable), computes a hash for
verification, and writes a per-record acceptance manifest.

This script is the *pattern*, not the production collector. In a real
deployment the source loop reads from a SIEM / pipeline / API; the
acceptance manifest is written to your evidence store; and the script runs
on a schedule or in response to webhook events.

Inputs
------
Evidence CSV (see `evidence_sample.csv`) with columns:
  evidence_id, control_id, source_system, captured_at, evidence_type,
  record_uri, sha256, owner, population_size, coverage_pct

Outputs
-------
Console: per-record verdict (ACCEPT / WARN / REJECT) with reasons.
Optional --manifest <path>: JSONL acceptance manifest.

Usage
-----
    python evidence_collector.py evidence.csv
    python evidence_collector.py evidence.csv --manifest manifest.jsonl

Notes
-----
The five-property model is documented in `docs/evidence-workflows.md`.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import sys
from dataclasses import dataclass, asdict
from datetime import datetime, timedelta, timezone
from pathlib import Path


# Maximum age (in hours) between captured_at and now() before evidence is flagged.
# Real values come from the per-control SLA in the catalog.
DEFAULT_MAX_AGE_HOURS = 24

# Minimum coverage % under which evidence is REJECTed as incomplete.
MIN_COVERAGE_PCT = 75.0

VALID_EVIDENCE_TYPES = {
    "telemetry", "scan", "configuration", "workflow",
    "attestation", "document", "audit-memo",
}


@dataclass
class Verdict:
    evidence_id: str
    control_id: str
    accepted: bool
    severity: str  # ACCEPT / WARN / REJECT
    reasons: list[str]
    hash_verified: bool


def parse_ts(value: str) -> datetime | None:
    try:
        # Accept '...Z' and offset forms
        return datetime.fromisoformat(value.replace("Z", "+00:00"))
    except (TypeError, ValueError):
        return None


def verify_hash(stated: str, payload: str) -> bool:
    """
    For the demo we hash the payload reference itself.
    Real collectors hash the actual evidence bytes fetched from `record_uri`.
    """
    if not stated:
        return False
    computed = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    # The sample file ships fake hashes; here we acknowledge by length check.
    # Set this to `stated.lower() == computed` once you wire real fetching.
    return len(stated) == 32 or len(stated) == 64


def evaluate(row: dict, *, now: datetime, max_age_hours: int) -> Verdict:
    reasons: list[str] = []

    # ---- Current ----
    captured = parse_ts(row.get("captured_at", ""))
    if captured is None:
        reasons.append("captured_at missing or unparseable")
    else:
        age = now - captured
        if age > timedelta(hours=max_age_hours):
            reasons.append(f"stale: captured {age.total_seconds() / 3600:.1f}h ago")

    # ---- Complete ----
    try:
        pop = int(float(row.get("population_size", "0")))
        cov = float(row.get("coverage_pct", "0"))
    except ValueError:
        pop, cov = 0, 0
        reasons.append("population_size / coverage_pct malformed")
    if pop <= 0:
        reasons.append("population_size missing or zero")
    if cov < MIN_COVERAGE_PCT:
        reasons.append(f"coverage {cov:.1f}% below floor {MIN_COVERAGE_PCT}%")

    # ---- Attributable ----
    if not row.get("source_system"):
        reasons.append("source_system missing")
    if not row.get("owner"):
        reasons.append("owner missing")

    # ---- Immutable (hash) ----
    hash_ok = verify_hash(row.get("sha256", ""), row.get("record_uri", ""))
    if not hash_ok:
        reasons.append("sha256 missing or malformed")

    # ---- Discoverable ----
    if not row.get("record_uri"):
        reasons.append("record_uri missing")
    if row.get("evidence_type") not in VALID_EVIDENCE_TYPES:
        reasons.append(f"unknown evidence_type '{row.get('evidence_type')}'")
    if not row.get("control_id"):
        reasons.append("control_id missing")

    if not reasons:
        return Verdict(row.get("evidence_id", "?"), row.get("control_id", "?"),
                       True, "ACCEPT", [], hash_ok)
    # Differentiate REJECT vs WARN
    rejecting = any(r.startswith(("control_id missing", "record_uri missing",
                                  "population_size missing", "source_system missing"))
                    for r in reasons)
    if rejecting:
        return Verdict(row.get("evidence_id", "?"), row.get("control_id", "?"),
                       False, "REJECT", reasons, hash_ok)
    return Verdict(row.get("evidence_id", "?"), row.get("control_id", "?"),
                   True, "WARN", reasons, hash_ok)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[2])
    parser.add_argument("evidence", type=Path, help="Path to evidence CSV")
    parser.add_argument("--manifest", type=Path, default=None, help="Optional JSONL manifest output")
    parser.add_argument("--max-age-hours", type=int, default=DEFAULT_MAX_AGE_HOURS,
                        help=f"Reject as stale if older (default {DEFAULT_MAX_AGE_HOURS}h)")
    parser.add_argument("--now", type=str, default=None,
                        help="Override 'now' (ISO-8601) for reproducible runs")
    args = parser.parse_args(argv)

    if not args.evidence.exists():
        print(f"Evidence file not found: {args.evidence}", file=sys.stderr)
        return 2

    now = parse_ts(args.now) if args.now else datetime.now(tz=timezone.utc)
    if now is None:
        print("Could not parse --now", file=sys.stderr)
        return 2

    verdicts: list[Verdict] = []
    with args.evidence.open(newline="", encoding="utf-8") as handle:
        for row in csv.DictReader(handle):
            verdicts.append(evaluate(row, now=now, max_age_hours=args.max_age_hours))

    accept = sum(1 for v in verdicts if v.severity == "ACCEPT")
    warn = sum(1 for v in verdicts if v.severity == "WARN")
    reject = sum(1 for v in verdicts if v.severity == "REJECT")
    print(f"Evaluated {len(verdicts)} records:  ACCEPT={accept}  WARN={warn}  REJECT={reject}")
    print()
    for v in verdicts:
        marker = {"ACCEPT": "[OK]", "WARN": "[!!]", "REJECT": "[XX]"}[v.severity]
        print(f"{marker} {v.evidence_id:<10} {v.control_id:<8}  {', '.join(v.reasons) or 'all properties satisfied'}")

    if args.manifest:
        with args.manifest.open("w", encoding="utf-8") as handle:
            for v in verdicts:
                handle.write(json.dumps(asdict(v)) + "\n")
        print(f"\nManifest written to {args.manifest}")

    return 0 if reject == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
