# ==============================================================================
# POWERSHELL 7 PROFILE (Optimized for Speed & Windows Terminal)
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. FAST OH-MY-POSH INIT (Cached script loading)
# ------------------------------------------------------------------------------
$ompCache = "$env:TEMP\omp_cache.ps1"
# Active oh-my-posh theme: the remembered choice from 'theme <name>', else the default
$themePrefFile = "$HOME\Documents\PowerShell\.posh-theme"
$ompConfig     = "$HOME\Documents\PowerShell\themes\catppuccin.omp.json"
if (Test-Path $themePrefFile) {
    $savedTheme = (Get-Content $themePrefFile -Raw).Trim()
    if ($savedTheme -and (Test-Path $savedTheme)) { $ompConfig = $savedTheme }
}
$ompCmd = Get-Command oh-my-posh -ErrorAction SilentlyContinue

if ($ompCmd) {
    $cacheInvalid = -not (Test-Path $ompCache) -or
        ([System.IO.File]::GetLastWriteTime($ompCache) -lt [System.IO.File]::GetLastWriteTime($ompCmd.Source)) -or
        ((Test-Path $ompConfig) -and ([System.IO.File]::GetLastWriteTime($ompCache) -lt [System.IO.File]::GetLastWriteTime($ompConfig))) -or
        ([System.IO.File]::GetLastWriteTime($ompCache) -lt (Get-Date).AddDays(-7))

    if ($cacheInvalid) {
        oh-my-posh init pwsh --config $ompConfig | Out-File $ompCache -Encoding utf8
    }
    . $ompCache
}

# ------------------------------------------------------------------------------
# 2. PSREADLINE, KEYBINDINGS & CATPPUCCIN $PSSTYLE
# ------------------------------------------------------------------------------
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle InlineView
Set-PSReadLineOption -HistoryNoDuplicates
Set-PSReadLineOption -EditMode Windows
Set-PSReadLineOption -MaximumHistoryCount 8192  # default is 4096

# Completion, prediction toggle & history navigation
Set-PSReadLineKeyHandler -Key Tab              -Function MenuComplete
Set-PSReadLineKeyHandler -Key F2               -Function SwitchPredictionView
Set-PSReadLineKeyHandler -Key UpArrow          -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow        -Function HistorySearchForward
Set-PSReadLineKeyHandler -Key 'Alt+.'          -Function YankLastArg
Set-PSReadLineKeyHandler -Key 'Ctrl+Backspace' -Function BackwardKillWord

# Catppuccin Mocha accents for native file listings
$PSStyle.FileInfo.Directory    = "`e[38;2;203;166;247m" # Mauve
$PSStyle.FileInfo.SymbolicLink = "`e[38;2;116;199;236m" # Sapphire
$PSStyle.FileInfo.Executable   = "`e[38;2;166;227;161m" # Green

# --- Auto-correct mistyped commands (fuzzy match on CommandNotFound) ---------
# PowerShell's built-in hint only tells you the fix ('The most similar commands
# are: notepad'); this swaps in the closest match and RUNS it, with a notice.
# Only plain words are corrected, and only close matches are accepted.
# Toggle with 'cmdfix'.
if ($PSVersionTable.PSVersion -ge [version]'7.4') {
    $global:__CmdFix = {
        # The engine invokes this as (sender, eventArgs): $args[1] holds the
        # CommandLookupEventArgs (param($eventArgs) would bind the sender!)
        $eventArgs = $args[1]
        if ($null -eq $eventArgs) { return }
        $name = $eventArgs.CommandName
        if ($name -notmatch '^[a-z][\w.-]*$') { return }   # plain words only
        $best = $null
        try {
            $best = Get-Command -Name $name -UseFuzzyMatching -FuzzyMinimumDistance 3 -ErrorAction SilentlyContinue |
                Select-Object -First 1
        } catch { return }
        if (-not $best) { return }
        $display = if ($best.CommandType -eq 'Application') { [IO.Path]::GetFileNameWithoutExtension($best.Name) } else { $best.Name }
        if ($display -eq $name) { return }
        Write-Host "  ~ '$name' -> '$display'  (auto-corrected; 'cmdfix' toggles this)" -ForegroundColor DarkYellow
        $eventArgs.Command = $best
    }
    $ExecutionContext.InvokeCommand.CommandNotFoundAction = $global:__CmdFix
}

function Toggle-CmdAutocorrect {
    <#
    .SYNOPSIS
    Toggles the mistyped-command auto-correct on/off for this session.
    #>
    if ($ExecutionContext.InvokeCommand.CommandNotFoundAction) {
        $ExecutionContext.InvokeCommand.CommandNotFoundAction = $null
        Write-Host "Auto-correct OFF - mistyped commands only get the default hint." -ForegroundColor Yellow
    } elseif (Get-Variable __CmdFix -Scope Global -ErrorAction SilentlyContinue) {
        $ExecutionContext.InvokeCommand.CommandNotFoundAction = $global:__CmdFix
        Write-Host "Auto-correct ON." -ForegroundColor Green
    } else {
        Write-Host "Auto-correct is not available (needs PowerShell 7.4+)." -ForegroundColor Red
    }
}
Set-Alias cmdfix Toggle-CmdAutocorrect

# ------------------------------------------------------------------------------
# 3. LAZY-LOADED TERMINAL ICONS (Loads on first 'ls' / 'dir' execution)
# ------------------------------------------------------------------------------
function ls {
    <#
    .SYNOPSIS
    Lists directory contents, lazy-loading Terminal-Icons for the glyphs on first use.
    #>
    if (-not (Get-Module -Name Terminal-Icons)) {
        Import-Module -Name Terminal-Icons -ErrorAction SilentlyContinue
    }
    Get-ChildItem @args
}
Set-Alias -Name dir -Value ls -Option AllScope -Force

# ------------------------------------------------------------------------------
# 4. CUSTOM FUNCTIONS & ALIASES
# ------------------------------------------------------------------------------

# --- Elevation Helper ---
function Test-IsAdmin {
    <#
    .SYNOPSIS
    Returns $true when the current session runs elevated (Administrator).
    #>
    ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator
    )
}

# --- Package Management ---

# 1. Upgrade Chocolatey only
function Update-Choco {
    <#
    .SYNOPSIS
    Upgrades all Chocolatey packages.
    .DESCRIPTION
    Runs 'sudo choco upgrade all -y'; needs Windows sudo or an elevated shell.
    #>
    if (-not (Get-Command sudo -ErrorAction SilentlyContinue)) {
        Write-Host "==> 'sudo' is not available. Enable Windows sudo (Settings > System > For developers) or run from an elevated shell." -ForegroundColor Red
        return
    }
    Write-Host "==> Upgrading Chocolatey packages..." -ForegroundColor Cyan
    sudo choco upgrade all -y
}

