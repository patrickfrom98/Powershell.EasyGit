BeforeAll {
    . "$PSScriptRoot/../Helpers/Initialize-FakeGit.ps1"
    Initialize-FakeGit
    $manifest = Resolve-Path -Path "$PSScriptRoot/../../EasyGit/EasyGit.psd1"
    Import-Module -Name $manifest -Force
}

AfterAll {
    Stop-FakeGit
}

Describe 'Get-FileLevelBranchDiff' {
    BeforeEach {
        Clear-FakeGitCalls
        Clear-FakeGitResults
    }

    It 'has comment-based help for Get-Help' {
        $help = Get-Help -Name Get-FileLevelBranchDiff
        $help.Synopsis | Should -Match 'Git diff of one file'
        $help.Description | Should -Not -BeNullOrEmpty
        @($help.Examples.Example).Count | Should -BeGreaterOrEqual 1
        @($help.Parameters.Parameter).Name | Should -Contain 'Source'
        @($help.Parameters.Parameter).Name | Should -Contain 'Target'
        @($help.Parameters.Parameter).Name | Should -Contain 'File'
    }

    It 'requires Source, Target, and File' {
        $command = Get-Command -Name Get-FileLevelBranchDiff
        foreach ($name in @('Source', 'Target', 'File')) {
            $attribute = $command.Parameters[$name].Attributes |
                Where-Object -FilterScript { $_ -is [System.Management.Automation.ParameterAttribute] } |
                Select-Object -First 1
            $attribute.Mandatory | Should -BeTrue
        }
    }

    It 'returns git stdout when git exits 0' {
        Set-FakeGitResult -File 'a.txt' -ExitCode 0 -Output 'diff-line'
        $result = Get-FileLevelBranchDiff -Source 'feature' -Target 'main' -File 'a.txt'
        $result | Should -Be 'diff-line'
    }

    It 'returns nothing when the file is identical and git exits 0' {
        Set-FakeGitResult -File 'a.txt' -ExitCode 0 -Output ''
        $result = Get-FileLevelBranchDiff -Source 'feature' -Target 'main' -File 'a.txt'
        $result | Should -BeNullOrEmpty
    }

    It 'passes Target, then Source, then the file to git diff' {
        Set-FakeGitResult -File 'a.txt' -ExitCode 0 -Output 'diff-line'
        Get-FileLevelBranchDiff -Source 'feature' -Target 'main' -File 'a.txt' | Out-Null
        ((Get-FakeGitCalls)[0] -join ' ') | Should -Be 'diff main feature -- a.txt'
    }

    It 'throws when git exits 1' {
        Set-FakeGitResult -File 'a.txt' -ExitCode 1 -Output ''
        { Get-FileLevelBranchDiff -Source 'feature' -Target 'main' -File 'a.txt' } |
            Should -Throw "Git diff failed for file 'a.txt' with exit code 1."
    }

    It 'throws when git exits 2' {
        Set-FakeGitResult -File 'a.txt' -ExitCode 2 -Output ''
        { Get-FileLevelBranchDiff -Source 'feature' -Target 'main' -File 'a.txt' } |
            Should -Throw "Git diff failed for file 'a.txt' with exit code 2."
    }
}
