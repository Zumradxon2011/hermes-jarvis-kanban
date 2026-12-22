# Start a Hermes dashboard that uses THIS folder as its home (separate from AppData\Local\hermes).
# Usage: powershell -ExecutionPolicy Bypass -File D:\hermes_jarvis_agnet\start-dashboard.ps1 [-Port 9120] [-NoOpen]
param(
    [int]$Port = 9120,   # 9119 is left for the main Hermes dashboard
    [switch]$NoOpen
)

# HERMES_HOME is set only for this process, so the main install is untouched.
$env:HERMES_HOME = $PSScriptRoot
# CA bundle with the Kaspersky root (see start-gateway.ps1 for why).
$bundle = Join-Path $PSScriptRoot "certs\ca-bundle.pem"
if (Test-Path $bundle) { $env:SSL_CERT_FILE = $bundle; $env:REQUESTS_CA_BUNDLE = $bundle }

$hermes = "C:\Users\LENOVO\AppData\Local\hermes\hermes-agent\venv\Scripts\hermes.exe"

# GitHub CLI on PATH for agents started from the dashboard (auth: see start-gateway.ps1).
$ghBin = Join-Path $env:LOCALAPPDATA "Programs\gh\bin"
if ((Test-Path $ghBin) -and ($env:Path -notlike "*$ghBin*")) { $env:Path += ";$ghBin" }
$hermesArgs = @("dashboard", "--port", $Port)
if ($NoOpen) { $hermesArgs += "--no-open" }

Write-Host "HERMES_HOME = $env:HERMES_HOME"
Write-Host "Dashboard   = http://127.0.0.1:$Port"
& $hermes @hermesArgs