# 2. Upgrade Winget (all or specific app)
function Update-Winget {
    <#
    .SYNOPSIS
    Upgrades a specific Winget package, or all installed ones.
    .DESCRIPTION
    Runs silently, accepting package and source agreements.
    .EXAMPLE
    Update-Winget -PackageId Mozilla.Firefox
    #>
    param([string]$PackageId)
    $flags = @('--silent', '--accept-package-agreements', '--accept-source-agreements')
    if ($PackageId) {
        Write-Host "==> Upgrading Winget package: $PackageId..." -ForegroundColor Cyan
        winget upgrade --id $PackageId @flags
    } else {
        Write-Host "==> Upgrading all Winget packages..." -ForegroundColor Cyan
        winget upgrade --all @flags
    }
}

# Helper: Run 'winget upgrade' as a clean, aligned table (parses winget's output)
function Get-WingetPending {
    <#
    .SYNOPSIS
    Lists pending Winget updates as a clean, aligned table with a summary line.
    .DESCRIPTION
    winget's own table ignores the terminal width once its output is captured,
    so the columns collide and wrap. This helper locates the table in winget's
    output, parses it into objects and re-renders it with Format-Table, which
    always matches the current window width.
    .EXAMPLE
    Get-WingetPending
    #>
    $prevEncoding = [Console]::OutputEncoding
    [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
    try {
        $raw = @(winget upgrade)
        $noise = 'cannot be determined|have pins|--include-unknown|--include-pinned'

        # Find the table: a separator line like '----  ----  ------  -----'
        $sepIdx = -1
        for ($i = 0; $i -lt $raw.Count; $i++) {
            if ($raw[$i] -match '^\s*-{2,}(\s+-{2,})+') { $sepIdx = $i; break }
        }
        if ($sepIdx -lt 1) {
            # No table, just prose ('No available upgrade found.' or errors)
            $raw | Where-Object { $_.Trim() -and $_ -notmatch $noise -and $_ -notmatch '^\s*[-\\|/]\s*$' }
            return
        }

        # Derive each column's [start, end) offsets from the separator line
        $header = $raw[$sepIdx - 1]
        $sep   = $raw[$sepIdx]
        $spans = @(); $pos = 0
        while ($pos -lt $sep.Length) {
            if ($sep[$pos] -eq '-') {
                $end = $pos
                while ($end -lt $sep.Length -and $sep[$end] -eq '-') { $end++ }
                $spans += ,@($pos, $end); $pos = $end
            } else { $pos++ }
        }
        $names = foreach ($s in $spans) {
            $header.Substring($s[0], [Math]::Min($s[1] - $s[0], $header.Length - $s[0])).Trim()
        }

        # Slice each row at those offsets, until the first blank line
        $rows = [System.Collections.Generic.List[object]]::new()
        $i = $sepIdx + 1
        for (; $i -lt $raw.Count -and $raw[$i].Trim(); $i++) {
            $line = $raw[$i]
            $obj = [ordered]@{}
            for ($c = 0; $c -lt $spans.Count; $c++) {
                $s = $spans[$c][0]
                $e = [Math]::Min($spans[$c][1], $line.Length)
                $obj[$names[$c]] = if ($line.Length -gt $s) { $line.Substring($s, $e - $s).Trim() } else { '' }
            }
            $entry = [pscustomobject]$obj
            # A name long enough to wrap lands on its own line: other columns empty
            if ($rows.Count -and -not $entry.($names[1]) -and -not $entry.($names[2])) {
                $last = $rows[$rows.Count - 1]
                $last.($names[0]) = "$($last.($names[0])) $($entry.($names[0]))"
            } else {
                $rows.Add($entry)
            }
        }

        # Canonical column names: Name, Id, Version, Available, Source
        $iN = [array]::IndexOf($names, 'Name');    $iI = [array]::IndexOf($names, 'Id')
        $iV = [array]::IndexOf($names, 'Version'); $iA = [array]::IndexOf($names, 'Available')
        $iS = [array]::IndexOf($names, 'Source')
        if (-1 -in $iN, $iI, $iV, $iA, $iS) {
            # Unexpected layout: print the raw output as-is
            $raw | Where-Object { $_.Trim() -and $_ -notmatch $noise }
            return
        }
        $updates = foreach ($r in $rows) {
            [pscustomobject][ordered]@{
                Name    = $r.($names[$iN])
                Id      = $r.($names[$iI])
                Current = $r.($names[$iV])
                Latest  = $r.($names[$iA])
                Source  = $r.($names[$iS])
            }
        }

        if ($updates) {
            $updates | Sort-Object Name | Format-Table -AutoSize -Wrap
            Write-Host ("  {0} winget update{1} pending. Run 'upwinget' to install them." -f @($updates).Count, $(if (@($updates).Count -ne 1) { 's' })) -ForegroundColor Yellow
        } else {
            Write-Host "  All winget packages are up to date." -ForegroundColor Green
        }
        # Any remaining prose after the table (source warnings etc.)
        if ($i -lt $raw.Count) {
            $footer = @($raw[$i..($raw.Count - 1)] | Where-Object { $_.Trim() -and $_ -notmatch $noise })
            foreach ($f in $footer) { Write-Host "  $f" -ForegroundColor DarkGray }
        }
    } finally {
        [Console]::OutputEncoding = $prevEncoding
    }
}

# 3. Check for pending updates across all managers (non-destructive)
function Get-PackageUpdates {
    <#
    .SYNOPSIS
    Non-destructive check for pending Chocolatey and Winget updates.
    #>
    Write-Host "==> Checking Chocolatey..." -ForegroundColor Cyan
    choco outdated

    Write-Host "`n==> Checking Winget..." -ForegroundColor Cyan
    Get-WingetPending
}

# 4. Standard workflow: Auto-upgrade Choco, then list Winget updates to inspect
function Update-System {
    <#
    .SYNOPSIS
    Upgrades Chocolatey packages, then lists pending Winget updates to inspect.
    #>
    if (-not (Get-Command sudo -ErrorAction SilentlyContinue)) {
        Write-Host "==> 'sudo' is not available. Enable Windows sudo (Settings > System > For developers) or run from an elevated shell." -ForegroundColor Red
        $global:LastChocoExit = 1
        return
    }
    Write-Host "==> Upgrading Chocolatey packages..." -ForegroundColor Cyan
    sudo choco upgrade all -y
    $global:LastChocoExit = $LASTEXITCODE

    Write-Host "`n==> Pending Winget updates:" -ForegroundColor Cyan
    Get-WingetPending
}

# 5. Update installed PowerShell modules (gallery modules only)
function Update-PSModules {
    <#
    .SYNOPSIS
    Updates installed PowerShell gallery modules.
    .DESCRIPTION
    Uses Update-PSResource when available (PSResourceGet), else Update-Module.
    #>
    Write-Host "==> Updating PowerShell modules..." -ForegroundColor Cyan
    if (Get-Command Update-PSResource -ErrorAction SilentlyContinue) {
        Update-PSResource -ErrorAction SilentlyContinue
    } else {
        Get-InstalledModule | Update-Module -ErrorAction SilentlyContinue
    }
}

Set-Alias checkup   Get-PackageUpdates
Set-Alias updateall Update-System
Set-Alias upchoco   Update-Choco
Set-Alias upwinget  Update-Winget
Set-Alias upmods    Update-PSModules

# --- Small Helpers (touch, extract & safe delete) ---
# touch: update timestamp or create empty file(s), like Unix touch
function touch {
    <#
    .SYNOPSIS
    Creates empty file(s), or updates their last-write timestamp, like Unix touch.
    #>
    param([Parameter(Mandatory, ValueFromRemainingArguments)][string[]]$Path)
    foreach ($p in $Path) {
        if (Test-Path $p) { (Get-Item $p).LastWriteTime = Get-Date }
        else { New-Item -ItemType File -Path $p | Out-Null }
    }
}


function wu {
    <#
    .SYNOPSIS
    Upgrades a single installed app by a short keyword, via Winget.
    .DESCRIPTION
    Case-insensitive substring match on Name or Id. With several matches you get
    a numbered list to pick from.
    .EXAMPLE
    wu occt
    #>
    param([Parameter(Mandatory)][string]$Query)
    $found = @(Get-WinGetPackage | Where-Object { $_.Name -like "*$Query*" -or $_.Id -like "*$Query*" })
    if ($found.Count -eq 0) { Write-Warning "No installed app matching '$Query'."; return }
    if ($found.Count -gt 1) {
        for ($i = 0; $i -lt $found.Count; $i++) {
            "{0,2}. {1}  ->  {2}" -f ($i + 1), $found[$i].Name, $found[$i].Id
        }
        $pick = Read-Host "Enter a number to upgrade (Enter to cancel)"
        if ($pick -match '^\d+$' -and [int]$pick -ge 1 -and [int]$pick -le $found.Count) {
            winget upgrade -e --id $found[[int]$pick - 1].Id
        }
        return
    }
    winget upgrade -e --id $found[0].Id
}

# extract: unzip or untar any archive into the current folder
function extract {
    <#
    .SYNOPSIS
    Extracts zip/tar (and rar/7z via 7-Zip) archives into the current folder.
    .EXAMPLE
    extract downloaded.zip
    #>
    param([Parameter(Mandatory)][string]$Path)
    if (-not (Test-Path $Path)) { Write-Host "Archive not found: $Path" -ForegroundColor Red; return }
    switch -Regex ($Path) {
        "\.zip$" { Expand-Archive -Path $Path -DestinationPath (Get-Location).Path }
        "\.tar$|\.tar\.(gz|bz2|xz)$|\.t(gz|bz2|xz)$" { tar -xf $Path }
        "\.(rar|7z)$" {
            $7z = Get-Command 7z -ErrorAction SilentlyContinue
            if (-not $7z -and (Test-Path "${env:ProgramFiles}\7-Zip\7z.exe")) { $7z = "${env:ProgramFiles}\7-Zip\7z.exe" }
            if ($7z) { & $7z x $Path -y }
            else { Write-Host "7-Zip not found. Install it with 'winget install 7zip.7zip' to extract .rar/.7z." -ForegroundColor Red }
        }
        default { Write-Host "Unsupported archive type: $Path" -ForegroundColor Red }
    }
}

# rmsoft: send file(s)/folder(s) to the Recycle Bin instead of deleting permanently
function rmsoft {
    <#
    .SYNOPSIS
    Moves file(s)/folder(s) to the Recycle Bin instead of deleting permanently.
    .EXAMPLE
    rmsoft old-report.docx, temp-folder
    #>
    param([Parameter(Mandatory)][string[]]$Path)
    Add-Type -AssemblyName Microsoft.VisualBasic
    foreach ($p in $Path) {
        if (-not (Test-Path $p)) { Write-Host "Not found: $p" -ForegroundColor Red; continue }
        $full = (Resolve-Path $p).Path
        if (Test-Path $full -PathType Container) {
            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($full, "OnlyErrorDialogs", "SendToRecycleBin")
            } else {
            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($full, "OnlyErrorDialogs", "SendToRecycleBin")
        }
        Write-Host "Recycled: $p" -ForegroundColor Green
    }
}

# --- Google Drive helpers (via the Drive for Desktop mount, usually G:) ---

# Helper: locate the 'My Drive' root on the Google Drive mount
function Get-GDriveRoot {
    <#
    .SYNOPSIS
    Locates the 'My Drive' root on the Google Drive mount (G:) or its local mirror.
    #>
    if (-not (Get-PSDrive -Name G -ErrorAction SilentlyContinue)) {
        Write-Host "G: drive not found. Is Google Drive for Desktop installed and running?" -ForegroundColor Red
        return
    }
    # Layout 1: a real 'My Drive' folder under G:\ (may be hidden, hence -Force)
    $myDrive = Get-ChildItem 'G:\' -Directory -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^(My|Mon|Mijn) Drive$' } |
        Select-Object -First 1
    if ($myDrive) { return $myDrive.FullName }
    # Layout 2: the documented direct path even if enumeration hides it
    if (Test-Path 'G:\My Drive' -PathType Container) { return 'G:\My Drive' }
    # Layout 3: mirror mode - the drive letter only holds a shortcut and the real
    # files live in the local mirror folder under the user profile
    if (Test-Path "$env:USERPROFILE\My Drive" -PathType Container) { return "$env:USERPROFILE\My Drive" }
    # Layout 4: shortcut-only root (e.g. 'My Drive.lnk') -> resolve its target
    $lnk = Get-ChildItem 'G:\' -Filter '*.lnk' -ErrorAction SilentlyContinue |
        Where-Object { $_.BaseName -match '^(My|Mon|Mijn) Drive$' } |
        Select-Object -First 1
    if ($lnk) {
        $shell = New-Object -ComObject WScript.Shell
        $target = $shell.CreateShortcut($lnk.FullName).TargetPath
        if ($target -and (Test-Path -LiteralPath $target)) { return $target }
    }
    # Last resort: the mount root itself
    'G:\'
}

