<#
.SYNOPSIS
  Client-side first-line network diagnostic. Runs the checks a help desk agent
  walks through for "the internet is down" before escalating.
.EXAMPLE
  .\Test-NetworkHealth.ps1
#>
[CmdletBinding()]
param([string]$DomainController = '10.10.10.10')

$results = [ordered]@{}
$ip = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1
$results['IP address']      = ($ip.IPv4Address.IPAddress) ?? 'NONE - check DHCP'
$results['Gateway']         = ($ip.IPv4DefaultGateway.NextHop) ?? 'NONE'
$results['DHCP server']     = ($ip.DhcpServer.ServerAddresses -join ',') ?? 'NONE'
$results['DNS servers']     = ($ip.DNSServer.ServerAddresses -join ', ')
$results['Ping gateway']    = (Test-Connection $ip.IPv4DefaultGateway.NextHop -Count 2 -Quiet) ? 'OK' : 'FAIL'
$results['Ping DC']         = (Test-Connection $DomainController -Count 2 -Quiet) ? 'OK' : 'FAIL'
$results['DNS corp.lab']    = (try { (Resolve-DnsName 'dc01.corp.lab' -ErrorAction Stop).IPAddress; 'OK' } catch { 'FAIL' })
$results['DNS external']    = (try { (Resolve-DnsName 'www.microsoft.com' -ErrorAction Stop | Select-Object -First 1).IPAddress; 'OK' } catch { 'FAIL' })
$results['LDAP to DC']      = (Test-NetConnection $DomainController -Port 389 -WarningAction SilentlyContinue).TcpTestSucceeded ? 'OK' : 'FAIL'

$results.GetEnumerator() | ForEach-Object { '{0,-16} {1}' -f $_.Key, $_.Value }

switch ($true) {
    ($results['IP address'] -like '169.254*') { "`nDiagnosis: APIPA address - DHCP is unreachable. Check scope, then 'ipconfig /renew'." }
    ($results['Ping gateway'] -eq 'FAIL')     { "`nDiagnosis: local link problem - cable, Wi-Fi or virtual switch." }
    ($results['Ping DC'] -eq 'FAIL')          { "`nDiagnosis: LAN up but server unreachable - check DC01 and the lab switch." }
    ($results['DNS corp.lab'] -eq 'FAIL')     { "`nDiagnosis: DNS fault. Confirm the client points only at $DomainController." }
    ($results['DNS external'] -eq 'FAIL')     { "`nDiagnosis: internal DNS fine, forwarder or upstream down - check DC01 forwarders." }
    default { "`nAll checks passed - escalate with this output attached." }
}
