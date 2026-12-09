# ==============================================================================
# install.ps1 - One-shot setup of a Windows 11 machine from this dotfiles repo
# ==============================================================================
# Restores: PowerShell 7 profile + execution policy, oh-my-posh themes,
# Windows Terminal (settings + Catppuccin schemes), git config, fastfetch
# config, Nerd Font, and the winget/choco/scoop package exports.
#
# Repo layout: install.ps1, export.ps1 and README.md at the root; the config
# payloads live in configs\, prompt themes in themes\, package exports in
# exports\.
#
# Usage (from a NON-elevated PowerShell; the Chocolatey steps self-elevate):
#   git clone https://github.com/Timourgv/dotfiles.git
#   cd dotfiles
#   .\install.ps1                          # everything
#   .\install.ps1 -SkipPackages            # configs only, no package installs
#   .\install.ps1 -ResetWt                 # overwrite existing Terminal settings
#   .\install.ps1 -PromptTheme catppuccin_mocha -WtScheme 'Catppuccin Mocha'
#
# If git is missing on a fresh box: winget install Git.Git
# (or download this repo as a ZIP from GitHub and run the script from there)

param(
    [string]$PromptTheme = 'catppuccin_frappe',  # remembered oh-my-posh theme
    [string]$WtScheme    = 'Catppuccin Frappe',  # Windows Terminal color scheme
    [switch]$SkipPackages,
    [switch]$SkipTools,
    [switch]$ResetWt
)

$src = $PSScriptRoot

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
        }
        # refresh PATH so the tools are usable right away
        $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
    } else {
        Write-Warning "winget not found. Install 'App Installer' from the Microsoft Store, then re-run."
    }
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

# Fallback theme path hardcoded in the profile
if (Test-Path 'D:\') {
    New-Item 'D:\Backup' -ItemType Directory -Force | Out-Null
    Copy-Item "$src\configs\catppuccin.omp.json" 'D:\Backup\catppuccin.omp.json' -Force
} else {
    Write-Warning "No D: drive - skipped D:\Backup\catppuccin.omp.json (the themes\ pack covers it)."
}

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
# Done
# --------------------------------------------------------------------------
Write-Host "`n=== Done =====================================================" -ForegroundColor Green
Write-Host "Open a NEW Windows Terminal window to load the profile."
Write-Host "Handy first commands: 'cmds' (profile cheat sheet), 'theme' (list themes), 'checkup' (pending updates)."
