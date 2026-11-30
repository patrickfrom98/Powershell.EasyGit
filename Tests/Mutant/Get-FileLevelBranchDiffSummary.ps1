$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/Invoke-MutantTests.ps1" -Config "$PSScriptRoot/Get-FileLevelBranchDiffSummary.psmutant.json"
