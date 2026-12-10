# ==============================================================================
# install.ps1 - One-shot setup of a Windows 11 machine from this dotfiles repo
# ==============================================================================
# Restores: PowerShell 7 profile + execution policy, oh-my-posh themes,
# Windows Terminal (settings + Catppuccin schemes), git config, fastfetch
# config, Nerd Font, the winget/choco/scoop package exports, MPC-HC/madVR
# settings (HKCU registry) and Firefox profile files (scrubbed), plus a
# Firefox enterprise policy that auto-installs the extensions (latest from
# AMO).
#
# The mpv player config (mpv.conf, uosc options, player scripts) is
# restored too, plus Mica for Everyone rules, the Notepad++ config with
# its Catppuccin Mocha theme, and qBittorrent settings + custom UI theme.
#
# Repo layout: install.ps1, export.ps1 and README.md at the root; the config
# payloads live in configs\, prompt themes in themes\, package exports in
# exports\.
#
# Usage (from a NON-elevated PowerShell; the Chocolatey steps self-elevate):
#   git clone https://github.com/Timourgv/dotfiles.git
#   cd dotfiles
#   .\install.ps1                          # everything (Catppuccin Mocha look)
#   .\install.ps1 -Flavor frappe           # latte / frappe / macchiato / mocha
#   .\install.ps1 -SkipPackages            # configs only, no package installs
#   .\install.ps1 -ResetWt                 # overwrite existing Terminal settings
#   .\install.ps1 -SkipMpv                # skip the mpv config/uosc restore
#
# -PromptTheme / -WtScheme still override the names derived from -Flavor
# (e.g. -WtScheme 'Catppuccin Mocha OLED' for a pure-black background).
#
# If git is missing on a fresh box: winget install Git.Git
# (or download this repo as a ZIP from GitHub and run the script from there)

param(
    # Catppuccin flavor drives both the prompt theme and the WT color scheme
    [ValidateSet('latte','frappe','macchiato','mocha')]
    [string]$Flavor = 'mocha',
    [string]$PromptTheme,  # optional override, defaults to catppuccin_<flavor>
    [string]$WtScheme,     # optional override, defaults to 'Catppuccin <Flavor>'
    [switch]$SkipPackages,
    [switch]$SkipTools,
    [switch]$SkipMpc,
    [switch]$SkipMpv,
    [switch]$SkipFirefox,
    [switch]$SkipMica,
    [switch]$SkipNpp,
    [switch]$SkipQbittorrent,
    [switch]$ResetWt
)

$src = $PSScriptRoot

# Derive the prompt theme and WT scheme names from the flavor
# (unless -PromptTheme / -WtScheme were passed explicitly).
if (-not $PromptTheme) { $PromptTheme = 'catppuccin_' + $Flavor.ToLower() }
if (-not $WtScheme) {
    $flavorName = @{ latte = 'Latte'; frappe = 'Frappe'; macchiato = 'Macchiato'; mocha = 'Mocha' }[$Flavor]
    $WtScheme = "Catppuccin $flavorName"
}

# TLS 1.2 so downloads/module installs work from Windows PowerShell 5.1 too
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072

function Test-IsAdmin {
    ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Run a command in an elevated child shell and wait (used for Chocolatey).
function Invoke-Elevated {
    param([Parameter(Mandatory)][string]$Command)
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($Command))
    $shell = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
    Write-Host "  (an elevated window opens and closes by itself)" -ForegroundColor DarkGray
    $proc = Start-Process $shell -Verb RunAs -Wait -WindowStyle Minimized -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-EncodedCommand',$encoded)
    return $proc.ExitCode
}

Write-Host "=== dotfiles install =========================================" -ForegroundColor Cyan
Write-Host "Repo: $src`n"
Write-Host "Flavor: $Flavor  (prompt theme '$PromptTheme', WT scheme '$WtScheme')" -ForegroundColor DarkGray

# --------------------------------------------------------------------------
# 1. Core tools via winget
# --------------------------------------------------------------------------
if (-not $SkipTools) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        $core = @(
            'Microsoft.PowerShell',      # PowerShell 7
            'Microsoft.WindowsTerminal', # Windows Terminal
            'Git.Git',
            'JanDeDobbeleer.OhMyPosh',   # prompt engine + themes
            'ajeetdsouza.zoxide',        # smart cd
            '7zip.7zip',
            'Fastfetch.Fastfetch'
        )
        foreach ($id in $core) {
            Write-Host "==> winget install $id" -ForegroundColor Cyan
            winget install -e --id $id --silent --accept-package-agreements --accept-source-agreements | Out-Null
            if ($LASTEXITCODE -ne 0) {
                Write-Warning "winget install failed for $id (exit $LASTEXITCODE) - it may already be installed, otherwise install it manually."
            }
        }
        # refresh PATH so the tools are usable right away
        $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
    } else {
        Write-Warning "winget not found. Install 'App Installer' from the Microsoft Store, then re-run."
    }
}

