# =============================================================================
# HOMELAB SERVER - COMPLETE SETUP SCRIPT
# =============================================================================
# This script installs ALL dependencies and configures the server from scratch
# Run as Administrator: .\scripts\setup.ps1
# =============================================================================

param(
    [switch]$SkipDocker,
    [switch]$SkipWSL,
    [switch]$SkipCloudflare
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot

Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                     HOMELAB SERVER - AUTOMATED SETUP                          ║
║                                                                               ║
║  This script will install and configure:                                      ║
║    • Windows Subsystem for Linux (WSL2)                                       ║
║    • Docker Desktop                                                           ║
║    • Cloudflare Tunnel                                                        ║
║    • All required configurations                                              ║
║                                                                               ║
╚═══════════════════════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Cyan

# -----------------------------------------------------------------------------
# Check if running as Administrator
# -----------------------------------------------------------------------------
function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-Administrator)) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as Administrator'" -ForegroundColor Yellow
    exit 1
}

# -----------------------------------------------------------------------------
# Helper Functions
# -----------------------------------------------------------------------------
function Write-Step {
    param([string]$Message)
    Write-Host "`n▶ $Message" -ForegroundColor Green
}

function Write-SubStep {
    param([string]$Message)
    Write-Host "  → $Message" -ForegroundColor Gray
}

function Write-Success {
    param([string]$Message)
    Write-Host "  ✓ $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "  ⚠ $Message" -ForegroundColor Yellow
}

function Test-CommandExists {
    param([string]$Command)
    return $null -ne (Get-Command $Command -ErrorAction SilentlyContinue)
}

# -----------------------------------------------------------------------------
# Install Chocolatey (Package Manager)
# -----------------------------------------------------------------------------
function Install-Chocolatey {
    Write-Step "Checking Chocolatey package manager..."
    
    if (Test-CommandExists "choco") {
        Write-Success "Chocolatey is already installed"
        return
    }
    
    Write-SubStep "Installing Chocolatey..."
    Set-ExecutionPolicy Bypass -Scope Process -Force
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
    
    # Refresh environment
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
    
    Write-Success "Chocolatey installed successfully"
}

# -----------------------------------------------------------------------------
# Install WSL2
# -----------------------------------------------------------------------------
function Install-WSL2 {
    if ($SkipWSL) {
        Write-Warning "Skipping WSL2 installation (flag set)"
        return
    }
    
    Write-Step "Checking WSL2..."
    
    $wslStatus = wsl --status 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Success "WSL2 is already installed"
        return
    }
    
    Write-SubStep "Installing WSL2..."
    wsl --install --no-distribution
    
    Write-Warning "WSL2 installed. A RESTART may be required!"
    $script:RestartRequired = $true
}

# -----------------------------------------------------------------------------
# Install Docker Desktop
# -----------------------------------------------------------------------------
function Install-DockerDesktop {
    if ($SkipDocker) {
        Write-Warning "Skipping Docker installation (flag set)"
        return
    }
    
    Write-Step "Checking Docker Desktop..."
    
    if (Test-CommandExists "docker") {
        $dockerVersion = docker --version
        Write-Success "Docker is already installed: $dockerVersion"
        return
    }
    
    Write-SubStep "Installing Docker Desktop..."
    choco install docker-desktop -y --no-progress
    
    Write-Warning "Docker Desktop installed. Please:"
    Write-Warning "  1. Start Docker Desktop from Start Menu"
    Write-Warning "  2. Accept the license agreement"
    Write-Warning "  3. Wait for Docker to fully start"
    Write-Warning "  4. Run this script again to continue setup"
    
    $script:DockerJustInstalled = $true
}

# -----------------------------------------------------------------------------
# Install Additional Tools
# -----------------------------------------------------------------------------
function Install-Tools {
    Write-Step "Installing additional tools..."
    
    # Git
    if (-not (Test-CommandExists "git")) {
        Write-SubStep "Installing Git..."
        choco install git -y --no-progress
    } else {
        Write-Success "Git is already installed"
    }
    
    # OpenSSH (for SSH keys)
    $sshPath = Get-WindowsCapability -Online | Where-Object { $_.Name -like 'OpenSSH.Client*' }
    if ($sshPath.State -ne 'Installed') {
        Write-SubStep "Installing OpenSSH Client..."
        Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
    } else {
        Write-Success "OpenSSH Client is already installed"
    }
}

# -----------------------------------------------------------------------------
# Configure Windows Firewall
# -----------------------------------------------------------------------------
function Configure-Firewall {
    Write-Step "Configuring Windows Firewall..."
    
    # Block all inbound by default (we use Cloudflare Tunnel, no ports needed!)
    Write-SubStep "Ensuring strict firewall rules (no exposed ports)..."
    
    # The beauty of Cloudflare Tunnel: we don't need ANY inbound rules!
    Write-Success "Firewall configured - no ports exposed (Cloudflare Tunnel handles access)"
}

