# 01 - Lab architecture

## Goal

A small but realistic enterprise network for one fictional company, **Northgate Logistics** (~25 employees), that a help desk technician supports day to day: user accounts, permissions, network services, cloud identity, and a ticket queue.

## Topology

```
                 +-----------------------------+
                 |  Windows Server 2022 (DC01)  |
                 |  AD DS - DNS - DHCP - GPO    |
                 +--------------+--------------+
                                |
        +-----------------------+-----------------------+
        |                       |                       |
  Active Directory         DNS / DHCP             Entra ID
  Users, Groups, GPO    Network services      Identity & MFA
        |                       |                       |
        +-----------------------+-----------------------+
                                |
                    +-----------v-----------+
                    |  IT Help Desk /        |
                    |  Ticketing (SRV01)     |
                    +-----------+-----------+
                                |
            +-------------------+-------------------+
            |                   |                   |
        CLIENT01            CLIENT02            CLIENT03
        Win 11              Win 11              Win 10
```

## VM inventory

| VM | OS | vCPU / RAM | Disk | IP | Role |
|---|---|---|---|---|---|
| DC01 | Windows Server 2022 (Desktop Experience) | 2 / 4 GB | 60 GB | 10.10.10.10 | Domain controller, DNS, DHCP, file/print |
| SRV01 | Ubuntu Server 22.04 LTS | 1 / 2 GB | 25 GB | 10.10.10.20 | osTicket help desk |
| CLIENT01 | Windows 11 Pro (eval) | 2 / 4 GB | 64 GB | DHCP (reserved .101) | Sales workstation |
| CLIENT02 | Windows 11 Pro (eval) | 2 / 4 GB | 64 GB | DHCP (reserved .102) | Finance workstation |
| CLIENT03 | Windows 10 Pro (eval) | 2 / 4 GB | 64 GB | DHCP (reserved .103) | Operations workstation |

Any hypervisor works. On a single machine with 16 GB RAM, run DC01 + SRV01 + one client and add the other two clients when needed.

## Network plan

- Isolated host-only / internal network: `10.10.10.0/24`
- Gateway / NAT (hypervisor): `10.10.10.1`
- DNS for every domain machine: `10.10.10.10` only (never a public DNS, or AD lookups break)
- DHCP pool: `10.10.10.100 - 10.10.10.199`, reservations for the three clients

## Directory design

- Domain: `corp.lab` (NetBIOS `CORP`)
- OU tree: `Northgate` -> `Departments` -> `IT / HR / Finance / Sales / Operations`, plus `Workstations` and `Servers`
- Naming: users `first initial + last name` (e.g. `ahassan`), groups `GG-<Dept>-<Purpose>` and `DL-<Dept>`

## Software (all free)

- Windows Server 2022 Evaluation (180 days)
- Windows 11 / 10 Enterprise Evaluation (90 days)
- Ubuntu Server 22.04 LTS + osTicket (open source)
- Microsoft Entra ID free tier (tenant created in guide 05)

Next: [02-domain-controller-setup.md](02-domain-controller-setup.md)
