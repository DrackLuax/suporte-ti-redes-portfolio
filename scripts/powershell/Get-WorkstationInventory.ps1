<#
.SYNOPSIS
    Collects a hardware, software and network inventory of a Windows workstation.

.DESCRIPTION
    Gathers the information a support technician usually needs to open or document
    a ticket: computer and user, operating system, uptime, CPU, memory, disks,
    active network adapters (IP, gateway, DNS) and a quick connectivity check.

    The result is printed on screen and can also be exported to TXT, JSON or HTML
    so it can be attached to a help desk ticket.

.PARAMETER ExportPath
    Folder where the report file is saved. If omitted, nothing is exported.

.PARAMETER Format
    Export format: Txt, Json or Html. Default: Txt.

.PARAMETER SkipConnectivityTest
    Skips the ping test (useful on isolated networks).

.PARAMETER PublicIP
    Public IP used for the internet test. Default: 8.8.8.8

.EXAMPLE
    .\Get-WorkstationInventory.ps1

.EXAMPLE
    .\Get-WorkstationInventory.ps1 -ExportPath C:\Reports -Format Html

.NOTES
    Author : Leonardo Picanço Queiroz Fontinele
    Version: 2.0
    Requires Windows 10/11 or Windows Server 2016+ and PowerShell 5.1 or later.
    No administrator rights are needed for the information collected here.
#>
[CmdletBinding()]
param(
    [string]$ExportPath,

    [ValidateSet('Txt', 'Json', 'Html')]
    [string]$Format = 'Txt',

    [switch]$SkipConnectivityTest,

    [string]$PublicIP = '8.8.8.8'
)

$ErrorActionPreference = 'Stop'

function ConvertTo-GB {
    param([double]$Bytes)
    [math]::Round($Bytes / 1GB, 1)
}

# --- System ---------------------------------------------------------------
$os       = Get-CimInstance -ClassName Win32_OperatingSystem
$computer = Get-CimInstance -ClassName Win32_ComputerSystem
$bios     = Get-CimInstance -ClassName Win32_BIOS
$cpu      = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1
$uptime   = (Get-Date) - $os.LastBootUpTime

$system = [ordered]@{
    ComputerName = $env:COMPUTERNAME
    LoggedUser   = "$env:USERDOMAIN\$env:USERNAME"
    Domain       = $computer.Domain
    Manufacturer = $computer.Manufacturer
    Model        = $computer.Model
    SerialNumber = $bios.SerialNumber
    OS           = $os.Caption
    OSVersion    = $os.Version
    Architecture = $os.OSArchitecture
    LastBoot     = $os.LastBootUpTime.ToString('yyyy-MM-dd HH:mm')
    Uptime       = '{0}d {1}h {2}m' -f $uptime.Days, $uptime.Hours, $uptime.Minutes
    CPU          = $cpu.Name.Trim()
    CPUCores     = $cpu.NumberOfCores
    RAMTotalGB   = ConvertTo-GB ($os.TotalVisibleMemorySize * 1KB)
    RAMFreeGB    = ConvertTo-GB ($os.FreePhysicalMemory * 1KB)
}

# --- Disks ----------------------------------------------------------------
$disks = Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
    $freePercent = if ($_.Size -gt 0) { [math]::Round(($_.FreeSpace / $_.Size) * 100) } else { 0 }
    [pscustomobject]@{
        Drive       = $_.DeviceID
        SizeGB      = ConvertTo-GB $_.Size
        FreeGB      = ConvertTo-GB $_.FreeSpace
        FreePercent = $freePercent
        Status      = if ($freePercent -lt 10) { 'LOW SPACE' } else { 'OK' }
    }
}

# --- Network --------------------------------------------------------------
$network = Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq 'Up' } | ForEach-Object {
    [pscustomobject]@{
        Adapter    = $_.InterfaceAlias
        MacAddress = $_.NetAdapter.MacAddress
        IPv4       = ($_.IPv4Address.IPAddress -join ', ')
        Gateway    = ($_.IPv4DefaultGateway.NextHop -join ', ')
        DnsServers = ($_.DNSServer | Where-Object AddressFamily -eq 2 | ForEach-Object ServerAddresses) -join ', '
        DhcpActive = (Get-NetIPInterface -InterfaceIndex $_.InterfaceIndex -AddressFamily IPv4).Dhcp
    }
}