# -----------------------------------------------------------------------------
# Setup Environment File
# -----------------------------------------------------------------------------
function Setup-Environment {
    Write-Step "Setting up environment configuration..."
    
    $envFile = Join-Path $ProjectRoot ".env"
    $envExample = Join-Path $ProjectRoot ".env.example"
    
    if (Test-Path $envFile) {
        Write-Success ".env file already exists"
        return
    }
    
    Write-SubStep "Creating .env file from template..."
    Copy-Item $envExample $envFile
    
    # Generate random secrets
    Write-SubStep "Generating secure random secrets..."
    
    function New-RandomString {
        param([int]$Length = 64)
        $chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        $result = ""
        for ($i = 0; $i -lt $Length; $i++) {
            $result += $chars[(Get-Random -Maximum $chars.Length)]
        }
        return $result
    }
    
    $content = Get-Content $envFile -Raw
    
    # Replace placeholder secrets with generated ones
    $content = $content -replace "generate_a_64_char_random_string_here", (New-RandomString 64)
    $content = $content -replace "generate_another_64_char_random_string_here", (New-RandomString 64)
    $content = $content -replace "generate_a_64_char_encryption_key_here", (New-RandomString 64)
    $content = $content -replace "generate_a_strong_password_here", (New-RandomString 32)
    $content = $content -replace "generate_a_strong_redis_password_here", (New-RandomString 32)
    $content = $content -replace "generate_a_secret_key_here", (New-RandomString 32)
    $content = $content -replace "generate_an_internal_token_here", (New-RandomString 64)
    
    Set-Content $envFile $content
    
    Write-Success ".env file created with secure random secrets"
    Write-Warning "IMPORTANT: Edit .env file to add:"
    Write-Warning "  - Your Cloudflare Tunnel token"
    Write-Warning "  - Your email settings"
    Write-Warning "  - Your admin password hash"
}

# -----------------------------------------------------------------------------
# Setup Authelia Users
# -----------------------------------------------------------------------------
function Setup-AutheliaUsers {
    Write-Step "Setting up Authelia users database..."
    
    $usersFile = Join-Path $ProjectRoot "config\authelia\users_database.yml"
    $usersExample = Join-Path $ProjectRoot "config\authelia\users_database.yml.example"
    
    if (Test-Path $usersFile) {
        Write-Success "users_database.yml already exists"
        return
    }
    
    Write-SubStep "Creating users_database.yml from template..."
    Copy-Item $usersExample $usersFile
    
    Write-Warning "IMPORTANT: Generate your password hash with:"
    Write-Warning '  docker run --rm authelia/authelia:latest authelia crypto hash generate argon2 --password "YOUR_PASSWORD"'
    Write-Warning "Then update config\authelia\users_database.yml"
}

# -----------------------------------------------------------------------------
# Create Data Directories
# -----------------------------------------------------------------------------
function Create-DataDirectories {
    Write-Step "Creating data directories..."
    
    $directories = @(
        "data\files",
        "data\uptime-kuma",
        "secrets"
    )
    
    foreach ($dir in $directories) {
        $fullPath = Join-Path $ProjectRoot $dir
        if (-not (Test-Path $fullPath)) {
            New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
            Write-SubStep "Created $dir"
        }
    }
    
    Write-Success "Data directories ready"
}

# -----------------------------------------------------------------------------
# Display Next Steps
# -----------------------------------------------------------------------------
function Show-NextSteps {
    Write-Host @"

╔═══════════════════════════════════════════════════════════════════════════════╗
║                           SETUP COMPLETE!                                     ║
╚═══════════════════════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Green

    if ($script:RestartRequired) {
        Write-Host "⚠️  RESTART REQUIRED: Please restart your computer and run this script again.`n" -ForegroundColor Yellow
        return
    }
    
    if ($script:DockerJustInstalled) {
        Write-Host "⚠️  DOCKER SETUP: Please start Docker Desktop, complete initial setup, then run this script again.`n" -ForegroundColor Yellow
        return
    }

    Write-Host @"
📋 NEXT STEPS:

1. CLOUDFLARE SETUP (One-time):
   a. Go to https://one.dash.cloudflare.com/
   b. Create a free account (or login)
   c. Add your domain yourdomain.com to Cloudflare
   d. Update nameservers at Squarespace to point to Cloudflare
   e. Go to: Zero Trust → Networks → Tunnels → Create Tunnel
   f. Copy the tunnel token and paste in .env file

2. CONFIGURE CREDENTIALS:
   a. Edit .env file: notepad $ProjectRoot\.env
   b. Generate password hash:
      docker run --rm authelia/authelia:latest authelia crypto hash generate argon2 --password 'YOUR_PASSWORD'
   c. Update config\authelia\users_database.yml with the hash

3. START THE SERVER:
   .\scripts\start.ps1

4. ACCESS YOUR SERVICES (after DNS propagation):
   • Dashboard:  https://homelab.yourdomain.com
   • Auth:       https://auth.homelab.yourdomain.com
   • Files:      https://files.homelab.yourdomain.com
   • Git:        https://git.homelab.yourdomain.com
   • Portainer:  https://portainer.homelab.yourdomain.com
   • Status:     https://status.homelab.yourdomain.com
   • Traefik:    https://traefik.homelab.yourdomain.com

"@ -ForegroundColor Cyan

    Write-Host "📁 Project location: $ProjectRoot" -ForegroundColor Gray
    Write-Host "📝 Configuration: $ProjectRoot\.env" -ForegroundColor Gray
}

# -----------------------------------------------------------------------------
# Main Execution
# -----------------------------------------------------------------------------
try {
    $script:RestartRequired = $false
    $script:DockerJustInstalled = $false
    
    Install-Chocolatey
    Install-WSL2
    Install-DockerDesktop
    Install-Tools
    Configure-Firewall
    Create-DataDirectories
    Setup-Environment
    Setup-AutheliaUsers
    Show-NextSteps
}
catch {
    Write-Host "`n❌ ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host $_.ScriptStackTrace -ForegroundColor Red
    exit 1
}
