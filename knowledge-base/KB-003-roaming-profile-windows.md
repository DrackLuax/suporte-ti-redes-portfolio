# KB-003 - Roaming profile problems in Windows

| Field | Value |
|---|---|
| Category | Active Directory - user profile |
| Applies to | Windows clients in a domain |
| Typical priority | Medium |
| Average time to solve | 20-40 min |

## Symptoms

- The user's settings and documents do not follow them between computers
- Logon takes a long time while "Preparing Windows" or loading the profile
- Windows logs in with a **temporary profile**

## Diagnosis

1. Confirm in Active Directory that the account has a profile path set to a valid network location, such as `\\server\profiles\%username%`.
2. Test from the workstation whether that path is reachable and whether the user has permission on the folder.
3. Check the profile size: large Desktop or Downloads folders slow down every logon and logoff.
4. A temporary profile usually means the local copy is corrupted.

## Resolution

- **Wrong or unreachable path:** fix the profile path on the user account or the share permissions.
- **Profile too large:** move large files to a network folder or OneDrive instead of the local Desktop, or use Folder Redirection.
- **Corrupted profile:** back up the data, rename the local profile folder and let Windows recreate it, or restore it from the server copy.
- Confirm that the profile GPO is linked to the right OU (`gpresult /r`).

## Commands

```cmd
whoami /all
gpresult /r
gpupdate /force
net use \\server\profiles\<user>
rundll32.exe sysdm.cpl,EditUserProfiles
```
