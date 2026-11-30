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

Describe 'Get-FileLevelBranchDiff regression' {
    BeforeEach {
        Push-Location -Path $script:Repository.Root
    }

    AfterEach {
        Pop-Location
    }

    It 'shows the change from alpha on main to beta on feature' {
        $diff = Get-FileLevelBranchDiff -Source $script:Repository.Source -Target $script:Repository.Target -File 'changed.txt' | Out-String
        $diff | Should -Match '(?m)^-alpha\r?$'
        $diff | Should -Match '(?m)^\+beta\r?$'
        $diff | Should -Not -Match '(?m)^-beta\r?$'
        $diff | Should -Not -Match '(?m)^\+alpha\r?$'
    }

    It 'prints no diff when the file is the same on both branches' {
        $diff = Get-FileLevelBranchDiff -Source $script:Repository.Source -Target $script:Repository.Target -File 'same.txt'
        $diff | Should -BeNullOrEmpty
    }
}
