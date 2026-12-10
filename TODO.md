# TODO

Repo notes only. Listed in `.chezmoiignore`, so chezmoi doesn't deploy it.

## Windows

- [ ] Check the Windows `.gitconfig` for drift, then run `chezmoi apply` on Windows. Picks up `vscode-color.ps1`, the git clone hook, the mise install script and the `.wslconfig` changes.
- [ ] Run `wsl --shutdown` after that apply to switch to the stock WSL kernel. `uname -r` should show `6.18.58.1-microsoft-standard-WSL2`.

## Git

- [ ] Live `~/.gitconfig` has `gh` credential helper lines (from `gh auth setup-git`) that aren't in `dot_gitconfig`. Add them to the source, calling `gh` from PATH (mise) instead of `/usr/bin/gh`.
- [ ] After that, remove the Fedora `gh` and `powershell` RPMs (`/usr/bin/gh`, `/usr/sbin/pwsh`). mise provides both.

## Shell

- [ ] `.bashrc` runs `atuin login` and `atuin sync` on every shell start when `ATUIN_USERNAME`, `ATUIN_PW` and `ATUIN_KEY` are set. Likely related to the atuin login problem.
- [ ] `.bashrc` runs `gh auth login --with-token` on every shell start, and only sets the `gh copilot` aliases in the shell that installed the extension. `gh-copilot` has been replaced by GitHub's Copilot CLI.
- [ ] Mise install script: print "open a new shell to pick up the tools" after a first-time install.
- [ ] Review `dot_bash_aliases`, `dot_bash_functions`, `dot_bash_completion`.

## PowerShell

- [ ] Review the profile (`.chezmoitemplates/profile.ps1`), `PSHelpers/`, `.chezmoitemplates/atuin.profile.ps1`, `run_onchange_Install-DefaultPSResources.ps1`, and `LogLevel: verbose` in `Documents/PowerShell/powershell.config.json`.
- [ ] `pwsh -Command ...` prints `Exception calling "GetHistoryItems"` while loading the profile. Seen with both the Fedora RPM pwsh and mise's pwsh, in non-interactive runs. Source not found yet (not in the dotfiles, oh-my-posh or atuin init scripts, or installed modules).
- [ ] `PSHelpers/` isn't in `.chezmoiignore`, so chezmoi copies it to `~/PSHelpers`. The profile loads it from the source dir. Ignore it and delete `~/PSHelpers`.

## chezmoi

- [ ] `chezmoi diff` fails with `fatal: difftool requires worktree or --no-index`, caused by the `[diff]` git difftool config in `.chezmoi.toml.tmpl`.
- [ ] Review `install.sh`.
- [ ] Rename `dot_docker` to `private_dot_docker` so `~/.docker` is `0700`. `config.json` stores registry logins under `auths` when no credential helper handles them.
- [ ] Delete the leftover `~/.wslconfig` in the Linux home. `.wslconfig` is now ignored on Linux, and nothing reads it there.

## VS Code

- [ ] `dotfiles.repository` in `.chezmoitemplates/vscode.settings.json` is `connorcarnes/dotfiles`, but this repo's remote is `github.com/miscalibrated/dotfiles`.
- [ ] Review `.chezmoitemplates/vscode.settings.json` and `.chezmoitemplates/vscode.keybindings.json`.
- [ ] Run `vscode-color` once in each existing repo. New clones get it from the git hook.

## mise

- [ ] Review the tool list. Replace Bitwarden (`bitwarden`, `bitwarden-secrets-manager`) with another secrets tool.
