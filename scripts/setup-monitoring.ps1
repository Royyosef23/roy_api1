# Setup Automated Cost Monitoring for Weather API Project
# This script sets up Windows Task Scheduler to run daily cost monitoring

param(
    [Parameter()]
    [string]$TaskName = "WeatherAPI-CostMonitor",
    
    [Parameter()]
    [string]$RunTime = "09:00",  # 9 AM daily
    
    [Parameter()]
    [switch]$Remove = $false
)

$Red = "`e[31m"
$Green = "`e[32m"
$Yellow = "`e[33m"
$Blue = "`e[34m"
$Reset = "`e[0m"

function Write-ColorText {
    param($Text, $Color)
    Write-Host "$Color$Text$Reset"
}

function Test-AdminRights {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-AdminRights)) {
    Write-ColorText "This script requires Administrator privileges to create scheduled tasks" $Red
    Write-ColorText "Please run PowerShell as Administrator and try again" $Yellow
    exit 1
}

$scriptPath = Join-Path $PSScriptRoot "daily-cost-monitor.ps1"

if (-not (Test-Path $scriptPath)) {
    Write-ColorText "daily-cost-monitor.ps1 not found at: $scriptPath" $Red
    exit 1
}

if ($Remove) {
    Write-ColorText "Removing scheduled task: $TaskName" $Yellow
    
    try {
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction Stop
        Write-ColorText "Task removed successfully" $Green
    }
    catch {
        if ($_.Exception.Message -like "*cannot find*") {
            Write-ColorText "Task '$TaskName' was not found" $Yellow
        }
        else {
            Write-ColorText "Error removing task: $($_.Exception.Message)" $Red
        }
    }
    exit 0
}

Write-ColorText "Setting up automated cost monitoring..." $Blue
Write-ColorText "Task Name: $TaskName" $Blue
Write-ColorText "Run Time: Daily at $RunTime" $Blue
Write-ColorText "Script: $scriptPath" $Blue

# Create the scheduled task action
$action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-ExecutionPolicy Bypass -File `"$scriptPath`""

# Create the trigger for daily execution
$trigger = New-ScheduledTaskTrigger -Daily -At $RunTime

# Create task settings
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

# Create the principal (run as current user)
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive

# Task description
$description = @"
Daily cost monitoring for Weather API Azure resources.
Checks daily and weekly spending against budget limits.
Sends alerts if costs exceed thresholds.
Provides resource count analysis and optimization recommendations.
"@

try {
    # Check if task already exists
    $existingTask = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    
    if ($existingTask) {
        Write-ColorText "Task '$TaskName' already exists. Updating..." $Yellow
        Set-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Description $description
        Write-ColorText "Task updated successfully" $Green
    }
    else {
        # Create new task
        Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Description $description
        Write-ColorText "Task created successfully" $Green
    }
    
    # Display task info
    Write-ColorText "`nTask Details:" $Blue
    $task = Get-ScheduledTask -TaskName $TaskName
    Write-Host "State: $($task.State)"
    Write-Host "Next Run: $((Get-ScheduledTask -TaskName $TaskName | Get-ScheduledTaskInfo).NextRunTime)"
    
    # Show how to run manually
    Write-ColorText "`nManual Commands:" $Yellow
    Write-Host "Run now: Start-ScheduledTask -TaskName '$TaskName'"
    Write-Host "Check status: Get-ScheduledTask -TaskName '$TaskName'"
    Write-Host "View history: Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-TaskScheduler/Operational'; ID=200,201} | Where-Object {`$_.Message -like '*$TaskName*'}"
    Write-Host "Remove task: .\setup-monitoring.ps1 -Remove"
    
    # Test the script manually
    Write-ColorText "`nTesting the monitoring script..." $Blue
    Write-Host "Running: $scriptPath"
    & $scriptPath
    
}
catch {
    Write-ColorText "Error creating scheduled task: $($_.Exception.Message)" $Red
    exit 1
}

Write-ColorText "`nAutomated cost monitoring is now set up!" $Green
Write-ColorText "The system will check costs daily at $RunTime and alert you if needed." $Green
