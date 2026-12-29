#Requires -Version 7.0
[CmdletBinding()]
param(
 [string]$ProjectRoot = 'C:\Projects\Destiny2D',
 [ValidateSet('hive','vex','cabal','taken','all')][string]$Faction = 'all',
 [string]$Python = 'python',
 [switch]$PreviewOnly
)
$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$scriptFile = Join-Path $scriptDir 'process_enemy_sheets.py'
$profileFile = Join-Path $scriptDir 'enemy_profiles.json'
if (-not (Test-Path -LiteralPath $scriptFile)) { throw "Missing $scriptFile" }
if (-not (Test-Path -LiteralPath $profileFile)) { throw "Missing $profileFile" }
if (-not (Test-Path -LiteralPath (Join-Path $ProjectRoot 'project.godot'))) { throw "No project.godot in $ProjectRoot. Set -ProjectRoot to your actual Godot project root." }
& $Python -c 'from PIL import Image; print("Pillow ready")'
if ($LASTEXITCODE -ne 0) { throw 'Pillow not installed. Run: python -m pip install Pillow' }
$arguments = @($scriptFile,'--project',$ProjectRoot,'--profiles',$profileFile,'--faction',$Faction)
if ($PreviewOnly) { $arguments += '--preview-only' }
& $Python @arguments
if ($LASTEXITCODE -ne 0) { throw 'Processing reported errors; see report.json in assets/processed/enemies.' }
Write-Host 'Finished. Inspect the review images before using the generated animations.' -ForegroundColor Green
