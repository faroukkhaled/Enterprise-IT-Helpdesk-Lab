# 03 - Active Directory: users, groups and GPO

## OU structure

```
corp.lab
└── Northgate
    ├── Departments
    │   ├── IT
    │   ├── HR
    │   ├── Finance
    │   ├── Sales
    │   └── Operations
    ├── Workstations
    └── Servers
```

`New-LabGPOs.ps1` and `New-LabUsers.ps1` create this tree, so do not build it by hand.

## Group model

Access is granted to **groups**, never directly to users. Two group families:

- `GG-<Dept>-Full` / `GG-<Dept>-Read` - resource access (e.g. `GG-Finance-Full` on the Finance share)
- `DL-<Dept>` - distribution/organization grouping

The help desk changes access by editing group membership with `Set-UserPermissions.ps1`, which also writes a ticket log entry for the audit trail.

## Bulk user creation

`scripts/users.csv` seeds 24 employees. Deploy them:

```powershell
cd C:\lab
.\New-LabUsers.ps1 -CsvPath .\users.csv -DefaultPassword 'Lab-Start-2026!'
```

The script creates the OU tree, the security groups, then one user per CSV row in the right OU with the right group memberships, and forces a password change at first logon. It logs every action to `new-labusers-<date>.log`.

## Group Policy design

| GPO | Linked to | Key settings |
|---|---|---|
| `GPO-Baseline-Security` | Domain | Password policy (14 chars, history 10), lockout after 5 bad attempts / 15 min, audit policy |
| `GPO-Workstation-Baseline` | Northgate\Workstations | Disable USB storage, screen lock at 10 min, Windows Update settings |
| `GPO-Mapped-Drives` | Northgate\Departments | `\\DC01\Shared` as S:, department share as T: (item-level targeting by group) |
| `GPO-Helpdesk-Restricted` | CLIENT03 (kiosk-style) | No Control Panel, no registry tools |

Create them with:

```powershell
.\New-LabGPOs.ps1
```

Validate on a client:

```powershell
gpresult /r /scope:user
gpupdate /force
```

## Department file shares

```powershell
$depts = 'IT','HR','Finance','Sales','Operations','Shared'
foreach ($d in $depts) {
  New-Item -Path "E:\Shares\$d" -ItemType Directory
  New-SmbShare -Name $d -Path "E:\Shares\$d" -FullAccess "CORP\GG-$d-Full" -ReadAccess "CORP\GG-$d-Read"
}
```

Next: [04-dns-dhcp.md](04-dns-dhcp.md)
