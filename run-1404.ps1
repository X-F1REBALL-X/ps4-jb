# PS4 14.04 one-button GoldHEN host - one-click launcher for Windows.
#
# Works both ways:
#   local:  powershell -ExecutionPolicy Bypass -File .\run-1404.ps1
#   web:    irm https://raw.githubusercontent.com/X-F1REBALL-X/ps4-jb/master/run-1404.ps1 | iex
#
# Uses host-1404\ next to this script when it exists, otherwise downloads
# host-1404 from GitHub into %USERPROFILE%\ps4-1404\host-1404.
# Uses an installed Python 3, otherwise downloads the official portable
# Python (embeddable) into %USERPROFILE%\ps4-1404\.python. No admin rights.

$ErrorActionPreference = 'Stop'
$RepoZip   = 'https://github.com/X-F1REBALL-X/ps4-jb/archive/refs/heads/master.zip'
$PyEmbed   = 'https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip'
$Port      = 1992
$BaseDir   = Join-Path $env:USERPROFILE 'ps4-1404'

function Fail([string]$msg) {
    Write-Host ''
    Write-Host "ERROR: $msg" -ForegroundColor Red
    exit 1
}

try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}

# --- Where is this script? (empty when piped from the web with irm | iex) ---
$ScriptDir = $null
if ($PSScriptRoot) { $ScriptDir = $PSScriptRoot }
elseif ($MyInvocation.MyCommand.Path) { $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path }

# --- Stop any stale server on the port ---
function Stop-PortListener([int]$p) {
    $pids = @()
    try {
        $pids = @(Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction Stop |
            Select-Object -ExpandProperty OwningProcess -Unique)
    } catch {
        $pids = @(netstat -ano | Select-String -Pattern (":$p\s+\S+\s+LISTENING\s+(\d+)") |
            ForEach-Object { $_.Matches[0].Groups[1].Value } | Select-Object -Unique)
    }
    foreach ($procId in $pids) {
        $procId = [int]$procId
        if ($procId -le 4 -or $procId -eq $PID) { continue }
        try {
            $proc = Get-Process -Id $procId -ErrorAction Stop
            Write-Host "Stopping old server on port ${p} (PID $procId, $($proc.ProcessName))..."
            Stop-Process -Id $procId -Force -ErrorAction Stop
        } catch {}
    }
    if ($pids.Count -gt 0) { Start-Sleep -Milliseconds 800 }
}

# --- Locate host-1404 ---
function Get-HostDir {
    if ($ScriptDir) {
        $local = Join-Path $ScriptDir 'host-1404'
        if (Test-Path (Join-Path $local 'serve_1404.py')) { return (Resolve-Path $local).Path }
    }
    $target = Join-Path $BaseDir 'host-1404'
    $tmp = Join-Path $env:TEMP ("ps4-1404-" + [guid]::NewGuid().ToString('N'))
    $zip = "$tmp.zip"
    try {
        Write-Host 'Downloading host-1404 from GitHub...'
        New-Item -ItemType Directory -Path $tmp -Force | Out-Null
        Invoke-WebRequest -Uri $RepoZip -OutFile $zip -UseBasicParsing
        Expand-Archive -Path $zip -DestinationPath $tmp -Force
        $src = Get-ChildItem -Path $tmp -Directory | ForEach-Object { Join-Path $_.FullName 'host-1404' } |
            Where-Object { Test-Path (Join-Path $_ 'serve_1404.py') } | Select-Object -First 1
        if (-not $src) { throw 'host-1404 not found in the downloaded archive' }
        New-Item -ItemType Directory -Path $BaseDir -Force | Out-Null
        if (Test-Path $target) { Remove-Item -Path $target -Recurse -Force }
        Move-Item -Path $src -Destination $target
    } catch {
        Fail "Could not download host-1404 from GitHub: $($_.Exception.Message)"
    } finally {
        Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -Path $zip -Force -ErrorAction SilentlyContinue
    }
    return $target
}

# --- Find a real Python 3 (skip the Microsoft Store dummy stub) ---
function Test-Python([string]$exe, [string[]]$pre) {
    try {
        $out = & $exe @pre --version 2>&1 | Out-String
        return ($LASTEXITCODE -eq 0 -and $out -match 'Python 3\.')
    } catch { return $false }
}

