# Contributing to the Continuous Monitoring GRC Program

Thank you for considering a contribution. The program improves every time a practitioner running a real ConMon function challenges a frequency, suggests a missing control, or shares a sector-specific variant.

## Ways to contribute

**High-leverage**

- **New or refined CA-7 worked examples.** A control you have operated continuously, with the frequency, evidence type, automation tier, and a real-world failure scenario you handled.
- **Sector variants.** Federal, healthcare, financial services, and SaaS each prioritize controls differently — sector-specific frequency matrices welcome.
- **Integration recipes.** Splunk + ServiceNow, Sentinel + Archer, Wiz + Hyperproof, Tenable + LogicGate, etc.
- **OSCAL crosswalks.** OSCAL-formatted control definitions or assessment-results examples.
- **Python utility improvements.** Better risk scoring, additional control parsers, idempotent evidence collectors.

**Equally welcome**

- Typo and link fixes.
- Clarifications where wording is ambiguous.
- Updated references and citations.
- Excel formatting improvements.
- Translations.

**Generally declined**

- Vendor-specific lock-in or product placement.
- Removal of standards alignment in favor of a proprietary framework.
- "More frequency is always better" changes (frequencies should be defensible, not maximal).

## Before you start

For anything larger than a typo, open an issue first so we can align on direction.

## Development process

This is a documentation, templates, and small-Python-utility repository.

1. Fork the repository.
2. Clone your fork.
3. Create a branch off `main`: `git checkout -b feat/<short-description>`.
4. For Python changes, set up a virtual environment: `python -m venv .venv` and `pip install -r scripts/requirements.txt`.
5. Edit. Run any affected scripts on the sample data to confirm no regression.
6. Commit using [Conventional Commits](https://www.conventionalcommits.org/).
7. Push and open a PR against `main`.

## Branching and commits

Branch names: `<type>/<short-description>` (`feat`, `fix`, `docs`, `refactor`, `chore`).

Examples:
- `feat/oscal-export`
- `fix/ca-7-au-6-example-frequency`
- `docs/dora-sector-mapping`

## Pull request process

Each PR should:

1. Have a clear title.
2. Have a description covering what, why, and how to verify.
3. Be focused (one logical change).
4. Pass any CI checks.
5. Be up to date with `main`.

A maintainer reviews within a few business days.

## Content standards

**Voice and style**

- Plain English. Define jargon on first use.
- Active voice and present tense.
- Specific and falsifiable. "Within 30 days" beats "promptly."
- Distinguish MUST / SHOULD / MAY in normative passages.
- No marketing language.

**CA-7 examples**

Every worked example MUST include: control ID + name, organizational scope, monitoring objective, frequency, data sources, automation tier, evidence artifact, owner role, NIST baseline mapping, and at least one failure-mode scenario with response.

**Python code**

- PEP 8 / `ruff`-clean.
- Type hints.
- Docstrings on every public function.
- No external dependencies beyond what is in `scripts/requirements.txt` unless adding a dependency is justified in the PR.

## Security disclosures

See [`SECURITY.md`](SECURITY.md) for the private reporting channel.

## Recognition

Contributors credited in commit history, release notes, and a `CONTRIBUTORS.md` (added at v1.1).

Thank you for whatever you contribute.