# PowerShell 7 must exist before the configs land: the restored profile and
# the Windows Terminal default profile both point at pwsh.
if (-not (Get-Command pwsh -ErrorAction SilentlyContinue)) {
    Write-Warning "PowerShell 7 (pwsh) is not on PATH: the restored profile and the Windows Terminal default profile will not work without it."
    Write-Host "  Fix: winget install -e --id Microsoft.PowerShell   (then re-run install.ps1)" -ForegroundColor Yellow
}

# --------------------------------------------------------------------------
# 2. Packages: winget import, Chocolatey (elevated), Scoop (non-admin only)
# --------------------------------------------------------------------------
if (-not $SkipPackages) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-Host "`n==> winget import (this installs your apps, may take a while)" -ForegroundColor Cyan
        winget import -i "$src\exports\winget.json" --accept-package-agreements --accept-source-agreements --ignore-unavailable-installed
    }

    if (-not (Get-Command choco -ErrorAction SilentlyContinue) -and -not $env:ChocolateyInstall) {
        Write-Host "`n==> Installing Chocolatey (elevated)" -ForegroundColor Cyan
        Invoke-Elevated "Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))" | Out-Null
        $env:Path += ";$env:ProgramData\chocolatey\bin"
    }
    if (Get-Command choco -ErrorAction SilentlyContinue) {
        Write-Host "`n==> choco install from ChocolateyList.config (elevated)" -ForegroundColor Cyan
        Invoke-Elevated "choco install `"$src\exports\ChocolateyList.config`" -y" | Out-Null
    } else {
        Write-Warning "Chocolatey unavailable - skipping its packages."
    }

    if (Test-IsAdmin) {
        Write-Warning "Running elevated: skipping Scoop (it must be installed from a normal window)."
    } else {
        if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
            Write-Host "`n==> Installing Scoop" -ForegroundColor Cyan
            Invoke-RestMethod -Uri https://get.scoop.dev | Invoke-Expression
            $env:Path += ";$HOME\scoop\shims"
        }
        if (Get-Command scoop -ErrorAction SilentlyContinue) {
            Write-Host "`n==> scoop import" -ForegroundColor Cyan
            scoop import "$src\exports\scoop-packages.json"
        }
    }
}

# --------------------------------------------------------------------------
# 3. PowerShell modules used by the profile
# --------------------------------------------------------------------------
foreach ($m in @('Terminal-Icons','Microsoft.WinGet.Client')) {
    if (-not (Get-Module -ListAvailable $m)) {
        Write-Host "`n==> Install-Module $m" -ForegroundColor Cyan
        Install-Module $m -Scope CurrentUser -Force -AllowClobber
    }
}

# --------------------------------------------------------------------------
# 4. Configs
# --------------------------------------------------------------------------
$psDir = "$HOME\Documents\PowerShell"
New-Item $psDir -ItemType Directory -Force | Out-Null

Write-Host "`n==> PowerShell profile + config" -ForegroundColor Cyan
Copy-Item -LiteralPath (Join-Path $src 'configs\$profile.ps1') "$psDir\Microsoft.PowerShell_profile.ps1" -Force
Copy-Item "$src\configs\powershell.config.json" "$psDir\powershell.config.json" -Force
Copy-Item "$src\configs\install-wt-schemes.ps1" "$psDir\install-wt-schemes.ps1" -Force

Write-Host "==> oh-my-posh themes" -ForegroundColor Cyan
New-Item "$psDir\themes" -ItemType Directory -Force | Out-Null
Copy-Item "$src\themes\*.omp.json" "$psDir\themes\" -Force

# Remembered prompt theme (what 'theme <name>' writes)
$themeFile = "$psDir\themes\$PromptTheme.omp.json"
if (Test-Path $themeFile) {
    Set-Content -Path "$psDir\.posh-theme" -Value $themeFile -NoNewline
    Write-Host "  prompt theme: $PromptTheme" -ForegroundColor DarkGray
} else {
    Write-Warning "Prompt theme '$PromptTheme' not found in themes\; the profile fallback will be used."
}

# Fallback theme: kept with the theme pack, so no drive letter is hardcoded
Copy-Item "$src\configs\catppuccin.omp.json" "$psDir\themes\catppuccin.omp.json" -Force

Write-Host "==> git config" -ForegroundColor Cyan
Copy-Item "$src\configs\.gitconfig" "$HOME\.gitconfig" -Force

Write-Host "==> fastfetch config" -ForegroundColor Cyan
New-Item "$HOME\.config\fastfetch" -ItemType Directory -Force | Out-Null
Copy-Item "$src\configs\fastfetch.config.jsonc" "$HOME\.config\fastfetch\config.jsonc" -Force

# --------------------------------------------------------------------------
# 5. Windows Terminal: base settings + Catppuccin schemes
# --------------------------------------------------------------------------
$wt = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
if (-not (Test-Path $wt)) { $wt = "$env:LOCALAPPDATA\Microsoft\Windows Terminal" }
New-Item $wt -ItemType Directory -Force | Out-Null
$wtSettings = Join-Path $wt 'settings.json'

