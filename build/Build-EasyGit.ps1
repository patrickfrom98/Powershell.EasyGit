[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -Path (Join-Path $PSScriptRoot '..')).Path
$moduleRoot = Join-Path $root 'EasyGit'
$manifestPath = Join-Path $moduleRoot 'EasyGit.psd1'

function Assert-ScriptParses {
    param (
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    $tokens = $null
    $parseErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($Path, [ref]$tokens, [ref]$parseErrors)
    if ($parseErrors.Count -gt 0) {
        $details = $parseErrors | ForEach-Object -Process {
            '{0}:{1} {2}' -f $_.Extent.File, $_.Extent.StartLineNumber, $_.Message
        }
        throw ($details -join [Environment]::NewLine)
    }
}

$scripts = @(Get-ChildItem -Path $root -Recurse -Filter '*.ps1' -File | Where-Object -FilterScript { $_.FullName -notmatch '[\\/]artifacts[\\/]' })
foreach ($script in $scripts) {
    Assert-ScriptParses -Path $script.FullName
}
Assert-ScriptParses -Path (Join-Path $moduleRoot 'EasyGit.psm1')

$publicFiles = @(Get-ChildItem -Path (Join-Path $moduleRoot 'Public') -Filter '*.ps1' -File)
foreach ($file in $publicFiles) {
    $tokens = $null
    $parseErrors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$parseErrors)
    $functions = @(
        $ast.FindAll({ param ($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true) |
            ForEach-Object -Process { $_.Name }
    )
    if ($functions -notcontains $file.BaseName) {
        throw "Public script $($file.Name) must define a function named $($file.BaseName)."
    }
}

$manifestInfo = Test-ModuleManifest -Path $manifestPath -ErrorAction Stop
$exported = @($manifestInfo.ExportedFunctions.Keys | Sort-Object)
$expected = @('Get-FileLevelBranchDiff', 'Get-FileLevelBranchDiffSummary')
if (($exported -join ',') -ne (($expected | Sort-Object) -join ',')) {
    throw "Exported functions are '$($exported -join ', ')'. Expected '$($expected -join ', ')'."
}

$artifacts = Join-Path $root 'artifacts'
$destination = Join-Path $artifacts 'EasyGit'
if (Test-Path -Path $destination) {
    Remove-Item -Path $destination -Recurse -Force
}

New-Item -ItemType Directory -Path (Join-Path $destination 'Public') -Force | Out-Null
Copy-Item -Path $manifestPath -Destination $destination
Copy-Item -Path (Join-Path $moduleRoot 'EasyGit.psm1') -Destination $destination
Copy-Item -Path (Join-Path $moduleRoot 'Public/*.ps1') -Destination (Join-Path $destination 'Public')

$staged = Test-ModuleManifest -Path (Join-Path $destination 'EasyGit.psd1') -ErrorAction Stop
if (@($staged.ExportedFunctions.Keys).Count -ne $expected.Count) {
    throw 'The staged module does not export the expected commands.'
}

Write-Output "Built $destination"
