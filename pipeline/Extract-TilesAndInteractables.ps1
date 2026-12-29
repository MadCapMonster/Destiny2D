#Requires -Version 7.0
[CmdletBinding()]
param(
 [string]$ProjectRoot = 'C:\Projects\Destiny2D',
 [ValidateRange(0,255)][int]$Threshold = 242,
 [ValidateRange(1,1000000)][int]$MinArea = 150,
 [switch]$PreviewOnly
)
$ErrorActionPreference='Stop'
if (-not (Test-Path -LiteralPath $ProjectRoot -PathType Container)) { throw "Missing project: $ProjectRoot" }
& python -c 'import PIL'
if ($LASTEXITCODE -ne 0) { throw 'Python/Pillow missing. Run: python -m pip install Pillow' }
$engine=Join-Path $PSScriptRoot 'extract_atlases.py'
$arglist=@($engine,'--project',$ProjectRoot,'--threshold',"$Threshold",'--min-area',"$MinArea")
if ($PreviewOnly) {$arglist+='--preview-only'}
& python @arglist
if ($LASTEXITCODE -ne 0) {throw "Extractor exited with $LASTEXITCODE"}
