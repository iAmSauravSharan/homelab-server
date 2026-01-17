# =============================================================================
# HOMELAB SERVER - START SCRIPT
# =============================================================================
# Starts all homelab services
# Usage: .\scripts\start.ps1
# =============================================================================

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot

Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                      STARTING HOMELAB SERVER                                  ║
╚═══════════════════════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Cyan

# Check if Docker is running
try {
    docker info | Out-Null
}
catch {
    Write-Host "❌ Docker is not running!" -ForegroundColor Red
    Write-Host "Please start Docker Desktop and try again." -ForegroundColor Yellow
    exit 1
}

# Check if .env exists
$envFile = Join-Path $ProjectRoot ".env"
if (-not (Test-Path $envFile)) {
    Write-Host "❌ .env file not found!" -ForegroundColor Red
    Write-Host "Run .\scripts\setup.ps1 first or copy .env.example to .env" -ForegroundColor Yellow
    exit 1
}

# Check if users_database.yml exists
$usersFile = Join-Path $ProjectRoot "config\authelia\users_database.yml"
if (-not (Test-Path $usersFile)) {
    Write-Host "❌ Authelia users database not found!" -ForegroundColor Red
    Write-Host "Copy config\authelia\users_database.yml.example to users_database.yml" -ForegroundColor Yellow
    exit 1
}

# Navigate to project root
Push-Location $ProjectRoot

try {
    Write-Host "▶ Pulling latest images..." -ForegroundColor Green
    docker compose pull
    
    Write-Host "`n▶ Starting services..." -ForegroundColor Green
    docker compose up -d
    
    Write-Host "`n▶ Waiting for services to be healthy..." -ForegroundColor Green
    Start-Sleep -Seconds 10
    
    Write-Host "`n▶ Service Status:" -ForegroundColor Green
    docker compose ps
    
    Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                        HOMELAB SERVER STARTED!                                ║
╚═══════════════════════════════════════════════════════════════════════════════╝

🌐 Your services are now available at:

   Dashboard:  https://homelab.yourdomain.com
   Auth:       https://auth.homelab.yourdomain.com
   Files:      https://files.homelab.yourdomain.com
   Git:        https://git.homelab.yourdomain.com
   Portainer:  https://portainer.homelab.yourdomain.com
   Status:     https://status.homelab.yourdomain.com
   Traefik:    https://traefik.homelab.yourdomain.com

📊 View logs:     docker compose logs -f
🛑 Stop server:   .\scripts\stop.ps1
🔄 Update:        .\scripts\update.ps1

"@ -ForegroundColor Green
}
finally {
    Pop-Location
}
