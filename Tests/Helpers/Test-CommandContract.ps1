function Test-CommandContract {
    <#
    .SYNOPSIS
        Checks an exported command against a YAML contract.
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    if (-not (Get-Module -ListAvailable -Name powershell-yaml)) {
        throw 'powershell-yaml is required. Run pwsh -File ./build/Install-TestTools.ps1 -Suite Contract.'
    }

    Import-Module powershell-yaml
    $contract = ConvertFrom-Yaml -Yaml (Get-Content -Path $Path -Raw)
    $commandName = [string](Get-ContractValue -Object $contract -Name 'command')
    $moduleName = [string](Get-ContractValue -Object $contract -Name 'module')

    $moduleManifest = Resolve-Path -Path (Join-Path $PSScriptRoot '../../EasyGit/EasyGit.psd1')
    Import-Module -Name $moduleManifest -Force

    $command = Get-Command -Name $commandName -ErrorAction SilentlyContinue
    if (-not $command -or $command.Source -ne $moduleName) {
        throw "Contract failed: command '$commandName' is not exported by $moduleName."
    }

    $common = @(
        [System.Management.Automation.PSCmdlet]::CommonParameters
        [System.Management.Automation.PSCmdlet]::OptionalCommonParameters
    )
    $declared = @(
        $command.Parameters.Keys |
            Where-Object -FilterScript { $_ -notin $common }
    )
    $expectedParameters = @(Get-ContractValue -Object $contract -Name 'parameters')
    $expectedNames = @(
        $expectedParameters |
            ForEach-Object -Process { [string](Get-ContractValue -Object $_ -Name 'name') }
    )

    $missing = @($expectedNames | Where-Object -FilterScript { $_ -notin $declared })
    $extra = @($declared | Where-Object -FilterScript { $_ -notin $expectedNames })
    if ($missing.Count -gt 0 -or $extra.Count -gt 0) {
        throw "Contract failed: $commandName parameters differ. Missing: $($missing -join ', '). Extra: $($extra -join ', ')."
    }

    foreach ($expected in $expectedParameters) {
        $name = [string](Get-ContractValue -Object $expected -Name 'name')
        $actual = $command.Parameters[$name]
        $actualType = $actual.ParameterType.Name
        $expectedType = [string](Get-ContractValue -Object $expected -Name 'type')
        if ($actualType -ne $expectedType) {
            throw "Contract failed: $commandName -$name type is $actualType, contract requires $expectedType."
        }

        $parameterAttribute = $actual.Attributes |
            Where-Object -FilterScript { $_ -is [System.Management.Automation.ParameterAttribute] } |
            Select-Object -First 1
        $actualMandatory = [bool]$parameterAttribute.Mandatory
        $expectedMandatory = ConvertTo-ContractBoolean -Value (Get-ContractValue -Object $expected -Name 'mandatory')
        if ($actualMandatory -ne $expectedMandatory) {
            throw "Contract failed: $commandName -$name mandatory is $actualMandatory, contract requires $expectedMandatory."
        }
    }
}

function Get-ContractValue {
    param (
        $Object,
        [string]$Name
    )

    if ($Object -is [System.Collections.IDictionary]) {
        foreach ($key in $Object.Keys) {
            if ([string]$key -eq $Name) {
                return $Object[$key]
            }
        }
    }

    $property = $Object.PSObject.Properties[$Name]
    if ($property) {
        return $property.Value
    }

    return $null
}

function ConvertTo-ContractBoolean {
    param ($Value)

    if ($Value -is [bool]) {
        return $Value
    }

    return [System.Convert]::ToBoolean([string]$Value)
}
