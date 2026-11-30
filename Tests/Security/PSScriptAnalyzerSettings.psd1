@{
    IncludeRules = @(
        'PSAvoidUsingPlainTextForPassword'
        'PSAvoidUsingConvertToSecureStringWithPlainText'
        'PSAvoidUsingUserNameAndPasswordParams'
        'PSAvoidUsingInvokeExpression'
        'PSAvoidUsingBrokenHashAlgorithms'
        'PSAvoidUsingAllowUnencryptedAuthentication'
        'PSAvoidUsingComputerNameHardcoded'
    )
    Severity = @(
        'Error'
        'Warning'
        'Information'
    )
}
