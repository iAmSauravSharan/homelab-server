# =============================================================================
# HOMELAB SERVER - UPDATE SCRIPT
# =============================================================================
# Updates all containers to latest versions
# Usage: .\scripts\update.ps1
# =============================================================================

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot

Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                      UPDATING HOMELAB SERVER                                  ║
╚═══════════════════════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Cyan

Push-Location $ProjectRoot

try {
    Write-Host "▶ Pulling latest images..." -ForegroundColor Green
    docker compose pull
    
    Write-Host "`n▶ Recreating containers with new images..." -ForegroundColor Green
    docker compose up -d --force-recreate
    
    Write-Host "`n▶ Cleaning up old images..." -ForegroundColor Green
    docker image prune -f
    
    Write-Host "`n▶ Service Status:" -ForegroundColor Green
    docker compose ps
    
    Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                      UPDATE COMPLETE!                                         ║
╚═══════════════════════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Green
}
finally {
    Pop-Location
}
