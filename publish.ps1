# SY forward test: copy the trades file into this repo, commit and push.
# Usage (PowerShell, from the repo folder):
#   .\publish.ps1 -Source "C:\Users\YOU\AppData\Roaming\MetaQuotes\Terminal\<ID>\MQL5\Files\SYSA_trades.csv"
# Find the folder in MT5: File > Open Data Folder > MQL5 > Files.
param(
  [Parameter(Mandatory=$true)][string]$Source,
  [string]$Target = (Join-Path $PSScriptRoot "data\trades.csv")
)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Test-Path $Source)) { throw "Source file not found: $Source" }
if ((Split-Path $Source -Leaf) -ne "SYSA_trades.csv") { throw "Only SYSA_trades.csv may be published. Other EA files hold chat ids and state." }

$new = Get-Content $Source
$old = if (Test-Path $Target) { Get-Content $Target } else { @() }

# Safety checks: same header, never fewer rows, and old rows must be unchanged (history is append-only).
if ($new.Count -eq 0 -or $new[0] -notlike "logged_utc;symbol;range;*") { throw "Header looks wrong. Not publishing." }
if ($old.Count -gt 0) {
  if ($new.Count -lt $old.Count) { throw "New file has fewer rows ($($new.Count)) than the published one ($($old.Count)). Not publishing." }
  for ($i = 0; $i -lt $old.Count; $i++) {
    if ($new[$i] -ne $old[$i]) { throw "Row $($i+1) changed from the published version. Published rows must never be edited. Not publishing." }
  }
}
if ($new.Count -eq $old.Count -and $old.Count -gt 0) { Write-Host "No new rows. Nothing to publish."; exit 0 }

Copy-Item $Source $Target -Force
git add data/trades.csv
$added = if ($old.Count -gt 0) { $new.Count - $old.Count } else { $new.Count - 1 }
git commit -m "Add $added trade row(s), $(Get-Date -Format 'yyyy-MM-dd HH:mm') local"
git push
Write-Host "Published. The page updates within a minute or two."
