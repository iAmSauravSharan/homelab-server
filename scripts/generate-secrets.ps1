# =============================================================================
# HOMELAB SERVER - GENERATE SECRETS
# =============================================================================
# Generates secure random strings and password hashes
# Usage: .\scripts\generate-secrets.ps1
# =============================================================================

param(
    [string]$Password
)

Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                      SECRET GENERATION UTILITY                                ║
╚═══════════════════════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Cyan

function New-RandomString {
    param([int]$Length = 64)
    $chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    $result = ""
    $rng = [System.Security.Cryptography.RNGCryptoServiceProvider]::new()
    $bytes = New-Object byte[] 1
    
    for ($i = 0; $i -lt $Length; $i++) {
        $rng.GetBytes($bytes)
        $result += $chars[$bytes[0] % $chars.Length]
    }
    
    $rng.Dispose()
    return $result
}

Write-Host "▶ Generating random secrets..." -ForegroundColor Green
Write-Host ""

Write-Host "JWT Secret (64 chars):" -ForegroundColor Yellow
Write-Host (New-RandomString 64) -ForegroundColor White
Write-Host ""

Write-Host "Session Secret (64 chars):" -ForegroundColor Yellow
Write-Host (New-RandomString 64) -ForegroundColor White
Write-Host ""

Write-Host "Encryption Key (64 chars):" -ForegroundColor Yellow
Write-Host (New-RandomString 64) -ForegroundColor White
Write-Host ""

Write-Host "Database Password (32 chars):" -ForegroundColor Yellow
Write-Host (New-RandomString 32) -ForegroundColor White
Write-Host ""

Write-Host "Redis Password (32 chars):" -ForegroundColor Yellow
Write-Host (New-RandomString 32) -ForegroundColor White
Write-Host ""

if ($Password) {
    Write-Host "`n▶ Generating Argon2 password hash..." -ForegroundColor Green
    Write-Host "Password: $Password" -ForegroundColor Gray
    Write-Host ""
    
    try {
        docker run --rm authelia/authelia:latest authelia crypto hash generate argon2 --password $Password
    }
    catch {
        Write-Host "❌ Docker is required to generate password hash" -ForegroundColor Red
        Write-Host "Run: docker run --rm authelia/authelia:latest authelia crypto hash generate argon2 --password 'YOUR_PASSWORD'" -ForegroundColor Yellow
    }
}
else {
    Write-Host @"

▶ To generate a password hash for Authelia, run:

  .\scripts\generate-secrets.ps1 -Password "your_secure_password"

  Or directly with Docker:
  docker run --rm authelia/authelia:latest authelia crypto hash generate argon2 --password 'your_secure_password'

"@ -ForegroundColor Cyan
}
