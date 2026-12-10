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
#
# MPC-HC/madVR settings come from the HKCU registry and are SCRUBBED on the
# way in (playback history, file favorites, user paths, OpenSubtitles login).
# Firefox profile files are scrubbed too (Sync account/identity lines, user
# paths). Always review the diff before pushing.
# The mpv payloads (mpv.conf, script-opts, scripts) are clean by
# construction: watch-later files and playback history never enter the repo.
# Mica for Everyone (rules JSON), Notepad++ (config.xml find history +
# recent files scrubbed) and qBittorrent (log path + save-path history
# stripped, theme path -> %QB_THEME_PATH% placeholder) are synced too.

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
Copy-IntoRepo "$HOME\Documents\PowerShell\themes\catppuccin.omp.json" 'configs/catppuccin.omp.json'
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


# MPC-HC / madVR / MPC Video Renderer (HKCU registry, scrubbed on the way in)
$regKeys = [ordered]@{
    'HKCU\Software\MPC-HC\MPC-HC'                     = 'configs/mpc-hc/mpc-hc.reg'
    'HKCU\Software\madshi\madVR'                       = 'configs/mpc-hc/madVR.reg'
    'HKCU\Software\MPC-BE Filters\MPC Video Renderer' = 'configs/mpc-hc/mpc_video_renderer.reg'
}
foreach ($k in $regKeys.Keys) {
    $rel = $regKeys[$k]
    if (reg query $k 2>$null) {
        $target = Join-Path $dst $rel
        $targetDir = Split-Path $target -Parent
        if (-not (Test-Path $targetDir)) { New-Item $targetDir -ItemType Directory -Force | Out-Null }
        $tmp = Join-Path $env:TEMP (Split-Path $rel -Leaf)
        reg export $k $tmp /y | Out-Null
        # reg.exe writes UTF-16; keep the repo copy UTF-8 (no BOM), CRLF.
        $text = [IO.File]::ReadAllText($tmp, [Text.Encoding]::Unicode)
        Remove-Item $tmp -Force -ErrorAction SilentlyContinue
        # --- scrub personal data before it can enter the repo ---
        $lines = $text -split "`r`n"
        $keep = $true
        $clean = foreach ($line in $lines) {
            if ($line -match '^\[(.+)\]\s*$') {
                $keep = ($line -notmatch '\\MediaHistory(\\|\])') -and
                        ($line -notmatch '\\Favorites\\Files\]$') -and
                        ($line -notmatch '\\PlaylistHistory(\\|\])') -and
                        ($line -notmatch '\\Recent Dub List\]$')
            }
            if (-not $keep) { continue }
            if ($line -match '^"Name') { continue }                          # favorite entries
            if ($line -match '^"(DVDPath|SnapshotPath)"=') { continue }   # media folder paths
            if ($line.Contains('C:\\Users\\')) { continue }             # user paths (any username)
            if ($line -match 'OpenSubtitles|SubtitlesProviders') { continue } # login/credential
            $line
        }
        [IO.File]::WriteAllText($target, ($clean -join "`r`n"), (New-Object Text.UTF8Encoding $false))
        Write-Host "  updated (scrubbed): $rel" -ForegroundColor Green
    } else {
        Write-Host "  skipped (registry key not found): $rel" -ForegroundColor Yellow
    }
}

# mpv player: config + addon option files + single-file scripts
$mpvLive = "$env:APPDATA\mpv"
if (Test-Path $mpvLive) {
    Write-Host "`n==> mpv" -ForegroundColor Cyan
    Copy-IntoRepo "$mpvLive\mpv.conf" 'configs/mpv/mpv.conf'
    # addon option files (uosc, ...)
    if (Test-Path "$mpvLive\script-opts") {
        Get-ChildItem "$mpvLive\script-opts" -Filter *.conf | ForEach-Object {
            Copy-IntoRepo $_.FullName "configs/mpv/script-opts/$($_.Name)"
        }
    }
    # single-file scripts (subtitle-prefer.lua, thumbfast.lua, memo.lua, ...)
    if (Test-Path "$mpvLive\scripts") {
        Get-ChildItem "$mpvLive\scripts" -Filter *.lua | ForEach-Object {
            Copy-IntoRepo $_.FullName "configs/mpv/scripts/$($_.Name)"
        }
    }
} else {
    Write-Host "  skipped: no mpv config dir (%APPDATA%\mpv)" -ForegroundColor Yellow
}

