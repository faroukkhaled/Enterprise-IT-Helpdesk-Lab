# 04 - DNS and DHCP

## DNS

AD DS installed DNS on DC01 during promotion. Finish the service:

```powershell
# Forwarders: what the lab uses for names outside corp.lab
Add-DnsServerForwarder -IPAddress 8.8.8.8, 1.1.1.1

# Reverse zone (from guide 02) plus a check
Get-DnsServerZone
Resolve-DnsName DC01.corp.lab
Resolve-DnsName 10.10.10.10
```

Rules that keep AD healthy:

- Domain members point **only** at 10.10.10.10 for DNS. Mixing in a public DNS is the classic cause of "domain not available" logons.
- All servers get static A records; clients register themselves dynamically.
- Scavenging is left off in a small lab; turn it on only with low record churn understood.

## DHCP

Install and authorize:

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
Add-DhcpServerInDC -DnsName DC01.corp.lab -IPAddress 10.10.10.10
```

Create the scope:

```powershell
Add-DhcpServerv4Scope -Name "Northgate-LAN" `
  -StartRange 10.10.10.100 -EndRange 10.10.10.199 `
  -SubnetMask 255.255.255.0 -State Active

Set-DhcpServerv4OptionValue -ScopeId 10.10.10.0 `
  -Router 10.10.10.1 -DnsServer 10.10.10.10 -DnsDomain "corp.lab"
```

Reservations for the lab clients (replace MACs with the real ones from `Get-DhcpServerv4Lease`):

```powershell
Add-DhcpServerv4Reservation -ScopeId 10.10.10.0 -IPAddress 10.10.10.101 -ClientId "00-15-5D-0A-01-01" -Name "CLIENT01"
Add-DhcpServerv4Reservation -ScopeId 10.10.10.0 -IPAddress 10.10.10.102 -ClientId "00-15-5D-0A-01-02" -Name "CLIENT02"
Add-DhcpServerv4Reservation -ScopeId 10.10.10.0 -IPAddress 10.10.10.103 -ClientId "00-15-5D-0A-01-03" -Name "CLIENT03"
```

## Verification

```powershell
Get-DhcpServerv4ScopeStatistics
Get-DhcpServerv4Lease -ScopeId 10.10.10.0
Test-NetworkHealth.ps1        # scripts/ - full client-side check
```

Next: [05-entra-id-mfa.md](05-entra-id-mfa.md)
