@{
    # Name
    RootModule = 'EasyGit.psm1'

    # Version
    ModuleVersion = '1.0.0'

    # Author
    Author = 'Patrick Thompson'

    # Description
    Description = 'Compares file contents between two Git branches. Requires Git on PATH. No PowerShell module dependencies.'

    # Dependencies
    RequiredModules = @()

    # PowerShell compatibility
    PowerShellVersion = '5.1'
    CompatiblePSEditions = @('Desktop', 'Core')

    # Repository and license
    PrivateData = @{
        PSData = @{
            ProjectUri = 'https://github.com/patrickfrom98/EasyGit'
            LicenseUri = 'https://opensource.org/licenses/MIT'
        }
    }

    # Commands exported by the module
    FunctionsToExport = @(
        'Get-FileLevelBranchDiff'
        'Get-FileLevelBranchDiffSummary'
    )
    CmdletsToExport = @()
    VariablesToExport = @()
    AliasesToExport = @()

    # Required to publish to the PowerShell Gallery.
    GUID = '0b7184cd-b263-4cdb-9788-54665cf25c63'
}