# gup: upload file(s)/folder(s) to Google Drive
# e.g. 'gup report.pdf' (My Drive root) or 'gup *.zip -To Photos' (created if missing)
function Send-GDrive {
    <#
    .SYNOPSIS
    Uploads file(s)/folder(s) to Google Drive.
    .DESCRIPTION
    Copies into the My Drive root, or into the -To subfolder (created if missing);
    Drive for Desktop then syncs it to the cloud.
    .EXAMPLE
    gup report.pdf -To Photos
    #>
    param(
        [Parameter(Mandatory, Position = 0, ValueFromRemainingArguments)][string[]]$Path,
        [string]$To
    )
    $root = Get-GDriveRoot
    if (-not $root) { return }
    $dest = if ($To) { Join-Path $root $To } else { $root }
    if (-not (Test-Path -LiteralPath $dest)) { New-Item -ItemType Directory -Path $dest -Force | Out-Null }
    foreach ($p in $Path) {
        if (-not (Test-Path $p)) { Write-Host "Not found: $p" -ForegroundColor Red; continue }
        Copy-Item -Path $p -Destination $dest -Recurse -Force
        Write-Host "Uploading: $p -> $dest (syncs via Drive for Desktop)" -ForegroundColor Green
    }
}

# gls: list Google Drive contents, e.g. 'gls' or 'gls Photos'
function Get-GDriveChild {
    <#
    .SYNOPSIS
    Lists Google Drive contents, optionally inside a subfolder.
    .EXAMPLE
    gls Photos
    #>
    param([string]$Folder)
    $root = Get-GDriveRoot
    if (-not $root) { return }
    $target = if ($Folder) { Join-Path $root $Folder } else { $root }
    if (-not (Test-Path -LiteralPath $target)) { Write-Host "Folder not found on Drive: $Folder" -ForegroundColor Red; return }
    Get-ChildItem -LiteralPath $target
}

