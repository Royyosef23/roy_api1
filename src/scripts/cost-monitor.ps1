# Azure Cost Monitor Script
param(
    [string]$SubscriptionId = "",
    [string]$ResourceGroup = "roy-devops-learning-rg",
    [int]$BudgetLimit = 30
)

Write-Host "Azure Cost Monitor for Weather API Project" -ForegroundColor Green

function Get-CurrentCosts {
    Write-Host "Fetching current costs..." -ForegroundColor Yellow
    
    try {
        # Get current month costs
        $startDate = Get-Date -Day 1 -Hour 0 -Minute 0 -Second 0
        $endDate = Get-Date
        
        $startDateStr = $startDate.ToString("yyyy-MM-dd")
        $endDateStr = $endDate.ToString("yyyy-MM-dd")
        
        Write-Host "Cost period: $startDateStr to $endDateStr" -ForegroundColor Blue
        
        # Get costs by resource group
        $costs = az consumption usage list `
            --start-date $startDateStr `
            --end-date $endDateStr `
            --output json | ConvertFrom-Json
        
        if ($costs) {
            $totalCost = 0
            $weatherApiCosts = @()
            
            foreach ($cost in $costs) {
                if ($cost.instanceName -like "*weather*" -or 
                    $cost.instanceName -like "*roy*" -or
                    $cost.resourceGroup -eq $ResourceGroup) {
                    
                    $weatherApiCosts += $cost
                    $totalCost += [double]$cost.pretaxCost
                }
            }
            
            Write-Host "Current month costs for Weather API project:" -ForegroundColor Cyan
            Write-Host "Total cost so far: $([math]::Round($totalCost, 2)) USD" -ForegroundColor White
            
            # Calculate projected monthly cost
            $daysPassed = (Get-Date).Day
            $daysInMonth = [DateTime]::DaysInMonth((Get-Date).Year, (Get-Date).Month)
            $projectedCost = $totalCost * ($daysInMonth / $daysPassed)
            
            Write-Host "Projected monthly cost: $([math]::Round($projectedCost, 2)) USD" -ForegroundColor White
            
            # Cost warning
            if ($projectedCost -gt $BudgetLimit) {
                Write-Host "⚠️  WARNING: Projected cost exceeds budget limit of $BudgetLimit USD!" -ForegroundColor Red
                Write-Host "Consider stopping resources to prevent overspend" -ForegroundColor Yellow
            }
            else {
                Write-Host "✅ Projected cost is within budget limit" -ForegroundColor Green
            }
            
            # Show top cost items
            Write-Host "`nTop cost items:" -ForegroundColor Blue
            $weatherApiCosts | Sort-Object pretaxCost -Descending | Select-Object -First 5 | ForEach-Object {
                $costRounded = [math]::Round([double]$_.pretaxCost, 2)
                Write-Host "  $($_.instanceName): $costRounded USD" -ForegroundColor Gray
            }
            
        }
        else {
            Write-Host "No cost data found for this period" -ForegroundColor Yellow
        }
        
    }
    catch {
        Write-Host "Error fetching cost data: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "Make sure you're logged in to Azure CLI: az login" -ForegroundColor Yellow
    }
}

function Get-ResourceUsage {
    Write-Host "`nChecking resource usage..." -ForegroundColor Yellow
    
    try {
        # Check if kubectl is available and cluster is connected
        $nodes = kubectl get nodes --no-headers 2>$null
        if ($nodes) {
            Write-Host "✅ Connected to AKS cluster" -ForegroundColor Green
            
            # Get node resource usage
            Write-Host "`nNode resource usage:" -ForegroundColor Blue
            kubectl top nodes 2>$null
            
            # Get pod resource usage
            Write-Host "`nPod resource usage:" -ForegroundColor Blue
            kubectl top pods -n weather-api 2>$null
            
            # Get replica count
            $replicas = kubectl get deployment weather-api -n weather-api -o jsonpath='{.status.replicas}' 2>$null
            if ($replicas) {
                Write-Host "`nCurrent replica count: $replicas" -ForegroundColor Cyan
                if ([int]$replicas -gt 2) {
                    Write-Host "⚠️  WARNING: High replica count may increase costs!" -ForegroundColor Red
                }
            }
            
        }
        else {
            Write-Host "⚠️  Not connected to AKS cluster" -ForegroundColor Yellow
            Write-Host "Run: .\scripts\aks-deploy.ps1 -Action connect" -ForegroundColor Gray
        }
        
    }
    catch {
        Write-Host "Error checking resource usage: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Set-CostAlerts {
    Write-Host "`nSetting up cost alerts..." -ForegroundColor Yellow
    
    if (-not $SubscriptionId) {
        $SubscriptionId = az account show --query id --output tsv
    }
    
    if ($SubscriptionId) {
        Write-Host "Creating budget alert for subscription: $SubscriptionId" -ForegroundColor Blue
        
        try {
            # Create budget (if not exists)
            $budgetName = "weather-api-budget"
            $scope = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup"
            
            # Note: This requires the user to have proper permissions
            Write-Host "To create budget alerts, go to:" -ForegroundColor Cyan
            Write-Host "https://portal.azure.com/#blade/Microsoft_Azure_CostManagement/CreateBudgetBlade" -ForegroundColor Blue
            Write-Host "Set budget to $BudgetLimit USD for resource group: $ResourceGroup" -ForegroundColor White
            
        }
        catch {
            Write-Host "Note: Budget creation requires Cost Management permissions" -ForegroundColor Yellow
        }
    }
}

function Show-CostSavingTips {
    Write-Host "`nCost saving tips:" -ForegroundColor Green
    Write-Host "1. Stop environment when not in use:" -ForegroundColor White
    Write-Host "   kubectl scale deployment weather-api --replicas=0 -n weather-api" -ForegroundColor Gray
    Write-Host "2. Delete Load Balancer if not needed:" -ForegroundColor White  
    Write-Host "   kubectl delete service weather-api-service -n weather-api" -ForegroundColor Gray
    Write-Host "3. Clean up completely when done:" -ForegroundColor White
    Write-Host "   .\scripts\aks-deploy.ps1 -Action cleanup" -ForegroundColor Gray
    Write-Host "4. Monitor costs daily with this script" -ForegroundColor White
}

# Main execution
Write-Host "Budget limit: $BudgetLimit USD" -ForegroundColor Cyan
Write-Host "Resource group: $ResourceGroup" -ForegroundColor Cyan

Get-CurrentCosts
Get-ResourceUsage
Show-CostSavingTips

Write-Host "`n💡 Run this script daily to monitor costs!" -ForegroundColor Yellow
