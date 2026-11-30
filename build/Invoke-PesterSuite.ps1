[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [Parameter(Mandatory = $true)]
    [string]$ResultName
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -Path (Join-Path $PSScriptRoot '..')).Path

if (-not (Get-Module -ListAvailable -Name Pester)) {
    throw 'Pester 5.5+ is required. Run pwsh -File ./build/Install-TestTools.ps1 -Suite Unit.'
}

Import-Module Pester -MinimumVersion 5.5.0 -MaximumVersion 5.99.99

$results = Join-Path $root 'artifacts/test-results'
New-Item -ItemType Directory -Force -Path $results | Out-Null

$configuration = New-PesterConfiguration
$configuration.Run.Path = $Path
$configuration.Run.Exit = $true
$configuration.Run.PassThru = $false
$configuration.Output.Verbosity = 'Detailed'
$configuration.TestResult.Enabled = $true
$configuration.TestResult.OutputFormat = 'NUnitXml'
$configuration.TestResult.OutputPath = Join-Path $results "$ResultName.xml"
Invoke-Pester -Configuration $configuration