# gdc: jump into a Google Drive folder, e.g. 'gdc Photos'
function Set-GDriveLocation {
    <#
    .SYNOPSIS
    Changes the current location into a Google Drive folder.
    .EXAMPLE
    gdc Photos
    #>
    param([string]$Folder)
    $root = Get-GDriveRoot
    if (-not $root) { return }
    $target = if ($Folder) { Join-Path $root $Folder } else { $root }
    if (-not (Test-Path -LiteralPath $target)) { Write-Host "Folder not found on Drive: $Folder" -ForegroundColor Red; return }
    Set-Location -LiteralPath $target
}

Set-Alias gup Send-GDrive
Set-Alias gls Get-GDriveChild
Set-Alias gdc Set-GDriveLocation

# --- Dotfiles Sync (github.com/Timourgv/dotfiles) ---
# dotfiles: workflow reminder for the dotfiles repo
#   'dotfiles'       show the pull / export / commit / push cheat card
#   'dotfiles pull'  git pull in ~\dotfiles (always pull BEFORE exporting)
#   'dotfiles sync'  pull + run export.ps1, then you review and push
function Sync-Dotfiles {
    <#
    .SYNOPSIS
    Reminder and helper for the dotfiles repo (github.com/Timourgv/dotfiles).
    .DESCRIPTION
    No args  : prints the pull / export / commit / push cheat card.
    pull     : git pull in the clone (~\dotfiles).
    sync     : pull, then run export.ps1 (stages changes; never commits).
    #>
    param([string]$Action = '')

    $repo = Join-Path $HOME 'dotfiles'
    $mauve  = "`e[38;2;203;166;247m"
    $green  = "`e[38;2;166;227;161m"
    $yellow = "`e[38;2;249;226;175m"
    $blue   = "`e[38;2;137;180;250m"
    $muted  = "`e[38;2;108;112;134m"
    $reset  = "`e[0m"

    if (-not (Test-Path (Join-Path $repo '.git'))) {
        Write-Host "Clone not found at $repo" -ForegroundColor Red
        Write-Host "Fresh machine? git clone https://github.com/Timourgv/dotfiles.git ~\dotfiles  then run .\install.ps1"
        return
    }

    switch ($Action) {
        'pull' {
            git -C $repo pull
        }
        'sync' {
            Write-Host "$mauve==> git pull$reset"
            git -C $repo pull
            Write-Host "$mauve==> .\export.ps1$reset"
            Push-Location $repo
            .\export.ps1
            Pop-Location
            Write-Host ""
            Write-Host "$yellow Review the staged diff, then:$reset"
            Write-Host "$muted    git -C ~\dotfiles diff --cached$reset"
            Write-Host "$green    git -C ~\dotfiles commit -m 'Sync dotfiles'$reset"
            Write-Host "$green    git -C ~\dotfiles push$reset"
        }
        default {
            Write-Host ""
            Write-Host "$mauve  dotfiles$reset $muted- github.com/Timourgv/dotfiles (clone: ~\dotfiles)$reset"
            Write-Host ""
            Write-Host "$green  1. Pull$reset   $muted(always before exporting - the privacy scrub lives in the repo)$reset"
            Write-Host "     git -C ~\dotfiles pull"
            Write-Host ""
            Write-Host "$green  2. Export$reset  $muted(copies live configs, refreshes package exports, auto-scrubs)$reset"
            Write-Host "     cd ~\dotfiles; .\export.ps1"
            Write-Host ""
            Write-Host "$green  3. Review$reset $muted(watch configs\firefox\ and configs\mpc-hc\ for personal data)$reset"
            Write-Host "     git diff --cached"
            Write-Host ""
            Write-Host "$green  4. Ship it$reset"
            Write-Host "     git commit -m 'Sync dotfiles'; git push"
            Write-Host ""
            Write-Host "$blue  shortcuts:$reset $muted'dotfiles pull' / 'dotfiles sync'  |  fresh machine: git clone + .\install.ps1$reset"
            Write-Host ""
        }
    }
}
Set-Alias dotfiles Sync-Dotfiles

# --- Gaming & Modding (Vortex Launcher with Tab-Completion) ---
function Open-VortexGame {
    <#
    .SYNOPSIS
    Launches Vortex for a game, optionally with a profile. Tab-completes game IDs.
    .EXAMPLE
    vortexgame skyrimse
    #>
    param(
        [Parameter(Mandatory, Position = 0)]
        [ArgumentCompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
            $vortexData = "$env:APPDATA\Vortex"
            if (Test-Path $vortexData) {
                $excluded = @(
                    'blob_storage', 'Cache', 'Code Cache', 'CrashDumps', 'databases',
                    'DawnCache', 'DawnGraphiteCache', 'DawnWebGPUCache', 'dictionaries',
                    'GPUCache', 'IndexedDB', 'Local Storage', 'logs', 'metaserver',
                    'Network', 'plugins', 'sentry', 'Session Storage', 'Shared Dictionary',
                    'temp', 'WebStorage'
                )
                Get-ChildItem -Path $vortexData -Directory -ErrorAction SilentlyContinue |
                    Where-Object { $_.Name -notin $excluded -and $_.Name -notlike 'state*' -and $_.Name -like "$wordToComplete*" } |
                    ForEach-Object {
                        [System.Management.Automation.CompletionResult]::new($_.Name, $_.Name, 'ParameterValue', "Vortex game: $($_.Name)")
                    }
            }
        })]
        [string]$GameId,

        [Parameter(Position = 1)]
        [string]$ProfileId
    )

    $vortexExe = "${env:ProgramFiles}\Black Tree Gaming Ltd\Vortex\Vortex.exe"
    if (-not (Test-Path $vortexExe)) {
        $regPath = Get-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -like 'Vortex*' -and $_.InstallLocation } |
            Select-Object -First 1 -ExpandProperty InstallLocation
        if ($regPath) {
            $vortexExe = Join-Path $regPath 'Vortex.exe'
        }
    }

    if (-not (Test-Path $vortexExe)) {
        Write-Host "Vortex.exe not found. Check your installation path." -ForegroundColor Red
        return
    }

    $vortexArgs = @("--game", $GameId)
    if ($ProfileId) {
        $vortexArgs += @("--profile", $ProfileId)
    }

    Start-Process -FilePath $vortexExe -ArgumentList $vortexArgs
}
Set-Alias vortexgame Open-VortexGame

