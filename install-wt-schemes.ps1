# install-wt-schemes.ps1
# Adds the four official Catppuccin color schemes (Latte, Frappe, Macchiato, Mocha)
# to Windows Terminal's color scheme dropdown, plus OLED variants of the dark ones
# and Dracula (pure #000000 background for OLED panels). Safe to re-run.
#
# Usage:
#   .\install-wt-schemes.ps1                              # just add the schemes
#   .\install-wt-schemes.ps1 -Apply "Catppuccin Mocha"     # also switch ALL profiles to it
#
# Note: Windows Terminal itself rewrites settings.json through its UI, which drops
# comments; this script does the same. A backup is written next to the original.

param([string]$Apply)

$settingsPaths = @(
    "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json",
    "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json",
    "$env:LOCALAPPDATA\Microsoft\Windows Terminal\settings.json"
)
$settings = $settingsPaths | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $settings) {
    Write-Host "Windows Terminal settings.json not found." -ForegroundColor Red
    exit 1
}
Write-Host "Settings file: $settings"

# The four official Catppuccin schemes (from catppuccin/windows-terminal)
$schemesJson = @'
[
  {
    "name": "Catppuccin Latte",
    "cursorColor": "#DC8A78",
    "selectionBackground": "#ACB0BE",
    "background": "#EFF1F5",
    "foreground": "#4C4F69",
    "black": "#5C5F77",
    "red": "#D20F39",
    "green": "#40A02B",
    "yellow": "#DF8E1D",
    "blue": "#1E66F5",
    "purple": "#EA76CB",
    "cyan": "#179299",
    "white": "#ACB0BE",
    "brightBlack": "#ACB0BE",
    "brightRed": "#D20F39",
    "brightGreen": "#40A02B",
    "brightYellow": "#DF8E1D",
    "brightBlue": "#1E66F5",
    "brightPurple": "#EA76CB",
    "brightCyan": "#179299",
    "brightWhite": "#BCC0CC"
  },
  {
    "name": "Catppuccin Frappe",
    "cursorColor": "#F2D5CF",
    "selectionBackground": "#626880",
    "background": "#303446",
    "foreground": "#C6D0F5",
    "black": "#51576D",
    "red": "#E78284",
    "green": "#A6D189",
    "yellow": "#E5C890",
    "blue": "#8CAAEE",
    "purple": "#F4B8E4",
    "cyan": "#81C8BE",
    "white": "#B5BFE2",
    "brightBlack": "#626880",
    "brightRed": "#E78284",
    "brightGreen": "#A6D189",
    "brightYellow": "#E5C890",
    "brightBlue": "#8CAAEE",
    "brightPurple": "#F4B8E4",
    "brightCyan": "#81C8BE",
    "brightWhite": "#A5ADCE"
  },
  {
    "name": "Catppuccin Macchiato",
    "cursorColor": "#F4DBD6",
    "selectionBackground": "#5B6078",
    "background": "#24273A",
    "foreground": "#CAD3F5",
    "black": "#494D64",
    "red": "#ED8796",
    "green": "#A6DA95",
    "yellow": "#EED49F",
    "blue": "#8AADF4",
    "purple": "#F5BDE6",
    "cyan": "#8BD5CA",
    "white": "#B8C0E0",
    "brightBlack": "#5B6078",
    "brightRed": "#ED8796",
    "brightGreen": "#A6DA95",
    "brightYellow": "#EED49F",
    "brightBlue": "#8AADF4",
    "brightPurple": "#F5BDE6",
    "brightCyan": "#8BD5CA",
    "brightWhite": "#A5ADCB"
  },
  {
    "name": "Catppuccin Mocha",
    "cursorColor": "#F5E0DC",
    "selectionBackground": "#585B70",
    "background": "#1E1E2E",
    "foreground": "#CDD6F4",
    "black": "#45475A",
    "red": "#F38BA8",
    "green": "#A6E3A1",
    "yellow": "#F9E2AF",
    "blue": "#89B4FA",
    "purple": "#F5C2E7",
    "cyan": "#94E2D5",
    "white": "#BAC2DE",
    "brightBlack": "#585B70",
    "brightRed": "#F38BA8",
    "brightGreen": "#A6E3A1",
    "brightYellow": "#F9E2AF",
    "brightBlue": "#89B4FA",
    "brightPurple": "#F5C2E7",
    "brightCyan": "#94E2D5",
    "brightWhite": "#A6ADC8"
  },
  {
    "name": "Catppuccin Mocha OLED",
    "cursorColor": "#F5E0DC",
    "selectionBackground": "#585B70",
    "background": "#000000",
    "foreground": "#CDD6F4",
    "black": "#45475A",
    "red": "#F38BA8",
    "green": "#A6E3A1",
    "yellow": "#F9E2AF",
    "blue": "#89B4FA",
    "purple": "#F5C2E7",
    "cyan": "#94E2D5",
    "white": "#BAC2DE",
    "brightBlack": "#585B70",
    "brightRed": "#F38BA8",
    "brightGreen": "#A6E3A1",
    "brightYellow": "#F9E2AF",
    "brightBlue": "#89B4FA",
    "brightPurple": "#F5C2E7",
    "brightCyan": "#94E2D5",
    "brightWhite": "#A6ADC8"
  },
  {
    "name": "Catppuccin Frappe OLED",
    "cursorColor": "#F2D5CF",
    "selectionBackground": "#626880",
    "background": "#000000",
    "foreground": "#C6D0F5",
    "black": "#51576D",
    "red": "#E78284",
    "green": "#A6D189",
    "yellow": "#E5C890",
    "blue": "#8CAAEE",
    "purple": "#F4B8E4",
    "cyan": "#81C8BE",
    "white": "#B5BFE2",
    "brightBlack": "#626880",
    "brightRed": "#E78284",
    "brightGreen": "#A6D189",
    "brightYellow": "#E5C890",
    "brightBlue": "#8CAAEE",
    "brightPurple": "#F4B8E4",
    "brightCyan": "#81C8BE",
    "brightWhite": "#A5ADCE"
  },
  {
    "name": "Catppuccin Macchiato OLED",
    "cursorColor": "#F4DBD6",
    "selectionBackground": "#5B6078",
    "background": "#000000",
    "foreground": "#CAD3F5",
    "black": "#494D64",
    "red": "#ED8796",
    "green": "#A6DA95",
    "yellow": "#EED49F",
    "blue": "#8AADF4",
    "purple": "#F5BDE6",
    "cyan": "#8BD5CA",
    "white": "#B8C0E0",
    "brightBlack": "#5B6078",
    "brightRed": "#ED8796",
    "brightGreen": "#A6DA95",
    "brightYellow": "#EED49F",
    "brightBlue": "#8AADF4",
    "brightPurple": "#F5BDE6",
    "brightCyan": "#8BD5CA",
    "brightWhite": "#A5ADCB"
  },
  {
    "name": "Dracula OLED",
    "cursorColor": "#F8F8F2",
    "selectionBackground": "#44475A",
    "background": "#000000",
    "foreground": "#F8F8F2",
    "black": "#21222C",
    "red": "#FF5555",
    "green": "#50FA7B",
    "yellow": "#F1FA8C",
    "blue": "#BD93F9",
    "purple": "#FF79C6",
    "cyan": "#8BE9FD",
    "white": "#BFBFBF",
    "brightBlack": "#6272A4",
    "brightRed": "#FF6E67",
    "brightGreen": "#5AF78E",
    "brightYellow": "#F4F99D",
    "brightBlue": "#CAA9FA",
    "brightPurple": "#FF92D0",
    "brightCyan": "#9AEDFE",
    "brightWhite": "#E6E6E6"
  }
]
'@

