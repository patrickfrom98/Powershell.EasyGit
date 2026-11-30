$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../Helpers/New-EasyGitRepository.ps1"

$manifest = Resolve-Path -Path "$PSScriptRoot/../../EasyGit/EasyGit.psd1"
Import-Module -Name $manifest -Force

$command = Get-Command -Name Get-FileLevelBranchDiff -ErrorAction SilentlyContinue
if (-not $command -or $command.Source -ne 'EasyGit') {
    throw 'Get-FileLevelBranchDiff is not exported by EasyGit.'
}

$repository = New-EasyGitRepository
try {
    Push-Location -Path $repository.Root
    try {
        $diff = Get-FileLevelBranchDiff -Source $repository.Source -Target $repository.Target -File 'changed.txt' | Out-String
        if ($diff -notmatch '(?m)^-alpha\r?$' -or $diff -notmatch '(?m)^\+beta\r?$') {
            throw "Expected the feature-branch diff of changed.txt. Output:`n$diff"
        }

        $failed = $false
        try {
            Get-FileLevelBranchDiff -Source 'missing-source' -Target 'missing-target' -File 'changed.txt' | Out-Null
        }
        catch {
            $failed = $true
            if ($_.Exception.Message -notlike "Git diff failed for file 'changed.txt' with exit code *") {
                throw
            }
        }

        if (-not $failed) {
            throw 'Expected Get-FileLevelBranchDiff to throw when Git cannot resolve the revisions.'
        }
    }
    finally {
        Pop-Location
    }
}
finally {
    Remove-EasyGitRepository -Root $repository.Root
}