# --- Vanguard Management (Requires elevation) ---
function Stop-Vanguard {
    <#
    .SYNOPSIS
    Disables and stops Riot Vanguard services completely (needs elevation).
    #>
    if (-not (Test-IsAdmin)) {
        Write-Host "Run this from an elevated terminal (or via sudo) to modify Vanguard services." -ForegroundColor Red
        return
    }
    Write-Host "Disabling & Stopping Vanguard..." -ForegroundColor Yellow
    Set-Service -Name "vgc" -StartupType Disabled -ErrorAction SilentlyContinue
    Set-Service -Name "vgk" -StartupType Disabled -ErrorAction SilentlyContinue

    Stop-Service -Name "vgc" -Force -ErrorAction SilentlyContinue
    Stop-Service -Name "vgk" -Force -ErrorAction SilentlyContinue

    Stop-Process -Name "vgtray" -Force -ErrorAction SilentlyContinue
    Write-Host "Vanguard is completely off." -ForegroundColor Green
}

function Start-VanguardReboot {
    <#
    .SYNOPSIS
    Re-enables Vanguard services and reboots the PC (needs elevation).
    #>
    if (-not (Test-IsAdmin)) {
        Write-Host "Run this from an elevated terminal (or via sudo) to modify Vanguard services." -ForegroundColor Red
        return
    }
    Write-Host "Enabling Vanguard & Rebooting..." -ForegroundColor Red
    Set-Service -Name "vgc" -StartupType Manual -ErrorAction SilentlyContinue
    Set-Service -Name "vgk" -StartupType System -ErrorAction SilentlyContinue
    Restart-Computer -Force
}

Set-Alias stopvg  Stop-Vanguard
Set-Alias startvg Start-VanguardReboot

# --- Hardware & Network Helpers ---
function Get-HyperThreadStatus {
    <#
    .SYNOPSIS
    Shows CPU name, physical cores and logical processors.
    #>
    Get-CimInstance -ClassName Win32_Processor | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors
}
Set-Alias hypert Get-HyperThreadStatus

function Get-NetAdapters {
    <#
    .SYNOPSIS
    Lists your network adapters.
    #>
    Get-NetAdapter | Format-Table Name, InterfaceDescription -AutoSize
}
function Ethernet-On {
    <#
    .SYNOPSIS
    Enables the 'Ethernet' adapter (needs elevation).
    #>
    Enable-NetAdapter -Name "Ethernet"
}
function Ethernet-Off {
    <#
    .SYNOPSIS
    Disables the 'Ethernet' adapter (needs elevation).
    #>
    Disable-NetAdapter -Name "Ethernet"
}

Set-Alias getnet      Get-NetAdapters
Set-Alias etherneton  Ethernet-On
Set-Alias ethernetoff Ethernet-Off

# --- Quick Public & Local IP ---
function Get-MyIP {
    <#
    .SYNOPSIS
    Shows your local and public IPv4 addresses.
    #>
    $publicIP = try {
        (Invoke-RestMethod -Uri "https://api.ipify.org?format=json" -TimeoutSec 3).ip
    } catch {
        "Unavailable"
    }
    $localIP = (Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias "Ethernet*","Wi-Fi*" -AddressState Preferred -ErrorAction SilentlyContinue).IPAddress
    [PSCustomObject]@{
        LocalIP  = $localIP -join ', '
        PublicIP = $publicIP
    }
}
Set-Alias myip Get-MyIP

# --- Port Inspection (Single-pass process lookup) ---
function Get-ListeningPorts {
    <#
    .SYNOPSIS
    Lists all listening TCP ports with the owning process names.
    #>
    $procs = @{}
    Get-Process | ForEach-Object { $procs[$_.Id] = $_.ProcessName }

    Get-NetTCPConnection -State Listen |
        Sort-Object LocalPort |
        Select-Object LocalAddress, LocalPort, OwningProcess, @{
            N = 'ProcessName'
            E = { $procs[[int]$_.OwningProcess] }
        }
}
Set-Alias ports Get-ListeningPorts

# --- Flush DNS ---
function Flush-Dns {
    <#
    .SYNOPSIS
    Clears the Windows DNS resolver cache.
    #>
    Clear-DnsClientCache
    Write-Host "DNS Resolver Cache Flushed." -ForegroundColor Green
}
Set-Alias flushdns Flush-Dns

# --- System Helpers (uptime, drives, killname, mountiso, sha256, startup) ---

# uptime: when the PC last booted and how long it has been up
function Get-Uptime {
    <#
    .SYNOPSIS
    Shows when the PC last booted and how long it has been up.
    #>
    $boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
    $up = (Get-Date) - $boot
    [PSCustomObject]@{
        LastBoot = $boot
        Uptime   = '{0}d {1:00}h {2:00}m' -f $up.Days, $up.Hours, $up.Minutes
    }
}
Set-Alias uptime Get-Uptime

# drives: used/free space per local drive
function Get-DriveSpace {
    <#
    .SYNOPSIS
    One-table overview of used and free space on every local drive.
    #>
    Get-Volume | Where-Object { $_.DriveLetter } | Sort-Object DriveLetter | ForEach-Object {
        $sizeGB = [math]::Round($_.Size / 1GB, 1)
        $freeGB = [math]::Round($_.SizeRemaining / 1GB, 1)
        $pct = if ($_.Size -gt 0) { [math]::Round(100 - ($_.SizeRemaining / $_.Size * 100), 1) } else { 0 }
        [PSCustomObject]@{
            Drive = "$($_.DriveLetter):"
            Label = $_.FileSystemLabel
            Used  = "$pct %"
            Free  = "$freeGB GB"
            Total = "$sizeGB GB"
        }
    }
}
Set-Alias drives Get-DriveSpace

