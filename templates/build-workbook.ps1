# build-workbook.ps1
# ---------------------------------------------------------------------------
# Generates templates/metrics-workbook.xlsx from inline data definitions.
# The workbook ships eight sheets: README, Risk Appetite, Catalog, Scorecard,
# KPI Tracker, Heatmap, Risk Register, Changelog.
#
# No external dependencies -- pure PowerShell + .NET System.IO.Compression.
# Re-run after editing the data sections to regenerate the workbook.
# ---------------------------------------------------------------------------

[CmdletBinding()]
param(
    [string]$OutPath = (Join-Path $PSScriptRoot 'metrics-workbook.xlsx')
)

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

# ---------- helpers ----------

function ConvertTo-ExcelCol([int]$n) {
    $r = ''
    while ($n -gt 0) {
        $n--
        $r = [char](65 + ($n % 26)) + $r
        $n = [Math]::Floor($n / 26)
    }
    return $r
}

function XmlEsc([string]$s) {
    if ($null -eq $s) { return '' }
    return $s.Replace('&','&amp;').Replace('<','&lt;').Replace('>','&gt;').Replace('"','&quot;').Replace("'",'&apos;')
}

$Script:SST = [System.Collections.Generic.List[string]]::new()
$Script:SSTIndex = @{}
function Add-SharedString([string]$s) {
    if ($null -eq $s) { $s = '' }
    if ($Script:SSTIndex.ContainsKey($s)) { return $Script:SSTIndex[$s] }
    $i = $Script:SST.Count
    $Script:SST.Add($s)
    $Script:SSTIndex[$s] = $i
    return $i
}

