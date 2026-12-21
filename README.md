<h3 align="center">
  <img src="https://raw.githubusercontent.com/Timourgv/dotfiles/7fb301e9439f0a5994c77fc97141c73a9c59ece6/assets/banner.svg" alt="dotfiles" width="640"/>
</h3>

<p align="center">
  One script to restore a whole <b>Windows 11</b> machine: the PowerShell 7 profile and oh-my-posh prompt,
  Windows Terminal with Catppuccin schemes, git and fastfetch config, the winget/choco/scoop app lists,
  MPC-HC/madVR settings, the mpv player config (uosc, thumbfast, memo, subtitle-prefer), a Firefox profile whose extensions install themselves from AMO,
  Mica for Everyone rules, the Notepad++ config with its Catppuccin Mocha theme, qBittorrent settings with its custom UI theme, and the VSCodium editor setup
  (theme, fonts, integrated-terminal profiles).
</p>

<h6 align="center">
  <a href="#-fresh-install">Install</a> ·
  <a href="#-day-to-day-sync">Sync</a> ·
  <a href="#-repo-layout">Layout</a> ·
  <a href="#-what-each-file-restores">Restores</a> ·
  <a href="#-firefox-extensions-automatic-install">Firefox</a> ·
  <a href="#-privacy-what-gets-scrubbed">Privacy</a> ·
  <a href="#-quirks-worth-knowing">Quirks</a>
</h6>

<p align="center">
  <img src="https://img.shields.io/badge/PowerShell-7.7-8caaee?style=for-the-badge&labelColor=303446&logo=powershell&logoColor=c6d0f5" alt="PowerShell 7.7"/>
  <img src="https://img.shields.io/badge/Windows-11-ca9ee6?style=for-the-badge&labelColor=303446&logo=windows11&logoColor=c6d0f5" alt="Windows 11"/>
  <img src="https://img.shields.io/badge/Catppuccin-Mocha-f5c2e7?style=for-the-badge&labelColor=303446" alt="Catppuccin Mocha"/>
  <img src="https://img.shields.io/badge/oh--my--posh-prompt-a6d189?style=for-the-badge&labelColor=303446" alt="oh-my-posh"/>
  <img src="https://img.shields.io/badge/packages-winget%20%2F%20choco%20%2F%20scoop-ef9f76?style=for-the-badge&labelColor=303446" alt="winget, choco and scoop"/>
</p>

## 📁 Repo layout

```
dotfiles/
├── install.ps1   ← run this on a fresh machine
├── export.ps1   ← run this to sync your live settings back into the repo
├── README.md
├── configs/      ← PowerShell profile, Terminal settings, git, fastfetch...
│   ├── mpv/      ← mpv.conf, uosc options + player scripts (thumbfast, memo, subtitle-prefer)
│   ├── mpc-hc/   ← MPC-HC + madVR + MPC Video Renderer settings (HKCU .reg)
│   ├── mica-for-everyone/ ← Mica for Everyone rules (Store/MSIX settings.json)
│   ├── notepadplusplus/   ← Notepad++ config + Catppuccin Mocha theme
│   ├── qbittorrent/       ← qBittorrent.ini + custom UI theme (.qbtheme)
│   ├── vscodium/          ← VSCodium settings.json (theme, fonts, terminal profiles)
│   └── firefox/  ← Firefox profile files, extension auto-install policy + Violentmonkey userscripts
├── themes/       ← Catppuccin oh-my-posh themes (custom prompt pack)
└── exports/      ← winget / Chocolatey / Scoop package lists
```

## 🚀 Fresh install

Elevated-free, self-elevates for Chocolatey:

```powershell
git clone https://github.com/Timourgv/dotfiles.git
cd dotfiles
.\install.ps1
```

Handy switches:

