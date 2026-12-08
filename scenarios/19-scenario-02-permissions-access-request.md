# Scenario 02 - Access request to the Finance share

**Ticket:** NG-1002 - Sara Farouk (Finance, `sfarouk`) needs edit access to `\\DC01\Finance` to close month-end. Manager approval attached (Karim Ibrahim, ref NG-1022). Priority P3.

## Triage
- Access is group-controlled (`GG-Finance-Full` = edit, `GG-Finance-Read` = read). No direct ACL changes - ever.
- Approval reference verified before touching anything.

## Resolution
```powershell
.\Set-UserPermissions.ps1 -SamAccountName sfarouk -Group 'GG-Finance-Full' -Action Add -ApprovalRef 'NG-1022'
```
- Membership confirmed in the script output; user re-logs (or `klist purge`) for the new token.
- Drive mapping GPO (`GPO-Mapped-Drives`) already targets `GG-Finance-Full`, so the T: drive maps automatically at next logon.

## Closure note
Edit access granted via group membership with manager approval on file. Logged by the script for audit. Reminder in the ticket: membership changes take effect at next logon - the most common "it still says access denied" follow-up call.