if ($ResetWt -or -not (Test-Path $wtSettings)) {
    Write-Host "==> Windows Terminal settings" -ForegroundColor Cyan
    if (Test-Path $wtSettings) { Copy-Item $wtSettings "$wtSettings.bak" -Force }
    Copy-Item "$src\configs\WindowsTerminal.settings.json" $wtSettings -Force
    # The repo settings hardcode THIS machine's pwsh path (Store install);
    # a fresh box gets the winget MSI in Program Files instead, so repoint
    # the PowerShell profile at the pwsh that actually exists there.
    try {
        $pwshExe = (Get-Command pwsh -ErrorAction SilentlyContinue).Source
        $wtJson = Get-Content $wtSettings -Raw | ConvertFrom-Json
        $ps7 = @($wtJson.profiles.list) | Where-Object { $_.commandline -match 'pwsh\.exe' } | Select-Object -First 1
        $ref = if ($ps7) { $ps7.commandline -replace '^"([^"]+)".*    Write-Host "==> Windows Terminal: keeping existing settings.json (use -ResetWt to overwrite)" -ForegroundColor Yellow
}

if (Test-Path $wtSettings) {
    Write-Host "==> Windows Terminal color schemes (applying '$WtScheme')" -ForegroundColor Cyan
    & "$src\configs\install-wt-schemes.ps1" -Apply $WtScheme
}

# --------------------------------------------------------------------------
# 6. Nerd Font (CaskaydiaCove, used by Terminal + oh-my-posh glyphs)
# --------------------------------------------------------------------------
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    Write-Host "`n==> Installing CaskaydiaCove Nerd Font" -ForegroundColor Cyan
    $ok = $false
    try { oh-my-posh font install CascadiaCode --user; $ok = $true } catch { }
    if (-not $ok) {
        try { oh-my-posh font install CascadiaCode; $ok = $true } catch { }
    }
    if (-not $ok) { Write-Warning "Font install failed - run 'oh-my-posh font install CascadiaCode' manually." }
}


# --------------------------------------------------------------------------
# 7. MPC-HC + madVR settings (HKCU registry, no elevation needed)
# --------------------------------------------------------------------------
if (-not $SkipMpc) {
    $mpcDir = Join-Path $src 'configs\mpc-hc'
    if (Test-Path $mpcDir) {
        foreach ($reg in Get-ChildItem $mpcDir -Filter *.reg) {
            Write-Host "`n==> reg import $($reg.Name)" -ForegroundColor Cyan
            # reg.exe wants UTF-16 .reg files; the repo keeps them UTF-8,
            # so convert through a temp copy first.
            $tmp = Join-Path $env:TEMP $reg.Name
            [IO.File]::WriteAllText($tmp, [IO.File]::ReadAllText($reg.FullName, [Text.Encoding]::UTF8), [Text.Encoding]::Unicode)
            reg import $tmp 2>$null
            if ($LASTEXITCODE -eq 0) {
                Write-Host "  imported: $($reg.Name)" -ForegroundColor DarkGray
            } else {
                Write-Warning "reg import failed for $($reg.Name)"
            }
            Remove-Item $tmp -Force -ErrorAction SilentlyContinue
        }
    } else {
        Write-Host "`n==> No configs\mpc-hc directory - skipping player settings." -ForegroundColor DarkGray
    }
}

# --------------------------------------------------------------------------
# 8. Firefox profile settings + Violentmonkey userscripts
# --------------------------------------------------------------------------
if (-not $SkipFirefox) {
    $ffSrc = Join-Path $src 'configs\firefox'
    if (Test-Path $ffSrc) {
        $profRoot = "$env:APPDATA\Mozilla\Firefox\Profiles"
        $prof = $null
        if (Test-Path $profRoot) {
            # prefer the modern .default-release profile; a bare ".default"
            # folder is often a stale legacy stub (files missing there)
            $prof = Get-ChildItem $profRoot -Directory |
                Where-Object { $_.Name -match '\.default-release' } | Select-Object -First 1
            if (-not $prof) {
                $prof = Get-ChildItem $profRoot -Directory |
                    Where-Object { $_.Name -match '\.default' } | Select-Object -First 1
            }
        }
        if (-not $prof) {
            Write-Host "`n==> Firefox: no profile found - launch Firefox once, then re-run (or -SkipFirefox)." -ForegroundColor Yellow
        } elseif (Get-Process firefox -ErrorAction SilentlyContinue) {
            Write-Warning "Firefox is running - close it first, then re-run (prefs.js is only safe to replace while it is closed)."
        } else {
            Write-Host "`n==> Firefox profile: $($prof.Name)" -ForegroundColor Cyan
            foreach ($f in @('prefs.js','containers.json','handlers.json','extension-preferences.json')) {
                $srcF = Join-Path $ffSrc $f
                if (Test-Path $srcF) {
                    $dstF = Join-Path $prof.FullName $f
                    if (Test-Path $dstF) { Copy-Item $dstF "$dstF.bak" -Force }
                    Copy-Item $srcF $dstF -Force
                    Write-Host "  restored: $f" -ForegroundColor DarkGray
                }
            }
            Write-Host "  (logins, history and search engines are intentionally NOT in this repo)" -ForegroundColor DarkGray
        }
        # Violentmonkey has no import CLI: stage the scripts and tell the user.
        if (Test-Path (Join-Path $ffSrc 'violentmonkey')) {
            Write-Host "==> Violentmonkey userscripts: open the VM dashboard (about:addons -> Violentmonkey)" -ForegroundColor Cyan
            Write-Host "    and drag the files from 'configs\firefox\violentmonkey' into its window." -ForegroundColor Cyan
        }

        # Enterprise policy: auto-install the extensions (latest) from AMO.
        # Firefox reads <install dir>\distribution\policies.json at startup.
        $polSrc = Join-Path $ffSrc 'policies.json'
        if (Test-Path $polSrc) {
            $ffDir = $null
            $cv = (Get-ItemProperty 'HKLM:\SOFTWARE\Mozilla\Mozilla Firefox' -Name CurrentVersion -ErrorAction SilentlyContinue).CurrentVersion
            if ($cv) { $ffDir = (Get-ItemProperty "HKLM:\SOFTWARE\Mozilla\Mozilla Firefox\$cv\Main" -Name 'Install Directory' -ErrorAction SilentlyContinue).'Install Directory' }
            if (-not $ffDir) {
                $ffDir = @("$env:ProgramFiles\Mozilla Firefox", "${env:ProgramFiles(x86)}\Mozilla Firefox") |
                    Where-Object { Test-Path (Join-Path $_ 'firefox.exe') } | Select-Object -First 1
            }
            if (-not $ffDir) {
                $ffCmd = Get-Command firefox -ErrorAction SilentlyContinue
                if ($ffCmd) { $ffDir = Split-Path $ffCmd.Source }
            }
            if ($ffDir -and (Test-Path (Join-Path $ffDir 'firefox.exe'))) {
                $dist = Join-Path $ffDir 'distribution'
                Write-Host "`n==> Firefox extension policy (auto-installs your extensions, latest from AMO)" -ForegroundColor Cyan
                if (Test-IsAdmin) {
                    New-Item $dist -ItemType Directory -Force | Out-Null
                    Copy-Item $polSrc (Join-Path $dist 'policies.json') -Force
                } else {
                    Invoke-Elevated "New-Item -ItemType Directory -Force -Path '$dist' | Out-Null; Copy-Item -LiteralPath '$polSrc' -Destination '$(Join-Path $dist 'policies.json')' -Force" | Out-Null
                }
                if (Test-Path (Join-Path $dist 'policies.json')) {
                    Write-Host "  installed: $dist\policies.json" -ForegroundColor DarkGray
                    Write-Host "  Firefox downloads/updates the extensions automatically on next launch." -ForegroundColor DarkGray
                    Write-Host "  ('Managed by your organization' in about:policies is expected.)" -ForegroundColor DarkGray
                } else {
                    Write-Warning "Could not copy policies.json into $dist - approve the UAC prompt, or re-run from an elevated shell."
                }
            } else {
                Write-Host "`n==> Firefox not installed yet - skipped the extension policy." -ForegroundColor DarkGray
                Write-Host "    Re-run install.ps1 after installing Firefox to deploy it." -ForegroundColor DarkGray
            }
        }
    } else {
        Write-Host "`n==> No configs\firefox directory - skipping Firefox settings." -ForegroundColor DarkGray
    }
}

# --------------------------------------------------------------------------
# 9. mpv player: config + addon options + scripts
# --------------------------------------------------------------------------
if (-not $SkipMpv) {
    $mpvSrc = Join-Path $src 'configs\mpv'
    if (Test-Path $mpvSrc) {
        Write-Host "`n==> mpv config" -ForegroundColor Cyan
        $mpvDst = "$env:APPDATA\mpv"
        foreach ($d in 'script-opts','scripts') { New-Item (Join-Path $mpvDst $d) -ItemType Directory -Force | Out-Null }
        if (Test-Path (Join-Path $mpvSrc 'mpv.conf')) { Copy-Item (Join-Path $mpvSrc 'mpv.conf') $mpvDst -Force }

        # uosc is a frequently-updated multi-file addon: install/refresh it
        # with its official installer, then re-apply the repo uosc.conf
        # (the installer only writes a default conf if none exists yet, but
        # restoring afterwards makes sure the repo copy always wins).
        Write-Host "==> uosc (official installer, latest stable)" -ForegroundColor Cyan
        try {
            Invoke-RestMethod https://raw.githubusercontent.com/tomasklaen/uosc/HEAD/installers/windows.ps1 | Invoke-Expression
        } catch {
            Write-Warning "uosc installer failed - run it manually:"
            Write-Host "  irm https://raw.githubusercontent.com/tomasklaen/uosc/HEAD/installers/windows.ps1 | iex" -ForegroundColor Yellow
        }

        if (Test-Path (Join-Path $mpvSrc 'script-opts')) {
            Copy-Item (Join-Path $mpvSrc 'script-opts\*.conf') (Join-Path $mpvDst 'script-opts') -Force
        }
        if (Test-Path (Join-Path $mpvSrc 'scripts')) {
            Copy-Item (Join-Path $mpvSrc 'scripts\*.lua') (Join-Path $mpvDst 'scripts') -Force
        }
        Write-Host "  restored: mpv.conf + script-opts + scripts (the mpv player itself is installed separately)" -ForegroundColor DarkGray
    } else {
        Write-Host "`n==> No configs\mpv directory - skipping mpv settings." -ForegroundColor DarkGray
    }
}

# --------------------------------------------------------------------------
# 10. Mica for Everyone (Store/MSIX): title bar + backdrop rules
# --------------------------------------------------------------------------
if (-not $SkipMica) {
    $mfeSrc = Join-Path $src 'configs\mica-for-everyone\settings.json'
    if (Test-Path $mfeSrc) {
        $mfePkg = Get-ChildItem "$env:LOCALAPPDATA\Packages" -Directory -Filter 'MicaForEveryone.MicaForEveryone2_*' -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $mfePkg) {
            Write-Host "`n==> Mica for Everyone (Store) not installed - skipped its settings." -ForegroundColor DarkGray
            Write-Host "    Re-run install.ps1 after installing it from the Microsoft Store." -ForegroundColor DarkGray
        } elseif (Get-Process MicaForEveryone -ErrorAction SilentlyContinue) {
            Write-Warning "Mica for Everyone is running - close it first, then re-run (it rewrites settings.json on exit)."
        } else {
            Write-Host "`n==> Mica for Everyone rules" -ForegroundColor Cyan
            Copy-Item $mfeSrc (Join-Path $mfePkg.FullName 'LocalState\settings.json') -Force
            Write-Host "  restored: settings.json (restart the app to apply)" -ForegroundColor DarkGray
        }
    }
}

