# Scenario 01 - "I can't log in" (password reset / lockout)

**Ticket:** NG-1001 - Laila Mustafa (Sales, `lmustafa`), CLIENT01. "I changed my phone and now I can't sign in to anything." Priority P2.

## Triage
- Caller identity verified against the HR record (name, department, manager).
- `Get-ADUser lmustafa -Properties LockedOut,BadLogonCount` shows the account locked after 5 bad attempts.

## Root cause
Old phone still had the saved session; repeated bad sign-ins from cached credentials tripped the lockout policy set in `GPO-Baseline-Security`.

## Resolution
```powershell
.\Reset-UserPassword.ps1 -SamAccountName lmustafa
```
- Account unlocked, temporary password set, change enforced at next logon (delivered by phone, never by email).
- In Entra ID: user profile > Authentication methods > **require re-register MFA** so the new phone picks up the authenticator at next sign-in.
- Ticket auto-logged as Resolved by the script.

## Closure note
Lockout caused by stale cached credentials on the old phone. Advised the user to remove work accounts from a device before replacing it. Prevention: SSPR rollout (docs/05) lets users self-serve this next time.
