<#
.SYNOPSIS
    Step-by-step network diagnosis for a Windows workstation, from the network card to the internet.

.DESCRIPTION
    Follows the same order a support technician uses on the phone with a user:

      1. Network adapter is up
      2. Valid IPv4 address (detects APIPA 169.254.x.x)
      3. Default gateway answers
      4. DNS server answers and resolves a name
      5. Internet answers by IP
      6. HTTPS port is reachable on a public site

    The first failed step is reported together with the most likely cause and the
    next action, matching the articles in the knowledge-base folder of this repository.

.PARAMETER TestHost
    Public host used for the DNS and HTTPS tests. Default: www.google.com

.PARAMETER PublicIP
    Public IP used for the "internet by IP" test. Default: 8.8.8.8

.EXAMPLE
    .\Test-NetworkHealth.ps1

.EXAMPLE
    .\Test-NetworkHealth.ps1 -TestHost www.microsoft.com -PublicIP 1.1.1.1

.NOTES
    Author : Leonardo Picanço Queiroz Fontinele
    Version: 1.0
    Requires Windows 10/11 and PowerShell 5.1 or later.
#>
[CmdletBinding()]
param(
    [string]$TestHost = 'www.google.com',
    [string]$PublicIP = '8.8.8.8'
)

$results = New-Object System.Collections.Generic.List[object]

function Add-Result {
    param(
        [string]$Step,
        [bool]$Passed,
        [string]$Detail,
        [string]$Hint
    )
    $results.Add([pscustomobject]@{
        Step   = $Step
        Result = if ($Passed) { 'PASS' } else { 'FAIL' }
        Detail = $Detail
        Hint   = if ($Passed) { '' } else { $Hint }
    })
    $color = if ($Passed) { 'Green' } else { 'Red' }
    Write-Host ('[{0}] {1} - {2}' -f $results[-1].Result, $Step, $Detail) -ForegroundColor $color
    return $Passed
}

Write-Host "`n===== NETWORK HEALTH CHECK - $env:COMPUTERNAME =====`n" -ForegroundColor Cyan

# 1. Adapter
$config = Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq 'Up' -and $_.IPv4DefaultGateway } | Select-Object -First 1
if (-not $config) {
    $config = Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1
}
$ok = Add-Result -Step '1. Network adapter' -Passed ([bool]$config) `
    -Detail $(if ($config) { "$($config.InterfaceAlias) is up" } else { 'no adapter is connected' }) `
    -Hint 'Check the cable or Wi-Fi, and whether the adapter is disabled in ncpa.cpl. See KB-001.'

# 2. IPv4 address
if ($ok) {
    $ip = ($config.IPv4Address | Select-Object -First 1).IPAddress
    $isApipa = $ip -like '169.254.*'
    $ok = Add-Result -Step '2. IPv4 address' -Passed ($ip -and -not $isApipa) `
        -Detail $(if ($ip) { $ip } else { 'no IPv4 address' }) `
        -Hint 'APIPA address: the DHCP server did not answer. Run ipconfig /release and /renew, then check the DHCP server or router. See KB-001.'
}

# 3. Gateway
if ($ok) {
    $gateway = ($config.IPv4DefaultGateway | Select-Object -First 1).NextHop
    $gatewayUp = $gateway -and (Test-Connection -ComputerName $gateway -Count 2 -Quiet)
    $ok = Add-Result -Step '3. Default gateway' -Passed $gatewayUp `
        -Detail $(if ($gateway) { $gateway } else { 'no gateway configured' }) `
        -Hint 'Local network problem: check the switch port, VLAN, gateway setting or a duplicate IP (arp -a). See KB-002.'
}

# 4. DNS
if ($ok) {
    $dnsServer = ($config.DNSServer | Where-Object AddressFamily -eq 2 | Select-Object -First 1).ServerAddresses | Select-Object -First 1
    try {
        $answer = Resolve-DnsName -Name $TestHost -Type A -ErrorAction Stop | Where-Object Type -eq 'A' | Select-Object -First 1
        $dnsOk = [bool]$answer
    } catch {
        $dnsOk = $false
    }
    $null = Add-Result -Step '4. DNS resolution' -Passed $dnsOk `
        -Detail ("server {0}, {1} -> {2}" -f $dnsServer, $TestHost, $(if ($dnsOk) { $answer.IPAddress } else { 'no answer' })) `
        -Hint 'Names do not resolve: run ipconfig /flushdns and check the DNS server set on the adapter. See KB-004.'
}

# 5. Internet by IP
if ($ok) {
    $internetOk = Test-Connection -ComputerName $PublicIP -Count 2 -Quiet
    $ok = Add-Result -Step '5. Internet (by IP)' -Passed $internetOk -Detail $PublicIP `
        -Hint 'The gateway answers but the internet does not: check the modem/ONT, the provider link or a firewall rule.'
}

# 6. HTTPS
if ($ok) {
    $https = Test-NetConnection -ComputerName $TestHost -Port 443 -WarningAction SilentlyContinue
    $null = Add-Result -Step '6. HTTPS (port 443)' -Passed $https.TcpTestSucceeded -Detail "$TestHost`:443" `
        -Hint 'Ping works but web access does not: check proxy settings, firewall or content filter.'
}

# Summary
$failed = $results | Where-Object Result -eq 'FAIL' | Select-Object -First 1
Write-Host ''
if ($failed) {
    Write-Host "Diagnosis: first failure at '$($failed.Step)'." -ForegroundColor Yellow
    Write-Host "Next action: $($failed.Hint)" -ForegroundColor Yellow
} else {
    Write-Host 'Diagnosis: all steps passed. The network is healthy from this workstation.' -ForegroundColor Green
}

$results
