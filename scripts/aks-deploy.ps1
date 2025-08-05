# PowerShell script for AKS deployment
param(
    [string]$Action = "help",
    [string]$Environment = "dev",
    [string]$ResourceGroup = "roy-devops-learning-rg",
    [string]$ClusterName = "roy-weather-aks"
)

Write-Host "AKS Deployment Script" -ForegroundColor Green

function Check-CostSafety {
    Write-Host "Checking cost safety configuration..." -ForegroundColor Yellow
    
    # Check Terraform variables
    $terraformVars = Get-Content "terraform/variables.tf" -Raw
    
    # Check VM size
    if ($terraformVars -match 'default\s*=\s*"Standard_B1s"') {
        Write-Host "VM size is cost-optimized (Standard_B1s)" -ForegroundColor Green
    }
    else {
        Write-Host "WARNING: VM size might be expensive!" -ForegroundColor Red
        Write-Host "Current setting should be Standard_B1s" -ForegroundColor Yellow
        $continue = Read-Host "Continue anyway? (y/N)"
        if ($continue -ne "y" -and $continue -ne "Y") {
            exit 1
        }
    }
    
    # Check node count
    if ($terraformVars -match 'default\s*=\s*1') {
        Write-Host "Node count is cost-optimized (1 node)" -ForegroundColor Green
    }
    else {
        Write-Host "Check node count setting" -ForegroundColor Yellow
    }
    
    # Check HPA settings
    $hpaConfig = Get-Content "k8s/hpa.yaml" -Raw
    if ($hpaConfig -match 'maxReplicas:\s*2') {
        Write-Host "HPA max replicas is safe (2)" -ForegroundColor Green
    }
    else {
        Write-Host "WARNING: HPA maxReplicas might cause cost spikes!" -ForegroundColor Red
    }
    
    Write-Host "Estimated monthly cost: 20-30 USD" -ForegroundColor Cyan
    Write-Host "See COST_ANALYSIS.md for details" -ForegroundColor Blue
}

function Deploy-Infrastructure {
    Write-Host "Deploying infrastructure with Terraform..." -ForegroundColor Yellow
    
    # Run cost safety check first
    Check-CostSafety
    
    Set-Location terraform
    
    terraform init
    terraform plan -var="environment=$Environment"
    
    Write-Host "COST WARNING: This will create Azure resources that cost money!" -ForegroundColor Yellow
    Write-Host "Estimated cost: 20-30 USD/month" -ForegroundColor Cyan
    $confirm = Read-Host "Continue with deployment? (y/N)"
    if ($confirm -eq "y" -or $confirm -eq "Y") {
        terraform apply -var="environment=$Environment" -auto-approve
    }
    
    Set-Location ..
}

function Connect-AKS {
    Write-Host "Connecting to AKS cluster..." -ForegroundColor Yellow
    
    az aks get-credentials --resource-group $ResourceGroup --name $ClusterName --overwrite-existing
    
    Write-Host "Testing connection..." -ForegroundColor Blue
    kubectl get nodes
}

function Deploy-Application {
    Write-Host "Deploying application to AKS..." -ForegroundColor Yellow
    
    # Apply Kubernetes manifests
    kubectl apply -f k8s/
    
    Write-Host "Waiting for deployment to be ready..." -ForegroundColor Blue
    kubectl wait --for=condition=available --timeout=300s deployment/weather-api -n weather-api
    
    Write-Host "Checking deployment status..." -ForegroundColor Blue
    kubectl get pods -n weather-api
    kubectl get services -n weather-api
}

function Install-ArgoCD {
    Write-Host "Installing ArgoCD..." -ForegroundColor Yellow
    
    # Create ArgoCD namespace
    kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
    
    # Install ArgoCD
    kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
    
    Write-Host "Waiting for ArgoCD to be ready..." -ForegroundColor Blue
    kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd
    
    # Get initial admin password
    $adminPassword = kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | ForEach-Object { [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($_)) }
    
    Write-Host "ArgoCD installed successfully!" -ForegroundColor Green
    Write-Host "Admin password: $adminPassword" -ForegroundColor Cyan
    Write-Host "Access ArgoCD UI: kubectl port-forward svc/argocd-server -n argocd 8080:443" -ForegroundColor Cyan
}