# --------------------------------------------------------------------------
# 11. Notepad++: config + Catppuccin Mocha theme (session.xml stays out)
# --------------------------------------------------------------------------
if (-not $SkipNpp) {
    $nppSrc = Join-Path $src 'configs\notepadplusplus'
    if (Test-Path $nppSrc) {
        if (Get-Process notepad++ -ErrorAction SilentlyContinue) {
            Write-Warning "Notepad++ is running - close it first, then re-run (it rewrites config.xml on exit)."
        } else {
            Write-Host "`n==> Notepad++ config + theme" -ForegroundColor Cyan
            $nppDst = "$env:APPDATA\Notepad++"
            New-Item $nppDst -ItemType Directory -Force | Out-Null
            foreach ($f in @('config.xml','shortcuts.xml','stylers.xml')) {
                Copy-Item (Join-Path $nppSrc $f) (Join-Path $nppDst $f) -Force
            }
            if (Test-Path (Join-Path $nppSrc 'themes')) {
                New-Item (Join-Path $nppDst 'themes') -ItemType Directory -Force | Out-Null
                Copy-Item (Join-Path $nppSrc 'themes\*.xml') (Join-Path $nppDst 'themes') -Force
            }
            Write-Host "  restored: config + shortcuts + stylers + themes (session.xml intentionally NOT restored)" -ForegroundColor DarkGray
        }
    }
}

