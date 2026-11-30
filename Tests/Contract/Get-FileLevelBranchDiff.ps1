$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../Helpers/Test-CommandContract.ps1"
Test-CommandContract -Path "$PSScriptRoot/Get-FileLevelBranchDiff.contract.yaml"
