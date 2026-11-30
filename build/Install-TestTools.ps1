[CmdletBinding()]
param (
    [ValidateSet('All', 'Unit', 'Integration', 'Contract', 'Regression', 'Security', 'Quality', 'Mutant')]
    [string]$Suite = 'All'
)

$ErrorActionPreference = 'Stop'
$ConfirmPreference = 'None'

$modules = @()
if ($Suite -in @('All', 'Unit', 'Regression', 'Mutant')) {
    $modules += @{ Name = 'Pester'; MinimumVersion = '5.5.0'; MaximumVersion = '5.99.99' }
}
if ($Suite -in @('All', 'Security', 'Quality')) {
    $modules += @{ Name = 'PSScriptAnalyzer'; RequiredVersion = '1.23.0' }
}
if ($Suite -in @('All', 'Contract')) {
    $modules += @{ Name = 'powershell-yaml'; MinimumVersion = '0.4.7' }
}
if ($Suite -in @('All', 'Mutant')) {
    $modules += @{ Name = 'PSMutant'; MinimumVersion = '0.9.0' }
}

foreach ($module in $modules) {
    $installed = @(Get-Module -ListAvailable -Name $module.Name) |
        Where-Object -FilterScript {
            if ($module.RequiredVersion) {
                $_.Version -eq [version]$module.RequiredVersion
            }
            else {
                $_.Version -ge [version]$module.MinimumVersion -and
                (-not $module.MaximumVersion -or $_.Version -le [version]$module.MaximumVersion)
            }
        } |
        Sort-Object -Property Version -Descending |
        Select-Object -First 1

    if ($installed) {
        Write-Output "$($module.Name) $($installed.Version) already installed."
        continue
    }

    $install = @{
        Name = $module.Name
        Scope = 'CurrentUser'
        Repository = 'PSGallery'
        Force = $true
        AllowClobber = $true
    }
    if ($module.RequiredVersion) {
        $install.RequiredVersion = $module.RequiredVersion
    }
    else {
        $install.MinimumVersion = $module.MinimumVersion
        if ($module.MaximumVersion) {
            $install.MaximumVersion = $module.MaximumVersion
        }
    }

    Install-Module @install
    Write-Output "Installed $($module.Name)."
}
