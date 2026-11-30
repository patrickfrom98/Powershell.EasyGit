function Get-FileLevelBranchDiff {
    <#
    .SYNOPSIS
        Shows the Git diff of one file between two branches.
    .DESCRIPTION
        Runs git diff for a single path. Target is the baseline branch and
        Source is the branch compared against it, so the diff is the change
        that turns Target into Source.

        Git writes the diff to the output stream. A non-zero Git exit code
        means the diff could not be produced, and this command throws.
        Content differences themselves are a successful diff: Git exits 0
        and prints the patch.
    .PARAMETER Source
        Branch, tag, or commit to compare against Target.
    .PARAMETER Target
        Baseline branch, tag, or commit.
    .PARAMETER File
        Path of the file to diff, relative to the Git repository.
    .EXAMPLE
        Get-FileLevelBranchDiff -Source feature -Target main -File README.md

        Prints the diff that turns main's README.md into the feature branch copy.
    .INPUTS
        None.
    .OUTPUTS
        System.String. Lines written by git diff.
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

        [Parameter(Mandatory = $true)]
        [string]$File
    )

    git diff $Target $Source -- $File

    if ($LASTEXITCODE -ne 0) {
        throw "Git diff failed for file '$File' with exit code $LASTEXITCODE."
    }
}
