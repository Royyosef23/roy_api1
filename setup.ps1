# Setup script for the Weather API DevOps project
param(
    [switch]$InstallTools,
    [switch]$SetupPython,
    [switch]$ConfigureAzure,
    [switch]$All
)

Write-Host "Weather API DevOps Project Setup" -ForegroundColor Green

function Install-RequiredTools {
    Write-Host "Installing required tools..." -ForegroundColor Yellow
    
    # Check if running as administrator
    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    
    if (-not $isAdmin) {
        Write-Host "Warning: Running without administrator privileges. Some installations may fail." -ForegroundColor Yellow
    }
    
    # Install Chocolatey if not present
    if (!(Get-Command choco -ErrorAction SilentlyContinue)) {
        Write-Host "Installing Chocolatey..." -ForegroundColor Blue
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
    }
    
    # Install tools using Chocolatey
    $tools = @(
        "docker-desktop",
        "kubernetes-cli",
        "azure-cli",
        "terraform",
        "git",
        "vscode",
        "python"
    )
    
    foreach ($tool in $tools) {
        if (!(Get-Command $tool.Replace("-", "") -ErrorAction SilentlyContinue)) {
            Write-Host "Installing $tool..." -ForegroundColor Blue
            choco install $tool -y
        }
        else {
            Write-Host "$tool is already installed" -ForegroundColor Green
        }
    }
    
    Write-Host "Tools installation completed!" -ForegroundColor Green
}

function Setup-PythonEnvironment {
    Write-Host "Setting up Python environment..." -ForegroundColor Yellow
    
    # Create virtual environment
    if (!(Test-Path "venv")) {
        Write-Host "Creating virtual environment..." -ForegroundColor Blue
        python -m venv venv
    }
    
    # Activate virtual environment
    Write-Host "Activating virtual environment..." -ForegroundColor Blue
    & .\venv\Scripts\Activate.ps1
    
    # Upgrade pip
    Write-Host "Upgrading pip..." -ForegroundColor Blue
    python -m pip install --upgrade pip
    
    # Install requirements
    Write-Host "Installing Python dependencies..." -ForegroundColor Blue
    pip install -r src\app\requirements.txt
    
    # Install development dependencies
    Write-Host "Installing development dependencies..." -ForegroundColor Blue
    pip install pytest pytest-cov flake8 black
    
    Write-Host "Python environment setup completed!" -ForegroundColor Green
}

function Configure-Azure {
    Write-Host "Configuring Azure..." -ForegroundColor Yellow
    
    # Check if Azure CLI is installed
    if (!(Get-Command az -ErrorAction SilentlyContinue)) {
        Write-Host "Azure CLI not found. Please install it first." -ForegroundColor Red
        return
    }
    
    # Login to Azure
    Write-Host "Logging in to Azure..." -ForegroundColor Blue
    az login
    
    # List subscriptions
    Write-Host "Available subscriptions:" -ForegroundColor Blue
    az account list --output table
    
    # Set default subscription
    $subscriptionId = Read-Host "Enter your subscription ID (or press Enter to skip)"
    if ($subscriptionId) {
        az account set --subscription $subscriptionId
        Write-Host "Default subscription set to: $subscriptionId" -ForegroundColor Green
    }
    
    # Enable required providers
    Write-Host "Enabling required Azure providers..." -ForegroundColor Blue
    az provider register --namespace Microsoft.ContainerService
    az provider register --namespace Microsoft.ContainerRegistry
    az provider register --namespace Microsoft.OperationalInsights
    
    Write-Host "Azure configuration completed!" -ForegroundColor Green
}

function Show-NextSteps {
    Write-Host "`nSetup completed! Next steps:" -ForegroundColor Green
    Write-Host "1. Copy .env.example to .env and fill in your values" -ForegroundColor Cyan
    Write-Host "2. Run: .\scripts\dev-setup.ps1 -Build -Test -Run" -ForegroundColor Cyan
    Write-Host "3. Access the application at http://localhost:5000" -ForegroundColor Cyan
    Write-Host "4. For AKS deployment: .\scripts\aks-deploy.ps1 -Action all" -ForegroundColor Cyan
    Write-Host "`nUseful commands:" -ForegroundColor Yellow
    Write-Host "- Local development: .\scripts\dev-setup.ps1 -Run" -ForegroundColor White
    Write-Host "- Run tests: .\scripts\dev-setup.ps1 -Test" -ForegroundColor White
    Write-Host "- Deploy to AKS: .\scripts\aks-deploy.ps1 -Action deploy" -ForegroundColor White
    Write-Host "- Check status: .\scripts\aks-deploy.ps1 -Action status" -ForegroundColor White
}

if ($All) {
    $InstallTools = $true
    $SetupPython = $true
    $ConfigureAzure = $true
}

if ($InstallTools) {
    Install-RequiredTools
}

if ($SetupPython) {
    Setup-PythonEnvironment
}

if ($ConfigureAzure) {
    Configure-Azure
}

if ($InstallTools -or $SetupPython -or $ConfigureAzure -or $All) {
    Show-NextSteps
}
else {
    Write-Host "Weather API DevOps Project Setup" -ForegroundColor Green
    Write-Host "Usage:" -ForegroundColor Yellow
    Write-Host "  .\setup.ps1 -InstallTools    # Install required tools" -ForegroundColor White
    Write-Host "  .\setup.ps1 -SetupPython     # Setup Python environment" -ForegroundColor White
    Write-Host "  .\setup.ps1 -ConfigureAzure  # Configure Azure CLI" -ForegroundColor White
    Write-Host "  .\setup.ps1 -All             # Run all setup steps" -ForegroundColor White
}