# killname: stop processes by name fragment (pkill-style)
function Stop-ProcessByName {
    <#
    .SYNOPSIS
    Stops every process whose name contains the given fragment.
    .EXAMPLE
    killname qbittorrent
    #>
    param([Parameter(Mandatory)][string]$Name)
    $procs = Get-Process -Name "*$Name*" -ErrorAction SilentlyContinue
    if (-not $procs) { Write-Host "No process matches '$Name'." -ForegroundColor Yellow; return }
    foreach ($p in $procs) {
        try {
            Stop-Process -Id $p.Id -Force -ErrorAction Stop
            Write-Host "Stopped: $($p.ProcessName) (PID $($p.Id))" -ForegroundColor Green
        } catch {
            Write-Host "Could not stop $($p.ProcessName): $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}
Set-Alias killname Stop-ProcessByName

# mountiso: mount an ISO file and show its drive letter
function Mount-Iso {
    <#
    .SYNOPSIS
    Mounts an ISO file as a virtual DVD drive and prints the drive letter.
    .EXAMPLE
    mountiso archlinux.iso
    #>
    param([Parameter(Mandatory)][string]$Path)
    if (-not (Test-Path $Path)) { Write-Host "Not found: $Path" -ForegroundColor Red; return }
    $img = Mount-DiskImage -ImagePath (Resolve-Path $Path).Path -PassThru
    $letter = ($img | Get-Volume).DriveLetter
    Write-Host "Mounted: $Path -> $letter`:" -ForegroundColor Green
}
Set-Alias mountiso Mount-Iso

# umountiso: unmount ISO files ('umountiso' alone unmounts all of them)
function Dismount-Iso {
    <#
    .SYNOPSIS
    Unmounts ISO files. Without arguments, unmounts every mounted ISO.
    .EXAMPLE
    umountiso archlinux.iso
    #>
    param([string]$Path)
    if ($Path) {
        if (-not (Test-Path $Path)) { Write-Host "Not found: $Path" -ForegroundColor Red; return }
        Dismount-DiskImage -ImagePath (Resolve-Path $Path).Path | Out-Null
        Write-Host "Unmounted: $Path" -ForegroundColor Green
    } else {
        $mounted = Get-DiskImage | Where-Object { $_.Attached }
        if (-not $mounted) { Write-Host "No mounted ISOs." -ForegroundColor Yellow; return }
        foreach ($m in $mounted) {
            Dismount-DiskImage -ImagePath $m.ImagePath | Out-Null
            Write-Host "Unmounted: $($m.ImagePath)" -ForegroundColor Green
        }
    }
}
Set-Alias umountiso Dismount-Iso

# sha256: SHA-256 (default) / SHA-1 / MD5 hash of a file
function Get-Sha256 {
    <#
    .SYNOPSIS
    Prints a file hash in lowercase, for verifying downloads.
    .EXAMPLE
    sha256 win11.iso
    #>
    param([Parameter(Mandatory)][string]$Path, [ValidateSet('SHA256','SHA1','MD5')][string]$Algorithm = 'SHA256')
    if (-not (Test-Path $Path)) { Write-Host "Not found: $Path" -ForegroundColor Red; return }
    (Get-FileHash -Path $Path -Algorithm $Algorithm).Hash.ToLower()
}
Set-Alias sha256 Get-Sha256

# startup: list everything registered to launch at sign-in
function Get-StartupItems {
    <#
    .SYNOPSIS
    Lists registered startup items (Run keys, Startup folders and friends).
    #>
    $mySid = [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    Get-CimInstance Win32_StartupCommand |
        Sort-Object Location, Name |
        ForEach-Object {
            $loc = if ($_.Location) { $_.Location } else { 'Unknown' }
            # your own SID shows up as HKU\S-1-5-...: shorten it to HKCU
            $loc = $loc -replace "^HKU\\$mySid\\", 'HKCU\'
            # collapse long registry paths / startup folder paths to a short label
            $src = switch -Regex ($loc) {
                '^HKLM\\'     { 'HKLM ' + (($loc -split '\\')[-1]); break }
                '^HKCU\\'     { 'HKCU ' + (($loc -split '\\')[-1]); break }
                'Roaming'     { 'User Startup folder'; break }
                'ProgramData' { 'All Users Startup folder'; break }
                default       { $loc }
            }
            [PSCustomObject]@{
                Name    = $_.Name
                Source  = $src
                Command = $_.Command
            }
        } | Format-Table -AutoSize -Wrap
}
Set-Alias startup Get-StartupItems

# --- Hardware Quick Checks ---
function Get-GpuStatus {
    <#
    .SYNOPSIS
    NVIDIA GPU snapshot: temperature, core/memory load, VRAM and power draw.
    #>
    if (-not (Get-Command nvidia-smi -ErrorAction SilentlyContinue)) {
        Write-Host "nvidia-smi not found in PATH." -ForegroundColor Red
        return
    }
    $parts = (nvidia-smi --query-gpu=name,temperature.gpu,utilization.gpu,utilization.memory,memory.used,memory.total,power.draw --format=csv,noheader,nounits) -split ',\s*'
    [PSCustomObject]@{
        GPU      = $parts[0]
        Temp     = "$($parts[1]) °C"
        CoreLoad = "$($parts[2]) %"
        MemLoad  = "$($parts[3]) %"
        VRAM     = "$($parts[4]) / $($parts[5]) MiB"
        Power    = "$($parts[6]) W"
    }
}
Set-Alias gpu Get-GpuStatus

function Get-DiskHealth {
    <#
    .SYNOPSIS
    Physical disk overview: operational status, health and temperature.
    #>
    Get-PhysicalDisk | Select-Object DeviceId, FriendlyName, OperationalStatus, HealthStatus, Temperature
}
Set-Alias diskhealth Get-DiskHealth

# --- Editor Overrides ---
function Start-Notepad {
    <#
    .SYNOPSIS
    Opens file(s) in Notepad++ when installed, otherwise plain notepad.
    #>
    $nppPath   = "${env:ProgramFiles}\Notepad++\notepad++.exe"
    $nppPath32 = "${env:ProgramFiles(x86)}\Notepad++\notepad++.exe"

    if (Test-Path $nppPath) {
        & $nppPath @args
    } elseif (Test-Path $nppPath32) {
        & $nppPath32 @args
    } else {
        notepad.exe @args
    }
}

Remove-Item alias:notepad -ErrorAction SilentlyContinue
Set-Alias -Name notepad -Value Start-Notepad -Option AllScope -Force

# --- Prompt Theme Switcher (oh-my-posh, hot-swappable) ---
function Set-PoshTheme {
    <#
    .SYNOPSIS
    Switches the oh-my-posh prompt theme on the fly and remembers the choice.
    .DESCRIPTION
    'theme' lists available themes; 'theme <name>' applies one immediately,
    no reload needed, and new shells keep using it.
    Themes are searched in the local themes pack (~\Documents\PowerShell\themes),
    then the built-in oh-my-posh theme pack.
    .EXAMPLE
    theme catppuccin
    #>
    param(
        [ArgumentCompleter({
            param($commandName, $parameterName, $wordToComplete)
            # Complete theme names from the same folders Set-PoshTheme searches
            $themeDirs = @("$HOME\Documents\PowerShell\themes")
            if ($env:POSH_THEMES_PATH -and (Test-Path $env:POSH_THEMES_PATH)) { $themeDirs += $env:POSH_THEMES_PATH }
            $typed = $wordToComplete -replace '\.omp\.json$','' -replace '\.omp$','' -replace '\.json$',''
            $themeDirs | ForEach-Object {
                Get-ChildItem $_ -Filter '*.omp.json' -ErrorAction SilentlyContinue
            } | Sort-Object Name -Unique | Where-Object {
                $_.BaseName -like "$typed*"
            } | ForEach-Object {
                [System.Management.Automation.CompletionResult]::new(
                    $_.BaseName, $_.BaseName, 'ParameterValue', $_.FullName)
            }
        })]
        [string]$Name
    )

    # Accept sloppy input: 'catppuccin_frappe.omp', '.omp.json' file names, etc.
    $Name = $Name -replace '\.omp\.json$','' -replace '\.omp$','' -replace '\.json$',''

    if (-not (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) {
        Write-Host "oh-my-posh not found." -ForegroundColor Red
        return
    }

    # Candidate theme folders: the current config's folder, then the local themes
    # pack (~\Documents\PowerShell\themes), then the built-in oh-my-posh pack
    $themeDirs = @("$HOME\Documents\PowerShell\themes")
    if ($env:POSH_THEMES_PATH -and (Test-Path $env:POSH_THEMES_PATH)) { $themeDirs += $env:POSH_THEMES_PATH }

    if (-not $Name) {
        $themes = $themeDirs | ForEach-Object { Get-ChildItem $_ -Filter '*.omp.json' -ErrorAction SilentlyContinue } |
            Sort-Object Name -Unique
        Write-Host "Available themes:" -ForegroundColor Cyan
        $themes | ForEach-Object { "  " + $_.BaseName }
        return
    }

    # Locate the theme file: by name in the theme folders, or as a literal path
    $themeFile = $themeDirs |
        ForEach-Object { Get-ChildItem $_ -Filter "$Name.omp.json" -ErrorAction SilentlyContinue } |
        Select-Object -First 1
    if (-not $themeFile -and (Test-Path $Name)) { $themeFile = (Get-Item $Name) }
    if (-not $themeFile) {
        Write-Host "Theme '$Name' not found. Run 'theme' to list them." -ForegroundColor Red
        return
    }

    # Apply now (bypass the startup cache), remember it, and force a cache rebuild
    oh-my-posh init pwsh --config $themeFile.FullName | Out-String | Invoke-Expression
    Set-Content -Path "$HOME\Documents\PowerShell\.posh-theme" -Value $themeFile.FullName -NoNewline
    Remove-Item "$env:TEMP\omp_cache.ps1" -ErrorAction SilentlyContinue
    Write-Host "Theme switched to $($themeFile.BaseName)." -ForegroundColor Green
}
Set-Alias theme Set-PoshTheme

# --- Shell Navigation & Quick Utilities ---
function which {
    <#
    .SYNOPSIS
    Shows where a command lives: name, command type and source path.
    #>
    Get-Command @args -ErrorAction SilentlyContinue | Select-Object Name, CommandType, Source
}

function ep {
    <#
    .SYNOPSIS
    Opens your PowerShell profile in Notepad++ (or notepad).
    #>
    notepad $PROFILE
}
function reload {
    <#
    .SYNOPSIS
    Re-runs the profile to refresh the current session.
    .DESCRIPTION
    Definitions only stick fully when dot-sourced: run '. reload' at the prompt.
    #>
    # NOTE: '. $PROFILE' inside a function defines everything in THIS function's
    # scope, which is discarded when it returns, so new functions/aliases never stick.
    # Run this function dot-sourced at the prompt ('. reload') for a full, sticky refresh.
    Write-Host "For definitions to stick, run:  . reload" -ForegroundColor DarkGray
    . $PROFILE
}

function mkcd {
    <#
    .SYNOPSIS
    Creates a folder and moves into it in one go.
    .EXAMPLE
    mkcd Projects\NewThing
    #>
    param([Parameter(Mandatory)][string]$Path)
    # Create first, then cd to its full path (avoids the $PWD provider-prefix quirk)
    $newDir = New-Item -ItemType Directory -Path $Path -Force
    Set-Location -LiteralPath $newDir.FullName
}


# List all custom commands, aliases, and descriptions from $PROFILE
function Get-ProfileCommands {
    <#
    .SYNOPSIS
    Lists every command, alias and shortcut defined in your profile (cheat sheet).
    .DESCRIPTION
    Use 'cmds <word>' to filter by category, command or target name.
    #>
    param([string]$Filter)

    $tokens = $null
    $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($PROFILE, [ref]$tokens, [ref]$errors)

    # Map "# --- Section Name ---" headers
    $sections = $tokens | Where-Object {
        $_.Kind -eq 'Comment' -and $_.Text -match '^#\s*---\s*(.+?)\s*---$'
    } | ForEach-Object {
        [PSCustomObject]@{ Line = $_.Extent.StartLineNumber; Name = ($Matches[1] -replace '\s*\(.*\)$', '') }
    }

    # Map Set-Alias targets -> alias names
    $aliasMap = @{}
    $ast.FindAll({
        param($node)
        $node -is [System.Management.Automation.Language.CommandAst] -and
        $node.GetCommandName() -eq 'Set-Alias'
    }, $true) | ForEach-Object {
        $elements = $_.CommandElements
        $name = $null; $val = $null
        for ($i = 1; $i -lt $elements.Count; $i++) {
            $txt = $elements[$i].ToString()
            if ($txt -eq '-Name' -and ($i + 1) -lt $elements.Count) {
                $name = $elements[++$i].ToString().Trim('"', "'")
            } elseif ($txt -eq '-Value' -and ($i + 1) -lt $elements.Count) {
                $val = $elements[++$i].ToString().Trim('"', "'")
            } elseif (-not $txt.StartsWith('-')) {
                if (-not $name) { $name = $txt.Trim('"', "'") }
                elseif (-not $val) { $val = $txt.Trim('"', "'") }
            }
        }
        if ($name -and $val) { $aliasMap[$val] += @($name) }
    }

    # Internal helpers to omit from the cheat sheet
    $excludedFuncs = @('Get-ProfileCommands', 'Test-IsAdmin', 'Get-WingetPending')

    # Collect profile functions + aliases
    $entries = [System.Collections.Generic.List[object]]::new()
    $ast.FindAll({
        param($node)
        $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and
        $node.Parent -is [System.Management.Automation.Language.NamedBlockAst] -and
        $node.Parent.Parent -eq $ast -and
        $node.Name -notin $excludedFuncs
    }, $false) | ForEach-Object {
        $line = $_.Extent.StartLineNumber

        # Skip any future function marked with "# Helper: ..." directly above it
        $above = $tokens | Where-Object {
            $_.Kind -eq 'Comment' -and $_.Extent.EndLineNumber -eq ($line - 1)
        } | Select-Object -Last 1
        if ($above -and $above.Text -match '^#\s*Helper:') { return }

        $sec = ($sections | Where-Object { $_.Line -lt $line } | Select-Object -Last 1).Name
        if (-not $sec) { $sec = 'Shell & Utilities' }

        $aliases = $aliasMap[$_.Name]
        $entries.Add([PSCustomObject]@{
            Category = $sec
            Primary  = if ($aliases) { $aliases -join '/' } else { $_.Name }
            Target   = if ($aliases) { $_.Name } else { '' }
        })
    }

    # Everyday PowerShell, Zoxide & CLI essentials
    $commonCmds = @(
        @{ Category = 'Common Navigation'; Primary = 'z / zi';         Target = 'zoxide jump' }
        @{ Category = 'Common Navigation'; Primary = 'ii .';           Target = 'open Explorer' }
        @{ Category = 'Common Navigation'; Primary = 'Alt+.';          Target = 'yank last arg' }
        @{ Category = 'Common Navigation'; Primary = 'F2';             Target = 'prediction view' }
        @{ Category = 'Common PowerShell'; Primary = 'scb / gcb';      Target = 'set/get clipboard' }
        @{ Category = 'Common PowerShell'; Primary = 'sls';            Target = 'Select-String (grep)' }
        @{ Category = 'Common PowerShell'; Primary = 'Get-FileHash';   Target = 'SHA256 hash' }
        @{ Category = 'Common PowerShell'; Primary = 'sudo';           Target = 'run elevated' }
        @{ Category = 'Common Packages';   Primary = 'winget / choco'; Target = 'search / install' }
    )
    foreach ($c in $commonCmds) {
        $entries.Add([PSCustomObject]$c)
    }

    if ($Filter) {
        $pattern = [regex]::Escape($Filter)
        $entries = $entries | Where-Object {
            $_.Category -match $pattern -or $_.Primary -match $pattern -or $_.Target -match $pattern
        }
    }

    # Catppuccin Mocha ANSI colors
    $mauve = "`e[38;2;203;166;247m"
    $green = "`e[38;2;166;227;161m"
    $muted = "`e[38;2;108;112;134m"
    $reset = "`e[0m"

    # Wrap items at the terminal width; piece widths are measured on PLAIN text
    # (the ANSI color codes must not count toward the line length)
    $termWidth = try { [Math]::Max(50, $Host.UI.RawUI.WindowWidth - 2) } catch { 100 }

    $entries | Group-Object Category | ForEach-Object {
        Write-Host ""
        Write-Host "$mauve$($_.Name)$reset"

        $pieces = foreach ($e in $_.Group) {
            if ($e.Target) {
                [PSCustomObject]@{
                    Text = "$green$($e.Primary)$reset $muted($($e.Target))$reset"
                    Width = "$($e.Primary) ($($e.Target))".Length
                }
            } else {
                [PSCustomObject]@{
                    Text = "$green$($e.Primary)$reset"
                    Width = "$($e.Primary)".Length
                }
            }
        }

        $line = ''; $lineWidth = 0
        foreach ($p in $pieces) {
            if ($lineWidth -gt 0 -and ($lineWidth + 2 + $p.Width) -gt $termWidth) {
                Write-Host "  $line,"
                $line = $p.Text; $lineWidth = $p.Width
            } else {
                if ($lineWidth -gt 0) { $line += ', '; $lineWidth += 2 }
                $line += $p.Text; $lineWidth += $p.Width
            }
        }
        if ($lineWidth -gt 0) { Write-Host "  $line" }
    }
}
Set-Alias cmds Get-ProfileCommands

# ------------------------------------------------------------------------------
# 5. AUTO-COMPLETION & SMART NAVIGATION (Winget, Chocolatey, Zoxide)
# ------------------------------------------------------------------------------
if (Get-Command winget -ErrorAction SilentlyContinue) {
    Register-ArgumentCompleter -Native -CommandName winget -ScriptBlock {
        param($wordToComplete, $commandAst, $cursorPosition)
        [Console]::InputEncoding = [Console]::OutputEncoding = $OutputEncoding = [System.Text.Utf8Encoding]::new()
        $Local:word = $wordToComplete.Replace('"', '""')
        $Local:ast  = $commandAst.ToString().Replace('"', '""')
        winget complete --word="$Local:word" --commandline "$Local:ast" --position $cursorPosition | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
        }
    }
}

# Lazy-load Chocolatey completions on first 'choco' Tab press
if ($env:ChocolateyInstall -and (Test-Path "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1")) {
    Register-ArgumentCompleter -Native -CommandName choco -ScriptBlock {
        param($wordToComplete, $commandAst, $cursorPosition)
        $chocoProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
        if (Test-Path $chocoProfile) {
            Import-Module $chocoProfile -Global
        }
        TabExpansion2 -inputScript $commandAst.ToString() -cursorColumn $cursorPosition |
            Select-Object -ExpandProperty CompletionMatches
    }
}

# Smart directory jumping (cached init, refreshed weekly or when zoxide updates)
$zxCmd = Get-Command zoxide -ErrorAction SilentlyContinue
if ($zxCmd) {
    $zxCache = "$env:TEMP\zoxide_cache.ps1"
    $zxCacheInvalid = -not (Test-Path $zxCache) -or
        ([System.IO.File]::GetLastWriteTime($zxCache) -lt [System.IO.File]::GetLastWriteTime($zxCmd.Source)) -or
        ([System.IO.File]::GetLastWriteTime($zxCache) -lt (Get-Date).AddDays(-7))
    if ($zxCacheInvalid) {
        zoxide init powershell | Out-File $zxCache -Encoding utf8
    }
    . $zxCache
}

# ------------------------------------------------------------------------------
# 6. STARTUP TIMING & FASTFETCH EXECUTION
# ------------------------------------------------------------------------------
$loadMs = [math]::Round(((Get-Date) - (Get-Process -Id $PID).StartTime).TotalMilliseconds)
$env:PS_LOAD_TIME       = "${loadMs}ms"
$env:POWERSHELL_VERSION = $PSVersionTable.PSVersion.ToString()

fastfetch

Write-Host "Shell loaded in $loadMs ms" -ForegroundColor Blue

# ------------------------------------------------------------------------------
# 7. AUTO-UPDATE ON STARTUP (Once per day, interactive shells only)
# ------------------------------------------------------------------------------
$updateStamp   = "$env:TEMP\ps_last_update.txt"
$isInteractive = [Environment]::UserInteractive -and ($Host.Name -eq 'ConsoleHost')

if ($isInteractive -and (-not (Test-Path $updateStamp) -or ((Get-Item $updateStamp).LastWriteTime.Date -lt (Get-Date).Date))) {
    # Run the daily upgrade inline in this shell (UAC, if shown, belongs to this window).
    Write-Host "==> Daily package upgrade starting..." -ForegroundColor Cyan
    updateall
    # Stamp only on a successful run so a failed one retries on the next terminal.
    if ($global:LastChocoExit -eq 0) {
        New-Item -Path $updateStamp -ItemType File -Force | Out-Null
    } else {
        Write-Warning "Daily upgrade did not complete; it will retry on your next terminal."
    }
}
