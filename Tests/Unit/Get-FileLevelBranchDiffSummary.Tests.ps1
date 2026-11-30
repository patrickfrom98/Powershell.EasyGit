BeforeAll {
    . "$PSScriptRoot/../Helpers/Initialize-FakeGit.ps1"
    Initialize-FakeGit
    $manifest = Resolve-Path -Path "$PSScriptRoot/../../EasyGit/EasyGit.psd1"
    Import-Module -Name $manifest -Force

    function New-TemporaryDirectory {
        $directory = Join-Path ([System.IO.Path]::GetTempPath()) ("easygit-list-" + [guid]::NewGuid().ToString('n'))
        New-Item -ItemType Directory -Path $directory | Out-Null
        return $directory
    }
}

AfterAll {
    Stop-FakeGit
}

Describe 'Get-FileLevelBranchDiffSummary' {
    BeforeEach {
        Clear-FakeGitCalls
        Clear-FakeGitResults
    }

    It 'has comment-based help for Get-Help' {
        $help = Get-Help -Name Get-FileLevelBranchDiffSummary
        $help.Synopsis | Should -Match 'whether each file in a list differs'
        $help.Description | Should -Not -BeNullOrEmpty
        @($help.Examples.Example).Count | Should -BeGreaterOrEqual 1
        @($help.Parameters.Parameter).Name | Should -Contain 'Source'
        @($help.Parameters.Parameter).Name | Should -Contain 'Target'
        @($help.Parameters.Parameter).Name | Should -Contain 'FileList'
    }

    It 'requires Source and Target' {
        $command = Get-Command -Name Get-FileLevelBranchDiffSummary
        foreach ($name in @('Source', 'Target')) {
            $attribute = $command.Parameters[$name].Attributes |
                Where-Object -FilterScript { $_ -is [System.Management.Automation.ParameterAttribute] } |
                Select-Object -First 1
            $attribute.Mandatory | Should -BeTrue
        }

        $fileList = $command.Parameters['FileList'].Attributes |
            Where-Object -FilterScript { $_ -is [System.Management.Automation.ParameterAttribute] } |
            Select-Object -First 1
        $fileList.Mandatory | Should -BeFalse
    }

    It 'throws when the file list does not exist' {
        $missing = Join-Path ([System.IO.Path]::GetTempPath()) ("missing-" + [guid]::NewGuid().ToString('n') + '.txt')
        { Get-FileLevelBranchDiffSummary -Source 'feature' -Target 'main' -FileList $missing } |
            Should -Throw "File list not found: $missing"
        (Get-FakeGitCalls).Count | Should -Be 0
    }

    It 'ignores blank lines and trims names' {
        $directory = New-TemporaryDirectory
        try {
            $list = Join-Path $directory 'custom.txt'
            [System.IO.File]::WriteAllText($list, "`n  a.txt  `n   `nb.txt`n")
            Set-FakeGitResult -File 'a.txt' -ExitCode 0
            Set-FakeGitResult -File 'b.txt' -ExitCode 1

            $text = Get-FileLevelBranchDiffSummary -Source 'feature' -Target 'main' -FileList $list | Out-String

            $text | Should -Match '(?m)^\s*a\.txt\s+0\s*$'
            $text | Should -Match '(?m)^\s*b\.txt\s+1\s*$'
            $calls = Get-FakeGitCalls
            $calls.Count | Should -Be 2
            ($calls[0] -join ' ') | Should -Be 'diff --quiet main feature -- a.txt'
            ($calls[1] -join ' ') | Should -Be 'diff --quiet main feature -- b.txt'
        }
        finally {
            Remove-Item -Path $directory -Recurse -Force
        }
    }

    It 'reads files.txt from the current location when FileList is omitted' {
        $directory = New-TemporaryDirectory
        try {
            [System.IO.File]::WriteAllText((Join-Path $directory 'files.txt'), "c.txt`n")
            Set-FakeGitResult -File 'c.txt' -ExitCode 0
            Push-Location -Path $directory
            try {
                $text = Get-FileLevelBranchDiffSummary -Source 'feature' -Target 'main' | Out-String
            }
            finally {
                Pop-Location
            }

            $text | Should -Match '(?m)^\s*c\.txt\s+0\s*$'
            ((Get-FakeGitCalls)[0] -join ' ') | Should -Be 'diff --quiet main feature -- c.txt'
        }
        finally {
            Remove-Item -Path $directory -Recurse -Force
        }
    }

    It 'throws when git exits with a code other than 0 or 1' {
        $directory = New-TemporaryDirectory
        try {
            $list = Join-Path $directory 'files.txt'
            [System.IO.File]::WriteAllText($list, "d.txt`n")
            Set-FakeGitResult -File 'd.txt' -ExitCode 3
            { Get-FileLevelBranchDiffSummary -Source 'feature' -Target 'main' -FileList $list } |
                Should -Throw "Git diff failed for file 'd.txt' with exit code 3."
        }
        finally {
            Remove-Item -Path $directory -Recurse -Force
        }
    }

    It 'prints an empty table when the list has no file names' {
        $directory = New-TemporaryDirectory
        try {
            $list = Join-Path $directory 'files.txt'
            [System.IO.File]::WriteAllText($list, " `n`n")
            $text = Get-FileLevelBranchDiffSummary -Source 'feature' -Target 'main' -FileList $list | Out-String
            $text | Should -Not -Match '(?m)^\s*\S+\s+[01]\s*$'
            (Get-FakeGitCalls).Count | Should -Be 0
        }
        finally {
            Remove-Item -Path $directory -Recurse -Force
        }
    }
}
