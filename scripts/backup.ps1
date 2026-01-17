# =============================================================================
# HOMELAB SERVER - BACKUP SCRIPT
# =============================================================================
# Creates a backup of all data and configurations
# Usage: .\scripts\backup.ps1
# =============================================================================

param(
    [string]$BackupDir = ".\backups",
    [switch]$IncludeVolumes
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$BackupPath = Join-Path $ProjectRoot "$BackupDir\backup_$Timestamp"

Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                      BACKING UP HOMELAB SERVER                                ║
╚═══════════════════════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Cyan

# Create backup directory
New-Item -ItemType Directory -Path $BackupPath -Force | Out-Null
Write-Host "▶ Backup location: $BackupPath" -ForegroundColor Green

Push-Location $ProjectRoot

try {
    # Backup configurations
    Write-Host "`n▶ Backing up configurations..." -ForegroundColor Green
    
    $configBackup = Join-Path $BackupPath "config"
    Copy-Item -Path ".\config" -Destination $configBackup -Recurse -Force
    Write-Host "  ✓ Configuration files backed up" -ForegroundColor Green
    
    # Backup .env (encrypted would be better in production)
    if (Test-Path ".\.env") {
        Copy-Item ".\.env" -Destination $BackupPath -Force
        Write-Host "  ✓ Environment file backed up" -ForegroundColor Green
    }
    
    # Backup data directory
    Write-Host "`n▶ Backing up data directory..." -ForegroundColor Green
    $dataBackup = Join-Path $BackupPath "data"
    Copy-Item -Path ".\data" -Destination $dataBackup -Recurse -Force
    Write-Host "  ✓ Data directory backed up" -ForegroundColor Green
    
    # Backup Docker volumes (optional, can be large)
    if ($IncludeVolumes) {
        Write-Host "`n▶ Backing up Docker volumes..." -ForegroundColor Green
        
        $volumeBackup = Join-Path $BackupPath "volumes"
        New-Item -ItemType Directory -Path $volumeBackup -Force | Out-Null
        
        # Get all project volumes
        $volumes = docker volume ls --filter "name=homelab" --format "{{.Name}}"
        
        foreach ($volume in $volumes) {
            Write-Host "  → Backing up volume: $volume" -ForegroundColor Gray
            $volumeFile = Join-Path $volumeBackup "$volume.tar"
            
            # Create a temporary container to backup the volume
            docker run --rm -v "${volume}:/data" -v "${volumeBackup}:/backup" alpine tar cvf "/backup/$volume.tar" /data 2>&1 | Out-Null
            
            Write-Host "  ✓ $volume backed up" -ForegroundColor Green
        }
    }
    
    # Create compressed archive
    Write-Host "`n▶ Creating compressed archive..." -ForegroundColor Green
    $archivePath = "$BackupPath.zip"
    Compress-Archive -Path $BackupPath -DestinationPath $archivePath -Force
    
    # Remove uncompressed backup folder
    Remove-Item -Path $BackupPath -Recurse -Force
    
    # Get archive size
    $archiveSize = (Get-Item $archivePath).Length / 1MB
    
    Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                        BACKUP COMPLETE!                                       ║
╚═══════════════════════════════════════════════════════════════════════════════╝

📦 Backup saved to: $archivePath
📊 Size: $([math]::Round($archiveSize, 2)) MB

💡 To restore, extract the archive and:
   1. Copy config folder back
   2. Copy .env file back
   3. Run: .\scripts\start.ps1

"@ -ForegroundColor Green
}
finally {
    Pop-Location
}
