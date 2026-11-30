[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -Path (Join-Path $PSScriptRoot '..')).Path
$artifacts = Join-Path $root 'artifacts'
$feed = Join-Path $artifacts 'packaging-feed'
$repositoryName = 'EasyGitPackaging'
New-Item -ItemType Directory -Force -Path $artifacts | Out-Null

Get-ChildItem -Path $artifacts -Filter '*.nupkg' -File -ErrorAction SilentlyContinue |
    Remove-Item -Force

if (Get-PSResourceRepository -Name $repositoryName -ErrorAction SilentlyContinue) {
    Unregister-PSResourceRepository -Name $repositoryName
}

try {
    New-Item -ItemType Directory -Force -Path $feed | Out-Null
    Register-PSResourceRepository -Name $repositoryName -Uri $feed -Trusted
    Publish-PSResource -Path (Join-Path $root 'EasyGit') -Repository $repositoryName

    $package = Get-ChildItem -Path $feed -Filter '*.nupkg' -File | Select-Object -First 1
    if (-not $package) {
        throw "Publish-PSResource did not write a nupkg to $feed."
    }

    Copy-Item -Path $package.FullName -Destination (Join-Path $artifacts $package.Name)
    Write-Output "Packaged $(Join-Path $artifacts $package.Name)"
}
finally {
    if (Get-PSResourceRepository -Name $repositoryName -ErrorAction SilentlyContinue) {
        Unregister-PSResourceRepository -Name $repositoryName
    }

    if (Test-Path -Path $feed) {
        Remove-Item -Path $feed -Recurse -Force
    }
}
