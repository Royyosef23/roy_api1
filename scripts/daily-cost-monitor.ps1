# Daily Cost Monitor - Weather API Project
# This script runs daily checks on Azure costs and sends alerts if needed

param(
    [Parameter()]
    [switch]$SendEmail = $false,
    
    [Parameter()]
    [string]$EmailTo = "",
    
    [Parameter()]
    [decimal]$DailyBudget = 1.0,  # $1 per day = $30/month max
    
    [Parameter()]
    [decimal]$WeeklyBudget = 5.0   # $5 per week
)

# ANSI Colors for better output
$Red = "`e[31m"
$Green = "`e[32m"
$Yellow = "`e[33m"
$Blue = "`e[34m"
$Reset = "`e[0m"

function Write-ColorText {
    param($Text, $Color)
    Write-Host "$Color$Text$Reset"
}

function Get-AzureCosts {
    Write-ColorText "Fetching Azure costs..." $Blue
    
    # Get costs for last 24 hours
    $endDate = Get-Date
    $startDate = $endDate.AddDays(-1)
    
    try {
        $costs = az consumption usage list `
            --start-date $startDate.ToString("yyyy-MM-dd") `
            --end-date $endDate.ToString("yyyy-MM-dd") `
            --query '[].{Service:meterName, Cost:pretaxCost, Currency:currency}' `
            --output json | ConvertFrom-Json
        
        if ($costs) {
            $totalCost = ($costs | Measure-Object -Property Cost -Sum).Sum
            return [PSCustomObject]@{
                TotalCost = $totalCost
                Services  = $costs
                Currency  = $costs[0].Currency
            }
        }
    }
    catch {
        Write-ColorText "Error fetching costs: $($_.Exception.Message)" $Red
        return $null
    }
    
    return [PSCustomObject]@{
        TotalCost = 0
        Services  = @()
        Currency  = "USD"
    }
}

function Get-WeeklyCosts {
    Write-ColorText "Fetching weekly costs..." $Blue
    
    $endDate = Get-Date
    $startDate = $endDate.AddDays(-7)
    
    try {
        $costs = az consumption usage list `
            --start-date $startDate.ToString("yyyy-MM-dd") `
            --end-date $endDate.ToString("yyyy-MM-dd") `
            --query '[].{Cost:pretaxCost}' `
            --output json | ConvertFrom-Json
        
        if ($costs) {
            return ($costs | Measure-Object -Property Cost -Sum).Sum
        }
    }
    catch {
        Write-ColorText "Error fetching weekly costs: $($_.Exception.Message)" $Red
    }
    
    return 0
}

function Get-ResourceCounts {
    Write-ColorText "Checking resource counts..." $Blue
    
    # Check AKS nodes
    $nodes = kubectl get nodes --no-headers 2>$null
    $nodeCount = if ($nodes) { ($nodes | Measure-Object).Count } else { 0 }
    
    # Check running pods
    $pods = kubectl get pods --all-namespaces --field-selector=status.phase=Running --no-headers 2>$null
    $podCount = if ($pods) { ($pods | Measure-Object).Count } else { 0 }
    
    # Check services with LoadBalancer
    $lbServices = kubectl get services --all-namespaces --no-headers 2>$null | Where-Object { $_ -match "LoadBalancer" }
    $lbCount = if ($lbServices) { ($lbServices | Measure-Object).Count } else { 0 }
    
    return [PSCustomObject]@{
        Nodes         = $nodeCount
        RunningPods   = $podCount
        LoadBalancers = $lbCount
    }
}

function Send-Alert {
    param($Message, $Level = "WARNING")
    
    Write-ColorText "ALERT ($Level): $Message" $Red
    
    # Log to file
    $logFile = "cost-alerts.log"
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp [$Level] $Message" | Add-Content -Path $logFile
    
    # Email alert (if configured)
    if ($SendEmail -and $EmailTo) {
        # This would need email configuration
        Write-ColorText "Email alert would be sent to: $EmailTo" $Yellow
    }
}

