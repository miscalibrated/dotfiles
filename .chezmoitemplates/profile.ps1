<#
    .SYNOPSIS
    Custom PowerShell profile and workstation configuration.

    Author: Connor Carnes

    .NOTES
    There are four default PowerShell profile locations (listed below). Copy the contents of this file to the file located at $Profile.AllUsersAllHosts.
    Create the file if it doesn't exist. For the other locations, confirm the file does not exist or is empty. This will ensure that the profile is loaded from the AllUsersAllHosts location.

    $Profile.AllUsersAllHosts
    $Profile.AllUsersCurrentHost
    $Profile.CurrentUserAllHosts
    $Profile.CurrentUserCurrentHost

    ## Modules
    Install-Module -Name PowerShellGet -Force ; exit
    Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
    Install-Module PSReadLine
    Install-Module PSReadline -AllowPrerelease -Force
    PowerShellGet\Install-Module posh-git -Scope CurrentUser -Force
    Install-Module Microsoft.PowerShell.SecretManagement -Scope CurrentUser -Force
    Install-Module Microsoft.PowerShell.SecretStore -Scope CurrentUser -Force
    Install-Module PSGitHub

    AWS.Tools.Backup
    AWS.Tools.Common
    AWS.Tools.EC2
    AWS.Tools.Installer
    posh-git
    JiraPS
#>



Write-Host 'Loading profile...' -ForegroundColor Cyan
Set-PSResourceRepository -Name PSGallery -Trusted

if ($IsLinux -or $IsMacOS) {
    Write-Verbose 'loading linux/macOS path variables'
    $NixProfiles = '/etc/profile', '~/.profile', '~/.bash_profile', '~/.bashrc', '~/.bash_login', '~/.bash_logout'
    [array]::Reverse($NixProfiles)  # user overrides system
    $NixPathLines = Get-Content $NixProfiles -ErrorAction Ignore | Select-String -Pattern '^\s+PATH='
    $Expressions = @($NixPathLines) -replace '.*PATH\s*=\s*' -replace "^(?<quote>['`"])(.*)(\k<quote>)$", '$1' -split ':' |
        Where-Object { $_ -ne '$PATH' } | Write-Output | Select-Object -Unique
    $PATH = $Expressions | ForEach-Object { $ExecutionContext.InvokeCommand.ExpandString($_) }
    $PATH += $env:PATH -split ':'
    $PATH = $PATH | Select-Object -Unique
    $env:PATH = @($PATH) -ne '' -join ':'
    Remove-Variable PATH, NixProfiles, NixPathLines, Expressions
}

# Activate mise before anything that uses tools it installs (oh-my-posh, atuin, gh, ...).
# Tools are installed by chezmoi (run_onchange_after_install-misetools) when the config changes.
if (Get-Command mise -ErrorAction SilentlyContinue) {
    Write-Verbose 'activating mise'
    mise activate pwsh | Out-String | Invoke-Expression
}

if (Get-Command chezmoi -ErrorAction SilentlyContinue) {
    Write-Verbose 'chezmoi command found, setting CHEZMOI_PATH'
    if (-not $env:CHEZMOI_PATH) {
        [System.Environment]::SetEnvironmentVariable('CHEZMOI_PATH', $(chezmoi source-path))
    }
}

# Module Imports
# $modulesToLoad = @(
#     'posh-git',
#     'Terminal-Icons'
# )
# foreach ($module in $modulesToLoad) {
#     try {
#         Import-Module 'asdf'  -ErrorAction Stop
#     }
#     catch {
#         Write-Error $_
#     }
# }

if (Get-InstalledPSResource -Name 'PSReadLine' -ErrorAction SilentlyContinue) {
    Write-Verbose 'Configuring PSReadLine'
    $Splat = @{
        EditMode            = 'Windows'
        PredictionSource    = 'History'
        Colors              = @{ InlinePrediction = '#2F7004' } # #2F7004 Green
        PredictionViewStyle = 'ListView' # Alternative: InlineView
        MaximumHistoryCount = 10000
        HistorySaveStyle    = 'SaveIncrementally'
    }
    Set-PSReadLineOption @Splat
}

if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    Write-Verbose 'oh-my-posh command found'
    if (Get-Command Install-NerdFont -ErrorAction SilentlyContinue) {
        Write-Verbose 'Installing nerd font'
        Install-NerdFont
    }

    $OMPFilePath = "$HOME\.oh-my-posh\custom.omp.json"
    if (Test-Path $OMPFilePath) {
        Write-Verbose "Found $OMPFilePath, initializing oh-my-posh"
        [System.Environment]::SetEnvironmentVariable('OMP_CONFIG', $OMPFilePath)
        oh-my-posh init pwsh --config  $env:OMP_CONFIG | Invoke-Expression
    }
    else {
        Write-Warning "$env:OMP_CONFIG not found, default theme will be applied"
        oh-my-posh init pwsh | Invoke-Expression
    }
}
else {
    Write-Warning 'oh-my-posh command not found'
}

if (Get-Command atuin -ErrorAction SilentlyContinue) {
    Write-Verbose 'initializing atuin'
    atuin init powershell | Out-String | Invoke-Expression
}

# vscode-color: Peacock color per git remote (on Linux the bash version is on PATH)
$VSCodeColorScript = Join-Path $HOME '.local/bin/vscode-color.ps1'
if ($IsWindows -and (Test-Path $VSCodeColorScript)) {
    Set-Alias -Name vscode-color -Value $VSCodeColorScript
}

if (Test-Path $env:CHEZMOI_PATH -ErrorAction Ignore) {
    Write-Verbose 'Found $($env:CHEZMOI_PATH), creating $ProfileAsyncScriptBlock'
    $ProfileAsyncScriptBlock = {
        . "$ENV:CHEZMOI_PATH/PSHelpers/Misc.ps1"
        . "$ENV:CHEZMOI_PATH/PSHelpers/Install-VSCodeExtension.ps1"
    }
    if (Import-Module ProfileAsync -PassThru -ErrorAction Ignore) {
        Write-Verbose 'Executing Import-ProfileAsync'
        Import-ProfileAsync $ProfileAsyncScriptBlock
    }
    else {
        Write-Verbose 'ProfileAsync module not found.'
        . $ProfileAsyncScriptBlock
    }
}