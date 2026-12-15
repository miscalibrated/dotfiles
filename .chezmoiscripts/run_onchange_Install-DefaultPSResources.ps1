#! /usr/bin/pwsh -NoProfile

<#
.SYNOPSIS
    Installs PowerShell modules.
.DESCRIPTION
    This script is meant to run when an environment is being initialized (e.g. chezmoi init --apply), or if chezmoi apply is run
    and the file contents have changed since the previous run.
.LINK
    https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/
.LINK
    https://www.chezmoi.io/reference/commands/init/
#>

function Install-DefaultPSResources {
    # Microsoft Artifact Registry is a default repository from PSResourceGet v1.3.0-preview1
    # (https://learn.microsoft.com/en-us/powershell/gallery/powershellget/supported-repositories).
    # Versions without Register-PSResourceRepository -MicrosoftArtifactRegistry register it by URI instead;
    # versions with the switch reject registering it by name.
    if (-not (Get-PSResourceRepository -Name MicrosoftArtifactRegistry -ErrorAction SilentlyContinue)) {
        if ((Get-Command Register-PSResourceRepository).Parameters.ContainsKey('MicrosoftArtifactRegistry')) {
            Register-PSResourceRepository -MicrosoftArtifactRegistry
        }
        else {
            Register-PSResourceRepository -Name MicrosoftArtifactRegistry -Uri 'https://mcr.microsoft.com/' -ApiVersion ContainerRegistry -Priority 40 -Trusted
        }
    }
    Set-PSResourceRepository -Name MicrosoftArtifactRegistry -Trusted -Confirm:$false
    Set-PSResourceRepository -Name PSGallery -Trusted -Confirm:$false
    $PSScriptPath = (Get-Item $MyInvocation.ScriptName).FullName
    $Commands = @()
    # PSReadLine and Microsoft.PowerShell.PSResourceGet ship with PowerShell 7, so they aren't listed.
    # Entries without a version install the latest release.
    $PSResources = @{
        'Microsoft.PowerShell.SecretManagement' = @{}
        'Microsoft.PowerShell.SecretStore'      = @{}
        'posh-git'                              = @{}
        'Pester'                                = @{}
        'Terminal-Icons'                        = @{}
        'PSScriptAnalyzer'                      = @{}
        'InvokeBuild'                           = @{}
        'SecretManagement.Warden'               = @{}
        'ProfileAsync'                          = @{}
    }
    if ($IsWindows) {
        $PSResources['Microsoft.WinGet.Configuration'] = @{}
    }
    $ToInstall = $PSResources.Keys |
        Where-Object {
            -not (Get-InstalledPSResource -Name $_ -ErrorAction 'SilentlyContinue') -or
            $PSResources[$_].Reinstall -eq $true
        }
    $ToInstall | ForEach-Object {
        $Name = $_
        $Version = $PSResources[$_].version
        $Reinstall = $PSResources[$_].Reinstall
        $PreRelease = $PSResources[$_].PreRelease
        $Command = "Install-PSResource -Name $Name"
        if ($Version) { $Command += " -Version '$Version'" }
        if ($Reinstall) { $Command += ' -Reinstall' }
        if ($PreRelease) { $Command += ' -Prerelease' }
        #$Commands += "try { $Command -ErrorAction Stop } catch { Write-Error -Message '$Error[] $($PSScriptPath)' }"
        # Install-PSResource doesn't fall back to the next repository when a package isn't found,
        # so try Microsoft Artifact Registry first, then PSGallery.
        $Commands += "try { $Command -Repository MicrosoftArtifactRegistry -ErrorAction Stop } catch { try { $Command -Repository PSGallery -ErrorAction Stop } catch { `$msg = '$($PSScriptPath) ' + `$_ ; Write-Error -Message `$msg} }"
    }
    if (-not $Commands) {
        Write-Verbose 'No modules to install'
    }
    else {
        Write-Verbose "Installing modules: $Commands"
        pwsh -NoProfile -Command ($Commands -join '; ')
    }
}

Install-DefaultPSResources