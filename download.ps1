param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Url,
    [string]$Out = "$env:USERPROFILE\Downloads",
    [string]$Proxy = "",
    [string]$YtDlp = "",
    [int]$Connections = 16,
    [string]$Cookies = "",
    [switch]$Simulate,
    [switch]$NoImpersonate
)

$ErrorActionPreference = "Stop"

function Find-YtDlp {
    $cmd = Get-Command yt-dlp -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        "$env:LOCALAPPDATA\Programs\Python\Python312\Scripts\yt-dlp.exe",
        "$env:USERPROFILE\scoop\shims\yt-dlp.exe",
        "$env:SCOOP\shims\yt-dlp.exe"
    )
    foreach ($c in $candidates) {
        if (Test-Path -LiteralPath $c) { return $c }
    }
    throw "yt-dlp not found. Install: pip install -U yt-dlp"
}

function Test-ProxyPort {
    param([int]$Port)
    & curl.exe -x "http://127.0.0.1:$Port" -s -o NUL --max-time 5 "https://www.google.com" 2>$null
    return ($LASTEXITCODE -eq 0)
}

function Find-ClashProxy {
    $procs = Get-Process -Name verge-mihomo, mihomo, clash-meta, clash-verge-service -ErrorAction SilentlyContinue
    if (-not $procs) { return $null }
    $pids = $procs | ForEach-Object { $_.Id }
    $lines = netstat -ano | Select-String "LISTENING"
    $ports = @()
    foreach ($line in $lines) {
        if ($line -match "127\.0\.0\.1:(\d+)\s" -and ($line -split '\s+')[-1] -in $pids) {
            $ports += [int]$Matches[1]
        }
    }
    $ports = $ports | Sort-Object -Descending -Unique
    foreach ($port in $ports) {
        Write-Host "Testing proxy port $port ..." -ForegroundColor DarkGray
        if (Test-ProxyPort -Port $port) {
            return "http://127.0.0.1:$port"
        }
    }
    return $null
}

if (-not $YtDlp) { $YtDlp = Find-YtDlp }
Write-Host "yt-dlp: $YtDlp" -ForegroundColor DarkGray

if (-not $Proxy) {
    $Proxy = Find-ClashProxy
    if ($Proxy) {
        Write-Host "Proxy:  $Proxy" -ForegroundColor DarkGray
    } else {
        Write-Host "Proxy:  none detected" -ForegroundColor DarkGray
    }
}

if (-not (Test-Path -LiteralPath $Out)) {
    New-Item -ItemType Directory -Path $Out -Force | Out-Null
}

$ytdlpArgs = @("--newline", "-c", "--no-playlist", "--retries", "5", "--fragment-retries", "10")
if (-not $NoImpersonate) { $ytdlpArgs += @("--impersonate", "chrome") }
if ($Cookies) { $ytdlpArgs += @("--cookies-from-browser", $Cookies) }
if ($Proxy) { $ytdlpArgs += @("--proxy", $Proxy) }
$ytdlpArgs += @("-S", "proto")
$ytdlpArgs += @("--concurrent-fragments", "8")
$ytdlpArgs += @("--remote-components", "ejs:github")
$aria2 = Get-Command aria2c -ErrorAction SilentlyContinue
if ($aria2) {
    $ytdlpArgs += @("--downloader", "aria2c")
    $ytdlpArgs += @("--downloader-args", "aria2c:-x$Connections -s$Connections -j$Connections --console-log-level=warn")
    Write-Host "Using aria2c with $Connections connections" -ForegroundColor DarkGray
}
$ytdlpArgs += @("-P", $Out)
if ($Simulate) {
    $ytdlpArgs += @("--simulate", "--print", "%(title)s [%(duration_string)s]")
} else {
    $ytdlpArgs += @("-o", "%(title)s [%(id)s].%(ext)s")
}
$ytdlpArgs += $Url

& $YtDlp @ytdlpArgs
exit $LASTEXITCODE
