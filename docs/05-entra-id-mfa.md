# 05 - Microsoft Entra ID: identity and MFA

Goal: extend the lab's on-prem identities into the cloud and enforce MFA, the same way a small company running Microsoft 365 would.

## 1. Create the tenant

1. Sign up for a free tenant at entra.microsoft.com (or a Microsoft 365 trial; a free Entra tenant is enough for this lab).
2. Note the tenant domain, e.g. `northgatelab.onmicrosoft.com`.
3. Add a custom domain only if you own one; the lab works fine on the `onmicrosoft.com` domain.

## 2. Sync on-prem users (optional but realistic)

Microsoft Entra Connect Sync on DC01 replicates the `Northgate` OU to the tenant:

1. Download Entra Connect from the Entra admin center (Identity > Hybrid management).
2. Install with **Express Settings** against `corp.lab`.
3. Scope synchronization to the `Northgate` OU only.
4. Verify in the admin center: users appear with source "Windows Server AD".

No internet on the isolated lab network? Create a handful of cloud-only users instead (same names as `users.csv`) and skip the sync. Every MFA and SSPR step below still works.

## 3. Enforce MFA

Free tier: enable **Security Defaults** (one switch, MFA for everyone):

- Entra admin center > Identity > Overview > Properties > Manage security defaults > Enabled.

With a P1 trial, use Conditional Access instead for granular control:

- Policy `CA-Require-MFA-All-Users`: all cloud apps, grant control = require multifactor authentication.

## 4. Self-service password reset (SSPR)

- Entra admin center > Identity > Users > Password reset > Properties: enable for all users.
- Authentication methods: mobile app code + email.
- Registration: combined registration at aka.ms/mysecurityinfo on first sign-in.

SSPR feeds directly into help desk workload: users fix the 30% of tickets that are password resets themselves, and the queue shows it.

## 5. What the help desk does in Entra day to day

- Reset MFA for a user who changed phones: user profile > Authentication methods > require re-register.
- Revoke sessions for a lost device: user profile > Sign-in logs > revoke sessions.
- Check sign-in logs for impossible travel or lockouts (scenario 04 uses this).

Next: [06-helpdesk-ticketing.md](06-helpdesk-ticketing.md)
