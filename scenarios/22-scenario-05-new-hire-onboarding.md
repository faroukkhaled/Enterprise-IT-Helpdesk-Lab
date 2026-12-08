# Scenario 05 - New hire starts Monday

**Ticket:** NG-1005 - HR request: Ziad Shawky starts Monday as Junior Developer (IT). Needs account, email, laptop, share access. Priority P3, scheduled.

## Provisioning (scripted, not hand-built)
`zshawky` is already in `scripts/users.csv`, so:

```powershell
.\New-LabUsers.ps1 -CsvPath .\users.csv -DefaultPassword 'Lab-Start-2026!'
```
The script creates the account in the IT OU with `GG-IT-Full` and `DL-IT`, forces a password change at first logon, and logs every action.

## Checklist
- [x] AD account created, right OU, right groups (script log as evidence)
- [x] Entra ID: synced/cloud user present, MFA registration ready (aka.ms/mysecurityinfo)
- [x] Laptop: domain-joined per docs/07, `gpresult /r` shows baseline GPOs
- [x] Drive mappings appear after first logon (group-targeted)
- [x] First-login walkthrough booked with the hire: password change, MFA setup, where to find help

## Closure note
Account live before the hire arrived; zero day-one "I can't log in" calls. The CSV + script approach means the next hire is a one-line edit, not a 20-click manual job.