# Mica for Everyone (Store/MSIX): rules JSON (clean as-is)
$mfePkg = Get-ChildItem "$env:LOCALAPPDATA\Packages" -Directory -Filter 'MicaForEveryone.MicaForEveryone2_*' -ErrorAction SilentlyContinue | Select-Object -First 1
if ($mfePkg -and (Test-Path (Join-Path $mfePkg.FullName 'LocalState\settings.json'))) {
    Write-Host "`n==> Mica for Everyone" -ForegroundColor Cyan
    Copy-IntoRepo (Join-Path $mfePkg.FullName 'LocalState\settings.json') 'configs/mica-for-everyone/settings.json'
} else {
    Write-Host "  skipped: no Mica for Everyone settings (Store install)" -ForegroundColor Yellow
}

# Notepad++: config (scrubbed) + shortcuts + stylers + the custom theme
$nppLive = "$env:APPDATA\Notepad++"
if (Test-Path $nppLive) {
    Write-Host "`n==> Notepad++" -ForegroundColor Cyan
    Copy-IntoRepo "$nppLive\shortcuts.xml" 'configs/notepadplusplus/shortcuts.xml'
    Copy-IntoRepo "$nppLive\stylers.xml" 'configs/notepadplusplus/stylers.xml'
    Copy-IntoRepo "$nppLive\themes\catppuccin-mocha.xml" 'configs/notepadplusplus/themes/catppuccin-mocha.xml'
    Copy-IntoRepo "$nppLive\config.xml" 'configs/notepadplusplus/config.xml'
    # strip the find/replace history + recent-file paths from config.xml
    $cf = Join-Path $dst 'configs\notepadplusplus\config.xml'
    if (Test-Path $cf) {
        $clean = Get-Content $cf | Where-Object {
            $_ -notmatch '^\s*<(Find|Replace) name=' -and
            $_ -notmatch '^\s*<File filename='
        }
        Set-Content $cf $clean -Encoding UTF8
        Write-Host "  scrubbed: find history + recent files (configs/notepadplusplus/config.xml)" -ForegroundColor Green
    }
} else {
    Write-Host "  skipped: no Notepad++ config dir (%APPDATA%\Notepad++)" -ForegroundColor Yellow
}

# qBittorrent: settings (scrubbed) + custom UI theme
$qbLive = "$env:APPDATA\qBittorrent"
if (Test-Path "$qbLive\qBittorrent.ini") {
    Write-Host "`n==> qBittorrent" -ForegroundColor Cyan
    Copy-IntoRepo "$qbLive\qBittorrent.ini" 'configs/qbittorrent/qBittorrent.ini'
    $qi = Join-Path $dst 'configs\qbittorrent\qBittorrent.ini'
    if (Test-Path $qi) {
        # theme path -> %QB_THEME_PATH%; drop the log path + save-path history
        $themePath = $null
        $clean = foreach ($line in (Get-Content $qi)) {
            if ($line -match '^General\\CustomUIThemePath=(.+)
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
if ($prof) {
    Write-Host "`n==> Firefox profile: $($prof.Name)" -ForegroundColor Cyan
    foreach ($f in @('prefs.js','containers.json','handlers.json','extension-preferences.json')) {
        Copy-IntoRepo (Join-Path $prof.FullName $f) "configs/firefox/$f"
    }
    # strip Sync account/identity lines and any user paths from prefs.js
    $pf = Join-Path $dst 'configs\firefox\prefs.js'
    if (Test-Path $pf) {
        $clean = Get-Content $pf | Where-Object {
            $_ -notmatch '^user_pref\("(services\.sync\.|identity\.fxaccounts\.)' -and
            $_ -notmatch '^user_pref\("browser\.download\.lastDir"' -and
            -not $_.Contains('C:\\Users\\')
        }
        Set-Content $pf $clean -Encoding UTF8
    }
    # clean extension list from the (machine-specific) extensions.json
    $extJson = Join-Path $prof.FullName 'extensions.json'
    if (Test-Path $extJson) {
        $addons = (Get-Content $extJson -Raw | ConvertFrom-Json).addons
        $list = foreach ($a in $addons) {
            [pscustomobject]@{
                id      = $a.id
                name    = $a.defaultLocale.name
                version = $a.version
                type    = $a.type
                enabled = -not $a.userDisabled
                source  = $a.sourceURI
            }
        }
        $list | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $dst 'configs\firefox\extension-list.json')
        Write-Host "  updated: configs/firefox/extension-list.json" -ForegroundColor Green
        # remind about extensions the auto-install policy doesn't cover yet
        $polFile = Join-Path $dst 'configs\firefox\policies.json'
        if (Test-Path $polFile) {
            $policyIds = (Get-Content $polFile -Raw | ConvertFrom-Json).policies.ExtensionSettings.PSObject.Properties.Name
            $uncovered = @($list | Where-Object {
                $_.enabled -and
                $_.type -eq 'extension' -and
                $_.id -notmatch '@mozilla\.(org|com)$' -and
                $policyIds -notcontains $_.id
            })
            if ($uncovered.Count) {
                Write-Warning "Extensions not in configs/firefox/policies.json (won't auto-install):"
                foreach ($u in $uncovered) { Write-Host "    $($u.id)  ($($u.name))" -ForegroundColor Yellow }
                Write-Host "    Add them to policies.json to have install.ps1 deploy them." -ForegroundColor Yellow
            }
        }
    }
} else {
    Write-Host "  skipped: no Firefox profile found" -ForegroundColor Yellow
}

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
) {
                $themePath = $Matches[1]
                'General\CustomUIThemePath=%QB_THEME_PATH%'
            } elseif ($line -notmatch '^FileLogger\\Path=' -and $line -notmatch '^SavePathHistory=') {
                $line
            }
        }
        Set-Content $qi $clean -Encoding UTF8
        Write-Host "  scrubbed: log path + save-path history (configs/qbittorrent/qBittorrent.ini)" -ForegroundColor Green
        # copy the .qbtheme from wherever the live ini points (undo ini escaping)
        if ($themePath) {
            $themeFile = $themePath.Replace('\\', '\')
            Copy-IntoRepo $themeFile "configs/qbittorrent/$(Split-Path $themeFile -Leaf)"
        }
    }
} else {
    Write-Host "  skipped: no qBittorrent config dir (%APPDATA%\qBittorrent)" -ForegroundColor Yellow
}

