# Lab: Active Directory + Help Desk

A small company network built in virtual machines to practice the daily work of a Service Desk / L1 support analyst: user accounts, password resets, group policies, file shares and a ticketing system where every request is logged, solved and documented.

**Status:** in progress (January 2027). Each step below has a checkbox; evidence (screenshots and exported reports) goes to [`evidence/`](./evidence) as the steps are completed.

## Architecture

```mermaid
flowchart LR
    subgraph Host["Host notebook - VirtualBox, internal network 10.10.10.0/24"]
        DC["DC01<br/>Windows Server 2022<br/>AD DS, DNS, DHCP, file server<br/>10.10.10.10"]
        CL["CLIENT01<br/>Windows 11 Enterprise<br/>joined to lab.local<br/>DHCP"]
        HD["HELPDESK01<br/>Ubuntu Server 24.04<br/>osTicket (Apache, PHP, MySQL)<br/>10.10.10.20"]
    end
    CL -- "logon, GPO, DNS" --> DC
    CL -- "opens tickets in the browser" --> HD
```

| VM | OS | RAM | Role |
|---|---|---|---|
| DC01 | Windows Server 2022 (evaluation) | 4 GB | Domain controller `lab.local`, DNS, DHCP, file shares |
| CLIENT01 | Windows 11 Enterprise (evaluation) | 4 GB | Domain workstation used by the "employees" |
| HELPDESK01 | Ubuntu Server 24.04 LTS | 1 GB | osTicket help desk |

Evaluation images are free from the [Microsoft Evaluation Center](https://www.microsoft.com/evalcenter) and [ubuntu.com](https://ubuntu.com/download/server). [osTicket](https://osticket.com) is open source.

## Build steps

### 1. Domain controller
- [ ] Install Windows Server 2022 with a fixed IP `10.10.10.10/24` and DNS pointing to itself
- [ ] Add the AD DS role and promote the server to a new forest `lab.local`
- [ ] Create the OU structure: `Company > Financeiro, RH, TI, Comercial, Computers, Groups`
- [ ] Create the users in bulk with [`New-LabUsersFromCsv.ps1`](../../scripts/powershell/New-LabUsersFromCsv.ps1) (run with `-WhatIf` first)

### 2. Network services
- [ ] DHCP scope `10.10.10.100 - 10.10.10.200`, gateway and DNS options, authorized in AD
- [ ] DNS: confirm the A records of the servers and a reverse lookup zone

### 3. File shares and permissions
- [ ] Share `\\DC01\Departamentos` with one folder per department
- [ ] NTFS permissions through security groups (`GG_Financeiro`, `GG_RH`...), never per user
- [ ] Map the department drive with a GPO (drive `S:`)

### 4. Group policies
- [ ] Password policy: 10 characters, history of 5, lockout after 5 attempts
- [ ] Desktop wallpaper and screen lock after 10 minutes for the whole company
- [ ] Block USB storage for the Financeiro OU

### 5. Workstation
- [ ] Join CLIENT01 to `lab.local`, move it to the `Computers` OU
- [ ] Confirm with `gpresult /r` that the GPOs are applied

### 6. Help desk (osTicket)
- [ ] Install osTicket on HELPDESK01
- [ ] Departments, SLA (4 h for priority High, 24 h for Normal) and help topics
- [ ] Log and solve the ticket scenarios below, each one with a written resolution

## Ticket scenarios

Each ticket is opened as the user, solved as the technician and closed with a resolution note in the format used in the [knowledge base](../../knowledge-base).

| # | User request | Expected technician actions | KB |
|---|---|---|---|
| 1 | "I forgot my password and now my account is locked." | Verify identity, `Unlock-ADAccount`, reset with change at next logon, check lockout source | [KB-005](../../knowledge-base/KB-005-ad-account-locked-out.md) |
| 2 | New employee starts on Monday | Create the account in the right OU and groups, map the drive, send first-access instructions | [Checklist](../../docs/templates/new-user-onboarding-checklist.md) |
| 3 | "I can't open the Financeiro folder." | Check group membership and NTFS permissions, `gpupdate /force`, log off/on | KB-003 |
| 4 | "No internet on my computer." | Run [`Test-NetworkHealth.ps1`](../../scripts/powershell/Test-NetworkHealth.ps1) and follow the first failed step | [KB-001](../../knowledge-base/KB-001-no-network-tcp-ip.md) |
| 5 | "The printer does not print." | Check the queue, restart the spooler, confirm the printer IP | [KB-006](../../knowledge-base/KB-006-network-printer-offline.md) |
| 6 | Employee leaves the company | Disable the account, remove groups, move to a disabled OU, keep the data per policy | [Checklist](../../docs/templates/new-user-onboarding-checklist.md) |

## Useful commands

```powershell
# Accounts
Get-ADUser ana.souza -Properties LockedOut, LastLogonDate, PasswordLastSet
Unlock-ADAccount -Identity ana.souza
Set-ADAccountPassword -Identity ana.souza -Reset -NewPassword (Read-Host -AsSecureString "New password")
Set-ADUser -Identity ana.souza -ChangePasswordAtLogon $true
Search-ADAccount -LockedOut | Select-Object Name, SamAccountName

# Groups and policies
Get-ADPrincipalGroupMembership ana.souza | Select-Object Name
gpupdate /force
gpresult /r
```

## What this lab proves

Active Directory administration, DNS and DHCP on Windows Server, NTFS and share permissions, Group Policy, ticket handling with SLA, and written documentation of every solution.