```powershell
.\install.ps1 -SkipPackages   # configs only, skip package installs
.\install.ps1 -ResetWt        # overwrite existing Windows Terminal settings
.\install.ps1 -Flavor frappe    # any Catppuccin flavor (default: mocha)
.\install.ps1 -SkipFirefox      # skip the Firefox profile restore
.\install.ps1 -SkipMpc          # skip the MPC-HC/madVR registry import
.\install.ps1 -SkipMpv          # skip the mpv config/uosc restore
.\install.ps1 -SkipMica         # skip the Mica for Everyone rules
.\install.ps1 -SkipNpp          # skip the Notepad++ config/theme restore
.\install.ps1 -SkipQbittorrent  # skip the qBittorrent settings/theme restore
.\install.ps1 -SkipVscodium     # skip the VSCodium settings restore
```

On a brand-new box without git: install "App Installer" from the Microsoft Store (gives you winget), then `winget install Git.Git`, or just download this repo as a ZIP from GitHub.

## 🔄 Day-to-day sync

After changing your profile, Terminal settings, installed apps, ...:

```powershell
cd (git clone path)\dotfiles
git pull
.\export.ps1
git diff
git add -A; git commit -m 'Sync dotfiles'; git push
```

`git pull` first keeps local and remote from diverging into a surprise merge; `git diff` reviews what the export staged (the Firefox JSONs are stored pretty-printed, so their diffs are line-based).

## 📦 What each file restores

### 🐚 Shell & prompt

