# System health check script for Weather API DevOps project
param(
    [switch]$Local,
    [switch]$AKS,
    [switch]$Detailed,
    [switch]$All
)

Write-Host "Weather API System Health Check" -ForegroundColor Green
Write-Host "=" * 40

function Test-LocalEnvironment {
    Write-Host "`nLocal Environment Health Check" -ForegroundColor Yellow
    
    # Check Docker
    try {
        $dockerVersion = docker --version
        Write-Host "Docker: $dockerVersion" -ForegroundColor Green
    }
    catch {
        Write-Host "Docker not found or not running" -ForegroundColor Red
    }
    
    # Check Docker Compose
    try {
        $composeVersion = docker-compose --version
        Write-Host "Docker Compose: $composeVersion" -ForegroundColor Green
    }
    catch {
        Write-Host "Docker Compose not found" -ForegroundColor Red
    }
    
    # Check if containers are running
    try {
        $containers = docker-compose ps --services
        if ($containers) {
            Write-Host "Running containers:" -ForegroundColor Blue
            docker-compose ps
        }
        else {
            Write-Host "No containers running" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "Error checking containers" -ForegroundColor Red
    }
    
    # Test API endpoints
    Write-Host "`nAPI Endpoint Tests:" -ForegroundColor Blue
    
    $endpoints = @(
        @{url = "http://localhost:5000/health"; name = "Health Check" },
        @{url = "http://localhost:5000/"; name = "Root Endpoint" },
        @{url = "http://localhost:5000/weather/London"; name = "Weather API" },
        @{url = "http://localhost:5000/metrics"; name = "Metrics" }
    )
    
    foreach ($endpoint in $endpoints) {
        try {
            $response = Invoke-RestMethod -Uri $endpoint.url -TimeoutSec 5
            Write-Host "$($endpoint.name): OK" -ForegroundColor Green
            if ($Detailed) {
                Write-Host "   Response: $($response | ConvertTo-Json -Compress)" -ForegroundColor Gray
            }
        }
        catch {
            Write-Host "$($endpoint.name): Failed - $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    # Check monitoring services
    Write-Host "`nMonitoring Services:" -ForegroundColor Blue
    
    $monitoringEndpoints = @(
        @{url = "http://localhost:9090"; name = "Prometheus" },
        @{url = "http://localhost:3000"; name = "Grafana" }
    )
    
    foreach ($endpoint in $monitoringEndpoints) {
        try {
            $response = Invoke-WebRequest -Uri $endpoint.url -TimeoutSec 5 -UseBasicParsing
            Write-Host "$($endpoint.name): Available" -ForegroundColor Green
        }
        catch {
            Write-Host "$($endpoint.name): Not available" -ForegroundColor Yellow
        }
    }
}

function Test-AKSEnvironment {
    Write-Host "`nAKS Environment Health Check" -ForegroundColor Yellow
    
    # Check kubectl
    try {
        $kubectlVersion = kubectl version --client --short
        Write-Host "kubectl: $kubectlVersion" -ForegroundColor Green
    }
    catch {
        Write-Host "kubectl not found" -ForegroundColor Red
        return
    }
    
    # Check cluster connection
    try {
        $clusterInfo = kubectl cluster-info --request-timeout=5s 2>$null
        Write-Host "Cluster connection: OK" -ForegroundColor Green
        if ($Detailed) {
            Write-Host "   $clusterInfo" -ForegroundColor Gray
        }
    }
    catch {
        Write-Host "Cannot connect to cluster" -ForegroundColor Red
        return
    }
    
    # Check namespace
    try {
        $namespace = kubectl get namespace weather-api 2>$null
        if ($namespace) {
            Write-Host "weather-api namespace: Exists" -ForegroundColor Green
        }
        else {
            Write-Host "weather-api namespace: Not found" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "Error checking namespace" -ForegroundColor Red
    }
    
    # Check deployments
    Write-Host "`nDeployment Status:" -ForegroundColor Blue
    try {
        $deployments = kubectl get deployments -n weather-api -o json | ConvertFrom-Json
        foreach ($deployment in $deployments.items) {
            $name = $deployment.metadata.name
            $ready = $deployment.status.readyReplicas
            $desired = $deployment.status.replicas
            
            if ($ready -eq $desired) {
                Write-Host "${name}: $ready/$desired replicas ready" -ForegroundColor Green
            }
            else {
                Write-Host "$name: $ready/$desired replicas ready" -ForegroundColor Yellow
            }
        }
    }
    catch {
        Write-Host "Error checking deployments" -ForegroundColor Red
    }
    
    # Check services
    Write-Host "`n🌐 Service Status:" -ForegroundColor Blue
    try {
        $services = kubectl get services -n weather-api -o json | ConvertFrom-Json
        foreach ($service in $services.items) {
            $name = $service.metadata.name
            $type = $service.spec.type
            $clusterIP = $service.spec.clusterIP
            
            Write-Host "$name ($type): $clusterIP" -ForegroundColor Green
            
            if ($service.status.loadBalancer.ingress) {
                $externalIP = $service.status.loadBalancer.ingress[0].ip
                Write-Host "   External IP: $externalIP" -ForegroundColor Cyan
            }
        }
    }
    catch {
        Write-Host "❌ Error checking services" -ForegroundColor Red
    }
    
    # Check pods
    Write-Host "`n📦 Pod Status:" -ForegroundColor Blue
    try {
        $pods = kubectl get pods -n weather-api -o json | ConvertFrom-Json
        foreach ($pod in $pods.items) {
            $name = $pod.metadata.name
            $phase = $pod.status.phase
            $ready = ($pod.status.containerStatuses | Where-Object { $_.ready -eq $true }).Count
            $total = $pod.status.containerStatuses.Count
            
            if ($phase -eq "Running" -and $ready -eq $total) {
                Write-Host "✅ $name: Running ($ready/$total)" -ForegroundColor Green
            }
            else {
                Write-Host "⚠️  $name: $phase ($ready/$total)" -ForegroundColor Yellow
            }
        }
    }
    catch {
        Write-Host "❌ Error checking pods" -ForegroundColor Red
    }
    
    # Test API if external IP available
    try {
        $externalIP = kubectl get service weather-api-service -n weather-api -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>$null
        if ($externalIP) {
            Write-Host "`n🌐 External API Test:" -ForegroundColor Blue
            try {
                $response = Invoke-RestMethod -Uri "http://$externalIP/health" -TimeoutSec 10
                Write-Host "✅ External API: Accessible" -ForegroundColor Green
                if ($Detailed) {
                    Write-Host "   Health check: $($response.status)" -ForegroundColor Gray
                }
            }
            catch {
                Write-Host "⚠️  External API: Not accessible yet" -ForegroundColor Yellow
            }
        }
    }
    catch {
        Write-Host "⚠️  External IP not available yet" -ForegroundColor Yellow
    }
}

function Test-Prerequisites {
    Write-Host "`n🔧 Prerequisites Check" -ForegroundColor Yellow
    
    $tools = @(
        @{name = "Python"; command = "python --version" },
        @{name = "Git"; command = "git --version" },
        @{name = "Azure CLI"; command = "az --version" },
        @{name = "Terraform"; command = "terraform --version" }
    )
    
    foreach ($tool in $tools) {
        try {
            $version = Invoke-Expression $tool.command 2>$null
            Write-Host "✅ $($tool.name): Installed" -ForegroundColor Green
            if ($Detailed -and $version) {
                Write-Host "   $($version.Split("`n")[0])" -ForegroundColor Gray
            }
        }
        catch {
            Write-Host "⚠️  $($tool.name): Not found" -ForegroundColor Yellow
        }
    }
}

function Show-Summary {
    Write-Host "`n📋 Health Check Summary" -ForegroundColor Green
    Write-Host "=" * 30
    
    if ($Local -or $All) {
        Write-Host "🏠 Local Environment: Checked" -ForegroundColor Cyan
    }
    
    if ($AKS -or $All) {
        Write-Host "☁️  AKS Environment: Checked" -ForegroundColor Cyan
    }
    
    Write-Host "`n💡 Next Steps:" -ForegroundColor Yellow
    Write-Host "   • For local issues: .\scripts\dev-setup.ps1 -Run" -ForegroundColor White
    Write-Host "   • For AKS issues: .\scripts\aks-deploy.ps1 -Action status" -ForegroundColor White
    Write-Host "   • For detailed logs: kubectl logs -n weather-api deployment/weather-api" -ForegroundColor White
}

# Main execution
if ($All) {
    $Local = $true
    $AKS = $true
}

Test-Prerequisites

if ($Local) {
    Test-LocalEnvironment
}

if ($AKS) {
    Test-AKSEnvironment
}

if (!$Local -and !$AKS -and !$All) {
    Write-Host "Usage:" -ForegroundColor Yellow
    Write-Host "  .\health-check.ps1 -Local     # Check local environment" -ForegroundColor White
    Write-Host "  .\health-check.ps1 -AKS       # Check AKS environment" -ForegroundColor White
    Write-Host "  .\health-check.ps1 -All       # Check everything" -ForegroundColor White
    Write-Host "  .\health-check.ps1 -Detailed  # Show detailed output" -ForegroundColor White
}
else {
    Show-Summary
}