$schemes = $schemesJson | ConvertFrom-Json

# Back up, then merge
Copy-Item $settings "$settings.bak" -Force
Write-Host "Backup written: $settings.bak" -ForegroundColor DarkGray

$json = Get-Content $settings -Raw | ConvertFrom-Json
if (-not $json.schemes) { $json.schemes = @() }

foreach ($s in $schemes) {
    $json.schemes = @($json.schemes | Where-Object { $_.name -ne $s.name })
    $json.schemes += $s
}

# Optionally apply a scheme to ALL profiles via the defaults block
if ($Apply) {
    if (-not $json.profiles) {
        $json | Add-Member -NotePropertyName profiles -NotePropertyValue ([pscustomobject]@{}) -Force
    }
    if (-not $json.profiles.defaults) {
        $json.profiles | Add-Member -NotePropertyName defaults -NotePropertyValue ([pscustomobject]@{}) -Force
    }
    $json.profiles.defaults | Add-Member -NotePropertyName colorScheme -NotePropertyValue $Apply -Force
    Write-Host "Applied color scheme '$Apply' to all profiles (was overriding via defaults)." -ForegroundColor Yellow
}

$json | ConvertTo-Json -Depth 32 | Set-Content -Path $settings -Encoding utf8
Write-Host "Catppuccin schemes installed. Pick them in Windows Terminal Settings > Profile > Appearance > Color scheme." -ForegroundColor Green