| File | Restore target |
| --- | --- |
| `configs/Microsoft.PowerShell_profile.ps1` | `~\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` (profile + `cmds` cheat sheet) |
| `configs/powershell.config.json` | `~\Documents\PowerShell\powershell.config.json` (ExecutionPolicy RemoteSigned) |
| `configs/catppuccin.omp.json` | `~\Documents\PowerShell\themes\catppuccin.omp.json` (prompt theme fallback) |
| `themes/catppuccin_*.omp.json` | `~\Documents\PowerShell\themes\` (prompt theme pack) |

### 🖥️ Windows Terminal & tools

| File | Restore target |
| --- | --- |
| `configs/WindowsTerminal.settings.json` | Windows Terminal `settings.json` (kept unless `-ResetWt`; backup made as `.bak`) |
| `configs/install-wt-schemes.ps1` | Windows Terminal Catppuccin color schemes |
| `configs/.gitconfig` | `~\.gitconfig` |
| `configs/fastfetch.config.jsonc` | `~\.config\fastfetch\config.jsonc` |

### 🎬 MPC-HC / madVR

| File | Restore target |
| --- | --- |
| `configs/mpc-hc/mpc-hc.reg` | MPC-HC settings via `reg import` (HKCU, no elevation) |
| `configs/mpc-hc/madVR.reg` | madVR settings via `reg import` |
| `configs/mpc-hc/mpc_video_renderer.reg` | MPC Video Renderer settings via `reg import` |

### 🎞️ mpv

| File | Restore target |
| --- | --- |
| `configs/mpv/mpv.conf` | `%APPDATA%\mpv\mpv.conf` (HDR-tuned for the LG 34GS95QE, uosc integration) |
| `configs/mpv/script-opts/*.conf` | `%APPDATA%\mpv\script-opts\` (uosc options) |
| `configs/mpv/scripts/*.lua` | `%APPDATA%\mpv\scripts\` (subtitle-prefer, thumbfast, memo) |
| - | **uosc itself** is installed/updated by its official installer (install.ps1 runs it); only its `uosc.conf` comes from this repo |

### 🪉 Mica for Everyone

| File | Restore target |
| --- | --- |
| `configs/mica-for-everyone/settings.json` | Mica for Everyone (Store/MSIX) `LocalState\settings.json`: global MicaAlt + per-process rules (incl. the fullscreen `firefox`/`mpc-hc64` fix) |

### 📝 Notepad++

| File | Restore target |
| --- | --- |
| `configs/notepadplusplus/config.xml` | `%APPDATA%\Notepad++\config.xml` (Dark mode with the Catppuccin Mocha theme selected; find history + recent files scrubbed) |
| `configs/notepadplusplus/shortcuts.xml` | `%APPDATA%\Notepad++\shortcuts.xml` (macros + Run-menu commands) |
| `configs/notepadplusplus/stylers.xml` | `%APPDATA%\Notepad++\stylers.xml` (the active theme's full style set) |
| `configs/notepadplusplus/themes/catppuccin-mocha.xml` | `%APPDATA%\Notepad++\themes\` (the theme in the picker) |
| - | `session.xml` is intentionally NOT restored (no stale tabs/files) |

### 🧲 qBittorrent

| File | Restore target |
| --- | --- |
| `configs/qbittorrent/qBittorrent.ini` | `%APPDATA%\qBittorrent\qBittorrent.ini` (WebUI off, no credentials; log path + save-path history stripped) |
| `configs/qbittorrent/*.qbtheme` | `%APPDATA%\qBittorrent\` and the `CustomUIThemePath` line is rewritten to it (no drive letters) |

### 🦊 Firefox

| File | Restore target |
| --- | --- |
| `configs/firefox/prefs.js` | Firefox profile `prefs.js` (backup `.bak` made; Firefox must be closed) |
| `configs/firefox/containers.json`, `handlers.json`, `extension-preferences.json` | same files in the default profile |
| `configs/firefox/extension-list.json` | informational: snapshot of installed extensions/themes |
| `configs/firefox/policies.json` | Firefox enterprise policy: auto-installs the extensions (latest from AMO) into `<Firefox install dir>\distribution\policies.json` |
| `configs/firefox/violentmonkey/*.user.js` | Violentmonkey userscripts, manual import via the VM dashboard |

### ⌨️ VSCodium

| File | Restore target |
| --- | --- |
| `configs/vscodium/settings.json` | `%APPDATA%\VSCodium\User\settings.json` (Catppuccin Mocha theme, CaskaydiaCove Nerd Font Mono 12pt for editor + terminal, pwsh default profile with `-nologo`; a `.bak` is made, and the hardcoded Store-build pwsh path is repointed like the Terminal one) |
| - | Extensions (Catppuccin, PowerShell, Notepad++ keybindings) install manually from VSCodium's open-vsx marketplace; extensions and keybindings are not part of the repo |

### 📋 Packages

| File | Restore target |
| --- | --- |
| `exports/winget.json` | `winget import` (apps list) |
| `exports/ChocolateyList.config` | `choco install` (elevated) |
| `exports/scoop-packages.json` | `scoop import` |

**Not in the repo:** modules (`Terminal-Icons`, `Microsoft.WinGet.Client` installed on demand), the Nerd Font file (install.ps1 installs CaskaydiaCove automatically via `oh-my-posh font install`), the remembered theme pointer `~\Documents\PowerShell\.posh-theme` (recreated from `-Flavor`/`-PromptTheme`, default `catppuccin_mocha`), and all personal Firefox data: logins, cookies, history, Sync account identity, and Violentmonkey script values (forum logins etc.). The mpv player binary and the uosc addon code are not in the repo either (both installed by their official installers); mpv watch-later files and playback history never enter the repo. Notepad++ sessions/backups and qBittorrent logs/torrent state (`BT_backup`) never enter the repo either.

## 🦊 Firefox extensions: automatic install

`configs/firefox/policies.json` is a Firefox [enterprise policy](https://support.mozilla.org/kb/setting-corporate-policies-firefox). install.ps1 copies it to `<Firefox install dir>\distribution\policies.json` (one elevated copy), and from the next launch Firefox installs every listed extension at its **latest AMO version** and keeps it updated like a normal add-on:

- `installation_mode: normal_installed` - you can still disable or remove them; nothing is locked.
- Extensions already installed from AMO just get picked up by the policy; nothing is reinstalled.
- `about:addons`/`about:policies` will say "Managed by your organization" - that's this local file, not an actual organization.
- When you install a **new** extension, `.\export.ps1` warns if it is missing from the policy; add a block with its GUID and `https://addons.mozilla.org/firefox/downloads/latest/<slug>/latest.xpi` to have it restored on fresh machines. The GUIDs/slugs were verified against the AMO API.
- **Violentmonkey userscripts** can't be injected by policies: import the repo copies once from the VM dashboard.

## 🧩 Manual restore (no script)

<details>
<summary>Click to expand the copy-paste version</summary>

```powershell
$src = 'C:\path\to\dotfiles'
Copy-Item -LiteralPath (Join-Path $src 'configs\Microsoft.PowerShell_profile.ps1') "$HOME\Documents\PowerShell\Microsoft.PowerShell_profile.ps1" -Force
Copy-Item "$src\configs\powershell.config.json" "$HOME\Documents\PowerShell\" -Force
Copy-Item "$src\configs\.gitconfig" "$HOME\.gitconfig" -Force
Copy-Item "$src\configs\fastfetch.config.jsonc" "$HOME\.config\fastfetch\config.jsonc" -Force
$wt = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
Copy-Item "$src\configs\WindowsTerminal.settings.json" "$wt\settings.json" -Force
& "$src\configs\install-wt-schemes.ps1" -Apply 'Catppuccin Mocha'   # or Latte / Frappe / Macchiato
# MPC-HC / madVR (HKCU only, no elevation)
foreach ($r in Get-ChildItem "$src\configs\mpc-hc" -Filter *.reg) {
    $tmp = "$env:TEMP\$($r.Name)"
    [IO.File]::WriteAllText($tmp, [IO.File]::ReadAllText($r.FullName, [Text.Encoding]::UTF8), [Text.Encoding]::Unicode)
    reg import $tmp
}
# mpv (uosc itself comes from its official installer:
#   irm https://raw.githubusercontent.com/tomasklaen/uosc/HEAD/installers/windows.ps1 | iex )
New-Item "$env:APPDATA\mpv\script-opts", "$env:APPDATA\mpv\scripts" -ItemType Directory -Force
Copy-Item "$src\configs\mpv\mpv.conf" "$env:APPDATA\mpv\" -Force
Copy-Item "$src\configs\mpv\script-opts\*.conf" "$env:APPDATA\mpv\script-opts\" -Force
Copy-Item "$src\configs\mpv\scripts\*.lua" "$env:APPDATA\mpv\scripts\" -Force
# Mica for Everyone + Notepad++ + qBittorrent (close the apps first)
Copy-Item "$src\configs\mica-for-everyone\settings.json" ((Get-ChildItem "$env:LOCALAPPDATA\Packages\MicaForEveryone.MicaForEveryone2_*" -Directory | Select-Object -First 1).FullName + "\LocalState\settings.json") -Force
New-Item "$env:APPDATA\Notepad++\themes" -ItemType Directory -Force
Copy-Item "$src\configs\notepadplusplus\config.xml","$src\configs\notepadplusplus\shortcuts.xml","$src\configs\notepadplusplus\stylers.xml" "$env:APPDATA\Notepad++\" -Force
Copy-Item "$src\configs\notepadplusplus\themes\*.xml" "$env:APPDATA\Notepad++\themes\" -Force
New-Item "$env:APPDATA\qBittorrent" -ItemType Directory -Force
Copy-Item "$src\configs\qbittorrent\qBittorrent.ini","$src\configs\qbittorrent\*.qbtheme" "$env:APPDATA\qBittorrent\" -Force
#   (then point General\CustomUIThemePath in the ini at the copied .qbtheme)

# Firefox (close Firefox first; $prof = default-release profile folder)
Copy-Item "$src\configs\firefox\prefs.js","$src\configs\firefox\containers.json","$src\configs\firefox\handlers.json","$src\configs\firefox\extension-preferences.json" "$env:APPDATA\Mozilla\Firefox\Profiles\<profile>\" -Force
# extension auto-install policy (elevated; adjust the path if Firefox lives elsewhere)
New-Item 'C:\Program Files\Mozilla Firefox\distribution' -ItemType Directory -Force
Copy-Item "$src\configs\firefox\policies.json" 'C:\Program Files\Mozilla Firefox\distribution\policies.json' -Force
winget import -i "$src\exports\winget.json"
choco install "$src\exports\ChocolateyList.config" -y
scoop import "$src\exports\scoop-packages.json"
```

</details>

## 🔒 Privacy: what gets scrubbed

Nothing personal is meant to live in this repo. `export.ps1` re-applies these rules on every export, but **review the diff before pushing**:

- **MPC-HC** (`configs/mpc-hc/mpc-hc.reg`): the playback history (`MediaHistory`, `PlaylistHistory`), the recent dubs list (`Recent Dub List`), file favorites (`Favorites\Files`), any `C:\Users\...` paths, media folder paths (`DVDPath`, `SnapshotPath`), and the OpenSubtitles login (`SubtitlesProviders`) are stripped.
- **Firefox** (`configs/firefox/prefs.js`): all `services.sync.*` and `identity.fxaccounts.*` lines (account identity, device name) and any `C:\Users\...` paths are stripped. `containers.json`, `handlers.json` and `extension-preferences.json` are clean by construction; logins/cookies/history were never exported. `policies.json` holds only public extension IDs and AMO download URLs.
- **Violentmonkey**: only the public userscripts are kept (they are all downloadable scripts); the extension's stored *values* (per-site settings, forum logins) are not in the repo.
- **Firefox search engines** (`search.json.mozlz4`) are not in the repo: Firefox rebuilds them on its own.
- **mpv** (`configs/mpv/`): mpv.conf, script-opts and the .lua scripts are clean by construction; watch-later files, playback history and the uosc cache never enter the repo.
- **Notepad++** (`configs/notepadplusplus/`): the find/replace history and the recent-file list (absolute paths) are stripped from `config.xml` on export; `session.xml` and the `backup/` folder are never exported. `stylers.xml`, `shortcuts.xml` and the theme are pure styling.
- **qBittorrent** (`configs/qbittorrent/qBittorrent.ini`): the log path (`FileLogger\Path`) and the save-path history are stripped; no WebUI password is stored in the ini (WebUI is disabled). The theme path is replaced with a `%QB_THEME_PATH%` placeholder so no drive letters enter the repo.
- **Mica for Everyone** (`configs/mica-for-everyone/settings.json`): only process names and color values; nothing personal.
- **VSCodium** (`configs/vscodium/settings.json`): theme, fonts and integrated-terminal profile paths only; no extensions, keybindings or editor state are stored.

## ⚠️ Quirks worth knowing

- **Scoop refuses admin.** Run install.ps1 from a normal (non-elevated) window; only the Chocolatey part self-elevates.
- **Portable theme fallback.** The fallback theme lives in `~\Documents\PowerShell\themes\` next to the theme pack, so nothing depends on a specific drive letter (this used to be `D:\Backup\`).
- **Windows Terminal schemes** are injected into the existing `settings.json` by `configs/install-wt-schemes.ps1`, so they survive Terminal updates; the full settings file is only applied with `-ResetWt` (a `.bak` is made first).
- **Close Firefox before restoring** its profile files; install.ps1 warns and skips if Firefox is running. A `.bak` of each overwritten file is made in the profile folder.
- **madVR display data is machine-specific**: the calibration/`DisplayModeMeasurements` entries reference this machine's GPU and monitor (RTX 4070 Ti SUPER @ 3440x1440p240). They import harmlessly elsewhere; madVR re-measures per display.
- **The .reg files are stored UTF-8 in the repo** (diff-friendly); install.ps1 converts them to the UTF-16 `reg.exe` expects on the fly, and export.ps1 converts back.
- **mpv config lives in `%APPDATA%\mpv`** (the Program Files install cannot host portable_config without admin). uosc keeps itself updated via its official installer; this repo pins only its `uosc.conf` and the single-file scripts (thumbfast, memo, subtitle-prefer).
- **Close Notepad++, qBittorrent, Mica for Everyone and VSCodium before restoring**: each rewrites its settings on exit and would clobber the restored files; install.ps1 warns and skips while they run. All of them are installed earlier by the package step (winget import + Chocolatey), so on a fresh box they are never running yet — this only matters when re-running on a machine where they are open.
- **The qBittorrent theme path is portable**: the repo ini stores a `%QB_THEME_PATH%` placeholder; install.ps1 copies the `.qbtheme` next to the ini and expands it, so no drive letters enter the repo.
- **Firefox JSON payloads are stored pretty-printed**: `handlers.json`, `containers.json` and `extension-preferences.json` are minified one-liners inside the profile; export.ps1 re-serializes them (`ConvertFrom-Json | ConvertTo-Json`) so `git diff` stays line-based. Firefox reads either format on restore, and install.ps1 just copies the file as-is.

<h6 align="center">Made with 💜 and Catppuccin Mocha</h6>