# Firefox profile files (scrubbed on the way in)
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
if ($prof) {
    Write-Host "`n==> Firefox profile: $($prof.Name)" -ForegroundColor Cyan
    foreach ($f in @('prefs.js','containers.json','handlers.json','extension-preferences.json')) {
        Copy-IntoRepo (Join-Path $prof.FullName $f) "configs/firefox/$f"
    }
    # strip Sync account/identity lines and any user paths from prefs.js
    $pf = Join-Path $dst 'configs\firefox\prefs.js'
    if (Test-Path $pf) {
        $clean = Get-Content $pf | Where-Object {
            $_ -notmatch '^user_pref\("(services\.sync\.|identity\.fxaccounts\.)' -and
            $_ -notmatch '^user_pref\("browser\.download\.lastDir"' -and
            -not $_.Contains('C:\\Users\\')
        }
        Set-Content $pf $clean -Encoding UTF8
    }
    # clean extension list from the (machine-specific) extensions.json
    $extJson = Join-Path $prof.FullName 'extensions.json'
    if (Test-Path $extJson) {
        $addons = (Get-Content $extJson -Raw | ConvertFrom-Json).addons
        $list = foreach ($a in $addons) {
            [pscustomobject]@{
                id      = $a.id
                name    = $a.defaultLocale.name
                version = $a.version
                type    = $a.type
                enabled = -not $a.userDisabled
                source  = $a.sourceURI
            }
        }
        $list | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $dst 'configs\firefox\extension-list.json')
        Write-Host "  updated: configs/firefox/extension-list.json" -ForegroundColor Green
        # remind about extensions the auto-install policy doesn't cover yet
        $polFile = Join-Path $dst 'configs\firefox\policies.json'
        if (Test-Path $polFile) {
            $policyIds = (Get-Content $polFile -Raw | ConvertFrom-Json).policies.ExtensionSettings.PSObject.Properties.Name
            $uncovered = @($list | Where-Object {
                $_.enabled -and
                $_.type -eq 'extension' -and
                $_.id -notmatch '@mozilla\.(org|com)$' -and
                $policyIds -notcontains $_.id
            })
            if ($uncovered.Count) {
                Write-Warning "Extensions not in configs/firefox/policies.json (won't auto-install):"
                foreach ($u in $uncovered) { Write-Host "    $($u.id)  ($($u.name))" -ForegroundColor Yellow }
                Write-Host "    Add them to policies.json to have install.ps1 deploy them." -ForegroundColor Yellow
            }
        }
    }
} else {
    Write-Host "  skipped: no Firefox profile found" -ForegroundColor Yellow
}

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
