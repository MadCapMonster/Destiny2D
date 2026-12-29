#Requires -Version 7.0
[CmdletBinding()]
param(
    [string]$ProjectRoot = 'C:\Projects\Destiny2D',
    [ValidateRange(0,255)][int]$Threshold = 242,
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
$Source = Join-Path $ProjectRoot 'assets\source_sheets'
$Engine = Join-Path $PSScriptRoot 'remove_backgrounds.py'
if (-not (Test-Path -LiteralPath $Source -PathType Container)) { throw "Source folder missing: $Source" }
if (-not (Get-Command python -ErrorAction SilentlyContinue)) { throw 'Python is not in PATH.' }
& python -c 'import PIL; print("Pillow ready")'
if ($LASTEXITCODE -ne 0) { throw 'Install Pillow: python -m pip install Pillow' }
$Arguments = @($Engine, '--root', $Source, '--threshold', "$Threshold")
if ($Apply) { $Arguments += '--apply' }
else { Write-Host 'PREVIEW ONLY. Add -Apply to update PNGs.' -ForegroundColor Yellow }
& python @Arguments
if ($LASTEXITCODE -ne 0) { throw "Background processing failed with exit code $LASTEXITCODE" }
