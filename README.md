<h3 align="center">
  <img src="https://raw.githubusercontent.com/Timourgv/dotfiles/7fb301e9439f0a5994c77fc97141c73a9c59ece6/assets/banner.svg" alt="dotfiles" width="640"/>
</h3>

<p align="center">
  One script to restore a whole <b>Windows 11</b> machine: the PowerShell 7 profile and oh-my-posh prompt,
  Windows Terminal with Catppuccin schemes, git and fastfetch config, the winget/choco app lists,
  MPC-HC/madVR settings, the mpv player config (uosc, thumbfast, memo, subtitle-prefer), a Firefox profile whose
  extensions install themselves from AMO, Mica for Everyone rules, Notepad++ with its Catppuccin Mocha theme,
  qBittorrent with its custom UI theme, and the VSCodium editor setup.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/PowerShell-7.7-8caaee?style=for-the-badge&labelColor=303446&logo=powershell&logoColor=c6d0f5" alt="PowerShell 7.7"/>
  <img src="https://img.shields.io/badge/Windows-11-ca9ee6?style=for-the-badge&labelColor=303446&logo=windows11&logoColor=c6d0f5" alt="Windows 11"/>
  <img src="https://img.shields.io/badge/Catppuccin-Mocha-f5c2e7?style=for-the-badge&labelColor=303446" alt="Catppuccin Mocha"/>
  <img src="https://img.shields.io/badge/oh--my--posh-prompt-a6d189?style=for-the-badge&labelColor=303446" alt="oh-my-posh"/>
  <img src="https://img.shields.io/badge/packages-winget%20%2F%20choco-ef9f76?style=for-the-badge&labelColor=303446" alt="winget and choco"/>
</p>

## 📁 Repo layout

```
dotfiles/
├── install.ps1   ← run this on a fresh machine
├── export.ps1   ← run this to sync your live settings back into the repo
├── configs/      ← PowerShell profile, Terminal settings, git, fastfetch,
│   ├── mpv/  mpc-hc/  mica-for-everyone/  notepadplusplus/
│   ├── qbittorrent/  vscodium/  firefox/   (one subfolder per app)
├── themes/       ← Catppuccin oh-my-posh themes (custom prompt pack)
└── exports/      ← winget / Chocolatey package lists
```

## 🚀 Fresh install

```powershell
git clone https://github.com/Timourgv/dotfiles.git
cd dotfiles
.\install.ps1
```

Run non-elevated (only the Chocolatey part self-elevates). Switches:

- `-SkipPackages` - configs only, skip package installs
- `-ResetWt` - overwrite existing Windows Terminal settings (a `.bak` is made)
- `-Flavor latte|frappe|macchiato|mocha` - Catppuccin flavor for prompt + Terminal (default: mocha)
- `-SkipFirefox`, `-SkipMpc`, `-SkipMpv`, `-SkipMica`, `-SkipNpp`, `-SkipQbittorrent`, `-SkipVscodium` - skip any one app's restore

No git yet? Install "App Installer" from the Store (that gives you winget), then `winget install Git.Git`, or download the repo as a ZIP. install.ps1's sections map 1:1 to plain copy commands if you ever want to restore a single app by hand.

## 🔄 Day-to-day sync

```powershell
cd ~\dotfiles
git pull          # keep local/remote from diverging
.\export.ps1      # syncs live configs + package exports, scrubs, stages
git diff          # review what the export staged
git add -A; git commit -m 'Sync dotfiles'; git push
```

## 📦 What gets restored

