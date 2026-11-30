$script:FakeGitRoot = $null
$script:FakeGitLog = $null
$script:FakeGitMap = $null
$script:OriginalPath = $null

function Initialize-FakeGit {
    [CmdletBinding()]
    param()

    if ($script:FakeGitRoot) {
        Clear-FakeGitCalls
        Clear-FakeGitResults
        return
    }

    $script:OriginalPath = $env:PATH
    $script:FakeGitRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("easygit-fake-" + [guid]::NewGuid().ToString('n'))
    New-Item -ItemType Directory -Path $script:FakeGitRoot | Out-Null

    $script:FakeGitLog = Join-Path $script:FakeGitRoot 'calls.log'
    $script:FakeGitMap = Join-Path $script:FakeGitRoot 'map.json'
    $shimPath = Join-Path $script:FakeGitRoot 'git-shim.ps1'
    $utf8 = [System.Text.UTF8Encoding]::new($false)

    $shim = @'
$ErrorActionPreference = 'Stop'
$record = [ordered]@{
    args = @($args)
}
$json = $record | ConvertTo-Json -Compress -Depth 4
[System.IO.File]::AppendAllText($env:EASYGIT_FAKE_LOG, $json + [Environment]::NewLine)

$exitCode = 0
$output = ''
if ($env:EASYGIT_FAKE_MAP -and (Test-Path -Path $env:EASYGIT_FAKE_MAP)) {
    $map = Get-Content -Path $env:EASYGIT_FAKE_MAP -Raw | ConvertFrom-Json
    $file = [string]$args[-1]
    $property = $map.PSObject.Properties[$file]
    if ($property) {
        $exitCode = [int]$property.Value.exit
        $output = [string]$property.Value.output
    }
}

if (-not [string]::IsNullOrEmpty($output)) {
    [Console]::Out.Write($output)
}

exit $exitCode
'@
    [System.IO.File]::WriteAllText($shimPath, $shim.Replace("`r`n", "`n"), $utf8)
    [System.IO.File]::WriteAllText($script:FakeGitLog, '', $utf8)
    [System.IO.File]::WriteAllText($script:FakeGitMap, "{`n}", $utf8)

    $wrapper = "#!/bin/sh`nexec pwsh -NoProfile -File '$shimPath' `"`$@`"`n"
    $wrapperPath = Join-Path $script:FakeGitRoot 'git'
    [System.IO.File]::WriteAllText($wrapperPath, $wrapper, $utf8)
    if (Get-Command -Name chmod -CommandType Application -ErrorAction SilentlyContinue) {
        & chmod +x $wrapperPath
    }

    $cmd = "@echo off`r`npwsh -NoProfile -File `"%~dp0git-shim.ps1`" %*`r`n"
    [System.IO.File]::WriteAllText((Join-Path $script:FakeGitRoot 'git.cmd'), $cmd, $utf8)

    $env:EASYGIT_FAKE_LOG = $script:FakeGitLog
    $env:EASYGIT_FAKE_MAP = $script:FakeGitMap
    $env:PATH = $script:FakeGitRoot + [System.IO.Path]::PathSeparator + $script:OriginalPath
}

function Clear-FakeGitCalls {
    [CmdletBinding()]
    param()

    if ($script:FakeGitLog) {
        [System.IO.File]::WriteAllText($script:FakeGitLog, '')
    }
}

function Clear-FakeGitResults {
    [CmdletBinding()]
    param()

    if ($script:FakeGitMap) {
        [System.IO.File]::WriteAllText($script:FakeGitMap, "{`n}")
    }
}

function Set-FakeGitResult {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$File,

        [Parameter(Mandatory = $true)]
        [int]$ExitCode,

        [string]$Output = ''
    )

    $map = [ordered]@{}
    if (Test-Path -Path $script:FakeGitMap) {
        $existing = Get-Content -Path $script:FakeGitMap -Raw | ConvertFrom-Json
        foreach ($property in $existing.PSObject.Properties) {
            $map[$property.Name] = [ordered]@{
                exit = [int]$property.Value.exit
                output = [string]$property.Value.output
            }
        }
    }

    $map[$File] = [ordered]@{
        exit = $ExitCode
        output = $Output
    }

    $map | ConvertTo-Json -Depth 4 | Set-Content -Path $script:FakeGitMap -Encoding utf8
}

function Get-FakeGitCalls {
    [CmdletBinding()]
    param()

    if (-not (Test-Path -Path $script:FakeGitLog)) {
        return @()
    }

    $lines = @(Get-Content -Path $script:FakeGitLog | Where-Object -FilterScript { -not [string]::IsNullOrWhiteSpace($_) })
    $calls = [System.Collections.Generic.List[string[]]]::new()
    foreach ($line in $lines) {
        $parsed = ConvertFrom-Json -InputObject $line
        $calls.Add([string[]]@($parsed.args))
    }

    # The comma keeps the list intact. Returning it directly would unroll every argument.
    return ,$calls
}

function Stop-FakeGit {
    [CmdletBinding()]
    param()

    if ($script:OriginalPath) {
        $env:PATH = $script:OriginalPath
    }

    Remove-Item -Path Env:EASYGIT_FAKE_LOG -ErrorAction SilentlyContinue
    Remove-Item -Path Env:EASYGIT_FAKE_MAP -ErrorAction SilentlyContinue

    if ($script:FakeGitRoot -and (Test-Path -Path $script:FakeGitRoot)) {
        Remove-Item -Path $script:FakeGitRoot -Recurse -Force
    }

    $script:FakeGitRoot = $null
    $script:FakeGitLog = $null
    $script:FakeGitMap = $null
    $script:OriginalPath = $null
}
