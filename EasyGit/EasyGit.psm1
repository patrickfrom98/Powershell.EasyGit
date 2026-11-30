$publicFunctions = Get-ChildItem "$PSScriptRoot/Public/*.ps1"

foreach ($file in $publicFunctions) {
    . $file.FullName
}
