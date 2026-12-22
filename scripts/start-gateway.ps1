# Start the messaging gateway (Telegram bot @zumrad_jarvis_bot) for the "jarvis" profile of THIS Hermes home.
# Since 2026-12-17 the bot token, Telegram settings and cron jobs live in profiles\jarvis (.env, cron\jobs.json).
# Keep this window open; Ctrl+C stops it. Cron jobs only run (and deliver to Telegram) while the gateway is running.
# Usage: start-gateway.ps1 [-Profile jarvis]   (use -Profile default only after moving the bot back)
param([string]$Profile = "jarvis")

$env:HERMES_HOME = $PSScriptRoot
# Kaspersky intercepts HTTPS to api.anthropic.com with its own root CA; Python (certifi) does not
# trust it, so we pass a bundle = certifi + Kaspersky root (exported from the Windows Root store).
$bundle = Join-Path $PSScriptRoot "certs\ca-bundle.pem"
if (Test-Path $bundle) { $env:SSL_CERT_FILE = $bundle; $env:REQUESTS_CA_BUNDLE = $bundle }
$hermes = "C:\Users\LENOVO\AppData\Local\hermes\hermes-agent\venv\Scripts\hermes.exe"

# GitHub CLI for Jarvis (portable install, 2026-12-19). Auth comes from `gh auth login` (Windows Credential
# Manager): Hermes strips GH_TOKEN/GITHUB_TOKEN from every terminal child on purpose, so env tokens never work.
$ghBin = Join-Path $env:LOCALAPPDATA "Programs\gh\bin"
if ((Test-Path $ghBin) -and ($env:Path -notlike "*$ghBin*")) { $env:Path += ";$ghBin" }

Write-Host "HERMES_HOME = $env:HERMES_HOME  |  profile = $Profile"
if ($Profile -eq "default") { & $hermes gateway run } else { & $hermes -p $Profile gateway run }
