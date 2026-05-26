# ConMon Python Utilities

Small, focused Python utilities that demonstrate the data-side of the program. Each script is single-file, dependency-light (standard library wherever possible), and self-documenting (`--help`).

These are reference implementations &mdash; readable, runnable, copy-able into a real pipeline &mdash; not a production framework. For a real deployment you would harden error handling, add structured logging, wire into your secrets manager, and replace CSV with whatever your evidence store provides.

## Scripts

| Script | What it does |
|---|---|
| [`conmon_risk_scoring.py`](conmon_risk_scoring.py) | Computes the program's composite risk and automation maturity scores from a control catalog CSV |
| [`nist_control_mapper.py`](nist_control_mapper.py) | Maps catalog controls to NIST 800-53 / CSF 2.0 subcategories; reports coverage and gaps |
| [`csv_control_analysis.py`](csv_control_analysis.py) | Generic CSV control analysis: aging, distribution, by-owner roll-ups, top-N reports |
| [`ai_inventory_parser.py`](ai_inventory_parser.py) | Parses an AI asset inventory CSV/JSON and produces a ConMon-ready control coverage report |
| [`evidence_collector.py`](evidence_collector.py) | A skeleton evidence collector showing the property-check (current / complete / attributable / immutable / discoverable) pattern |
| [`dashboard_data_processor.py`](dashboard_data_processor.py) | Reads catalog + evidence + findings CSVs, computes the dashboard metrics, writes a single JSON ready for a BI tool to consume |

## Requirements

```bash
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

`requirements.txt` lists only what we actually use: nothing heavy, nothing surprising.

## Sample data

[`sample_data/`](sample_data/) contains tiny, synthetic CSVs you can run the scripts against. They reproduce the dashboard's numbers so you can verify the scripts work end-to-end.

```bash
python conmon_risk_scoring.py sample_data/controls_sample.csv
python nist_control_mapper.py sample_data/controls_sample.csv --target csf
python csv_control_analysis.py sample_data/controls_sample.csv --by-owner
python ai_inventory_parser.py sample_data/ai_inventory_sample.csv
python evidence_collector.py sample_data/evidence_sample.csv
python dashboard_data_processor.py \
    --catalog sample_data/controls_sample.csv \
    --evidence sample_data/evidence_sample.csv \
    --out dashboard.json
```

## Conventions

- **Standard library first.** External dependencies are added only when they earn their weight.
- **Type hints everywhere.** Helps both the reader and IDEs.
- **`argparse` CLI.** Every script has `--help` that documents inputs and outputs.
- **Reads CSV, writes CSV or JSON.** Maximizes composability with shell pipelines and downstream tools.
- **Exit code 0 on success, non-zero on failure.** Suitable for CI / scheduled job orchestration.
- **No live secrets.** Where a script would normally call an API, the example reads from a file with a comment showing where the call would go.

## Testing

The scripts are small enough that smoke-testing on the sample data is sufficient. For production hardening you would add `pytest` cases, `ruff` linting, and CI execution.
