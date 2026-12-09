# Timour's dotfiles

One-shot setup for a Windows 11 machine: PowerShell 7 profile, oh-my-posh prompt, Windows Terminal with Catppuccin schemes, git config, fastfetch, and the winget/choco/scoop package exports.

```
dotfiles/
├── install.ps1   ← run this on a fresh machine
├── export.ps1   ← run this to sync your live settings back into the repo
├── README.md
├── configs/      ← PowerShell profile, Terminal settings, git, fastfetch...
├── themes/       ← Catppuccin oh-my-posh themes (custom prompt pack)
└── exports/      ← winget / Chocolatey / Scoop package lists
```

## Fresh install (elevated-free, self-elevates for Chocolatey)

```powershell
git clone https://github.com/Timourgv/dotfiles.git
cd dotfiles
.\install.ps1
```

Handy switches:

```powershell
.\install.ps1 -SkipPackages   # configs only, skip package installs
.\install.ps1 -ResetWt        # overwrite existing Windows Terminal settings
.\install.ps1 -PromptTheme catppuccin_mocha -WtScheme 'Catppuccin Mocha'
```

On a brand-new box without git: install "App Installer" from the Microsoft Store (gives you winget), then `winget install Git.Git`, or just download this repo as a ZIP from GitHub.

## Day-to-day: sync your settings into the repo

After changing your profile, Terminal settings, installed apps, ...:

```powershell
cd (git clone path)\dotfiles
.\export.ps1
git diff
git add -A; git commit -m 'Sync dotfiles'; git push
```

## What each file restores

| File | Restore target |
| --- | --- |
| `configs/$profile.ps1` | `~\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` (profile + `cmds` cheat sheet) |
| `configs/powershell.config.json` | `~\Documents\PowerShell\powershell.config.json` (ExecutionPolicy RemoteSigned) |
| `configs/WindowsTerminal.settings.json` | Windows Terminal `settings.json` (kept unless `-ResetWt`; backup made as `.bak`) |
| `configs/install-wt-schemes.ps1` | Windows Terminal Catppuccin color schemes |
| `configs/catppuccin.omp.json` | `D:\Backup\catppuccin.omp.json` (prompt theme fallback) |
| `configs/.gitconfig` | `~\.gitconfig` |
| `configs/fastfetch.config.jsonc` | `~\.config\fastfetch\config.jsonc` |
| `themes/catppuccin_*.omp.json` | `~\Documents\PowerShell\themes\` (prompt theme pack) |
| `exports/winget.json` | `winget import` (apps list) |
| `exports/ChocolateyList.config` | `choco install` (elevated) |
| `exports/scoop-packages.json` | `scoop import` |

Not in the repo: modules (`Terminal-Icons`, `Microsoft.WinGet.Client` installed on demand), the Nerd Font (installed via oh-my-posh), and the remembered theme pointer `~\Documents\PowerShell\.posh-theme` (recreated from `-PromptTheme`, default `catppuccin_frappe`).

## Manual restore (no script)

```powershell
$src = 'C:\path\to\dotfiles'
Copy-Item -LiteralPath (Join-Path $src 'configs\$profile.ps1') "$HOME\Documents\PowerShell\Microsoft.PowerShell_profile.ps1" -Force
Copy-Item "$src\configs\powershell.config.json" "$HOME\Documents\PowerShell\" -Force
Copy-Item "$src\configs\.gitconfig" "$HOME\.gitconfig" -Force
Copy-Item "$src\configs\fastfetch.config.jsonc" "$HOME\.config\fastfetch\config.jsonc" -Force
$wt = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
Copy-Item "$src\configs\WindowsTerminal.settings.json" "$wt\settings.json" -Force
& "$src\configs\install-wt-schemes.ps1" -Apply 'Catppuccin Frappe'
winget import -i "$src\exports\winget.json"
choco install "$src\exports\ChocolateyList.config" -y
scoop import "$src\exports\scoop-packages.json"
```

## Quirks worth knowing

- **Scoop refuses admin.** Run install.ps1 from a normal (non-elevated) window; only the Chocolatey part self-elevates.
- **D:\Backup fallback.** The profile looks for `D:\Backup\catppuccin.omp.json`; on machines without D: the themes pack covers it.
- **Windows Terminal schemes** are injected into the existing `settings.json` by `configs/install-wt-schemes.ps1`, so they survive Terminal updates; the full settings file is only applied with `-ResetWt` (a `.bak` is made first).
