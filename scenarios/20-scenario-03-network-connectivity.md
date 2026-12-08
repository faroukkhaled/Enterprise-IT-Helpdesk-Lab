# Scenario 03 - "The internet is down" (CLIENT02)

**Ticket:** NG-1003 - Huda Abdelrahman (Finance, `habdel`), CLIENT02. "No internet, Outlook not syncing, everything is down." Priority P2.

## Diagnosis (first-line, scripted)
```powershell
.\Test-NetworkHealth.ps1
```
Output:
```
IP address       169.254.12.44
Gateway          NONE
DHCP server      NONE
Ping gateway     FAIL
Diagnosis: APIPA address - DHCP is unreachable.
```
An APIPA address means the machine never got a lease - this is not an internet outage, it is a local DHCP problem. Checked DC01: the DHCP service had stopped after a Windows Update reboot.

## Resolution
```powershell
# on DC01
Restart-Service DHCPServer
Set-Service DHCPServer -StartupType Automatic
# on CLIENT02
ipconfig /release; ipconfig /renew
```
`Test-NetworkHealth.ps1` re-run: all checks OK. Outlook reconnects.

## Closure note
DHCP service stopped on DC01 after update reboot; restarted and set to Automatic. Added a monitoring note to check service state after patch nights. "Everything is down" translated to a single service - structured isolation beats rebooting the user's PC.
