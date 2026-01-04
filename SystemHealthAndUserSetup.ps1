# ================================
# System Health & User Setup Script
# ================================

# Variables
$Username = "ITTestUser"
$Password = ConvertTo-SecureString "TempP@ssw0rd!" -AsPlainText -Force
$LogFile = "$PSScriptRoot\SystemHealthReport.txt"

# Create local user account
Try {
    New-LocalUser -Name $Username -Password $Password -FullName "IT Test User" -ErrorAction Stop
    Add-LocalGroupMember -Group "Users" -Member $Username
    $UserStatus = "User account '$Username' created successfully."
}
Catch {
    $UserStatus = "User account '$Username' already exists or could not be created."
}

# Gather system information
$CPU = Get-CimInstance Win32_Processor | Select-Object -ExpandProperty LoadPercentage
$Memory = Get-CimInstance Win32_OperatingSystem
$FreeRAM = [math]::Round($Memory.FreePhysicalMemory / 1MB, 2)
$TotalRAM = [math]::Round($Memory.TotalVisibleMemorySize / 1MB, 2)

$Disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$FreeDisk = [math]::Round($Disk.FreeSpace / 1GB, 2)
$TotalDisk = [math]::Round($Disk.Size / 1GB, 2)

# Write report to log file
@"
SYSTEM HEALTH REPORT
====================
Date: $(Get-Date)

USER TASK
---------
$UserStatus

CPU USAGE
---------
Current Load: $CPU %

MEMORY
------
Free RAM: $FreeRAM GB
Total RAM: $TotalRAM GB

DISK (C:)
---------
Free Space: $FreeDisk GB
Total Size: $TotalDisk GB
"@ | Out-File -FilePath $LogFile

Write-Host "System health report saved to $LogFile"
