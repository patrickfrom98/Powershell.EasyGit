$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../Helpers/New-EasyGitRepository.ps1"

$manifest = Resolve-Path -Path "$PSScriptRoot/../../EasyGit/EasyGit.psd1"
Import-Module -Name $manifest -Force

$command = Get-Command -Name Get-FileLevelBranchDiffSummary -ErrorAction SilentlyContinue
if (-not $command -or $command.Source -ne 'EasyGit') {
    throw 'Get-FileLevelBranchDiffSummary is not exported by EasyGit.'
}

$repository = New-EasyGitRepository
$empty = Join-Path ([System.IO.Path]::GetTempPath()) ("easygit-empty-" + [guid]::NewGuid().ToString('n'))
New-Item -ItemType Directory -Path $empty | Out-Null
try {
    $list = Join-Path $repository.Root 'files.txt'
    [System.IO.File]::WriteAllText($list, "same.txt`n`nchanged.txt`n")

    Push-Location -Path $repository.Root
    try {
        $table = Get-FileLevelBranchDiffSummary -Source $repository.Source -Target $repository.Target | Out-String
        if ($table -notmatch '(?m)^\s*same\.txt\s+0\s*$' -or $table -notmatch '(?m)^\s*changed\.txt\s+1\s*$') {
            throw "Expected files.txt in the working directory to drive the summary. Output:`n$table"
        }
    }
    finally {
        Pop-Location
    }

    Push-Location -Path $empty
    try {
        $failed = $false
        try {
            Get-FileLevelBranchDiffSummary -Source 'feature' -Target 'main' | Out-Null
        }
        catch {
            $failed = $true
            $expectedList = Join-Path (Get-Location) 'files.txt'
            if ($_.Exception.Message -ne "File list not found: $expectedList") {
                throw
            }
        }

        if (-not $failed) {
            throw 'Expected Get-FileLevelBranchDiffSummary to throw when files.txt is missing.'
        }
    }
    finally {
        Pop-Location
    }
}
finally {
    Remove-EasyGitRepository -Root $repository.Root
    Remove-Item -Path $empty -Recurse -Force
}