function Deploy-GitOps {
    Write-Host "Deploying GitOps application..." -ForegroundColor Yellow
    
    kubectl apply -f gitops/application.yaml
    
    Write-Host "GitOps application deployed!" -ForegroundColor Green
}

function Get-Status {
    Write-Host "Checking deployment status..." -ForegroundColor Yellow
    
    Write-Host "`nNamespaces:" -ForegroundColor Blue
    kubectl get namespaces
    
    Write-Host "`nWeather API Pods:" -ForegroundColor Blue
    kubectl get pods -n weather-api
    
    Write-Host "`nServices:" -ForegroundColor Blue
    kubectl get services -n weather-api
    
    Write-Host "`nIngress:" -ForegroundColor Blue
    kubectl get ingress -n weather-api
    
    # Try to get external IP
    Write-Host "`nGetting external access information..." -ForegroundColor Blue
    $externalIP = kubectl get service weather-api-service -n weather-api -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
    if ($externalIP) {
        Write-Host "External IP: http://$externalIP" -ForegroundColor Green
    }
    else {
        Write-Host "External IP not yet assigned. Check again in a few minutes." -ForegroundColor Yellow
    }
}

function Cleanup {
    Write-Host "Cleaning up resources..." -ForegroundColor Yellow
    
    $confirm = Read-Host "This will delete all resources. Are you sure? (y/N)"
    if ($confirm -eq "y" -or $confirm -eq "Y") {
        # Delete Kubernetes resources
        kubectl delete -f k8s/ --ignore-not-found=true
        kubectl delete -f gitops/application.yaml --ignore-not-found=true
        
        # Delete Terraform infrastructure
        Set-Location terraform
        terraform destroy -var="environment=$Environment" -auto-approve
        Set-Location ..
        
        Write-Host "Cleanup completed!" -ForegroundColor Green
    }
}

switch ($Action) {
    "cost-check" { Check-CostSafety }
    "plan" { 
        Check-CostSafety
        Set-Location terraform
        terraform init
        terraform plan -var="environment=$Environment"
        Set-Location ..
    }
    "infra" { Deploy-Infrastructure }
    "connect" { Connect-AKS }
    "deploy" { Deploy-Application }
    "argocd" { Install-ArgoCD }
    "gitops" { Deploy-GitOps }
    "status" { Get-Status }
    "cleanup" { Cleanup }
    "all" {
        Deploy-Infrastructure
        Connect-AKS
        Deploy-Application
        Install-ArgoCD
        Deploy-GitOps
        Get-Status
    }
    default {
        Write-Host "Usage:" -ForegroundColor Yellow
        Write-Host "  .\aks-deploy.ps1 -Action cost-check # Check cost safety" -ForegroundColor White
        Write-Host "  .\aks-deploy.ps1 -Action plan       # Terraform plan only" -ForegroundColor White
        Write-Host "  .\aks-deploy.ps1 -Action infra      # Deploy infrastructure" -ForegroundColor White
        Write-Host "  .\aks-deploy.ps1 -Action connect    # Connect to AKS" -ForegroundColor White
        Write-Host "  .\aks-deploy.ps1 -Action deploy     # Deploy application" -ForegroundColor White
        Write-Host "  .\aks-deploy.ps1 -Action argocd     # Install ArgoCD" -ForegroundColor White
        Write-Host "  .\aks-deploy.ps1 -Action gitops     # Deploy GitOps app" -ForegroundColor White
        Write-Host "  .\aks-deploy.ps1 -Action status     # Check status" -ForegroundColor White
        Write-Host "  .\aks-deploy.ps1 -Action cleanup    # Clean up all" -ForegroundColor White
        Write-Host "  .\aks-deploy.ps1 -Action all        # Full deployment" -ForegroundColor White
        Write-Host "" -ForegroundColor White
        Write-Host "Always run 'cost-check' or 'plan' first!" -ForegroundColor Yellow
    }
}
