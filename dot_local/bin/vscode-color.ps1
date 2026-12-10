#Requires -Version 7
<#
    .SYNOPSIS
    Set the Peacock color for the current git repo based on its remote.

    .DESCRIPTION
    The color comes from ~/.config/vscode-color/colors if the remote is listed there,
    otherwise from a hash of the remote, so each repo gets a stable color everywhere
    (Windows, WSL, containers). Keep the hash logic in sync with the bash vscode-color.

    .PARAMETER DryRun
    Print the remote and color, change nothing.

    .PARAMETER Force
    Write even if .vscode/settings.json is tracked by the repo.

    .PARAMETER Quiet
    No output unless something goes wrong.
#>
[CmdletBinding()]
param(
    [Alias('n')][switch]$DryRun,
    [Alias('f')][switch]$Force,
    [Alias('q')][switch]$Quiet
)

$ErrorActionPreference = 'Stop'

$top = git rev-parse --show-toplevel 2>$null
if ($LASTEXITCODE -ne 0 -or -not $top) {
    Write-Error 'vscode-color: not in a git repo'
    exit 1
}
Push-Location $top
try {
    # Normalize the remote so ssh and https URLs give the same key:
    # git@github.com:Owner/Repo.git, https://github.com/owner/repo -> github.com/owner/repo
    $url = git remote get-url origin 2>$null
    if ($LASTEXITCODE -eq 0 -and $url) {
        $key = $url.ToLowerInvariant() `
            -replace '/+$' -replace '\.git$' `
            -replace '^[a-z+]+://' -replace '^[^@/]+@' `
            -replace '^([^/:]+):([0-9]+/)?', '$1/'
    }
    else {
        $key = 'local/' + (Split-Path $top -Leaf).ToLowerInvariant()
    }

    $color = $null
    $configHome = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $HOME '.config' }
    $colorsFile = Join-Path $configHome 'vscode-color/colors'
    if (Test-Path $colorsFile) {
        foreach ($line in Get-Content $colorsFile) {
            $fields = -split $line
            if ($fields.Count -ge 2 -and $fields[0] -eq $key) { $color = $fields[1]; break }
        }
    }

    if (-not $color) {
        # hue from the first 8 hex digits of md5(key), fixed saturation and lightness
        $bytes = [System.Security.Cryptography.MD5]::HashData([System.Text.Encoding]::UTF8.GetBytes($key))
        $hex = [System.Convert]::ToHexString($bytes).ToLowerInvariant()
        $h = [System.Convert]::ToUInt32($hex.Substring(0, 8), 16) % 360
        $s = 0.6; $l = 0.45
        $c = (1 - [math]::Abs(2 * $l - 1)) * $s
        $hp = $h / 60
        $x = $c * (1 - [math]::Abs(($hp % 2) - 1))
        $r, $g, $b = switch ($hp) {
            { $_ -lt 1 } { $c, $x, 0; break }
            { $_ -lt 2 } { $x, $c, 0; break }
            { $_ -lt 3 } { 0, $c, $x; break }
            { $_ -lt 4 } { 0, $x, $c; break }
            { $_ -lt 5 } { $x, 0, $c; break }
            default { $c, 0, $x }
        }
        $o = $l - $c / 2
        $color = '#' + (($r, $g, $b | ForEach-Object { '{0:x2}' -f [int][math]::Floor(($_ + $o) * 255 + 0.5) }) -join '')
    }

    if ($DryRun) {
        "$key $color"
        return
    }

    $settings = '.vscode/settings.json'

    git ls-files --error-unmatch $settings *> $null
    if (-not $Force -and $LASTEXITCODE -eq 0) {
        if (-not $Quiet) { "vscode-color: $settings is tracked by this repo, skipping (use -Force to write anyway)" }
        return
    }

    if ((Test-Path $settings) -and (Get-Item $settings).Length -gt 0) {
        $raw = Get-Content $settings -Raw
        # rewriting would drop comments, so a JSONC file is left alone (matches the bash version)
        if ($raw -match '(?m)^\s*//|/\*') {
            Write-Error "vscode-color: $settings has comments, left it unchanged"
            exit 1
        }
        $obj = $raw | ConvertFrom-Json
        $obj | Add-Member -NotePropertyName 'peacock.color' -NotePropertyValue $color -Force
        $obj | Add-Member -NotePropertyName 'peacock.remoteColor' -NotePropertyValue $color -Force
        $obj | ConvertTo-Json -Depth 100 | Set-Content $settings -Encoding utf8NoBOM
    }
    else {
        $null = New-Item -ItemType Directory -Path .vscode -Force
        [ordered]@{ 'peacock.color' = $color; 'peacock.remoteColor' = $color } |
            ConvertTo-Json | Set-Content $settings -Encoding utf8NoBOM
    }

    # keep the file out of git status
    git check-ignore -q $settings
    if ($LASTEXITCODE -ne 0) {
        $exclude = git rev-parse --git-path info/exclude
        $null = New-Item -ItemType Directory -Path (Split-Path $exclude) -Force
        Add-Content -Path $exclude -Value "/$settings"
    }

    if (-not $Quiet) { "$key -> $color" }
}
finally {
    Pop-Location
}