- **Shell & prompt**: `Microsoft.PowerShell_profile.ps1` + `powershell.config.json` → `~\Documents\PowerShell\`; `catppuccin.omp.json` and `themes/catppuccin_*.omp.json` → `~\Documents\PowerShell\themes\` (fallback theme; the remembered `.posh-theme` pointer is recreated from `-Flavor`/`-PromptTheme`)
- **Windows Terminal**: `WindowsTerminal.settings.json` (kept unless `-ResetWt`) and `install-wt-schemes.ps1`, which injects the Catppuccin schemes into the existing settings so they survive Terminal updates
- **git / fastfetch**: `.gitconfig` → `~\`; `fastfetch.config.jsonc` → `~\.config\fastfetch\`
- **MPC-HC / madVR / MPC Video Renderer**: `configs/mpc-hc/*.reg` → HKCU `reg import` (no elevation; UTF-8 in the repo, converted to UTF-16 on the fly)
- **mpv**: `mpv.conf`, `script-opts\*.conf`, `scripts\*.lua` → `%APPDATA%\mpv\` (uosc itself comes from its official installer; only its config is pinned here)
- **Mica for Everyone**: `settings.json` → app `LocalState\` (global MicaAlt + per-process rules, incl. the fullscreen `firefox`/`mpc-hc64` fix)
- **Notepad++**: `config.xml`, `shortcuts.xml`, `stylers.xml` + `themes\catppuccin-mocha.xml` → `%APPDATA%\Notepad++\` (session/backup never restored)
- **qBittorrent**: `qBittorrent.ini` + `*.qbtheme` → `%APPDATA%\qBittorrent\` (the `%QB_THEME_PATH%` placeholder is expanded on install, so no drive letters enter the repo)
- **Firefox**: `prefs.js`, `containers.json`, `handlers.json`, `extension-preferences.json` → default profile (a `.bak` of each file is made; Firefox must be closed); `policies.json` → `<install dir>\distribution\policies.json` (see below); Violentmonkey userscripts import once via the VM dashboard
- **VSCodium**: `settings.json` → `%APPDATA%\VSCodium\User\` (theme, fonts, pwsh terminal profile; the hardcoded Store-build pwsh path is repointed like Terminal's)
- **Packages**: `exports/winget.json` → `winget import`; `exports/ChocolateyList.config` → `choco install` (elevated)

**Never in the repo:** PS modules (`Terminal-Icons`, `Microsoft.WinGet.Client`, installed on demand), the Nerd Font binary (`oh-my-posh font install` handles it), Firefox personal data (logins, cookies, history, Sync identity), Violentmonkey per-script values, the mpv binary and watch-later/history, Notepad++ sessions/backups, qBittorrent logs and `BT_backup`, VSCodium extensions and keybindings.

## 🦊 Firefox extensions: automatic install

`configs/firefox/policies.json` is a Firefox [enterprise policy](https://support.mozilla.org/kb/setting-corporate-policies-firefox): install.ps1 copies it to `<Firefox install dir>\distribution\`, and from the next launch Firefox installs every listed extension at its **latest AMO version** (`normal_installed`: nothing locked, already-installed ones just picked up, kept updated like normal add-ons). `about:policies` will say "Managed by your organization" - that's this local file. Add a new extension? `export.ps1` warns if it's missing from the policy; add its GUID and AMO `latest.xpi` URL. Userscripts can't be policy-installed.

## 🔒 Privacy: what gets scrubbed

`export.ps1` re-applies these rules on every export, but **review the diff before pushing**:

- **MPC-HC .reg**: playback history, recent dubs, file favorites, `C:\Users\...` paths, media folder paths and the OpenSubtitles login are stripped.
- **Firefox**: `services.sync.*` + `identity.fxaccounts.*` lines and user paths stripped from `prefs.js`; the JSON payloads are clean by construction and re-serialized pretty-printed so diffs stay line-based.
- **Notepad++**: find/replace history and recent files stripped; `session.xml` and `backup/` never exported.
- **qBittorrent**: log path and save-path history stripped; WebUI off, no credentials stored.
- **mpv / Mica for Everyone / VSCodium**: pure config by construction; no history, editor state or extensions.

## ⚠️ Quirks worth knowing

- **Non-elevated by design.** Only the Chocolatey part self-elevates.
- **Close the apps before restoring** (Firefox, Notepad++, qBittorrent, Mica for Everyone, VSCodium): they rewrite settings on exit and would clobber the restored files; install.ps1 warns and skips while they run. On a fresh box they are never running yet.
- **Prompt themes ship with the repo**: install.ps1 restores all four `themes/catppuccin_*.omp.json` flavors (plus a single-file fallback) into `~\Documents\PowerShell\themes\` and points `.posh-theme` at the `-Flavor` pick - nothing depends on a drive letter.
- **madVR display data is machine-specific** (this machine: RTX 4070 Ti SUPER @ 3440x1440p240). It imports harmlessly elsewhere; madVR re-measures per display.

<h6 align="center">Made with 💜 and Catppuccin Mocha</h6>
