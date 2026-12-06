# Onboarding and offboarding checklist

## New employee (onboarding)

**Before the first day**
- [ ] Ticket opened by HR with name, department, title, manager and start date
- [ ] Account created in the department OU (`New-LabUsersFromCsv.ps1` or ADUC), temporary password, change at next logon
- [ ] Added to the department security groups (shares, printers, applications)
- [ ] E-mail mailbox and licenses assigned
- [ ] Workstation prepared: OS updated, antivirus active, standard software installed, joined to the domain, asset tag recorded
- [ ] Inventory report saved to the asset record (`Get-WorkstationInventory.ps1 -Format Html`)

**First day**
- [ ] User logs on and changes the password
- [ ] Department drive and printer work
- [ ] User knows how to open a ticket and where to find the help desk portal
- [ ] Ticket closed with the list of accesses granted

## Employee leaving (offboarding)

- [ ] Ticket opened by HR with the last working day
- [ ] Account disabled at the end of the last day, not deleted
- [ ] Account moved to the `Disabled Users` OU, removed from groups
- [ ] Password reset and active sessions ended
- [ ] Files and mailbox kept or transferred to the manager, according to company policy
- [ ] Equipment returned, checked and recorded in the asset inventory
- [ ] Ticket closed with the date of each action
