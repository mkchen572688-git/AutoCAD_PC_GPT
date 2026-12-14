#requires -Version 5.1
<#
.SYNOPSIS
  Read-only Windows workstation audit for the Hardware AI Agent / EDA environment.
.DESCRIPTION
  Collects OS, hardware, storage and installed-software inventory.
  Writes reports only to a new timestamped folder under Documents (or -OutputRoot).
  Does not install, uninstall, update, configure, or modify system settings.
.NOTES
  Run in Windows PowerShell 5.1 or PowerShell 7. No administrator rights required.
  Some hardware fields may be unavailable without elevation; this is non-fatal.
#>
[CmdletBinding()]
param(
    [Parameter()]
    [string]$OutputRoot = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Hardware_AI_Agent_Audit')
)

$ErrorActionPreference = 'Continue'
$timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$outDir = Join-Path $OutputRoot ("Audit_" + $timestamp)
$null = New-Item -ItemType Directory -Path $outDir -Force -ErrorAction Stop

$errors = New-Object System.Collections.Generic.List[string]

function Get-CimSafe {
    param([string]$ClassName, [string]$Namespace = 'root/cimv2')
    try {
        Get-CimInstance -ClassName $ClassName -Namespace $Namespace -ErrorAction Stop |
            Select-Object *
    } catch {
        [void]$errors.Add("$ClassName : $($_.Exception.Message)")
        @()
    }
}

function Get-RegistryInstalledSoftware {
    $uninstallPaths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    $items = foreach ($path in $uninstallPaths) {
        try {
            Get-ItemProperty -Path $path -ErrorAction SilentlyContinue |
                Where-Object { $_.DisplayName } |
                ForEach-Object {
                    [PSCustomObject]@{
                        Name            = [string]$_.DisplayName
                        Version         = [string]$_.DisplayVersion
                        Publisher       = [string]$_.Publisher
                        InstallDate     = [string]$_.InstallDate
                        ArchitectureKey = if ($path -like '*WOW6432Node*') { '32-bit registry view' } else { 'native/current-user view' }
                    }
                }
        } catch {
            [void]$errors.Add("Software inventory ($path) : $($_.Exception.Message)")
        }
    }
    $items | Sort-Object Name, Version, Publisher -Unique
}

$osRaw = Get-CimSafe -ClassName Win32_OperatingSystem
$csRaw = Get-CimSafe -ClassName Win32_ComputerSystem
$cpuRaw = Get-CimSafe -ClassName Win32_Processor
$gpuRaw = Get-CimSafe -ClassName Win32_VideoController
$diskRaw = Get-CimSafe -ClassName Win32_DiskDrive
$logicalRaw = Get-CimSafe -ClassName Win32_LogicalDisk
$boardRaw = Get-CimSafe -ClassName Win32_BaseBoard
$biosRaw = Get-CimSafe -ClassName Win32_BIOS

$os = @($osRaw | Select-Object Caption, Version, BuildNumber, OSArchitecture, InstallDate, LastBootUpTime)
$computer = @($csRaw | Select-Object Manufacturer, Model, SystemType,
    @{Name='TotalPhysicalMemoryGB';Expression={[math]::Round($_.TotalPhysicalMemory / 1GB, 2)}})
$cpu = @($cpuRaw | Select-Object Name, Manufacturer, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed)
$gpu = @($gpuRaw | Select-Object Name, DriverVersion, DriverDate, AdapterRAM)
$physicalDisks = @($diskRaw | Select-Object Model, InterfaceType, MediaType,
    @{Name='SizeGB';Expression={if ($_.Size) {[math]::Round($_.Size / 1GB, 2)} else {$null}}})
$logicalDisks = @($logicalRaw | Select-Object DeviceID, FileSystem, VolumeName,
    @{Name='SizeGB';Expression={if ($_.Size) {[math]::Round($_.Size / 1GB, 2)} else {$null}}},
    @{Name='FreeGB';Expression={if ($_.FreeSpace) {[math]::Round($_.FreeSpace / 1GB, 2)} else {$null}}})
$board = @($boardRaw | Select-Object Manufacturer, Product, Version)
$bios = @($biosRaw | Select-Object Manufacturer, SMBIOSBIOSVersion, ReleaseDate)

$software = @(Get-RegistryInstalledSoftware)
$software | Export-Csv -LiteralPath (Join-Path $outDir 'Installed_Software.csv') -NoTypeInformation -Encoding UTF8

$report = [ordered]@{
    AuditTimestamp = (Get-Date).ToString('o')
    ComputerName = $env:COMPUTERNAME
    AuditMode = 'READ_ONLY'
    ChangesMade = $false
    OperatingSystem = $os
    ComputerSystem = $computer
    Processor = $cpu
    Graphics = $gpu
    PhysicalDisks = $physicalDisks
    LogicalDisks = $logicalDisks
    BaseBoard = $board
    BIOS = $bios
    InstalledSoftwareCount = $software.Count
    InstalledSoftware = $software
    CollectionWarnings = @($errors)
}
$report | ConvertTo-Json -Depth 7 |
    Set-Content -LiteralPath (Join-Path $outDir 'PC_Audit_Report.json') -Encoding UTF8

$summary = New-Object System.Collections.Generic.List[string]
[void]$summary.Add('Hardware AI Agent - Windows Read-Only Audit')
[void]$summary.Add("Timestamp: $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))")
[void]$summary.Add("Computer: $env:COMPUTERNAME")
[void]$summary.Add('Mode: READ ONLY - no system configuration changes')
[void]$summary.Add('')
[void]$summary.Add('OPERATING SYSTEM')
foreach ($x in $os) { [void]$summary.Add("  $($x.Caption) | Version $($x.Version) | Build $($x.BuildNumber) | $($x.OSArchitecture)") }
[void]$summary.Add('')
[void]$summary.Add('COMPUTER')
foreach ($x in $computer) { [void]$summary.Add("  $($x.Manufacturer) $($x.Model) | RAM $($x.TotalPhysicalMemoryGB) GB | $($x.SystemType)") }
[void]$summary.Add('')
[void]$summary.Add('CPU')
foreach ($x in $cpu) { [void]$summary.Add("  $($x.Name) | Cores $($x.NumberOfCores) | Threads $($x.NumberOfLogicalProcessors)") }
[void]$summary.Add('')
[void]$summary.Add('GPU')
foreach ($x in $gpu) { [void]$summary.Add("  $($x.Name) | Driver $($x.DriverVersion)") }
[void]$summary.Add('')
[void]$summary.Add('STORAGE')
foreach ($x in $logicalDisks) { [void]$summary.Add("  $($x.DeviceID) $($x.FileSystem) | $($x.SizeGB) GB total | $($x.FreeGB) GB free") }
[void]$summary.Add('')
[void]$summary.Add("INSTALLED SOFTWARE: $($software.Count) entries")
[void]$summary.Add("Full inventory: Installed_Software.csv")
[void]$summary.Add('')
[void]$summary.Add("WARNINGS: $($errors.Count)")
foreach ($e in $errors) { [void]$summary.Add("  - $e") }
$summary | Set-Content -LiteralPath (Join-Path $outDir 'PC_Audit_Summary.txt') -Encoding UTF8

Write-Host ''
Write-Host 'Read-only audit completed.' -ForegroundColor Green
Write-Host "Report folder: $outDir"
Write-Host 'Files: PC_Audit_Summary.txt, PC_Audit_Report.json, Installed_Software.csv'
Write-Host 'No software installation or system configuration changes were performed.'
