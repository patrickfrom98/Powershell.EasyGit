[CmdletBinding()]
param (
    [string]$Config
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -Path (Join-Path $PSScriptRoot '../..')).Path

if (-not (Get-Module -ListAvailable -Name Pester) -or -not (Get-Module -ListAvailable -Name PSMutant)) {
    throw 'Pester 5.5+ and PSMutant are required. Run pwsh -File ./build/Install-TestTools.ps1 -Suite Mutant.'
}

Import-Module Pester -MinimumVersion 5.5.0 -MaximumVersion 5.99.99
Import-Module PSMutant
New-Item -ItemType Directory -Force -Path (Join-Path $root 'reports') | Out-Null

if ($Config) {
    $configs = @((Resolve-Path -Path $Config).Path)
}
else {
    $configs = @(Get-ChildItem -Path $PSScriptRoot -Filter '*.psmutant.json' | ForEach-Object -Process { $_.FullName })
}

$failed = $false
foreach ($file in $configs) {
    $result = Invoke-PSMutation -ConfigFile $file -SourceRoot $root
    Write-Output ("{0}% killed {1} of {2} ({3})" -f $result.Score, $result.Killed, $result.Total, $file)
    if ($result.ExitCode -ne 0) {
        $failed = $true
    }
}

if ($failed) {
    exit 1
}
