# Local one-button HEN host for PS4 firmware 14.04.
# Needs Python 3. PC and console on the same network.
# On the console browser open the printed http:// URL, wait for JB, then press it.
# One press per cold boot. Do not Refresh or go Back during a run.

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$hostDir = Join-Path $root 'host-1404'
$server = Join-Path $hostDir 'serve_1404.py'
$port = 1992

if (-not (Test-Path $server)) {
  Write-Error "Missing host-1404/serve_1404.py under $root"
  exit 1
}

$pyCmd = Get-Command python -ErrorAction SilentlyContinue
if (-not $pyCmd) {
  Write-Error "Python 3 not found in PATH"
  exit 1
}

$ip = $null
try {
  $ip = (Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop |
    Where-Object {
      $_.IPAddress -notlike '127.*' -and
      $_.IPAddress -notlike '169.254.*' -and
      $_.PrefixOrigin -ne 'WellKnown'
    } |
    Select-Object -First 1 -ExpandProperty IPAddress)
} catch {}
if (-not $ip) {
  try {
    $ip = (ipconfig | Select-String -Pattern 'IPv4.*:\s*([0-9.]+)' |
      ForEach-Object { $_.Matches[0].Groups[1].Value } |
      Where-Object { $_ -notlike '127.*' -and $_ -notlike '169.254.*' } |
      Select-Object -First 1)
  } catch {}
}
if (-not $ip) { $ip = '127.0.0.1' }

Write-Host "Serving $hostDir"
Write-Host ""
Write-Host "Console browser (HTTP):"
Write-Host "  http://${ip}:${port}/"
Write-Host "  http://${ip}:${port}/index.html"
Write-Host ""
Write-Host "One press per cold boot. Ctrl+C to stop."
Set-Location $hostDir
python .\serve_1404.py --port $port
