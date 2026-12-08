# Scenario 04 - The lockout that keeps coming back

**Ticket:** NG-1004 - Wael Mostafa (Operations, `wmostafa`), CLIENT03. Account locks every ~20 minutes all morning. Priority P2.

## Diagnosis
Repeated lockouts mean something is *still trying* the old password. Trace it, don't just unlock it:

```powershell
# Find the lockout source on DC01
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4740} -MaxEvents 10 |
    ForEach-Object { $_.Message }
```
Event 4740 names the caller computer: CLIENT03. On CLIENT03, Credential Manager held a stale mapping to `\\DC01\Shared` from before the user's password change.

## Resolution
```powershell
Unlock-ADAccount -Identity wmostafa
# on CLIENT03
cmdkey /list
cmdkey /delete:DC01
```
Mapped drives re-created cleanly by `GPO-Mapped-Drives` at next logon. Checked Entra sign-in logs for the same account - no suspicious remote attempts, purely local stale credentials.

## Closure note
Lockout loop caused by a cached SMB credential on CLIENT03. Cleared with `cmdkey`, account stable for 24h before closing. Taught the user the pattern: lockouts right after a password change = a saved password somewhere (phone email, mapped drive, RDP file).
