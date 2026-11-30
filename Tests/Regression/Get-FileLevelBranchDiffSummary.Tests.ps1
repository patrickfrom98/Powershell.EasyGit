BeforeAll {
    . "$PSScriptRoot/../Helpers/New-EasyGitRepository.ps1"
    $script:Repository = New-EasyGitRepository
    $manifest = Resolve-Path -Path "$PSScriptRoot/../../EasyGit/EasyGit.psd1"
    Import-Module -Name $manifest -Force
}

AfterAll {
    if ($script:Repository) {
        Remove-EasyGitRepository -Root $script:Repository.Root
    }
}

Describe 'Get-FileLevelBranchDiffSummary regression' {
    BeforeEach {
        Push-Location -Path $script:Repository.Root
    }

    AfterEach {
        Pop-Location
    }

    It 'reports 0 for an unchanged file and 1 for a changed file' {
        $list = Join-Path $script:Repository.Root 'regression-files.txt'
        [System.IO.File]::WriteAllText($list, "same.txt`n`n  changed.txt  `n")

        $table = Get-FileLevelBranchDiffSummary -Source $script:Repository.Source -Target $script:Repository.Target -FileList $list | Out-String

        $table | Should -Match '(?m)^\s*same\.txt\s+0\s*$'
        $table | Should -Match '(?m)^\s*changed\.txt\s+1\s*$'
    }
}
