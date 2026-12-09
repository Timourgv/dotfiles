# dotfiles

My Windows 11 + PowerShell 7 setup: shell profile, terminal, prompt themes, git config, fastfetch, and package exports. Public pieces only: no credentials, no hostnames, no work data.

## Fresh install (the easy way)

```powershell
# If git is missing on a fresh box:  winget install Git.Git
git clone https://github.com/Timourgv/dotfiles.git
cd dotfiles
.\install.ps1
```

`install.ps1` does everything: installs the core tools (PowerShell 7, Windows Terminal, git, oh-my-posh, zoxide, 7-Zip, fastfetch), imports the winget/Chocolatey/Scoop packages, installs the PowerShell modules, restores all configs, applies the Catppuccin color schemes to Windows Terminal, and installs the CaskaydiaCove Nerd Font. Run it from a **non-elevated** PowerShell; only the Chocolatey steps self-elevate.

Useful switches: `-SkipPackages` (configs only), `-SkipTools`, `-ResetWt` (overwrite existing Terminal settings), `-PromptTheme catppuccin_mocha -WtScheme 'Catppuccin Mocha'`.

## Update this repo after local changes

From a clone of this repo on the machine you changed:

```powershell
.\export.ps1
git diff
git commit -m 'Sync dotfiles'
git push
```

`export.ps1` copies the live profile, git config, fastfetch config, Windows Terminal settings, oh-my-posh themes and the WT scheme installer into the repo, and refreshes the winget/Chocolatey/Scoop exports. Use `-NoExports` to skip the package exports.

## Contents

| File | What it is | Restore target |
|---|---|---|
| `$profile.ps1` | PowerShell 7 profile: oh-my-posh prompt with hot-swappable `theme` command, PSReadLine + Catppuccin `$PSStyle`, fastfetch on launch, package aliases (`checkup`, `updateall`, `upchoco`, `upwinget`, `upmods`, `wu`), Google Drive helpers (`gup`, `gls`, `gdc`), gaming/Vanguard/hardware helpers, `cmds` cheat sheet | `~\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` |
| `themes/catppuccin_*.omp.json` | Custom minimal Catppuccin prompt themes (latte, frappe, macchiato, mocha) for the `theme` switcher | `~\Documents\PowerShell\themes\` |
| `catppuccin.omp.json` | oh-my-posh fallback theme (profile default when no theme is remembered) | `D:\Backup\catppuccin.omp.json` (path hardcoded in the profile) |
| `install-wt-schemes.ps1` | Adds the Catppuccin (Latte/Frappe/Macchiato/Mocha) + OLED + Dracula-OLED schemes to Windows Terminal; `-Apply "<scheme>"` switches all profiles | run from the repo, also copied to `~\Documents\PowerShell\` |
| `powershell.config.json` | PowerShell execution policy (`RemoteSigned`) | `~\Documents\PowerShell\powershell.config.json` |
| `WindowsTerminal.settings.json` | Windows Terminal: keybindings, CaskaydiaCove Nerd Font Mono, profile defaults | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json` |
| `.gitconfig` | git user (GitHub noreply email), Notepad++ as editor | `~\.gitconfig` |
| `fastfetch.config.jsonc` | fastfetch system-info layout | `~\.config\fastfetch\config.jsonc` |
| `winget.json` | WinGet export | `winget import -i winget.json` |
| `ChocolateyList.config` | Chocolatey export | `choco install ChocolateyList.config -y` |
| `scoop-packages.json` | Scoop export | `scoop import scoop-packages.json` |

## Manual restore (without install.ps1)

```powershell
# from a fresh clone of this repo
$src = (Get-Location).Path

# PowerShell 7
New-Item "$HOME\Documents\PowerShell" -ItemType Directory -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $src '$profile.ps1') "$HOME\Documents\PowerShell\Microsoft.PowerShell_profile.ps1" -Force
Copy-Item "$src\powershell.config.json" "$HOME\Documents\PowerShell\powershell.config.json" -Force

# oh-my-posh themes (custom pack + fallback)
New-Item "$HOME\Documents\PowerShell\themes" -ItemType Directory -Force | Out-Null
Copy-Item "$src\themes\*.omp.json" "$HOME\Documents\PowerShell\themes\" -Force
New-Item "D:\Backup" -ItemType Directory -Force | Out-Null
Copy-Item "$src\catppuccin.omp.json" "D:\Backup\catppuccin.omp.json" -Force

# git
Copy-Item "$src\.gitconfig" "$HOME\.gitconfig" -Force

# Windows Terminal (close all Terminal windows first)
$wt = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
Copy-Item "$src\WindowsTerminal.settings.json" "$wt\settings.json" -Force
& "$src\install-wt-schemes.ps1" -Apply "Catppuccin Frappe"

# fastfetch
New-Item "$HOME\.config\fastfetch" -ItemType Directory -Force | Out-Null
Copy-Item "$src\fastfetch.config.jsonc" "$HOME\.config\fastfetch\config.jsonc" -Force

# packages
winget import -i "$src\winget.json" --accept-package-agreements --accept-source-agreements
choco install "$src\ChocolateyList.config" -y
scoop import "$src\scoop-packages.json"
```

## Notes

- The `.gitconfig` uses the GitHub noreply email (`55139207+Timourgv@users.noreply.github.com`) so commits do not expose a personal address.
- The remembered prompt theme lives in `~\Documents\PowerShell\.posh-theme`; switch with `theme <name>` in PowerShell.
- Profile dependencies (installed by `install.ps1`): PowerShell 7, git, oh-my-posh, fastfetch, zoxide, a Nerd Font (CaskaydiaCove Nerd Font Mono), the Terminal-Icons and Microsoft.WinGet.Client modules, and the scoop/winget/choco package managers.
- The extra themes in `~\Documents\PowerShell\themes` (atomic, jandedobbeleer, dracula, etc.) are stock oh-my-posh themes, re-downloadable with `oh-my-posh`; only the `catppuccin_*` ones are custom and stored here.
