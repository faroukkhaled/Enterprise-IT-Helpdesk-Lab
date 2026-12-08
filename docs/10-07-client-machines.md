# 07 - Client machines

## Build

1. Install Windows 11 Pro (CLIENT01/02) and Windows 10 Pro (CLIENT03) from evaluation media.
2. Name them and confirm DHCP gave them their reserved addresses:

```powershell
Rename-Computer -NewName "CLIENT01" -Restart
ipconfig /all          # should show 10.10.10.101 and DNS 10.10.10.10
```

## Join the domain

```powershell
Add-Computer -DomainName "corp.lab" -Credential CORP\helpdesk.admin -OUPath "OU=Workstations,OU=Northgate,DC=corp,DC=lab" -Restart
```

## Validate the build

Run this checklist on each client; it is the same checklist used in scenario tickets:

```powershell
whoami /upn                                # logged on as a domain user works
gpresult /r /scope:user                    # GPO-Mapped-Drives applied
Get-SmbMapping                             # S: and T: present for the user's department
Resolve-DnsName dc01.corp.lab              # DNS through DC01
Test-NetworkHealth.ps1                     # full scripted check from scripts/
```

Log on once as a seeded user from each department to confirm group-based drive mapping: Sales users get the Sales share, Finance users get Finance, and so on. A Finance user opening S:\Finance proves item-level targeting; access denied for the wrong department proves the group model.

## Where clients fit in the scenarios

- Scenario 01, 04: the user is on CLIENT01/CLIENT03 when the lockout happens.
- Scenario 03: CLIENT02 reports the outage; the fault is isolated from this machine with `Test-NetworkHealth.ps1`.
- Scenario 05: the new hire's first logon happens on a freshly joined machine.

Done - the environment is built. Work the scenarios in `scenarios/` to operate it like a help desk.
