# 02 - Domain controller setup (DC01)

## 1. Base install

1. Install Windows Server 2022 (Desktop Experience) from the evaluation ISO.
2. Set the computer name and static IP, then reboot:

```powershell
Rename-Computer -NewName "DC01" -Restart
```

After reboot:

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 10.10.10.10 -PrefixLength 24 -DefaultGateway 10.10.10.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1
```

## 2. Install AD DS and DNS, then promote

```powershell
Install-WindowsFeature AD-Domain-Services, DNS -IncludeManagementTools

Install-ADDSForest `
  -DomainName "corp.lab" `
  -DomainNetbiosName "CORP" `
  -InstallDns `
  -SafeModeAdministratorPassword (Read-Host "DSRM password" -AsSecureString) `
  -Force
```

The server reboots as the first domain controller of the new forest `corp.lab`.

## 3. Post-promotion checks

```powershell
Get-ADDomainController                    # DC01 listed, GC enabled
Get-Service DNS, NTDS, Netlogon           # all Running
dcdiag /v                                 # no failures
repadmin /replsummary                     # single DC: no errors
```

## 4. Create the help desk admin account

Day-to-day support is never done as the built-in Administrator. Create a dedicated help desk admin:

```powershell
New-ADUser -Name "Helpdesk Admin" -SamAccountName "helpdesk.admin" `
  -UserPrincipalName "helpdesk.admin@corp.lab" `
  -AccountPassword (Read-Host "Password" -AsSecureString) -Enabled $true
Add-ADGroupMember "Domain Admins" "helpdesk.admin"
```

## 5. Reverse DNS zone

PTR records make troubleshooting output readable:

```powershell
Add-DnsServerPrimaryZone -NetworkID "10.10.10.0/24" -ReplicationScope Forest
```

Next: [03-active-directory-users-gpo.md](03-active-directory-users-gpo.md)