function Show-CostBreakdown {
    param($CostData)
    
    Write-ColorText "`nCost Breakdown (Last 24h):" $Blue
    Write-Host "Total: $($CostData.Currency) $($CostData.TotalCost.ToString('F4'))"
    
    if ($CostData.Services.Count -gt 0) {
        Write-Host "`nBy Service:"
        $CostData.Services | Sort-Object Cost -Descending | ForEach-Object {
            $cost = [decimal]$_.Cost
            if ($cost -gt 0.001) {
                Write-Host "  $($_.Service): $($CostData.Currency) $($cost.ToString('F4'))"
            }
        }
    }
}

function Show-Recommendations {
    param($CostData, $Resources)
    
    Write-ColorText "`nCost Optimization Recommendations:" $Yellow
    
    if ($CostData.TotalCost -gt $DailyBudget) {
        Write-Host "- Daily cost exceeds budget! Consider:"
        Write-Host "  • Scale down deployments: kubectl scale deployment --replicas=0"
        Write-Host "  • Stop cluster during off-hours"
        Write-Host "  • Review LoadBalancer usage (costs ~$0.025/hour each)"
    }
    
    if ($Resources.LoadBalancers -gt 1) {
        Write-Host "- Multiple LoadBalancers detected ($($Resources.LoadBalancers))"
        Write-Host "  Consider using NodePort or Ingress instead"
    }
    
    if ($Resources.RunningPods -gt 5) {
        Write-Host "- High pod count ($($Resources.RunningPods))"
        Write-Host "  Review if all pods are necessary"
    }
    
    Write-Host "`n🔧 Quick cost-saving commands:"
    Write-Host "• Stop all pods: kubectl scale deployment --all --replicas=0 --all-namespaces"
    Write-Host "• Stop cluster: az aks stop --name weather-api-cluster --resource-group weather-api-rg"
    Write-Host "• Start cluster: az aks start --name weather-api-cluster --resource-group weather-api-rg"
}

# Main execution
Write-ColorText "Weather API - Daily Cost Monitor" $Blue
Write-ColorText "Budget: Daily $DailyBudget | Weekly $WeeklyBudget" $Blue
Write-Host ""

# Check if Azure CLI is logged in
$account = az account show 2>$null
if (-not $account) {
    Write-ColorText "Not logged in to Azure CLI. Run: az login" $Red
    exit 1
}

# Get cost data
$costData = Get-AzureCosts
$weeklyCost = Get-WeeklyCosts
$resources = Get-ResourceCounts

if ($costData) {
    Show-CostBreakdown $costData
    
    # Daily cost check
    if ($costData.TotalCost -gt $DailyBudget) {
        Send-Alert "Daily cost $($costData.TotalCost.ToString('F4')) exceeds budget of $DailyBudget!" "CRITICAL"
    }
    elseif ($costData.TotalCost -gt ($DailyBudget * 0.8)) {
        Send-Alert "Daily cost $($costData.TotalCost.ToString('F4')) approaching budget limit!" "WARNING"
    }
    else {
        Write-ColorText "Daily cost within budget" $Green
    }
    
    # Weekly cost check
    if ($weeklyCost -gt $WeeklyBudget) {
        Send-Alert "Weekly cost $($weeklyCost.ToString('F2')) exceeds budget of $WeeklyBudget!" "CRITICAL"
    }
    else {
        Write-ColorText "Weekly cost: $($weeklyCost.ToString('F2')) (Budget: $WeeklyBudget)" $Green
    }
}

# Resource check
Write-ColorText "`nCurrent Resources:" $Blue
Write-Host "Nodes: $($resources.Nodes)"
Write-Host "Running Pods: $($resources.RunningPods)"
Write-Host "LoadBalancers: $($resources.LoadBalancers)"

# Alerts for resource counts
if ($resources.LoadBalancers -gt 1) {
    Send-Alert "Multiple LoadBalancers detected! Each costs ~$0.60/day"
}

if ($resources.RunningPods -gt 10) {
    Send-Alert "High pod count detected: $($resources.RunningPods) pods running"
}

# Show recommendations
if ($costData) {
    Show-Recommendations $costData $resources
}

Write-ColorText "`nMonitoring completed at $(Get-Date)" $Blue
Write-ColorText "Next check: Schedule this script to run daily at 9 AM" $Yellow
