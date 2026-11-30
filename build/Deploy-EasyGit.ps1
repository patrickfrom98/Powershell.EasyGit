[CmdletBinding()]
param (
    [string]$PackagePath
)

$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($env:PSGALLERY_API_KEY)) {
    throw 'PSGALLERY_API_KEY is not set. Add it as a GitHub Actions secret before deploying.'
}

$root = (Resolve-Path -Path (Join-Path $PSScriptRoot '..')).Path
if (-not $PackagePath) {
    $PackagePath = Get-ChildItem -Path (Join-Path $root 'artifacts') -Filter '*.nupkg' -File -Recurse |
        Select-Object -First 1 -ExpandProperty FullName
}

if (-not $PackagePath -or -not (Test-Path -Path $PackagePath)) {
    throw 'No nupkg found. Run pwsh -File ./build/Package-EasyGit.ps1 first.'
}

Publish-PSResource -Path $PackagePath -Repository 'PSGallery' -ApiKey $env:PSGALLERY_API_KEY
Write-Output "Published $PackagePath to the PowerShell Gallery."