# --- Connectivity ---------------------------------------------------------
$connectivity = $null
if (-not $SkipConnectivityTest) {
    $connectivity = [ordered]@{
        Gateway  = $false
        Internet = Test-Connection -ComputerName $PublicIP -Count 2 -Quiet
        Dns      = $false
    }
    $firstGateway = ($network | Where-Object Gateway | Select-Object -First 1).Gateway
    if ($firstGateway) {
        $connectivity.Gateway = Test-Connection -ComputerName ($firstGateway -split ', ')[0] -Count 2 -Quiet
    }
    try {
        $null = Resolve-DnsName -Name 'www.microsoft.com' -ErrorAction Stop
        $connectivity.Dns = $true
    } catch {
        $connectivity.Dns = $false
    }
}

$report = [ordered]@{
    GeneratedAt  = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
    System       = $system
    Disks        = @($disks)
    Network      = @($network)
    Connectivity = $connectivity
}

# --- Screen output --------------------------------------------------------
Write-Host "`n===== WORKSTATION INVENTORY - $($system.ComputerName) =====" -ForegroundColor Cyan
[pscustomobject]$system | Format-List | Out-Host
Write-Host '--- Disks ---' -ForegroundColor Cyan
$disks | Format-Table -AutoSize | Out-Host
Write-Host '--- Network adapters ---' -ForegroundColor Cyan
$network | Format-List | Out-Host
if ($connectivity) {
    Write-Host '--- Connectivity ---' -ForegroundColor Cyan
    foreach ($item in $connectivity.GetEnumerator()) {
        $color = if ($item.Value) { 'Green' } else { 'Red' }
        $text  = if ($item.Value) { 'OK' } else { 'FAIL' }
        Write-Host ('{0,-10} {1}' -f $item.Key, $text) -ForegroundColor $color
    }
}

# --- Export ---------------------------------------------------------------
if ($ExportPath) {
    if (-not (Test-Path -Path $ExportPath)) {
        New-Item -Path $ExportPath -ItemType Directory | Out-Null
    }
    $stamp    = Get-Date -Format 'yyyyMMdd-HHmm'
    $baseName = "inventory-$($system.ComputerName)-$stamp"

    switch ($Format) {
        'Json' {
            $file = Join-Path $ExportPath "$baseName.json"
            $report | ConvertTo-Json -Depth 4 | Set-Content -Path $file -Encoding UTF8
        }
        'Html' {
            $file = Join-Path $ExportPath "$baseName.html"
            $style = '<style>body{font-family:Segoe UI,Arial;margin:24px}table{border-collapse:collapse;margin-bottom:18px}td,th{border:1px solid #ccc;padding:4px 8px;text-align:left}th{background:#eee}</style>'
            $body  = @(
                "<h1>Workstation inventory - $($system.ComputerName)</h1><p>Generated at $($report.GeneratedAt)</p>"
                ([pscustomobject]$system | ConvertTo-Html -Fragment -As List -PreContent '<h2>System</h2>')
                ($disks | ConvertTo-Html -Fragment -PreContent '<h2>Disks</h2>')
                ($network | ConvertTo-Html -Fragment -PreContent '<h2>Network</h2>')
            )
            if ($connectivity) {
                $body += ([pscustomobject]$connectivity | ConvertTo-Html -Fragment -As List -PreContent '<h2>Connectivity</h2>')
            }
            ConvertTo-Html -Head $style -Body ($body -join "`n") -Title $baseName | Set-Content -Path $file -Encoding UTF8
        }
        default {
            $file = Join-Path $ExportPath "$baseName.txt"
            @(
                "WORKSTATION INVENTORY - generated at $($report.GeneratedAt)"
                ([pscustomobject]$system | Format-List | Out-String)
                'DISKS'
                ($disks | Format-Table -AutoSize | Out-String)
                'NETWORK'
                ($network | Format-List | Out-String)
                'CONNECTIVITY'
                ($(if ($connectivity) { [pscustomobject]$connectivity | Format-List | Out-String } else { 'skipped' }))
            ) | Set-Content -Path $file -Encoding UTF8
        }
    }
    Write-Host "`nReport saved to: $file" -ForegroundColor Green
}