function Get-Python {
    $cands = @(
        @{ Exe = 'python';  Pre = @() },
        @{ Exe = 'py';      Pre = @('-3') },
        @{ Exe = 'python3'; Pre = @() }
    )
    foreach ($c in $cands) {
        if (-not (Get-Command $c.Exe -ErrorAction SilentlyContinue)) { continue }
        if (Test-Python $c.Exe $c.Pre) {
            return @{ Exe = $c.Exe; Pre = $c.Pre }
        }
    }
    # No installed Python 3: use (or fetch) the official portable build.
    $pyDir = Join-Path $BaseDir '.python'
    $pyExe = Join-Path $pyDir 'python.exe'
    if (-not (Test-Python $pyExe @())) {
        $zip = Join-Path $env:TEMP ("python-embed-" + [guid]::NewGuid().ToString('N') + '.zip')
        try {
            Write-Host 'Python 3 not found. Downloading portable Python 3.12 from python.org...'
            Invoke-WebRequest -Uri $PyEmbed -OutFile $zip -UseBasicParsing
            if (Test-Path $pyDir) { Remove-Item -Path $pyDir -Recurse -Force }
            New-Item -ItemType Directory -Path $pyDir -Force | Out-Null
            Expand-Archive -Path $zip -DestinationPath $pyDir -Force
        } catch {
            Fail "Could not download portable Python: $($_.Exception.Message)"
        } finally {
            Remove-Item -Path $zip -Force -ErrorAction SilentlyContinue
        }
        if (-not (Test-Python $pyExe @())) { Fail "Portable Python did not start ($pyExe)" }
    }
    return @{ Exe = $pyExe; Pre = @() }
}

# --- LAN IPv4 of the active (default-route) interface ---
function Get-LanIp {
    try {
        $routes = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop |
            Sort-Object { $_.RouteMetric + $_.InterfaceMetric }
        foreach ($r in $routes) {
            $a = Get-NetIPAddress -InterfaceIndex $r.InterfaceIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue |
                Where-Object { $_.AddressState -eq 'Preferred' -and $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } |
                Select-Object -First 1 -ExpandProperty IPAddress
            if ($a) { return $a }
        }
    } catch {}
    try {
        $a = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop |
            Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' -and $_.PrefixOrigin -ne 'WellKnown' } |
            Select-Object -First 1 -ExpandProperty IPAddress
        if ($a) { return $a }
    } catch {}
    try {
        $a = ipconfig | Select-String -Pattern 'IPv4.*:\s*([0-9.]+)' |
            ForEach-Object { $_.Matches[0].Groups[1].Value } |
            Where-Object { $_ -notlike '127.*' -and $_ -notlike '169.254.*' } |
            Select-Object -First 1
        if ($a) { return $a }
    } catch {}
    return '127.0.0.1'
}

# --- Main ---
Stop-PortListener $Port
$HostDir = Get-HostDir
$Py = Get-Python
$Ip = Get-LanIp
$Url = "http://${Ip}:${Port}/index.html"

$line = '=' * 60
Write-Host ''
Write-Host $line -ForegroundColor Cyan
Write-Host '   PS4 14.04  -  GoldHEN host' -ForegroundColor Cyan
Write-Host $line -ForegroundColor Cyan
Write-Host ''
Write-Host '   On the PS4 browser open:'
Write-Host ''
Write-Host "      $Url" -ForegroundColor Green
Write-Host ''
Write-Host '   1. Cold boot the console (fully off, not Rest Mode).'
Write-Host '   2. Wait until the button says JB, then press it once.'
Write-Host '   3. Do not Refresh or go Back during the run.'
Write-Host ''
Write-Host '   Keep this window open. Press Ctrl+C to stop the server.'
Write-Host $line -ForegroundColor Cyan
Write-Host "   Serving $HostDir"
Write-Host ''

$exitCode = 0
Push-Location $HostDir
try {
    $pre = $Py.Pre
    & $Py.Exe @pre -u '.\serve_1404.py' --port $Port
    $exitCode = $LASTEXITCODE
} finally {
    Pop-Location
}
if ($exitCode -ne 0) { exit $exitCode }