# --------------------------------------------------------------------------
# 12. qBittorrent: settings + custom UI theme
# --------------------------------------------------------------------------
if (-not $SkipQbittorrent) {
    $qbSrc = Join-Path $src 'configs\qbittorrent'
    if (Test-Path $qbSrc) {
        if (Get-Process qbittorrent -ErrorAction SilentlyContinue) {
            Write-Warning "qBittorrent is running - close it first, then re-run (it rewrites qBittorrent.ini on exit)."
        } else {
            Write-Host "`n==> qBittorrent settings + theme" -ForegroundColor Cyan
            $qbDst = "$env:APPDATA\qBittorrent"
            New-Item $qbDst -ItemType Directory -Force | Out-Null
            $ini = Join-Path $qbDst 'qBittorrent.ini'
            Copy-Item (Join-Path $qbSrc 'qBittorrent.ini') $ini -Force
            # the repo copy stores a %QB_THEME_PATH% placeholder: put the
            # theme next to the ini and expand it (ini doubles backslashes)
            $theme = Get-ChildItem $qbSrc -Filter *.qbtheme | Select-Object -First 1
            if ($theme) {
                Copy-Item $theme.FullName (Join-Path $qbDst $theme.Name) -Force
                $themeVal = (Join-Path $qbDst $theme.Name) -replace '\\', '\\'
                $content = (Get-Content $ini -Raw) -replace '%QB_THEME_PATH%', $themeVal
                [IO.File]::WriteAllText($ini, $content, (New-Object Text.UTF8Encoding $false))
                Write-Host "  restored: qBittorrent.ini + $($theme.Name)" -ForegroundColor DarkGray
            } else {
                Write-Host "  restored: qBittorrent.ini" -ForegroundColor DarkGray
            }
        }
    }
}

