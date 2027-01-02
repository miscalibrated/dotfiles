# TODO

Repo notes only. Listed in `.chezmoiignore`, so chezmoi doesn't deploy it.

## Windows

- [ ] Check the Windows `.gitconfig` for drift, then run `chezmoi apply` on Windows. Picks up `vscode-color.ps1`, the git clone hook, the mise install script and the `.wslconfig` changes.
- [ ] Run `wsl --shutdown` after that apply to switch to the stock WSL kernel. `uname -r` should show `6.18.58.1-microsoft-standard-WSL2`.

## PowerShell

- [ ] Review the profile (`.chezmoitemplates/profile.ps1`), `PSHelpers/`, `.chezmoitemplates/atuin.profile.ps1`, `run_onchange_Install-DefaultPSResources.ps1`, and `LogLevel: verbose` in `Documents/PowerShell/powershell.config.json`.
- [ ] `pwsh -Command ...` prints `Exception calling "GetHistoryItems"` while loading the profile. Seen with both the Fedora RPM pwsh and mise's pwsh, in non-interactive runs. Source not found yet (not in the dotfiles, oh-my-posh or atuin init scripts, or installed modules).
- [ ] `PSHelpers/` isn't in `.chezmoiignore`, so chezmoi copies it to `~/PSHelpers`. The profile loads it from the source dir. Ignore it and delete `~/PSHelpers`.

## mise

- [ ] Review the tool list. Replace Bitwarden (`bitwarden`, `bitwarden-secrets-manager`) with another secrets tool.
- [x] Install gopass with mise, pinned to major version 1 (`gopass = "1"`).
