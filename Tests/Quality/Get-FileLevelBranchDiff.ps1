$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../Helpers/Invoke-ScriptAnalyzerGate.ps1"
Invoke-ScriptAnalyzerGate -Path "$PSScriptRoot/../../EasyGit/Public/Get-FileLevelBranchDiff.ps1" -Settings "$PSScriptRoot/PSScriptAnalyzerSettings.psd1"
