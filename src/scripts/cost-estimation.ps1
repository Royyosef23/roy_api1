# Azure Cost Estimation Script for Weather API Project

param(
    [string]$Region = "East US",
    [string]$VMSize = "Standard_B1s",
    [int]$NodeCount = 1,
    [int]$DaysInMonth = 30
)

Write-Host "Azure Cost Estimation for Weather API Project" -ForegroundColor Green
Write-Host "=" * 50

# Current Azure pricing (as of August 2025)
$Pricing = @{
    "Standard_B1s"  = @{
        "HourlyRate"  = 0.0104  # $0.0104/hour
        "MonthlyRate" = 0.0104 * 24 * $DaysInMonth
        "Description" = "1 vCPU, 1 GiB RAM"
    }
    "Standard_B1ms" = @{
        "HourlyRate"  = 0.0083  # $0.0083/hour  
        "MonthlyRate" = 0.0083 * 24 * $DaysInMonth
        "Description" = "1 vCPU, 0.5 GiB RAM"
    }
    "Standard_B2s"  = @{
        "HourlyRate"  = 0.0208  # $0.0208/hour
        "MonthlyRate" = 0.0208 * 24 * $DaysInMonth
        "Description" = "2 vCPU, 4 GiB RAM"
    }
}

# Other Azure services pricing
$OtherServices = @{
    "AKS_ControlPlane"     = 0.00  # Free for single node
    "ACR_Basic"            = 5.00         # $5/month for 10GB
    "Storage_Standard_LRS" = 0.0184  # Per GB/month
    "Log_Analytics_Free"   = 0.00      # Free tier: 500MB/day
    "Public_IP"            = 3.65              # $3.65/month per IP
    "Load_Balancer_Basic"  = 0.00    # Free
    "Bandwidth_Outbound"   = 0.05     # $0.05/GB after first 100GB
}

function Calculate-VMCost {
    param($VMSize, $NodeCount)
    
    if ($Pricing.ContainsKey($VMSize)) {
        $vmInfo = $Pricing[$VMSize]
        $totalCost = $vmInfo.MonthlyRate * $NodeCount
        
        Write-Host "`nVM Cost Breakdown:" -ForegroundColor Yellow
        Write-Host "  VM Size: $VMSize ($($vmInfo.Description))" -ForegroundColor White
        Write-Host "  Hourly Rate: $($vmInfo.HourlyRate.ToString('F4'))" -ForegroundColor White
        Write-Host "  Monthly Rate per VM: $($vmInfo.MonthlyRate.ToString('F2'))" -ForegroundColor White
        Write-Host "  Number of Nodes: $NodeCount" -ForegroundColor White
        Write-Host "  Total VM Cost: $($totalCost.ToString('F2'))/month" -ForegroundColor Green
        
        return $totalCost
    }
    else {
        Write-Host "Unknown VM size: $VMSize" -ForegroundColor Red
        return 0
    }
}