# --------------------------------------------------------------------------
# Done
# --------------------------------------------------------------------------
Write-Host "`n=== Done =====================================================" -ForegroundColor Green
Write-Host "Open a NEW Windows Terminal window to load the profile."
Write-Host "Handy first commands: 'cmds' (profile cheat sheet), 'theme' (list themes), 'checkup' (pending updates)."
, '$1' } else { $null }
        if ($ps7 -and $ref -and -not (Test-Path $ref) -and $pwshExe) {
            $ps7.commandline = '"' + $pwshExe + '" -nologo'
            $wtJson | ConvertTo-Json -Depth 32 | Set-Content $wtSettings -Encoding UTF8
            Write-Host "  repointed the PowerShell profile at $pwshExe" -ForegroundColor DarkGray
        }
    } catch {
        Write-Warning "Could not verify the pwsh path inside the restored Terminal settings ($($_.Exception.Message))."
    }
} else {
    Write-Host "==> Windows Terminal: keeping existing settings.json (use -ResetWt to overwrite)" -ForegroundColor Yellow
}

if (Test-Path $wtSettings) {
    Write-Host "==> Windows Terminal color schemes (applying '$WtScheme')" -ForegroundColor Cyan
    & "$src\configs\install-wt-schemes.ps1" -Apply $WtScheme
}

# --------------------------------------------------------------------------
# 6. Nerd Font (CaskaydiaCove, used by Terminal + oh-my-posh glyphs)
# --------------------------------------------------------------------------
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    Write-Host "`n==> Installing CaskaydiaCove Nerd Font" -ForegroundColor Cyan
    $ok = $false
    try { oh-my-posh font install CascadiaCode --user; $ok = $true } catch { }
    if (-not $ok) {
        try { oh-my-posh font install CascadiaCode; $ok = $true } catch { }
    }
    if (-not $ok) { Write-Warning "Font install failed - run 'oh-my-posh font install CascadiaCode' manually." }
}


# --------------------------------------------------------------------------
# 7. MPC-HC + madVR settings (HKCU registry, no elevation needed)
# --------------------------------------------------------------------------
if (-not $SkipMpc) {
    $mpcDir = Join-Path $src 'configs\mpc-hc'
    if (Test-Path $mpcDir) {
        foreach ($reg in Get-ChildItem $mpcDir -Filter *.reg) {
            Write-Host "`n==> reg import $($reg.Name)" -ForegroundColor Cyan
            # reg.exe wants UTF-16 .reg files; the repo keeps them UTF-8,
            # so convert through a temp copy first.
            $tmp = Join-Path $env:TEMP $reg.Name
            [IO.File]::WriteAllText($tmp, [IO.File]::ReadAllText($reg.FullName, [Text.Encoding]::UTF8), [Text.Encoding]::Unicode)
            reg import $tmp 2>$null
            if ($LASTEXITCODE -eq 0) {
                Write-Host "  imported: $($reg.Name)" -ForegroundColor DarkGray
            } else {
                Write-Warning "reg import failed for $($reg.Name)"
            }
            Remove-Item $tmp -Force -ErrorAction SilentlyContinue
        }
    } else {
        Write-Host "`n==> No configs\mpc-hc directory - skipping player settings." -ForegroundColor DarkGray
    }
}

