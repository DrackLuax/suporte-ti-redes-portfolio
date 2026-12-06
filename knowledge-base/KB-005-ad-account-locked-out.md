# KB-005 - User account locked out in Active Directory

| Field | Value |
|---|---|
| Category | Active Directory - accounts |
| Applies to | Windows Server AD DS, domain users |
| Typical priority | High |
| Average time to solve | 5-15 min |

## Symptoms

- "The referenced account is currently locked out and may not be logged on to"
- The user is locked again a few minutes after being unlocked

## Before any change

**Confirm the caller's identity** using the procedure defined by the company (employee ID, manager callback). A password reset for the wrong person is a security incident.

## Diagnosis

1. Check the account state:
   `Get-ADUser <user> -Properties LockedOut, BadLogonCount, LastBadPasswordAttempt, PasswordLastSet`
2. If the account locks again after the unlock, something keeps sending the old password: a phone with company e-mail, a mapped drive with saved credentials, a scheduled task or a second session.
3. On the domain controller, find the source in the Security log, event ID **4740** (account locked out). The "Caller Computer Name" field shows the device.

## Resolution

- Unlock the account: `Unlock-ADAccount -Identity <user>`
- If the user forgot the password, reset it and force a change at next logon.
- Remove the old saved credentials from the source device (Credential Manager, phone mail app, mapped drives).
- Record the cause in the ticket.

## Commands

```powershell
Search-ADAccount -LockedOut | Select-Object Name, SamAccountName
Get-ADUser ana.souza -Properties LockedOut, BadLogonCount, LastBadPasswordAttempt
Unlock-ADAccount -Identity ana.souza
Set-ADAccountPassword -Identity ana.souza -Reset -NewPassword (Read-Host -AsSecureString "New password")
Set-ADUser -Identity ana.souza -ChangePasswordAtLogon $true
Get-WinEvent -FilterHashtable @{LogName = 'Security'; Id = 4740} -MaxEvents 10
```

Practiced in the [Active Directory + Help Desk lab](../labs/active-directory-helpdesk).
