#Requires -Version 7.0
[CmdletBinding()]
param(
 [string]$ProjectRoot='C:\Projects\Destiny2D',
 [ValidateRange(0,255)][int]$Threshold=242,
 [switch]$PreviewOnly
)
$ErrorActionPreference='Stop'
if (-not (Test-Path -LiteralPath $ProjectRoot -PathType Container)) {throw "Project not found: $ProjectRoot"}
& python -c 'import PIL'
if ($LASTEXITCODE -ne 0) {throw 'Install Pillow: python -m pip install Pillow'}
$engine=Join-Path $PSScriptRoot 'process_bosses.py'
$arguments=@($engine,'--project',$ProjectRoot,'--threshold',"$Threshold")
if ($PreviewOnly) {$arguments+='--preview-only'}
& python @arguments
if ($LASTEXITCODE -ne 0) {throw "Boss extraction failed: $LASTEXITCODE"}
