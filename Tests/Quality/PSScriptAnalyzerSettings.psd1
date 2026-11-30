@{
    IncludeRules = @(
        'PSUseApprovedVerbs'
        'PSProvideCommentHelp'
        'PSAvoidUsingCmdletAliases'
        'PSUseDeclaredVarsMoreThanAssignments'
        'PSUseSingularNouns'
        'PSReservedCmdletChar'
        'PSReservedParams'
        'PSAvoidUsingPositionalParameters'
        'PSUseConsistentIndentation'
        'PSUseConsistentWhitespace'
        'PSAvoidTrailingWhitespace'
        'PSUseShouldProcessForStateChangingFunctions'
        'PSPossibleIncorrectComparisonWithNull'
        'PSUseCompatibleSyntax'
        'PSAvoidUsingEmptyCatchBlock'
    )
    Rules = @{
        PSUseConsistentIndentation = @{
            Enable = $true
            IndentationSize = 4
            Kind = 'space'
        }
        PSUseCompatibleSyntax = @{
            Enable = $true
            TargetVersions = @(
                '5.1'
                '7.0'
            )
        }
    }
    Severity = @(
        'Error'
        'Warning'
        'Information'
    )
}