# Build a single <c .../> cell.  t = data type, sIdx = style index (0 = default).
# v can be a string (shared string lookup) or a number; type drives interpretation.
function Cell {
    param(
        [string]$Coord,            # e.g. A1
        $Value,                    # string or number
        [int]$Style = 0,
        [ValidateSet('s','n','inlineStr','bool')] [string]$Type = 's'
    )
    if ($null -eq $Value -or $Value -eq '') {
        if ($Style -eq 0) { return "<c r=`"$Coord`"/>" }
        return "<c r=`"$Coord`" s=`"$Style`"/>"
    }
    if ($Type -eq 's') {
        $idx = Add-SharedString -s ([string]$Value)
        return "<c r=`"$Coord`" s=`"$Style`" t=`"s`"><v>$idx</v></c>"
    } elseif ($Type -eq 'n') {
        return "<c r=`"$Coord`" s=`"$Style`"><v>$Value</v></c>"
    } elseif ($Type -eq 'inlineStr') {
        return "<c r=`"$Coord`" s=`"$Style`" t=`"inlineStr`"><is><t>$(XmlEsc $Value)</t></is></c>"
    } elseif ($Type -eq 'bool') {
        $bv = if ([bool]$Value) { 1 } else { 0 }
        return "<c r=`"$Coord`" s=`"$Style`" t=`"b`"><v>$bv</v></c>"
    }
}

# Render a row of cells, where $cells is an array of @{V=...; S=...; T=...}
function Row {
    param([int]$RowNum, [array]$Cells, [double]$Height = 0)
    $sb = [System.Text.StringBuilder]::new()
    $ht = if ($Height -gt 0) { " ht=`"$Height`" customHeight=`"1`"" } else { '' }
    [void]$sb.Append("<row r=`"$RowNum`"$ht>")
    for ($i = 0; $i -lt $Cells.Count; $i++) {
        $col = ConvertTo-ExcelCol ($i + 1)
        $c = $Cells[$i]
        if ($null -eq $c) { continue }
        $t = if ($c.T) { $c.T } else { 's' }
        $s = if ($c.S) { [int]$c.S } else { 0 }
        [void]$sb.Append( (Cell -Coord "$col$RowNum" -Value $c.V -Style $s -Type $t) )
    }
    [void]$sb.Append('</row>')
    return $sb.ToString()
}

# ---------- styles ----------
# fonts:  0 default, 1 bold, 2 bold-white, 3 small-muted, 4 bold-large, 5 bold-italic
# fills:  0 none, 1 gray125, 2 green-soft, 3 amber-soft, 4 red-soft, 5 critical-soft,
#         6 header-dark, 7 hm-low-1, 8 hm-low-2, 9 hm-med-1, 10 hm-med-2, 11 hm-high-1,
#         12 hm-high-2, 13 hm-vhigh, 14 hm-crit, 15 panel-bg, 16 blue-header
# borders: 0 none, 1 thin all
# cellXfs (style indexes used in sheets):
#   0 default
#   1 header  (bold-white on dark, thin border, wrapText, center)
#   2 header-blue
#   3 thin-bordered (default font)
#   4 green band   (default font, green fill, border, center-align)
#   5 amber band
#   6 red band
#   7 critical band
#   8 thin-bordered + bold (sub-headers)
#   9 percent format (0.0%) with border
#  10 integer (0) with border
#  11 wrap-text with border (long descriptions)
#  12 thin-bordered + italic (notes)
#  13 thin-bordered + bold-italic
#  14 panel bg (alt row stripe)
#  15 hm-low-1 (heatmap, lightest green)
#  16 hm-low-2
#  17 hm-med-1
#  18 hm-med-2
#  19 hm-high-1
#  20 hm-high-2
#  21 hm-vhigh
#  22 hm-crit
#  23 risk-marker (white text on dark, bold, centered)
#  24 right-align bordered
#  25 center-align bordered
#  26 small-muted with border
#  27 hyperlink-blue (bold blue, no fill, border)

$STYLES_XML = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
<numFmts count="3">
<numFmt numFmtId="164" formatCode="0.0%"/>
<numFmt numFmtId="165" formatCode="0"/>
<numFmt numFmtId="166" formatCode="#,##0"/>
</numFmts>
<fonts count="6">
<font><sz val="11"/><name val="Calibri"/><family val="2"/></font>
<font><b/><sz val="11"/><name val="Calibri"/><family val="2"/></font>
<font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/><family val="2"/></font>
<font><sz val="10"/><color rgb="FF64748B"/><name val="Calibri"/><family val="2"/></font>
<font><b/><sz val="16"/><color rgb="FF0F172A"/><name val="Calibri"/><family val="2"/></font>
<font><b/><i/><sz val="11"/><name val="Calibri"/><family val="2"/></font>
</fonts>
<fills count="17">
<fill><patternFill patternType="none"/></fill>
<fill><patternFill patternType="gray125"/></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFDCFCE7"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFFEF3C7"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFFEE2E2"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFFECACA"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FF1E293B"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FF86EFAC"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFBBF7D0"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFD9F99D"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFFDE68A"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFFBBF24"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFF97316"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFB91C1C"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FF7F1D1D"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFF8FAFC"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FF2563EB"/></patternFill></fill>
</fills>
<borders count="2">
<border/>
<border>
<left style="thin"><color rgb="FFD1D5DB"/></left>
<right style="thin"><color rgb="FFD1D5DB"/></right>
<top style="thin"><color rgb="FFD1D5DB"/></top>
<bottom style="thin"><color rgb="FFD1D5DB"/></bottom>
</border>
</borders>
<cellStyleXfs count="1">
<xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>
</cellStyleXfs>
<cellXfs count="28">
<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
<xf numFmtId="0" fontId="2" fillId="6" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="center" wrapText="1"/></xf>
<xf numFmtId="0" fontId="2" fillId="16" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="center" wrapText="1"/></xf>
<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>
<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="1" fillId="3" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="1" fillId="4" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="2" fillId="5" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="1" fillId="0" borderId="1" xfId="0" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>
<xf numFmtId="164" fontId="0" fillId="0" borderId="1" xfId="0" applyNumberFormat="1" applyBorder="1" applyAlignment="1"><alignment horizontal="right" vertical="center"/></xf>
<xf numFmtId="165" fontId="0" fillId="0" borderId="1" xfId="0" applyNumberFormat="1" applyBorder="1" applyAlignment="1"><alignment horizontal="right" vertical="center"/></xf>
<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>
<xf numFmtId="0" fontId="3" fillId="0" borderId="1" xfId="0" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>
<xf numFmtId="0" fontId="5" fillId="0" borderId="1" xfId="0" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>
<xf numFmtId="0" fontId="0" fillId="15" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>
<xf numFmtId="0" fontId="0" fillId="7" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="0" fillId="8" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="0" fillId="9" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="0" fillId="10" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="0" fillId="11" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="0" fillId="12" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="2" fillId="13" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="2" fillId="14" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="2" fillId="6" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="right" vertical="center"/></xf>
<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
<xf numFmtId="0" fontId="3" fillId="0" borderId="0" xfId="0" applyFont="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>
<xf numFmtId="0" fontId="4" fillId="0" borderId="0" xfId="0" applyFont="1" applyAlignment="1"><alignment vertical="center"/></xf>
</cellXfs>
<cellStyles count="1">
<cellStyle name="Normal" xfId="0" builtinId="0"/>
</cellStyles>
</styleSheet>
'@

# ---------- sheet builders ----------

function Build-Sheet {
    param(
        [string]$Title,
        [string]$ColsXml,            # <cols>...</cols>
        [string]$Rows,               # concatenated <row>...</row>
        [string]$FreezeRows = '1',
        [string]$Merges = '',
        [int]$TabSelected = 0
    )
    $sel = if ($TabSelected -eq 1) { ' tabSelected="1"' } else { '' }
    $pane = if ([int]$FreezeRows -gt 0) {
        "<pane ySplit=`"$FreezeRows`" topLeftCell=`"A$([int]$FreezeRows+1)`" activePane=`"bottomLeft`" state=`"frozen`"/>"
    } else { '' }
    $mergeXml = if ($Merges) { "<mergeCells count=`"$($Merges.Split('|').Count)`">" +
        (($Merges.Split('|') | ForEach-Object { "<mergeCell ref=`"$_`"/>" }) -join '') + '</mergeCells>' } else { '' }
    return @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
<sheetViews><sheetView$sel workbookViewId="0">$pane</sheetView></sheetViews>
<sheetFormatPr defaultRowHeight="16"/>
$ColsXml
<sheetData>
$Rows
</sheetData>
$mergeXml
<pageMargins left="0.5" right="0.5" top="0.5" bottom="0.5" header="0.3" footer="0.3"/>
</worksheet>
"@
}

# ===================================================================
# SHEET 1 -- README
# ===================================================================
$readme_rows = @()
$readme_rows += Row 1 @(@{V='Continuous Monitoring GRC -- Program Workbook'; S=27}) 28
$readme_rows += Row 2 @(@{V='Version 1.0.0 | Generated 2026-05-26 | Apache 2.0'; S=26})
$readme_rows += Row 3 @()
$readme_rows += Row 4 @(@{V='What is in this workbook'; S=1})
$readme_rows += Row 5 @(@{V='Sheet'; S=1}, @{V='Purpose'; S=1})
$sheetIntro = @(
    @('Strategy','One-page summary of the ConMon program: scope, objectives, key cadences.'),
    @('Controls','The control catalog: 20 representative controls with frequencies, owners, thresholds, automation tiers, NIST CSF mapping.'),
    @('Frequencies','The six frequency tiers (F1-F6) with their canonical definitions.'),
    @('Maturity','The five-tier automation maturity model with per-family current and target tiers.'),
    @('POA&M','Sample POA&M register with treatment plans, owners, target close dates.'),
    @('Evidence Sources','Pipeline catalog: each evidence source with cadence, owner, health status.'),
    @('Changelog','Version history of this workbook.')
)
$rn = 6
foreach ($si in $sheetIntro) {
    $readme_rows += Row $rn @(@{V=$si[0]; S=8}, @{V=$si[1]; S=11})
    $rn++
}
$readme_rows += Row $rn @()
$rn++
$readme_rows += Row $rn @(@{V='How to use'; S=1})
$rn++
$howto = @(
    'Adapt the Controls sheet to your environment: prune to your in-scope controls; adjust thresholds and frequencies to your risk appetite.',
    'Score each control on the Maturity sheet quarterly using the dimension-minimum method (see docs/automation-maturity-model.md).',
    'Update the POA&M sheet on the cadence your authorizing official requires (monthly for FedRAMP/FISMA).',
    'The Evidence Sources sheet drives the pipeline-health panel in the dashboard; keep it current.',
    'The Changelog sheet is the audit trail; append every material change.'
)
foreach ($h in $howto) {
    $readme_rows += Row $rn @(@{V=" | $h"; S=11})
    $rn++
}
$readme_rows += Row $rn @()
$rn++
$readme_rows += Row $rn @(@{V='Source: github.com/ernestablankson-beep/Continuous-Monitoring-GRC | Apache 2.0'; S=26})

$readme_cols = '<cols><col min="1" max="1" width="22"/><col min="2" max="2" width="100"/></cols>'
$readme = Build-Sheet -Title 'README' -ColsXml $readme_cols -Rows ($readme_rows -join "`n") -TabSelected 1

# ===================================================================
# SHEET 2 -- Strategy summary
# ===================================================================
$ra_rows = @()
$ra_rows += Row 1 @(@{V='Continuous Monitoring Program -- Strategy Summary'; S=27}) 28
$ra_rows += Row 2 @(@{V='Effective: 2026-Q2 (annual review cycle) | Full strategy: docs/conmon-strategy.md'; S=26})
$ra_rows += Row 3 @()
$ra_rows += Row 4 @(
    @{V='Element'; S=1}, @{V='Value'; S=1}, @{V='Notes'; S=1}
)
$strat = @(
    @('Standards alignment','NIST SP 800-137, 800-137A, 800-53 Rev. 5 (CA-7), CSF 2.0','OSCAL-friendly catalog; FedRAMP CONMON cadence compatible'),
    @('Program scope','All Tier-1 systems + all systems processing Restricted/Regulated data + FedRAMP boundary','Detailed scope in conmon-program-charter.md'),
    @('Three planes','Governance / Control / Data','See diagrams/conmon-data-flow.html'),
    @('Year-1 maturity target','3.5 / 5.0 composite','Per docs/automation-maturity-model.md'),
    @('Coverage target','>=95% of cataloged controls with active monitoring','Tracked monthly'),
    @('Reporting cadence','D ops / W ops review / M council / Q exec / Q board','See conmon-strategy.md S7'),
    @('Authority -- Acceptances','Low: Control Owner; Medium: PD+RO; High: CISO; Critical: CIO+CRO+CEO consult','12-month default expiry'),
    @('Authority -- Tier moves','Tier loosens require PD approval + compensating control','Audited annually'),
    @('Independence','Annual third-line audit of the program','Findings track to closure on dashboard'),
    @('Funding','Standing line in security/GRC budget','Annual ask via Quarterly Exec Review prior to budget cycle'),
    @('Tools (illustrative)','SIEM: Splunk; CSPM: Wiz; EDR: CrowdStrike; IGA: SailPoint; GRC: ServiceNow GRC','Replace with your stack')
)
$rn = 5
foreach ($e in $strat) {
    $ra_rows += Row $rn @(
        @{V=$e[0]; S=8}, @{V=$e[1]; S=11}, @{V=$e[2]; S=11}
    )
    $rn++
}

$ra_cols = '<cols><col min="1" max="1" width="28"/><col min="2" max="2" width="60"/><col min="3" max="3" width="60"/></cols>'
$ra = Build-Sheet -Title 'Strategy' -ColsXml $ra_cols -Rows ($ra_rows -join "`n")

# ===================================================================
# SHEET 3 -- Controls catalog
# ===================================================================
$cat_rows = @()
$cat_rows += Row 1 @(@{V='Control Catalog'; S=27}) 28
$cat_rows += Row 2 @(@{V='In-scope controls with frequencies, owners, thresholds, automation tier, NIST mapping.'; S=26})
$cat_rows += Row 3 @()
$cat_rows += Row 4 @(
    @{V='Control ID'; S=1},@{V='Title'; S=1},@{V='Family'; S=1},@{V='Freq Tier'; S=1},@{V='Direction'; S=1},
    @{V='Unit'; S=1},
    @{V='Green'; S=4},@{V='Amber'; S=5},@{V='Red'; S=6},@{V='Critical'; S=7},
    @{V='Current'; S=1},@{V='Owner'; S=1},@{V='Criticality'; S=1},
    @{V='Auto Tier'; S=1},@{V='NIST CSF 2.0'; S=1},@{V='Findings Open'; S=1},@{V='Findings Aged'; S=1}
)

# (id, title, family, freq_tier, direction, unit, green, amber, red, critical, current, owner, criticality, autoTier, csf, fOpen, fAged)
$catalog = @(
    @('AC-2','Account Management','AC','F2','higher_is_better','%','>=99','95-99','90-95','<90','99.7','A. Williams','High','3','PR.AA-01','3','0'),
    @('AC-2(12)','Atypical Usage Detection','AC','F1','lower_is_better','count','0','1-5','6-15','>15','1','A. Williams','High','4','PR.AA-05','1','0'),
    @('AC-6','Least Privilege','AC','F2','higher_is_better','%','>=95','90-95','80-90','<80','93.0','A. Williams','High','3','PR.AA-05','2','0'),
    @('AU-2','Event Logging','AU','F1','higher_is_better','%','>=99','95-99','90-95','<90','99.9','SecOps','Critical','5','PR.PS-04','0','0'),
    @('AU-6','Audit Review','AU','F1','lower_is_better','hours','<=4','4-12','12-24','>24','3.7','SecOps','Critical','4','DE.AE-02','5','0'),
    @('AU-9','Protect Audit Information','AU','F2','higher_is_better','%','>=99','95-99','90-95','<90','100','SecOps','High','5','PR.DS-01','0','0'),
    @('CA-2','Control Assessments','CA','F5','lower_is_better','findings','<=5','6-15','16-30','>30','12','GRC','Medium','3','GV.OV-03','7','1'),
    @('CA-5','POA&M','CA','F2','lower_is_better','count','<=5','6-15','16-30','>30','18','GRC','Medium','4','GV.OV-03','18','3'),
    @('CA-7','Continuous Monitoring','CA','F1','higher_is_better','%','>=95','85-95','75-85','<75','96','Program Director','Critical','4','GV.OV-03','1','0'),
    @('CM-2','Baseline Configuration','CM','F1','higher_is_better','%','>=98','90-98','80-90','<80','98.5','Cloud Sec','High','4','PR.PS-01','9','2'),
    @('CM-3','Configuration Change Control','CM','F2','higher_is_better','%','>=95','90-95','85-90','<85','94.0','Cloud Sec','Medium','4','PR.PS-01','5','0'),
    @('CM-8','System Component Inventory','CM','F2','higher_is_better','%','>=98','95-98','90-95','<90','97.5','IT Ops','Medium','4','ID.AM-01','8','1'),
    @('CP-4','Contingency Plan Testing','CP','F6','higher_is_better','%','>=90','80-90','70-80','<70','85','BCM Lead','Medium','2','RC.RP-01','2','1'),
    @('IA-2(1)','MFA on Privileged','IA','F2','higher_is_better','%','>=99','95-99','90-95','<90','99.7','A. Williams','High','5','PR.AA-03','2','0'),
    @('IR-4','Incident Handling','IR','F3','lower_is_better','reopen','<=2','3-5','6-10','>10','1','IR Lead','High','3','RS.MA-04','3','0'),
    @('PE-6','Monitor Physical Access','PE','F4','lower_is_better','gaps','<=2','3-5','6-10','>10','3','Facilities','Medium','2','DE.CM-02','2','0'),
    @('RA-5','Vulnerability Scanning','RA','F2','higher_is_better','%','>=95','85-95','75-85','<75','93.0','Vuln Mgmt','High','3','ID.RA-01','38','4'),
    @('SI-4','System Monitoring','SI','F1','higher_is_better','%','>=99','95-99','90-95','<90','99.5','SecOps','Critical','3','DE.CM-01','19','2'),
    @('SI-7','Software Integrity','SI','F2','higher_is_better','%','>=99','95-99','90-95','<90','99.0','Endpoint','High','3','PR.DS-06','2','0'),
    @('SR-6','Supplier Assessments','SR','F4','higher_is_better','%','>=98','90-98','80-90','<80','89.6','TPRM','High','2','GV.SC-04','12','8')
)
$rn = 5
foreach ($m in $catalog) {
    $cat_rows += Row $rn @(
        @{V=$m[0]; S=8}, @{V=$m[1]; S=11}, @{V=$m[2]; S=25}, @{V=$m[3]; S=25}, @{V=$m[4]; S=11},
        @{V=$m[5]; S=25},
        @{V=$m[6]; S=4}, @{V=$m[7]; S=5}, @{V=$m[8]; S=6}, @{V=$m[9]; S=7},
        @{V=$m[10]; S=25}, @{V=$m[11]; S=11}, @{V=$m[12]; S=25},
        @{V=$m[13]; S=25}, @{V=$m[14]; S=25}, @{V=$m[15]; S=25}, @{V=$m[16]; S=25}
    )
    $rn++
}

$cat_cols = '<cols><col min="1" max="1" width="11"/><col min="2" max="2" width="32"/><col min="3" max="3" width="9"/><col min="4" max="4" width="10"/><col min="5" max="5" width="16"/><col min="6" max="6" width="9"/><col min="7" max="10" width="9"/><col min="11" max="11" width="10"/><col min="12" max="12" width="18"/><col min="13" max="13" width="11"/><col min="14" max="14" width="11"/><col min="15" max="15" width="14"/><col min="16" max="17" width="14"/></cols>'
$cat = Build-Sheet -Title 'Controls' -ColsXml $cat_cols -Rows ($cat_rows -join "`n") -FreezeRows 4

# ===================================================================
# SHEET 4 -- Frequencies reference
# ===================================================================
$sc_rows = @()
$sc_rows += Row 1 @(@{V='Frequency Tier Reference'; S=27}) 28
$sc_rows += Row 2 @(@{V='F1-F6 tiers; assign per control. Methodology: docs/control-monitoring-frequencies.md.'; S=26})
$sc_rows += Row 3 @()
$sc_rows += Row 4 @(
    @{V='Tier'; S=1},@{V='Cadence'; S=1},@{V='Typical Pattern'; S=1},@{V='Example Controls'; S=1},@{V='Telemetry Requirement'; S=1}
)
$freq = @(
    @('F1','Continuous (<5 min lag)','Streaming pipeline + automated rule','SI-4, AU-2, AU-6, CM-2 (drift)','Streaming source required'),
    @('F2','Daily (every 24h or less)','Scheduled scan + dashboard refresh','CM-8, RA-5, AC-2, AC-6, IA-2','Scheduled or pull source'),
    @('F3','Weekly (every 7 days)','Aggregation + owner review','CA-7 program review, AU-6 tuning','Source not required; aggregation cadence'),
    @('F4','Monthly (every calendar month)','Sampling + walk-through','CP-2 review, IR-3 rotation, PE-6','Manual or batch'),
    @('F5','Quarterly (every 90 days)','Assessment with documentation','CA-2 sampling, MA-6, SA-9','Manual or vendor-paced'),
    @('F6','Annual (every 12 months)','Full re-assessment','PL-1, PE-3 policy, training-cycle','Manual')
)
$rn = 5
foreach ($f in $freq) {
    $sc_rows += Row $rn @(
        @{V=$f[0]; S=8}, @{V=$f[1]; S=11}, @{V=$f[2]; S=11}, @{V=$f[3]; S=11}, @{V=$f[4]; S=11}
    )
    $rn++
}

$sc_cols = '<cols><col min="1" max="1" width="8"/><col min="2" max="2" width="28"/><col min="3" max="3" width="38"/><col min="4" max="4" width="40"/><col min="5" max="5" width="30"/></cols>'
$scSheet = Build-Sheet -Title 'Frequencies' -ColsXml $sc_cols -Rows ($sc_rows -join "`n") -FreezeRows 4

# ===================================================================
# SHEET 5 -- Maturity model
# ===================================================================
$tr_rows = @()
$tr_rows += Row 1 @(@{V='Automation Maturity -- by family'; S=27}) 28
$tr_rows += Row 2 @(@{V='Tiers 0-5. Binding tier = min across dimensions. Methodology: docs/automation-maturity-model.md.'; S=26})
$tr_rows += Row 3 @()
$tr_rows += Row 4 @(
    @{V='Family'; S=1}, @{V='Today Tier'; S=1}, @{V='Target Tier'; S=1}, @{V='Gap'; S=1},
    @{V='Collection'; S=1}, @{V='Evaluation'; S=1}, @{V='Routing'; S=1},
    @{V='Response'; S=1}, @{V='Attestation'; S=1}, @{V='Notes'; S=1}
)
# (family, today, target, collection, evaluation, routing, response, attestation, notes)
$maturity = @(
    @('AC',3,4,4,4,3,2,3,'IGA + CIEM + SOAR is path to 4'),
    @('AT',1,2,2,1,1,1,2,'LMS + phishing platform; manual evidence dominant'),
    @('AU',3,5,5,5,4,3,4,'SIEM + log pipeline + auto-find creation'),
    @('CA',2,4,4,4,3,2,3,'ConMon program itself; council monthly'),
    @('CM',3,5,5,5,4,3,4,'IaC + CSPM; auto-remediate medium-severity drift'),
    @('CP',1,2,2,2,2,2,3,'Periodic exercise dominant; not a tier-5 candidate'),
    @('IA',4,5,5,5,5,4,5,'IdP + MFA + risk-based authn'),
    @('IR',2,3,3,3,3,3,3,'SOAR uplift in scope'),
    @('MA',1,2,1,2,1,1,2,'Vendor-paced; episodic'),
    @('MP',1,2,1,2,1,1,2,'Episodic events'),
    @('PE',2,3,3,2,2,2,3,'PACS + monitoring; manual reviews dominant'),
    @('PL',1,2,1,1,2,1,2,'Policy mgmt platform; review cadence tracked'),
    @('PM',2,3,3,3,2,2,3,'Program telemetry into dashboards'),
    @('PS',2,3,3,3,2,2,3,'HRIS + JML automation'),
    @('RA',4,5,5,5,5,3,4,'Vuln management toolchain most mature'),
    @('SA',2,3,3,2,2,2,3,'Procurement integration; intake automation'),
    @('SC',3,4,4,4,3,3,4,'Crypto inventory + cert lifecycle'),
    @('SI',4,5,5,5,4,3,5,'SIEM + EDR + integrity + log pipelines'),
    @('SR',2,3,2,3,3,2,3,'TPRM tooling + continuous vendor monitoring')
)
$rn = 5
foreach ($m in $maturity) {
    $gap = $m[2] - $m[1]
    $gapStyle = if ($gap -le 0) { 4 } elseif ($gap -le 1) { 5 } else { 6 }
    $tr_rows += Row $rn @(
        @{V=$m[0]; S=8},
        @{V=$m[1]; T='n'; S=10}, @{V=$m[2]; T='n'; S=10}, @{V=$gap; T='n'; S=$gapStyle},
        @{V=$m[3]; T='n'; S=10}, @{V=$m[4]; T='n'; S=10}, @{V=$m[5]; T='n'; S=10},
        @{V=$m[6]; T='n'; S=10}, @{V=$m[7]; T='n'; S=10}, @{V=$m[8]; S=11}
    )
    $rn++
}

$tr_cols = '<cols><col min="1" max="1" width="8"/><col min="2" max="4" width="11"/><col min="5" max="9" width="12"/><col min="10" max="10" width="60"/></cols>'
$trSheet = Build-Sheet -Title 'Maturity' -ColsXml $tr_cols -Rows ($tr_rows -join "`n") -FreezeRows 4

# ===================================================================
# SHEET 6 -- POA&M (FedRAMP/FISMA-style)
# ===================================================================
$hm_rows = @()
$hm_rows += Row 1 @(@{V='POA&M Register -- May 2026'; S=27}) 28
$hm_rows += Row 2 @(@{V='Sample POA&M entries. For FedRAMP/FISMA orgs, submit monthly within 3 business days of month-end.'; S=26})
$hm_rows += Row 3 @()
$hm_rows += Row 4 @(
    @{V='POA&M ID'; S=1},@{V='Control'; S=1},@{V='Weakness'; S=1},@{V='Severity'; S=1},
    @{V='Owner'; S=1},@{V='Opened'; S=1},@{V='Target Close'; S=1},
    @{V='Status'; S=1},@{V='Treatment'; S=1}
)
$poam = @(
    @('POAM-2026-001','SR-6','12 critical vendors with overdue remediation; reassessment cycle delayed by vendor responsiveness','High',6,'TPRM Lead','2026-04-01','2026-06-30','Overdue','Escalated to vendor leadership; alternate vendors identified for the two most concerning'),
    @('POAM-2026-002','RA-5','Vulnerability scan coverage gap on legacy banking platform (4 hosts)','Medium',5,'Vuln Mgmt','2026-03-15','2026-07-31','On Track','Coverage rollout in sprint; expected closure ahead of target'),
    @('POAM-2026-003','CM-2','IaC pipeline misconfiguration permitted bypass on 2026-03-14','High',5,'Cloud Sec','2026-03-14','2026-05-31','On Track','Pipeline guardrail enhancement deployed; verified post-fix'),
    @('POAM-2026-004','AU-6','Detection coverage gap on WMI lateral movement (Windows endpoints)','Medium',5,'SecOps','2026-04-22','2026-06-15','On Track','Detection rule rebuilt; backfill validation in progress'),
    @('POAM-2026-005','CA-5','POA&M aging metric not auto-computed for legacy GRC tenant','Low',4,'GRC','2026-02-10','2026-08-31','On Track','GRC tenant migration scheduled; manual aging in interim'),
    @('POAM-2026-006','CP-4','DR test cadence on tier-2 systems below policy (semi-annual vs quarterly)','Medium',5,'BCM Lead','2025-11-20','2026-07-31','On Track','First missing test scheduled Q2 2026'),
    @('POAM-2026-007','AC-2','Periodic recon gap discovered after IGA upgrade; 28 stale accounts identified','Medium',5,'IAM','2026-05-02','2026-06-30','At Risk','Manual recon completed; auto recon hardening in flight'),
    @('POAM-2026-008','CMP-002','Three control exceptions outstanding > 90 days without re-evaluation','Medium',5,'GRC','2026-02-15','2026-06-15','On Track','Two of three under re-evaluation; one terminating')
)
$rn = 5
foreach ($p in $poam) {
    $hm_rows += Row $rn @(
        @{V=$p[0]; S=8}, @{V=$p[1]; S=11}, @{V=$p[2]; S=11}, @{V=$p[3]; S=$p[4]},
        @{V=$p[5]; S=11}, @{V=$p[6]; S=25}, @{V=$p[7]; S=25},
        @{V=$p[8]; S=$p[4]}, @{V=$p[9]; S=11}
    )
    $rn++
}

$hm_cols = '<cols><col min="1" max="1" width="16"/><col min="2" max="2" width="10"/><col min="3" max="3" width="60"/><col min="4" max="4" width="10"/><col min="5" max="5" width="15"/><col min="6" max="6" width="12"/><col min="7" max="7" width="12"/><col min="8" max="8" width="11"/><col min="9" max="9" width="60"/></cols>'
$hmSheet = Build-Sheet -Title 'POA&amp;M' -ColsXml $hm_cols -Rows ($hm_rows -join "`n") -FreezeRows 4

# ===================================================================
# SHEET 7 -- Evidence sources
# ===================================================================
$rr_rows = @()
$rr_rows += Row 1 @(@{V='Evidence Sources -- Pipeline Catalog'; S=27}) 28
$rr_rows += Row 2 @(@{V='Each source: cadence, owner, health. Pipeline health is itself a monitored control.'; S=26})
$rr_rows += Row 3 @()
$rr_rows += Row 4 @(
    @{V='Source'; S=1},@{V='Class'; S=1},@{V='Owner'; S=1},
    @{V='Mode'; S=1},@{V='Cadence'; S=1},
    @{V='Last Successful'; S=1},@{V='Completeness'; S=1},@{V='Health'; S=1}
)
$evidence = @(
    @('Splunk (SIEM)','SIEM','SecOps','Push','F1 Continuous','2026-05-26 06:01 UTC','99.8%','Healthy', 4),
    @('Wiz (CSPM)','CSPM','Cloud Sec','Pull','F1 Continuous','2026-05-26 05:58 UTC','99.5%','Healthy', 4),
    @('CrowdStrike (EDR)','EDR','Endpoint','Push','F1 Continuous','2026-05-26 06:00 UTC','98.7%','Healthy', 4),
    @('SailPoint (IGA)','IGA','IAM','Pull','F2 Daily','2026-05-26 05:45 UTC','97.2%','Healthy', 4),
    @('Tenable (VM)','Scanner','Vuln Mgmt','Pull','F2 Daily','2026-05-25 22:13 UTC','94.0%','Delayed', 5),
    @('ServiceNow ITSM','Workflow','ITSM','Push','F1 Continuous','2026-05-26 06:02 UTC','99.9%','Healthy', 4),
    @('OneTrust TPRM','Workflow','TPRM','Pull','F4 Monthly','2026-05-25 18:30 UTC','87.5%','Stale', 6),
    @('Workday HRIS','HRIS','HR Ops','Pull','F2 Daily','2026-05-26 04:15 UTC','99.2%','Healthy', 4),
    @('Confluence DMS','Document','GRC','Pull','F2 Daily','2026-05-26 03:00 UTC','96.8%','Healthy', 4),
    @('CyberArk PAM','PAM','IAM','Push','F1 Continuous','2026-05-26 06:00 UTC','99.5%','Healthy', 4),
    @('Splunk SOAR','SOAR','SecOps','Push','F1 Continuous','2026-05-26 05:59 UTC','99.0%','Healthy', 4),
    @('Snyk SAST','Scanner','AppSec','Pull','F1 Continuous','2026-05-26 04:30 UTC','98.0%','Healthy', 4)
)
$rn = 5
foreach ($e in $evidence) {
    $rr_rows += Row $rn @(
        @{V=$e[0]; S=8}, @{V=$e[1]; S=25}, @{V=$e[2]; S=11},
        @{V=$e[3]; S=25}, @{V=$e[4]; S=11},
        @{V=$e[5]; S=11}, @{V=$e[6]; S=25}, @{V=$e[7]; S=$e[8]}
    )
    $rn++
}

$rr_cols = '<cols><col min="1" max="1" width="20"/><col min="2" max="2" width="14"/><col min="3" max="3" width="14"/><col min="4" max="4" width="8"/><col min="5" max="5" width="16"/><col min="6" max="6" width="24"/><col min="7" max="7" width="14"/><col min="8" max="8" width="11"/></cols>'
$rrSheet = Build-Sheet -Title 'Evidence Sources' -ColsXml $rr_cols -Rows ($rr_rows -join "`n") -FreezeRows 4

# ===================================================================
# SHEET 8 -- Changelog
# ===================================================================
$cl_rows = @()
$cl_rows += Row 1 @(@{V='Changelog'; S=27}) 28
$cl_rows += Row 2 @()
$cl_rows += Row 3 @(@{V='Version'; S=1}, @{V='Date'; S=1}, @{V='Change'; S=1}, @{V='Author'; S=1})
$cl = @(
    @('1.0.0','2026-05-26','Initial release. 20-control catalog, frequency tier reference, maturity model with per-family scoring, POA&M register, evidence sources pipeline catalog, strategy summary.','ConMon Program Director')
)
$rn = 4
foreach ($c in $cl) {
    $cl_rows += Row $rn @(@{V=$c[0]; S=8}, @{V=$c[1]; S=25}, @{V=$c[2]; S=11}, @{V=$c[3]; S=11})
    $rn++
}
$cl_cols = '<cols><col min="1" max="1" width="10"/><col min="2" max="2" width="14"/><col min="3" max="3" width="80"/><col min="4" max="4" width="24"/></cols>'
$clSheet = Build-Sheet -Title 'Changelog' -ColsXml $cl_cols -Rows ($cl_rows -join "`n")

# ===================================================================
# ASSEMBLE PACKAGE
# ===================================================================

$Sheets = @(
    @{Name='README';           Xml=$readme},
    @{Name='Strategy';         Xml=$ra},
    @{Name='Controls';         Xml=$cat},
    @{Name='Frequencies';      Xml=$scSheet},
    @{Name='Maturity';         Xml=$trSheet},
    @{Name='POA&M';             Xml=$hmSheet},
    @{Name='Evidence Sources'; Xml=$rrSheet},
    @{Name='Changelog';        Xml=$clSheet}
)

# Build shared strings XML
$sstXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' + "`n" +
          "<sst xmlns=`"http://schemas.openxmlformats.org/spreadsheetml/2006/main`" count=`"$($Script:SST.Count)`" uniqueCount=`"$($Script:SST.Count)`">"
$sb = [System.Text.StringBuilder]::new()
[void]$sb.Append($sstXml)
foreach ($s in $Script:SST) {
    [void]$sb.Append("<si><t xml:space=`"preserve`">$(XmlEsc $s)</t></si>")
}
[void]$sb.Append('</sst>')
$sstXml = $sb.ToString()

# Build workbook.xml
$wbSheets = ''
for ($i = 0; $i -lt $Sheets.Count; $i++) {
    $wbSheets += "<sheet name=`"$(XmlEsc $Sheets[$i].Name)`" sheetId=`"$($i+1)`" r:id=`"rId$($i+1)`"/>"
}
$workbookXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
<sheets>$wbSheets</sheets>
</workbook>
"@

# workbook.xml.rels
$wbRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' + "`n" +
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
for ($i = 0; $i -lt $Sheets.Count; $i++) {
    $wbRels += "<Relationship Id=`"rId$($i+1)`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet`" Target=`"worksheets/sheet$($i+1).xml`"/>"
}
$styleRid = $Sheets.Count + 1
$sstRid = $Sheets.Count + 2
$wbRels += "<Relationship Id=`"rId$styleRid`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles`" Target=`"styles.xml`"/>"
$wbRels += "<Relationship Id=`"rId$sstRid`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/sharedStrings`" Target=`"sharedStrings.xml`"/>"
$wbRels += '</Relationships>'

# [Content_Types].xml
$ct = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' + "`n" +
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">' +
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>' +
      '<Default Extension="xml" ContentType="application/xml"/>' +
      '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
for ($i = 0; $i -lt $Sheets.Count; $i++) {
    $ct += "<Override PartName=`"/xl/worksheets/sheet$($i+1).xml`" ContentType=`"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml`"/>"
}
$ct += '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
$ct += '<Override PartName="/xl/sharedStrings.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sharedStrings+xml"/>'
$ct += '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>'
$ct += '<Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>'
$ct += '</Types>'

# _rels/.rels
$rootRels = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>
<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>
</Relationships>
'@

# docProps
$now = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ')
$coreXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
<dc:title>Cybersecurity Risk Metrics Workbook</dc:title>
<dc:creator>Cybersecurity Risk Metrics Program</dc:creator>
<cp:lastModifiedBy>Cybersecurity Risk Metrics Program</cp:lastModifiedBy>
<dcterms:created xsi:type="dcterms:W3CDTF">$now</dcterms:created>
<dcterms:modified xsi:type="dcterms:W3CDTF">$now</dcterms:modified>
</cp:coreProperties>
"@

$appXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">
<Application>Cybersecurity Risk Metrics Program -- build-workbook.ps1</Application>
<DocSecurity>0</DocSecurity>
<ScaleCrop>false</ScaleCrop>
<LinksUpToDate>false</LinksUpToDate>
<SharedDoc>false</SharedDoc>
<HyperlinksChanged>false</HyperlinksChanged>
<AppVersion>1.0</AppVersion>
</Properties>
'@

# ---------- assemble package as a ZipArchive with OOXML-compliant forward-slash entry names ----------
# OOXML spec requires forward slashes in part names; do not use CreateFromDirectory because it emits backslashes on Windows.

if (Test-Path $OutPath) { Remove-Item $OutPath -Force }

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$out = [System.IO.File]::Open($OutPath, [System.IO.FileMode]::Create)
try {
    $zip = New-Object System.IO.Compression.ZipArchive($out, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        $entries = @(
            @{Name = '[Content_Types].xml';         Content = $ct},
            @{Name = '_rels/.rels';                 Content = $rootRels},
            @{Name = 'xl/workbook.xml';             Content = $workbookXml},
            @{Name = 'xl/_rels/workbook.xml.rels';  Content = $wbRels},
            @{Name = 'xl/styles.xml';               Content = $STYLES_XML},
            @{Name = 'xl/sharedStrings.xml';        Content = $sstXml},
            @{Name = 'docProps/core.xml';           Content = $coreXml},
            @{Name = 'docProps/app.xml';            Content = $appXml}
        )
        for ($i = 0; $i -lt $Sheets.Count; $i++) {
            $entries += @{Name = "xl/worksheets/sheet$($i+1).xml"; Content = $Sheets[$i].Xml}
        }
        foreach ($e in $entries) {
            $entry = $zip.CreateEntry($e.Name, [System.IO.Compression.CompressionLevel]::Optimal)
            $es = $entry.Open()
            try {
                $bytes = $utf8NoBom.GetBytes($e.Content)
                $es.Write($bytes, 0, $bytes.Length)
            } finally { $es.Dispose() }
        }
    } finally { $zip.Dispose() }
} finally { $out.Dispose() }

Write-Host "Wrote $OutPath ($((Get-Item $OutPath).Length) bytes; $($Sheets.Count) sheets; $($Script:SST.Count) shared strings)"