function Calculate-TotalCost {
    param($VMCost)
    
    Write-Host "`nOther Services Cost:" -ForegroundColor Yellow
    
    $aksControlPlane = $OtherServices["AKS_ControlPlane"]
    Write-Host "  AKS Control Plane: $($aksControlPlane.ToString('F2'))/month" -ForegroundColor White
    
    $acrCost = $OtherServices["ACR_Basic"]
    Write-Host "  Container Registry (Basic): $($acrCost.ToString('F2'))/month" -ForegroundColor White
    
    $storageCost = $OtherServices["Storage_Standard_LRS"] * 10  # Estimate 10GB
    Write-Host "  Storage (10GB Standard LRS): $($storageCost.ToString('F2'))/month" -ForegroundColor White
    
    $logCost = $OtherServices["Log_Analytics_Free"]
    Write-Host "  Log Analytics (Free tier): $($logCost.ToString('F2'))/month" -ForegroundColor White
    
    $ipCost = $OtherServices["Public_IP"]
    Write-Host "  Public IP (1x): $($ipCost.ToString('F2'))/month" -ForegroundColor White
    
    $lbCost = $OtherServices["Load_Balancer_Basic"]
    Write-Host "  Load Balancer (Basic): $($lbCost.ToString('F2'))/month" -ForegroundColor White
    
    $bandwidthCost = 2.00  # Estimate $2 for small usage
    Write-Host "  Bandwidth (estimated): $($bandwidthCost.ToString('F2'))/month" -ForegroundColor White
    
    $otherTotal = $aksControlPlane + $acrCost + $storageCost + $logCost + $ipCost + $lbCost + $bandwidthCost
    $totalCost = $VMCost + $otherTotal
    
    Write-Host "`nCost Summary:" -ForegroundColor Green
    Write-Host "  VM Costs: $($VMCost.ToString('F2'))" -ForegroundColor White
    Write-Host "  Other Services: $($otherTotal.ToString('F2'))" -ForegroundColor White
    Write-Host "  TOTAL ESTIMATED COST: $($totalCost.ToString('F2'))/month" -ForegroundColor Yellow
    
    return $totalCost
}

function Show-CostComparison {
    Write-Host "`nVM Size Comparison:" -ForegroundColor Cyan
    Write-Host "VM Size       | Monthly Cost | Description" -ForegroundColor White
    Write-Host "------------- | ------------ | -----------" -ForegroundColor White
    
    foreach ($vmSize in $Pricing.Keys) {
        $cost = $Pricing[$vmSize].MonthlyRate
        $desc = $Pricing[$vmSize].Description
        Write-Host "$($vmSize.PadRight(13)) | $($cost.ToString('F2').PadLeft(10)) | $desc" -ForegroundColor White
    }
}

function Show-CostAlerts {
    param($TotalCost)
    
    Write-Host "`nCost Alerts and Recommendations:" -ForegroundColor Red
    
    if ($TotalCost -gt 50) {
        Write-Host "⚠️  WARNING: Cost exceeds $50/month target!" -ForegroundColor Red
        Write-Host "   Consider using Standard_B1ms instead of B1s" -ForegroundColor Yellow
    }
    elseif ($TotalCost -gt 30) {
        Write-Host "⚠️  CAUTION: Cost is above $30/month" -ForegroundColor Yellow
        Write-Host "   Monitor usage closely" -ForegroundColor Yellow
    }
    else {
        Write-Host "✅ Cost is within safe range ($30/month)" -ForegroundColor Green
    }
    
    Write-Host "`nCost Optimization Tips:" -ForegroundColor Blue
    Write-Host "- Use Standard_B1ms if 0.5GB RAM is sufficient" -ForegroundColor White
    Write-Host "- Disable auto-scaling to prevent surprise costs" -ForegroundColor White
    Write-Host "- Set up budget alerts at $25 and $35" -ForegroundColor White
    Write-Host "- Stop VMs during non-working hours if possible" -ForegroundColor White
    Write-Host "- Use Free tier Log Analytics (500MB/day limit)" -ForegroundColor White
}

# Main calculation
$vmCost = Calculate-VMCost -VMSize $VMSize -NodeCount $NodeCount
$totalCost = Calculate-TotalCost -VMCost $vmCost

Show-CostComparison
Show-CostAlerts -TotalCost $totalCost

Write-Host "`nNext Steps:" -ForegroundColor Green
Write-Host "1. Set up Azure Budget with alert at $($totalCost * 0.8) (80% of estimate)" -ForegroundColor White
Write-Host "2. Monitor daily costs for first week" -ForegroundColor White
Write-Host "3. Consider downgrading to B1ms if B1s is too expensive" -ForegroundColor White

Write-Host "`nTo set up budget:" -ForegroundColor Cyan
Write-Host "az consumption budget create --budget-name 'weather-api-budget' --amount $($totalCost + 5) --category Cost" -ForegroundColor Gray
