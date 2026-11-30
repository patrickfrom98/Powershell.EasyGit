function Invoke-ScriptAnalyzerGate {
    <#
    .SYNOPSIS
        Fails when PSScriptAnalyzer reports findings for a script.
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter(Mandatory = $true)]
        [string]$Settings
    )

    $analyzer = Get-Module -ListAvailable -Name PSScriptAnalyzer |
        Where-Object -FilterScript { $_.Version -eq [version]'1.23.0' } |
        Select-Object -First 1
    if (-not $analyzer) {
        throw 'PSScriptAnalyzer 1.23.0 is required. Run pwsh -File ./build/Install-TestTools.ps1 -Suite Quality.'
    }

    Import-Module PSScriptAnalyzer -RequiredVersion 1.23.0
    $findings = @(Invoke-ScriptAnalyzer -Path $Path -Settings $Settings)
    if ($findings.Count -gt 0) {
        $report = $findings | ForEach-Object -Process {
            '{0} {1}:{2} {3}' -f $_.RuleName, $_.ScriptPath, $_.Line, $_.Message
        }
        throw ($report -join [Environment]::NewLine)
    }
}
