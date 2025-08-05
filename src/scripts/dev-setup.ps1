# PowerShell script for local development setup
param(
    [switch]$Build,
    [switch]$Test,
    [switch]$Run,
    [switch]$Stop,
    [switch]$Clean,
    [switch]$Logs
)

Write-Host "Weather API Development Setup" -ForegroundColor Green

if ($Build) {
    Write-Host "Building Docker images..." -ForegroundColor Yellow
    docker-compose build
    Write-Host "Build completed!" -ForegroundColor Green
}

if ($Test) {
    Write-Host "Running tests..." -ForegroundColor Yellow
    
    # Install test dependencies if not exists
    if (!(Get-Command pytest -ErrorAction SilentlyContinue)) {
        Write-Host "Installing test dependencies..." -ForegroundColor Blue
        pip install pytest pytest-cov flake8
    }
    
    # Run tests
    pytest tests/ -v --cov=app --cov-report=html
    
    # Run linting
    flake8 app.py --max-line-length=127
    
    Write-Host "Tests completed!" -ForegroundColor Green
}

if ($Run) {
    Write-Host "Starting services..." -ForegroundColor Yellow
    docker-compose up -d
    
    Write-Host "Waiting for services to be ready..." -ForegroundColor Blue
    Start-Sleep -Seconds 10
    
    # Check health
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:5000/health" -TimeoutSec 10
        Write-Host "Weather API is running: $($response.status)" -ForegroundColor Green
    }
    catch {
        Write-Host "Weather API health check failed" -ForegroundColor Red
    }
    
    Write-Host "`nServices are running:" -ForegroundColor Green
    Write-Host "- Weather API: http://localhost:5000" -ForegroundColor Cyan
    Write-Host "- Prometheus: http://localhost:9090" -ForegroundColor Cyan
    Write-Host "- Grafana: http://localhost:3000 (admin/admin)" -ForegroundColor Cyan
}

if ($Stop) {
    Write-Host "Stopping services..." -ForegroundColor Yellow
    docker-compose down
    Write-Host "Services stopped!" -ForegroundColor Green
}

if ($Clean) {
    Write-Host "Cleaning up..." -ForegroundColor Yellow
    docker-compose down -v --rmi all
    docker system prune -f
    Write-Host "Cleanup completed!" -ForegroundColor Green
}

if ($Logs) {
    Write-Host "Showing logs..." -ForegroundColor Yellow
    docker-compose logs -f weather-api
}

if (!$Build -and !$Test -and !$Run -and !$Stop -and !$Clean -and !$Logs) {
    Write-Host "Usage:" -ForegroundColor Yellow
    Write-Host "  .\dev-setup.ps1 -Build    # Build Docker images" -ForegroundColor White
    Write-Host "  .\dev-setup.ps1 -Test     # Run tests and linting" -ForegroundColor White
    Write-Host "  .\dev-setup.ps1 -Run      # Start all services" -ForegroundColor White
    Write-Host "  .\dev-setup.ps1 -Stop     # Stop all services" -ForegroundColor White
    Write-Host "  .\dev-setup.ps1 -Clean    # Clean up everything" -ForegroundColor White
    Write-Host "  .\dev-setup.ps1 -Logs     # Show application logs" -ForegroundColor White
}
