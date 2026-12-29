#Requires -Version 7.0

[CmdletBinding()]
param(
	[string]$ProjectRoot = "C:\Projects\Destiny2D",

	[string]$AsepritePath = "C:\Program Files\Aseprite\Aseprite.exe",

	[switch]$Force,

	[switch]$SetupOnly
)

$ErrorActionPreference = "Stop"

$SourceRoot = Join-Path $ProjectRoot "assets\source_sheets"
$OutputRoot = Join-Path $ProjectRoot "assets\processed"
$PipelineRoot = Join-Path $ProjectRoot "pipeline"
$LogRoot = Join-Path $PipelineRoot "logs"

$LogFile = Join-Path $LogRoot (
	"asset-pipeline-{0}.log" -f (Get-Date -Format "yyyyMMdd-HHmmss")
)

$SupportedExtensions = @(
	".png",
	".jpg",
	".jpeg",
	".webp",
	".aseprite"
)

$Stats = @{
	Processed = 0
	Skipped   = 0
	Failed    = 0
}

function Write-Log {
	param(
		[string]$Message,
		[string]$Level = "INFO"
	)

	$Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

	$Line = "[$Timestamp] [$Level] $Message"

	Write-Host $Line

	Add-Content -LiteralPath $LogFile -Value $Line
}

function Initialize-Pipeline {

	$Folders = @(
		$SourceRoot,
		$OutputRoot,
		$PipelineRoot,
		$LogRoot
	)

	foreach ($Folder in $Folders) {
		if (-not (Test-Path -LiteralPath $Folder)) {
			New-Item `
				-ItemType Directory `
				-Path $Folder `
				-Force | Out-Null
		}
	}

	Write-Log "Pipeline directories ready."
}

function Test-AssetNeedsProcessing {
	param(
		[string]$Source,
		[string[]]$Outputs
	)

	if ($Force) {
		return $true
	}

	$SourceInfo = Get-Item -LiteralPath $Source

	foreach ($Output in $Outputs) {

		if (-not (Test-Path -LiteralPath $Output)) {
			return $true
		}

		$OutputInfo = Get-Item -LiteralPath $Output

		if ($SourceInfo.LastWriteTimeUtc -gt $OutputInfo.LastWriteTimeUtc) {
			return $true
		}
	}

	return $false
}

function Convert-Image {
	param(
		[string]$Source,
		[string]$Destination
	)

	$PythonCode = @'
import sys
from PIL import Image

source = sys.argv[1]
destination = sys.argv[2]

with Image.open(source) as image:
    image = image.convert("RGBA")
    image.save(destination, "PNG")

print(f"Converted: {source}")
'@

	$Result = & python -c $PythonCode $Source $Destination

	if ($LASTEXITCODE -ne 0) {
		throw "Python image conversion failed: $Source"
	}

	Write-Log ($Result | Out-String).Trim()
}

function Export-Aseprite {
	param(
		[string]$Source,
		[string]$Destination,
		[string]$Metadata
	)

	if (-not (Test-Path -LiteralPath $AsepritePath)) {
		throw "Aseprite executable not found: $AsepritePath"
	}

	& $AsepritePath `
		-b `
		$Source `
		--sheet-type packed `
		--sheet $Destination `
		--data $Metadata `
		--format json-array

	if ($LASTEXITCODE -ne 0) {
		throw "Aseprite export failed: $Source"
	}

	if (-not (
			(Test-Path -LiteralPath $Destination) -and
			(Test-Path -LiteralPath $Metadata)
		)) {
		throw "Aseprite did not generate the expected output files."
	}

	Write-Log "Exported sprite sheet: $Destination"
}

function Process-Asset {
	param(
		[System.IO.FileInfo]$File
	)

	$RelativePath = [System.IO.Path]::GetRelativePath(
		$SourceRoot,
		$File.FullName
	)

	$RelativeDirectory = Split-Path $RelativePath -Parent

	$DestinationDirectory = if ($RelativeDirectory) {
		Join-Path $OutputRoot $RelativeDirectory
	}
	else {
		$OutputRoot
	}

	if (-not (Test-Path -LiteralPath $DestinationDirectory)) {
		New-Item `
			-ItemType Directory `
			-Path $DestinationDirectory `
			-Force | Out-Null
	}

	$BaseName = [System.IO.Path]::GetFileNameWithoutExtension(
		$File.Name
	)

	$Extension = $File.Extension.ToLowerInvariant()

	$Destination = Join-Path $DestinationDirectory (
		"$BaseName.png"
	)

	Write-Log "Processing: $RelativePath"

	switch ($Extension) {

		".aseprite" {

			$Metadata = Join-Path $DestinationDirectory (
				"$BaseName.json"
			)

			if (-not (Test-AssetNeedsProcessing `
						-Source $File.FullName `
						-Outputs @($Destination, $Metadata))) {

				Write-Log "Unchanged: $RelativePath"
				$Stats.Skipped++
				return
			}

			Export-Aseprite `
				-Source $File.FullName `
				-Destination $Destination `
				-Metadata $Metadata
		}

		".png" {

			if (-not (Test-AssetNeedsProcessing `
						-Source $File.FullName `
						-Outputs @($Destination))) {

				Write-Log "Unchanged: $RelativePath"
				$Stats.Skipped++
				return
			}

			Copy-Item `
				-LiteralPath $File.FullName `
				-Destination $Destination `
				-Force
		}

		default {

			if (-not (Test-AssetNeedsProcessing `
						-Source $File.FullName `
						-Outputs @($Destination))) {

				Write-Log "Unchanged: $RelativePath"
				$Stats.Skipped++
				return
			}

			Convert-Image `
				-Source $File.FullName `
				-Destination $Destination
		}
	}

	$Stats.Processed++
}

# --------------------------------------------------
# MAIN
# --------------------------------------------------

Initialize-Pipeline

Write-Log "======================================"
Write-Log "DESTINY 2D ASSET PIPELINE"
Write-Log "======================================"
Write-Log "Project: $ProjectRoot"
Write-Log "Source: $SourceRoot"
Write-Log "Output: $OutputRoot"

if ($SetupOnly) {
	Write-Log "Setup completed."
	return
}

if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
	throw "Python is not available in PATH."
}

$Assets = @(
	Get-ChildItem `
		-LiteralPath $SourceRoot `
		-Recurse `
		-File |
	Where-Object {
		$_.Extension.ToLowerInvariant() -in $SupportedExtensions
	}
)

Write-Log "Found $($Assets.Count) source assets."

$Index = 0

foreach ($Asset in $Assets) {

	$Index++

	Write-Progress `
		-Activity "Processing Destiny2D assets" `
		-Status "$Index of $($Assets.Count)" `
		-PercentComplete (($Index / [Math]::Max(1, $Assets.Count)) * 100)

	try {
		Process-Asset -File $Asset
	}
	catch {
		$Stats.Failed++

		Write-Log `
			-Message "$($Asset.Name): $($_.Exception.Message)" `
			-Level "ERROR"
	}
}

Write-Progress `
	-Activity "Processing Destiny2D assets" `
	-Completed

Write-Log "======================================"
Write-Log "PIPELINE SUMMARY"
Write-Log "======================================"
Write-Log "Processed: $($Stats.Processed)"
Write-Log "Skipped:   $($Stats.Skipped)"
Write-Log "Failed:    $($Stats.Failed)"
Write-Log "Log:       $LogFile"

if ($Stats.Failed -gt 0) {
	throw "Asset pipeline completed with $($Stats.Failed) failures."
}

Write-Log "Pipeline completed successfully."