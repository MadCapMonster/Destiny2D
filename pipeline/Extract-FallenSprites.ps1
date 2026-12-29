#Requires -Version 7.0
[CmdletBinding()]
param(
 [string]$ProjectRoot = 'C:\Projects\Destiny2D',
 [string]$Python = 'python',
 [switch]$Force
)
$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$source = Join-Path $ProjectRoot 'assets\source_sheets\fallen'
$output = Join-Path $ProjectRoot 'assets\processed\enemies\fallen'
$manifest = Join-Path $scriptDir 'fallen_profiles.json'
$processor = Join-Path $scriptDir 'extract_fallen.py'
if (-not (Test-Path (Join-Path $ProjectRoot 'project.godot'))) { throw "Godot project.godot not found at $ProjectRoot. Pass the actual repository root." }
if (-not (Test-Path $source)) { throw "Missing source directory: $source" }
foreach ($name in @('dreg','vandal','captain','shank','servitor')) {
 if (-not (Test-Path (Join-Path $source "$name.png"))) { Write-Warning "Missing: $name.png" }
}
& $Python -c 'import PIL; print("Pillow:", PIL.__version__)'
if ($LASTEXITCODE -ne 0) { throw 'Python Pillow missing. Run: python -m pip install Pillow' }
$argsList = @($processor, '--source', $source, '--output', $output, '--project', $ProjectRoot, '--profiles', $manifest)
if ($Force) { $argsList += '--force' }
& $Python @argsList
if ($LASTEXITCODE -ne 0) { throw 'Sprite extraction failed. See report.json in the output folder.' }
Write-Host "Done. Review $output\review and report.json before using animations." -ForegroundColor Green
