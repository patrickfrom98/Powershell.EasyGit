# EasyGit

EasyGit compares file contents between two Git branches. `Get-FileLevelBranchDiff` prints the diff for one path. `Get-FileLevelBranchDiffSummary` reads a list of paths and reports whether each one differs. `Different` is `1` when the file differs and `0` when it does not.

## Getting started

You need PowerShell 5.1 or later and Git on your PATH.

```powershell
Import-Module ./EasyGit/EasyGit.psd1

Get-FileLevelBranchDiff -Source feature -Target main -File README.md
```

`Target` is the baseline. `Source` is the branch compared against it. The diff is the change that turns `Target` into `Source`.

For more than one file, put one path per line in `files.txt` in the working directory:

```powershell
Get-FileLevelBranchDiffSummary -Source feature -Target main
```

Pass `-FileList` to use a different list. Blank lines are ignored.

After a gallery release, install the packaged module with:

```powershell
Install-Module EasyGit -Scope CurrentUser
```

Repository: https://github.com/patrickfrom98/EasyGit

## Contribute

Add each public command as its own script under `EasyGit/Public`, named exactly as the function, with comment-based help. `EasyGit/EasyGit.psm1` only loads those scripts.

Install the test tools, then run the checks CI runs:

```powershell
pwsh -File ./build/Install-TestTools.ps1
pwsh -File ./build/Build-EasyGit.ps1
pwsh -File ./build/Invoke-TestSuite.ps1 -Suite Unit
pwsh -File ./build/Invoke-TestSuite.ps1 -Suite Integration
pwsh -File ./build/Invoke-TestSuite.ps1 -Suite Contract
pwsh -File ./build/Invoke-TestSuite.ps1 -Suite Regression
pwsh -File ./build/Invoke-TestSuite.ps1 -Suite Security
pwsh -File ./build/Invoke-TestSuite.ps1 -Suite Quality
pwsh -File ./build/Invoke-TestSuite.ps1 -Suite Mutant
```

`.github/workflows/CI.yml` builds the module, runs those checks, and uploads the module folder as an artifact. `.github/workflows/CD.yml` runs when a GitHub release is published. It packs a `.nupkg` and publishes it to the PowerShell Gallery. Add the gallery key as a repository secret named `PSGALLERY_API_KEY`, and bump `ModuleVersion` in `EasyGit/EasyGit.psd1` before each release.

EasyGit is licensed under the MIT license. See `LICENSE`.
