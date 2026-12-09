# Timour's dotfiles

One-shot setup for a Windows 11 machine: PowerShell 7 profile, oh-my-posh prompt, Windows Terminal with Catppuccin schemes, git config, fastfetch, the winget/choco/scoop package exports, MPC-HC/madVR settings, and Firefox profile files (scrubbed of personal data) with its extensions auto-installing from AMO via an enterprise policy.

```
dotfiles/
├── install.ps1   ← run this on a fresh machine
├── export.ps1   ← run this to sync your live settings back into the repo
├── README.md
├── configs/      ← PowerShell profile, Terminal settings, git, fastfetch...
│   ├── mpc-hc/   ← MPC-HC + madVR + MPC Video Renderer settings (HKCU .reg)
│   └── firefox/  ← Firefox profile files, extension auto-install policy + Violentmonkey userscripts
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
.\install.ps1 -SkipFirefox      # skip the Firefox profile restore
.\install.ps1 -SkipMpc          # skip the MPC-HC/madVR registry import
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
| `configs/mpc-hc/mpc-hc.reg` | MPC-HC settings via `reg import` (HKCU, no elevation) |
| `configs/mpc-hc/madVR.reg` | madVR settings via `reg import` |
| `configs/mpc-hc/mpc_video_renderer.reg` | MPC Video Renderer settings via `reg import` |
| `configs/firefox/prefs.js` | Firefox profile `prefs.js` (backup `.bak` made; Firefox must be closed) |
| `configs/firefox/containers.json`, `handlers.json`, `extension-preferences.json` | same files in the default profile |
| `configs/firefox/extension-list.json` | informational: snapshot of installed extensions/themes |
| `configs/firefox/policies.json` | Firefox enterprise policy: auto-installs the extensions (latest from AMO) into `<Firefox install dir>\\distribution\\policies.json` |
| `configs/firefox/violentmonkey/*.user.js` | Violentmonkey userscripts, manual import via the VM dashboard |
| `exports/winget.json` | `winget import` (apps list) |
| `exports/ChocolateyList.config` | `choco install` (elevated) |
| `exports/scoop-packages.json` | `scoop import` |

Not in the repo: modules (`Terminal-Icons`, `Microsoft.WinGet.Client` installed on demand), the Nerd Font (installed via oh-my-posh), the remembered theme pointer `~\Documents\PowerShell\.posh-theme` (recreated from `-PromptTheme`, default `catppuccin_frappe`), and all personal Firefox data: logins, cookies, history, Sync account identity, and Violentmonkey script values (forum logins etc.).

## Firefox extensions: automatic install

`configs/firefox/policies.json` is a Firefox [enterprise policy](https://support.mozilla.org/kb/setting-corporate-policies-firefox). install.ps1 copies it to `<Firefox install dir>\distribution\policies.json` (one elevated copy), and from the next launch Firefox installs every listed extension at its **latest AMO version** and keeps it updated like a normal add-on:

- `installation_mode: normal_installed` - you can still disable or remove them; nothing is locked.
- Extensions already installed from AMO just get picked up by the policy; nothing is reinstalled.
- `about:addons`/`about:policies` will say "Managed by your organization" - that's this local file, not an actual organization.
- When you install a **new** extension, `.\export.ps1` warns if it is missing from the policy; add a block with its GUID and `https://addons.mozilla.org/firefox/downloads/latest/<slug>/latest.xpi` to have it restored on fresh machines. The GUIDs/slugs were verified against the AMO API.

Not auto-installable (kept only in the informational list):

- **TwitchNoSub** - GitHub releases only, and the asset filenames carry the version, so there is no stable "latest" URL.
- **Messenger Dark Theme** - its AMO listing no longer resolves.
- **Bypass Paywalls Clean** - banned from AMO; the policy points at a pinned version (4.5.0.3) on its git host, so update the URL manually when it goes stale.
- **MyJDownloader** - installed from the vendor's own stable URL (works, but updates come only from JDownloader).
- **Violentmonkey userscripts** - Firefox policies cannot inject userscripts; import them from the VM dashboard once (see the table above).
- Themes, dictionaries and language packs are not covered (many were old/disabled leftovers).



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
# MPC-HC / madVR (HKCU only, no elevation)
foreach ($r in Get-ChildItem "$src\configs\mpc-hc" -Filter *.reg) {
    $tmp = "$env:TEMP\$($r.Name)"
    [IO.File]::WriteAllText($tmp, [IO.File]::ReadAllText($r.FullName, [Text.Encoding]::UTF8), [Text.Encoding]::Unicode)
    reg import $tmp
}
# Firefox (close Firefox first; $prof = default-release profile folder)
Copy-Item "$src\configs\firefox\prefs.js","$src\configs\firefox\containers.json","$src\configs\firefox\handlers.json","$src\configs\firefox\extension-preferences.json" "$env:APPDATA\Mozilla\Firefox\Profiles\<profile>\" -Force
# extension auto-install policy (elevated; adjust the path if Firefox lives elsewhere)
New-Item 'C:\Program Files\Mozilla Firefox\distribution' -ItemType Directory -Force
Copy-Item "$src\configs\firefox\policies.json" 'C:\Program Files\Mozilla Firefox\distribution\policies.json' -Force
winget import -i "$src\exports\winget.json"
choco install "$src\exports\ChocolateyList.config" -y
scoop import "$src\exports\scoop-packages.json"
```

## Privacy: what gets scrubbed

Nothing personal is meant to live in this repo. `export.ps1` re-applies these rules on every export, but **review the diff before pushing**:

- **MPC-HC** (`configs/mpc-hc/mpc-hc.reg`): the playback history (`MediaHistory`), file favorites (`Favorites\Files`), any `C:\Users\...` paths, media folder paths (`DVDPath`, `SnapshotPath`), and the OpenSubtitles login (`SubtitlesProviders`) are stripped.
- **Firefox** (`configs/firefox/prefs.js`): all `services.sync.*` and `identity.fxaccounts.*` lines (account identity, device name) and any `C:\Users\...` paths are stripped. `containers.json`, `handlers.json` and `extension-preferences.json` are clean by construction; logins/cookies/history were never exported. `policies.json` holds only public extension IDs and AMO download URLs.
- **Violentmonkey**: only the public userscripts are kept (they are all downloadable scripts); the extension's stored *values* (per-site settings, forum logins) are not in the repo.
- **Firefox search engines** (`search.json.mozlz4`) are not in the repo: Firefox rebuilds them on its own.

## Quirks worth knowing

- **Scoop refuses admin.** Run install.ps1 from a normal (non-elevated) window; only the Chocolatey part self-elevates.
- **D:\Backup fallback.** The profile looks for `D:\Backup\catppuccin.omp.json`; on machines without D: the themes pack covers it.
- **Windows Terminal schemes** are injected into the existing `settings.json` by `configs/install-wt-schemes.ps1`, so they survive Terminal updates; the full settings file is only applied with `-ResetWt` (a `.bak` is made first).
- **Close Firefox before restoring** its profile files; install.ps1 warns and skips if Firefox is running. A `.bak` of each overwritten file is made in the profile folder.
- **madVR display data is machine-specific**: the calibration/`DisplayModeMeasurements` entries reference this machine's GPU and monitor (RTX 4070 Ti SUPER @ 3440x1440p240). They import harmlessly elsewhere; madVR re-measures per display.
- **The .reg files are stored UTF-8 in the repo** (diff-friendly); install.ps1 converts them to the UTF-16 `reg.exe` expects on the fly, and export.ps1 converts back.
