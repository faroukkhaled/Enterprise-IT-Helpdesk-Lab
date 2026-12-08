# Enterprise-IT-Helpdesk-Lab

A complete, reproducible enterprise IT support lab: a Windows Server domain environment with Active Directory, DNS/DHCP, Microsoft Entra ID with MFA, and a working help desk ticketing workflow, plus six realistic employee support scenarios resolved end to end (ticket logged, diagnosed, fixed, documented).

Built to demonstrate day-one readiness for an IT Help Desk / Technical Support role.

![Lab architecture](assets/architecture.svg)

## Environment

| Component | Role | Details |
|---|---|---|
| **DC01** | Windows Server 2022 Domain Controller | AD DS, DNS, DHCP, GPO management |
| **SRV01** | Ticketing server | osTicket (free, open source) for the help desk queue |
| **CLIENT01-03** | Windows 10/11 workstations | Domain-joined employee machines |
| **Entra ID tenant** | Cloud identity | Synced users, MFA, self-service password reset |

- Domain: `corp.lab` (NetBIOS `CORP`) for the fictional company **Northgate Logistics**
- Network: `10.10.10.0/24` (isolated host-only lab network)
- 24 seeded employee accounts across IT, HR, Finance, Sales and Operations

Full topology and VM specs: [docs/01-lab-architecture.md](docs/01-lab-architecture.md)

## What's in the repo

```
Enterprise-IT-Helpdesk-Lab/
├── docs/                     Step-by-step deployment guides
│   ├── 01-lab-architecture.md        Topology, IP plan, VM inventory
│   ├── 02-domain-controller-setup.md AD DS promotion, core config
│   ├── 03-active-directory-users-gpo.md  OUs, groups, GPO design
│   ├── 04-dns-dhcp.md                Zones, scopes, reservations
│   ├── 05-entra-id-mfa.md            Tenant setup, MFA, SSPR
│   ├── 06-helpdesk-ticketing.md      osTicket install + queue workflow
│   └── 07-client-machines.md         Domain join and validation
├── scripts/                  Automation used to build and operate the lab
│   ├── users.csv                     24 seeded employees
│   ├── New-LabUsers.ps1              Bulk OU/group/user creation from CSV
│   ├── New-LabGPOs.ps1               GPO creation and linking
│   ├── New-HelpdeskTicket.ps1        Ticket logging (ID, SLA, status)
│   ├── Reset-UserPassword.ps1        Password reset + unlock + ticket log
│   ├── Set-UserPermissions.ps1       Group membership changes + ticket log
│   └── Test-NetworkHealth.ps1        DNS/DHCP/DC connectivity diagnostics
├── scenarios/                Six employee scenarios, ticket to resolution
│   └── tickets/tickets-log.csv       Sample ticket log produced by the scripts
└── assets/architecture.svg
```

## Skills demonstrated

- **Active Directory**: OU design, bulk user provisioning, security groups, Group Policy (password/lockout policy, drive mappings, desktop restrictions)
- **Network services**: DNS forward/reverse zones, DHCP scopes, reservations, options
- **Microsoft Entra ID**: user sync, MFA enforcement, self-service password reset
- **Help desk operations**: ticket intake, categorization, prioritization (SLA), resolution notes, escalation
- **PowerShell automation**: repeatable user/permission/password/ticket workflows with audit logging
- **Troubleshooting method**: structured diagnosis of account, permission and network issues

## Reproduce the lab

Everything is built on free evaluation software: Windows Server 2022 and Windows 11 evaluation ISOs, and any hypervisor (Hyper-V, VirtualBox or VMware Workstation). Start with [docs/01-lab-architecture.md](docs/01-lab-architecture.md) and follow the numbered guides. The scripts do the repetitive work; the guides explain every step.

## Scenarios

| # | Scenario | Category | What it exercises |
|---|---|---|---|
| 01 | [Locked-out sales rep](scenarios/scenario-01-password-reset.md) | Password reset / lockout | AD unlock, secure reset, MFA re-registration, ticket log |
| 02 | [Access request for Finance share](scenarios/scenario-02-permissions-access-request.md) | Permissions | Group-based access control, approval flow, audit |
| 03 | ["The internet is down"](scenarios/scenario-03-network-connectivity.md) | Network | DNS/DHCP diagnosis, structured fault isolation |
| 04 | [Account lockout loop](scenarios/scenario-04-account-lockout.md) | Account lockout | Lockout tracing, stale credentials, event logs |
| 05 | [New hire onboarding](scenarios/scenario-05-new-hire-onboarding.md) | Provisioning | Scripted account creation, GPO inheritance, first-login checks |
| 06 | [Printer not printing](scenarios/scenario-06-printer-issue.md) | Printing | Print queue/service triage, driver and permission checks |

## Notes

- All names, companies and data are fictional and generated for the lab.
- Credentials in scripts and guides are lab-only placeholders, never reused anywhere.
