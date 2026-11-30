[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [ValidateSet('Unit', 'Integration', 'Contract', 'Regression', 'Security', 'Quality', 'Mutant')]
    [string]$Suite
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -Path (Join-Path $PSScriptRoot '..')).Path

function Invoke-NativeSuite {
    param (
        [Parameter(Mandatory = $true)]
        [string]$Directory
    )

    $scripts = @(Get-ChildItem -Path $Directory -Filter '*.ps1' -File | Sort-Object -Property Name)
    if ($scripts.Count -eq 0) {
        throw "No scripts found in $Directory."
    }

    foreach ($script in $scripts) {
        Write-Output "Running $($script.FullName)"
        & $script.FullName
    }
}

switch ($Suite) {
    'Unit' {
        & "$PSScriptRoot/Invoke-PesterSuite.ps1" -Path (Join-Path $root 'Tests/Unit') -ResultName 'Unit'
    }
    'Regression' {
        & "$PSScriptRoot/Invoke-PesterSuite.ps1" -Path (Join-Path $root 'Tests/Regression') -ResultName 'Regression'
    }
    'Integration' {
        Invoke-NativeSuite -Directory (Join-Path $root 'Tests/Integration')
    }
    'Contract' {
        Invoke-NativeSuite -Directory (Join-Path $root 'Tests/Contract')
    }
    'Security' {
        Invoke-NativeSuite -Directory (Join-Path $root 'Tests/Security')
    }
    'Quality' {
        Invoke-NativeSuite -Directory (Join-Path $root 'Tests/Quality')
    }
    'Mutant' {
        & (Join-Path $root 'Tests/Mutant/Invoke-MutantTests.ps1')
    }
}