# --------------------------------------------------------------------------
# 8. Firefox profile settings + Violentmonkey userscripts
# --------------------------------------------------------------------------
if (-not $SkipFirefox) {
    $ffSrc = Join-Path $src 'configs\firefox'
    if (Test-Path $ffSrc) {
        $profRoot = "$env:APPDATA\Mozilla\Firefox\Profiles"
        $prof = $null
        if (Test-Path $profRoot) {
            # prefer the modern .default-release profile; a bare ".default"
            # folder is often a stale legacy stub (files missing there)
            $prof = Get-ChildItem $profRoot -Directory |
                Where-Object { $_.Name -match '\.default-release' } | Select-Object -First 1
            if (-not $prof) {
                $prof = Get-ChildItem $profRoot -Directory |
                    Where-Object { $_.Name -match '\.default' } | Select-Object -First 1
            }
        }
        if (-not $prof) {
            Write-Host "`n==> Firefox: no profile found - launch Firefox once, then re-run (or -SkipFirefox)." -ForegroundColor Yellow
        } elseif (Get-Process firefox -ErrorAction SilentlyContinue) {
            Write-Warning "Firefox is running - close it first, then re-run (prefs.js is only safe to replace while it is closed)."
        } else {
            Write-Host "`n==> Firefox profile: $($prof.Name)" -ForegroundColor Cyan
            foreach ($f in @('prefs.js','containers.json','handlers.json','extension-preferences.json')) {
                $srcF = Join-Path $ffSrc $f
                if (Test-Path $srcF) {
                    $dstF = Join-Path $prof.FullName $f
                    if (Test-Path $dstF) { Copy-Item $dstF "$dstF.bak" -Force }
                    Copy-Item $srcF $dstF -Force
                    Write-Host "  restored: $f" -ForegroundColor DarkGray
                }
            }
            Write-Host "  (logins, history and search engines are intentionally NOT in this repo)" -ForegroundColor DarkGray
        }
        # Violentmonkey has no import CLI: stage the scripts and tell the user.
        if (Test-Path (Join-Path $ffSrc 'violentmonkey')) {
            Write-Host "==> Violentmonkey userscripts: open the VM dashboard (about:addons -> Violentmonkey)" -ForegroundColor Cyan
            Write-Host "    and drag the files from 'configs\firefox\violentmonkey' into its window." -ForegroundColor Cyan
        }

        # Enterprise policy: auto-install the extensions (latest) from AMO.
        # Firefox reads <install dir>\distribution\policies.json at startup.
        $polSrc = Join-Path $ffSrc 'policies.json'
        if (Test-Path $polSrc) {
            $ffDir = $null
            $cv = (Get-ItemProperty 'HKLM:\SOFTWARE\Mozilla\Mozilla Firefox' -Name CurrentVersion -ErrorAction SilentlyContinue).CurrentVersion
            if ($cv) { $ffDir = (Get-ItemProperty "HKLM:\SOFTWARE\Mozilla\Mozilla Firefox\$cv\Main" -Name 'Install Directory' -ErrorAction SilentlyContinue).'Install Directory' }
            if (-not $ffDir) {
                $ffDir = @("$env:ProgramFiles\Mozilla Firefox", "${env:ProgramFiles(x86)}\Mozilla Firefox") |
                    Where-Object { Test-Path (Join-Path $_ 'firefox.exe') } | Select-Object -First 1
            }
            if (-not $ffDir) {
                $ffCmd = Get-Command firefox -ErrorAction SilentlyContinue
                if ($ffCmd) { $ffDir = Split-Path $ffCmd.Source }
            }
            if ($ffDir -and (Test-Path (Join-Path $ffDir 'firefox.exe'))) {
                $dist = Join-Path $ffDir 'distribution'
                Write-Host "`n==> Firefox extension policy (auto-installs your extensions, latest from AMO)" -ForegroundColor Cyan
                if (Test-IsAdmin) {
                    New-Item $dist -ItemType Directory -Force | Out-Null
                    Copy-Item $polSrc (Join-Path $dist 'policies.json') -Force
                } else {
                    Invoke-Elevated "New-Item -ItemType Directory -Force -Path '$dist' | Out-Null; Copy-Item -LiteralPath '$polSrc' -Destination '$(Join-Path $dist 'policies.json')' -Force" | Out-Null
                }
                if (Test-Path (Join-Path $dist 'policies.json')) {
                    Write-Host "  installed: $dist\policies.json" -ForegroundColor DarkGray
                    Write-Host "  Firefox downloads/updates the extensions automatically on next launch." -ForegroundColor DarkGray
                    Write-Host "  ('Managed by your organization' in about:policies is expected.)" -ForegroundColor DarkGray
                } else {
                    Write-Warning "Could not copy policies.json into $dist - approve the UAC prompt, or re-run from an elevated shell."
                }
            } else {
                Write-Host "`n==> Firefox not installed yet - skipped the extension policy." -ForegroundColor DarkGray
                Write-Host "    Re-run install.ps1 after installing Firefox to deploy it." -ForegroundColor DarkGray
            }
        }
    } else {
        Write-Host "`n==> No configs\firefox directory - skipping Firefox settings." -ForegroundColor DarkGray
    }
}

# --------------------------------------------------------------------------
# 9. mpv player: config + addon options + scripts
# --------------------------------------------------------------------------
if (-not $SkipMpv) {
    $mpvSrc = Join-Path $src 'configs\mpv'
    if (Test-Path $mpvSrc) {
        Write-Host "`n==> mpv config" -ForegroundColor Cyan
        $mpvDst = "$env:APPDATA\mpv"
        foreach ($d in 'script-opts','scripts') { New-Item (Join-Path $mpvDst $d) -ItemType Directory -Force | Out-Null }
        if (Test-Path (Join-Path $mpvSrc 'mpv.conf')) { Copy-Item (Join-Path $mpvSrc 'mpv.conf') $mpvDst -Force }

        # uosc is a frequently-updated multi-file addon: install/refresh it
        # with its official installer, then re-apply the repo uosc.conf
        # (the installer only writes a default conf if none exists yet, but
        # restoring afterwards makes sure the repo copy always wins).
        Write-Host "==> uosc (official installer, latest stable)" -ForegroundColor Cyan
        try {
            Invoke-RestMethod https://raw.githubusercontent.com/tomasklaen/uosc/HEAD/installers/windows.ps1 | Invoke-Expression
        } catch {
            Write-Warning "uosc installer failed - run it manually:"
            Write-Host "  irm https://raw.githubusercontent.com/tomasklaen/uosc/HEAD/installers/windows.ps1 | iex" -ForegroundColor Yellow
        }

        if (Test-Path (Join-Path $mpvSrc 'script-opts')) {
            Copy-Item (Join-Path $mpvSrc 'script-opts\*.conf') (Join-Path $mpvDst 'script-opts') -Force
        }
        if (Test-Path (Join-Path $mpvSrc 'scripts')) {
            Copy-Item (Join-Path $mpvSrc 'scripts\*.lua') (Join-Path $mpvDst 'scripts') -Force
        }
        Write-Host "  restored: mpv.conf + script-opts + scripts (the mpv player itself is installed separately)" -ForegroundColor DarkGray
    } else {
        Write-Host "`n==> No configs\mpv directory - skipping mpv settings." -ForegroundColor DarkGray
    }
}

