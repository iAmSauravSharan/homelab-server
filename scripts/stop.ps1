# =============================================================================
# HOMELAB SERVER - STOP SCRIPT
# =============================================================================
# Stops all homelab services
# Usage: .\scripts\stop.ps1
# =============================================================================

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot

Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                      STOPPING HOMELAB SERVER                                  ║
╚═══════════════════════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Yellow

Push-Location $ProjectRoot

try {
    Write-Host "▶ Stopping services..." -ForegroundColor Yellow
    docker compose down
    
    Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                        HOMELAB SERVER STOPPED                                 ║
╚═══════════════════════════════════════════════════════════════════════════════╝

💡 To start again: .\scripts\start.ps1

"@ -ForegroundColor Green
}
finally {
    Pop-Location
}
