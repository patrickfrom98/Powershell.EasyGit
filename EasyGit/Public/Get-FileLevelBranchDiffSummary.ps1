function Get-FileLevelBranchDiffSummary {
    <#
    .SYNOPSIS
        Reports whether each file in a list differs between two branches.
    .DESCRIPTION
        Reads one path per line and runs git diff --quiet for each path.
        Target is the baseline branch and Source is the branch compared
        against it.

        Different is 0 when Git exits 0 (the file is the same) and 1 when
        Git exits 1 (the file differs). Any other exit code means Git could
        not compare that file, and this command throws.

        Blank lines in the list are ignored. Names are trimmed.
    .PARAMETER Source
        Branch, tag, or commit to compare against Target.
    .PARAMETER Target
        Baseline branch, tag, or commit.
    .PARAMETER FileList
        Text file of paths to compare, one per line. Defaults to files.txt
        in the current location.
    .EXAMPLE
        Get-FileLevelBranchDiffSummary -Source feature -Target main

        Reads ./files.txt and prints a table of File and Different.
    .EXAMPLE
        Get-FileLevelBranchDiffSummary -Source feature -Target main -FileList ./changed-files.txt

        Uses an explicit list instead of ./files.txt.
    .INPUTS
        None.
    .OUTPUTS
        A table with columns File and Different. Different is 0 or 1.
    .NOTES
        Git must be installed and available on PATH. Run this command from
        inside the repository, or from a working directory Git can resolve.
    .LINK
        https://github.com/patrickfrom98/EasyGit
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$Source,

        [Parameter(Mandatory = $true)]
        [string]$Target,

        [Parameter(Mandatory = $false)]
        [string]$FileList = (Join-Path -Path (Get-Location) -ChildPath 'files.txt')
    )

    if (-not (Test-Path -Path $FileList)) {
        throw "File list not found: $FileList"
    }

    $files = Get-Content -Path $FileList |
        Where-Object -FilterScript { -not [string]::IsNullOrWhiteSpace($_) } |
        ForEach-Object -Process { $_.Trim() }

    $results = foreach ($file in $files) {
        git diff --quiet $Target $Source -- $file
        $exitCode = $LASTEXITCODE

        if ($exitCode -eq 0) {
            $isDifferent = 0
        }
        elseif ($exitCode -eq 1) {
            $isDifferent = 1
        }
        else {
            throw "Git diff failed for file '$file' with exit code $exitCode."
        }

        [PSCustomObject]@{
            File = $file
            Different = $isDifferent
        }
    }

    $results | Format-Table -AutoSize
}