# --------------------------------------------------------------------------
# 10. Mica for Everyone (Store/MSIX): title bar + backdrop rules
# --------------------------------------------------------------------------
if (-not $SkipMica) {
    $mfeSrc = Join-Path $src 'configs\mica-for-everyone\settings.json'
    if (Test-Path $mfeSrc) {
        $mfePkg = Get-ChildItem "$env:LOCALAPPDATA\Packages" -Directory -Filter 'MicaForEveryone.MicaForEveryone2_*' -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $mfePkg) {
            Write-Host "`n==> Mica for Everyone (Store) not installed - skipped its settings." -ForegroundColor DarkGray
            Write-Host "    Re-run install.ps1 after installing it from the Microsoft Store." -ForegroundColor DarkGray
        } elseif (Get-Process MicaForEveryone -ErrorAction SilentlyContinue) {
            Write-Warning "Mica for Everyone is running - close it first, then re-run (it rewrites settings.json on exit)."
        } else {
            Write-Host "`n==> Mica for Everyone rules" -ForegroundColor Cyan
            Copy-Item $mfeSrc (Join-Path $mfePkg.FullName 'LocalState\settings.json') -Force
            Write-Host "  restored: settings.json (restart the app to apply)" -ForegroundColor DarkGray
        }
    }
}

# --------------------------------------------------------------------------
# 11. Notepad++: config + Catppuccin Mocha theme (session.xml stays out)
# --------------------------------------------------------------------------
if (-not $SkipNpp) {
    $nppSrc = Join-Path $src 'configs\notepadplusplus'
    if (Test-Path $nppSrc) {
        if (Get-Process notepad++ -ErrorAction SilentlyContinue) {
            Write-Warning "Notepad++ is running - close it first, then re-run (it rewrites config.xml on exit)."
        } else {
            Write-Host "`n==> Notepad++ config + theme" -ForegroundColor Cyan
            $nppDst = "$env:APPDATA\Notepad++"
            New-Item $nppDst -ItemType Directory -Force | Out-Null
            foreach ($f in @('config.xml','shortcuts.xml','stylers.xml')) {
                Copy-Item (Join-Path $nppSrc $f) (Join-Path $nppDst $f) -Force
            }
            if (Test-Path (Join-Path $nppSrc 'themes')) {
                New-Item (Join-Path $nppDst 'themes') -ItemType Directory -Force | Out-Null
                Copy-Item (Join-Path $nppSrc 'themes\*.xml') (Join-Path $nppDst 'themes') -Force
            }
            Write-Host "  restored: config + shortcuts + stylers + themes (session.xml intentionally NOT restored)" -ForegroundColor DarkGray
        }
    }
}

# --------------------------------------------------------------------------
# 12. qBittorrent: settings + custom UI theme
# --------------------------------------------------------------------------
if (-not $SkipQbittorrent) {
    $qbSrc = Join-Path $src 'configs\qbittorrent'
    if (Test-Path $qbSrc) {
        if (Get-Process qbittorrent -ErrorAction SilentlyContinue) {
            Write-Warning "qBittorrent is running - close it first, then re-run (it rewrites qBittorrent.ini on exit)."
        } else {
            Write-Host "`n==> qBittorrent settings + theme" -ForegroundColor Cyan
            $qbDst = "$env:APPDATA\qBittorrent"
            New-Item $qbDst -ItemType Directory -Force | Out-Null
            $ini = Join-Path $qbDst 'qBittorrent.ini'
            Copy-Item (Join-Path $qbSrc 'qBittorrent.ini') $ini -Force
            # the repo copy stores a %QB_THEME_PATH% placeholder: put the
            # theme next to the ini and expand it (ini doubles backslashes)
            $theme = Get-ChildItem $qbSrc -Filter *.qbtheme | Select-Object -First 1
            if ($theme) {
                Copy-Item $theme.FullName (Join-Path $qbDst $theme.Name) -Force
                $themeVal = (Join-Path $qbDst $theme.Name) -replace '\\', '\\'
                $content = (Get-Content $ini -Raw) -replace '%QB_THEME_PATH%', $themeVal
                [IO.File]::WriteAllText($ini, $content, (New-Object Text.UTF8Encoding $false))
                Write-Host "  restored: qBittorrent.ini + $($theme.Name)" -ForegroundColor DarkGray
            } else {
                Write-Host "  restored: qBittorrent.ini" -ForegroundColor DarkGray
            }
        }
    }
}

# --------------------------------------------------------------------------
# Done
# --------------------------------------------------------------------------
Write-Host "`n=== Done =====================================================" -ForegroundColor Green
Write-Host "Open a NEW Windows Terminal window to load the profile."
Write-Host "Handy first commands: 'cmds' (profile cheat sheet), 'theme' (list themes), 'checkup' (pending updates)."
