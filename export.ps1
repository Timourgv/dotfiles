# ==============================================================================
# export.ps1 - Sync the live machine's settings INTO this repo clone
# ==============================================================================
# Run from a clone of the dotfiles repo whenever the local setup changed:
#   .\export.ps1           # copy configs + refresh winget/choco/scoop exports
#   .\export.ps1 -NoExports# configs only
# Afterwards: review the diff, then 'git add -A; git commit; git push'.
#
# Repo layout: install.ps1, export.ps1 and README.md stay at the root;
# configs land in configs\, prompt themes in themes\, package exports in
# exports\.

param([switch]$NoExports)

$dst = $PSScriptRoot
$ErrorActionPreference = 'Continue'

function Copy-IntoRepo {
    param([string]$From, [string]$ToName)
    if (Test-Path -LiteralPath $From) {
        $target = Join-Path $dst $ToName
        $targetDir = Split-Path $target -Parent
        if (-not (Test-Path $targetDir)) { New-Item $targetDir -ItemType Directory -Force | Out-Null }
        Copy-Item -LiteralPath $From $target -Force
        Write-Host "  updated: $ToName" -ForegroundColor Green
    } else {
        Write-Host "  skipped (not found): $ToName <- $From" -ForegroundColor Yellow
    }
}

Write-Host "=== dotfiles export =========================================" -ForegroundColor Cyan

# PowerShell 7 profile + config + WT scheme installer
Copy-IntoRepo $PROFILE 'configs/$profile.ps1'
Copy-IntoRepo "$HOME\Documents\PowerShell\powershell.config.json" 'configs/powershell.config.json'
Copy-IntoRepo "$HOME\Documents\PowerShell\install-wt-schemes.ps1" 'configs/install-wt-schemes.ps1'

# oh-my-posh: fallback theme + the custom themes pack
Copy-IntoRepo 'D:\Backup\catppuccin.omp.json' 'configs/catppuccin.omp.json'
New-Item "$dst\themes" -ItemType Directory -Force | Out-Null
if (Test-Path "$HOME\Documents\PowerShell\themes") {
    Get-ChildItem "$HOME\Documents\PowerShell\themes" -Filter 'catppuccin_*.omp.json' |
        ForEach-Object { Copy-Item $_.FullName "$dst\themes\" -Force; Write-Host "  updated: themes\$($_.Name)" -ForegroundColor Green }
}

# git + fastfetch
Copy-IntoRepo "$HOME\.gitconfig" 'configs/.gitconfig'
Copy-IntoRepo "$HOME\.config\fastfetch\config.jsonc" 'configs/fastfetch.config.jsonc'

# Windows Terminal settings (the schemes come from install-wt-schemes.ps1)
$wtSettings = @(
    "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json",
    "$env:LOCALAPPDATA\Microsoft\Windows Terminal\settings.json"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
Copy-IntoRepo $wtSettings 'configs/WindowsTerminal.settings.json'

# Package exports
if (-not $NoExports) {
    Write-Host "`n==> Refreshing package exports" -ForegroundColor Cyan
    New-Item "$dst\exports" -ItemType Directory -Force | Out-Null
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        winget export -o "$dst\exports\winget.json" | Out-Null
        Write-Host "  updated: exports/winget.json" -ForegroundColor Green
    }
    if (Get-Command choco -ErrorAction SilentlyContinue) {
        choco export --output-file="$dst\exports\ChocolateyList.config" | Out-Null
        Write-Host "  updated: exports/ChocolateyList.config" -ForegroundColor Green
    }
    if (Get-Command scoop -ErrorAction SilentlyContinue) {
        scoop export | Out-File "$dst\exports\scoop-packages.json" -Encoding utf8
        Write-Host "  updated: exports/scoop-packages.json" -ForegroundColor Green
    }
}

Write-Host "`n=== Done =====================================================" -ForegroundColor Green
if (Test-Path "$dst\.git") {
    git -C $dst add -A
    $status = git -C $dst status --short
    if ($status) {
        Write-Host $status
        Write-Host "Review the diff ('git diff --cached'), then commit and push:" -ForegroundColor Cyan
        Write-Host "  git commit -m 'Sync dotfiles' && git push"
    } else {
        Write-Host "Nothing changed."
    }
} else {
    Write-Host "Not a git repo - copy these files into your dotfiles clone manually."
}
