<#
.SYNOPSIS
  Download the latest signed VinylWatch release, pair with a Wear OS watch, install it and push music.

.EXAMPLE
  .\install.ps1 -Pair 192.168.1.50:37123 -Code 123456 -Watch 192.168.1.50:41234 -Music D:\Music
  .\install.ps1 -Watch 192.168.1.50:41234
#>
param(
    [Parameter(Mandatory)][string]$Watch,   # ip:port from "Wireless debugging" (connect port)
    [string]$Pair,                          # ip:port from "Pair new device" (first time only)
    [string]$Code,                          # 6-digit pairing code (asked interactively if omitted)
    [string]$Music,                         # folder with tracks on this PC
    [string]$Apk                            # optional: local APK instead of downloading the latest release
)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Run($exe) {
    & $exe @args
    if ($LASTEXITCODE -ne 0) { throw "$exe $($args -join ' ') failed (exit code $LASTEXITCODE)" }
}

# 1. Get the official signed APK from GitHub Releases
if (-not $Apk) {
    $api = 'https://api.github.com/repos/Eastman1734/VinylWatch/releases/latest'
    $release = Invoke-RestMethod $api -Headers @{ 'User-Agent' = 'VinylWatch-installer' }
    $asset = $release.assets | Where-Object { $_.name -like '*.apk' } | Select-Object -First 1
    if (-not $asset) { throw 'No APK found in the latest release.' }
    $Apk = Join-Path $env:TEMP $asset.name
    Write-Host "Downloading $($asset.name) ($($release.tag_name))..."
    Invoke-WebRequest $asset.browser_download_url -OutFile $Apk
}

# 2. Authorization: pairing (once) and connection
if ($Pair) {
    if (-not $Code) { $Code = Read-Host 'Pairing code shown on the watch' }
    Run adb pair $Pair $Code
}
Run adb connect $Watch
$env:ANDROID_SERIAL = $Watch   # all adb calls below target this watch

# 3. Install and grant permission to read music
Run adb install -r $Apk
Run adb shell pm grant app.vinylwatch android.permission.READ_MEDIA_AUDIO

# 4. Tracks
if ($Music) {
    $files = Get-ChildItem "$Music\*" -Include *.mp3, *.m4a, *.ogg, *.flac, *.wav, *.opus -File
    foreach ($f in $files) { Run adb push $f.FullName /sdcard/Music/ }
    Write-Host "Pushed $($files.Count) track(s)."
}

# 5. Launch
Run adb shell monkey -p app.vinylwatch -c android.intent.category.LAUNCHER 1
