function New-EasyGitRepository {
    <#
    .SYNOPSIS
        Creates a temporary repository with a known file difference.
    .DESCRIPTION
        The main branch contains same.txt ("same") and changed.txt ("alpha").
        The feature branch changes changed.txt to "beta".
    #>
    [CmdletBinding()]
    param()

    $root = Join-Path ([System.IO.Path]::GetTempPath()) ("easygit-" + [guid]::NewGuid().ToString('n'))
    New-Item -ItemType Directory -Path $root | Out-Null

    $utf8 = [System.Text.UTF8Encoding]::new($false)
    [System.IO.File]::WriteAllText((Join-Path $root 'same.txt'), "same`n", $utf8)
    [System.IO.File]::WriteAllText((Join-Path $root 'changed.txt'), "alpha`n", $utf8)

    Push-Location -Path $root
    try {
        & git init -b main
        if ($LASTEXITCODE -ne 0) {
            throw "git init failed with exit code $LASTEXITCODE."
        }

        & git add -- same.txt changed.txt
        if ($LASTEXITCODE -ne 0) {
            throw "git add failed with exit code $LASTEXITCODE."
        }

        & git -c user.email=easygit-tests@example.com -c user.name='EasyGit Tests' -c commit.gpgsign=false commit -m 'base'
        if ($LASTEXITCODE -ne 0) {
            throw "git commit failed with exit code $LASTEXITCODE."
        }

        & git checkout -b feature
        if ($LASTEXITCODE -ne 0) {
            throw "git checkout failed with exit code $LASTEXITCODE."
        }

        [System.IO.File]::WriteAllText((Join-Path $root 'changed.txt'), "beta`n", $utf8)
        & git add -- changed.txt
        if ($LASTEXITCODE -ne 0) {
            throw "git add failed with exit code $LASTEXITCODE."
        }

        & git -c user.email=easygit-tests@example.com -c user.name='EasyGit Tests' -c commit.gpgsign=false commit -m 'change'
        if ($LASTEXITCODE -ne 0) {
            throw "git commit failed with exit code $LASTEXITCODE."
        }

        & git checkout main
        if ($LASTEXITCODE -ne 0) {
            throw "git checkout main failed with exit code $LASTEXITCODE."
        }
    }
    finally {
        Pop-Location
    }

    [PSCustomObject]@{
        Root = $root
        Source = 'feature'
        Target = 'main'
    }
}

function Remove-EasyGitRepository {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$Root
    )

    if (Test-Path -Path $Root) {
        Remove-Item -Path $Root -Recurse -Force
    }
}
