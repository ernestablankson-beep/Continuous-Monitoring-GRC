# PDF Deliverables

PDF renders of the HTML deliverables, for embedding into board packs, sending to auditors, or printing.

| PDF | Source HTML | Use |
|---|---|---|
| `conmon-program-deck.pdf` | [`../deck/conmon-program-deck.html`](../deck/conmon-program-deck.html) | 12-slide director-level program brief |
| `conmon-dashboard-mockup.pdf` | [`../dashboards/conmon-dashboard-mockup.html`](../dashboards/conmon-dashboard-mockup.html) | Monthly ConMon dashboard mockup |
| `siem-grc-integration.pdf` | [`../diagrams/siem-grc-integration.html`](../diagrams/siem-grc-integration.html) | SIEM / GRC integration architecture |
| `conmon-data-flow.pdf` | [`../diagrams/conmon-data-flow.html`](../diagrams/conmon-data-flow.html) | Three-planes data-flow diagram |
| `ca-7-process-flow.pdf` | [`../diagrams/ca-7-process-flow.html`](../diagrams/ca-7-process-flow.html) | CA-7 (a)-(g) process flow |

## How these were generated

Rendered via **Microsoft Edge headless mode** &mdash; print-to-pdf from the source HTML. Reproducible on Windows:

```powershell
$edge = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
& $edge --headless=new --disable-gpu --no-pdf-header-footer `
    "--print-to-pdf=output.pdf" "file:///C:/path/to/source.html"
```

The source HTML is the canonical artifact &mdash; edit it, then regenerate the PDF. PDFs are checked in for convenience but should be regenerated whenever the source changes.

A small build script that does all of them at once:

```powershell
$edge = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
$base = "C:\path\to\Continuous-Monitoring-GRC"
$pairs = @(
  @{ html = "$base\deck\conmon-program-deck.html";            pdf = "$base\pdfs\conmon-program-deck.pdf" }
  @{ html = "$base\dashboards\conmon-dashboard-mockup.html";  pdf = "$base\pdfs\conmon-dashboard-mockup.pdf" }
  @{ html = "$base\diagrams\siem-grc-integration.html";       pdf = "$base\pdfs\siem-grc-integration.pdf" }
  @{ html = "$base\diagrams\conmon-data-flow.html";           pdf = "$base\pdfs\conmon-data-flow.pdf" }
  @{ html = "$base\diagrams\ca-7-process-flow.html";          pdf = "$base\pdfs\ca-7-process-flow.pdf" }
)
foreach ($p in $pairs) {
  $url = "file:///" + ($p.html -replace '\\','/')
  & $edge --headless=new --disable-gpu --no-sandbox --print-to-pdf-no-header `
      "--print-to-pdf=$($p.pdf)" $url
}
```

## What's not here

A `.pptx` of the deck. PPTX is a fragile format to hand-generate. The HTML deck is the canonical version; the PDF render of it is suitable for board distribution. If you need a `.pptx` for an executive who insists on editing it, the recommended path is: open the deck in Edge / Chrome, save as PDF, then import the PDF into PowerPoint (each slide becomes an image) and overlay editable text where needed.
