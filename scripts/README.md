# Scripts

Automation for everyday support work. PowerShell scripts run on Windows 10/11 and Windows Server; the Python tool runs anywhere with Python 3.10+.

| Script | What it does | Typical use |
|---|---|---|
| [`Get-WorkstationInventory.ps1`](./powershell/Get-WorkstationInventory.ps1) | Collects computer, user, OS, uptime, CPU, RAM, disks (flags low space), network adapters and connectivity. Exports TXT, JSON or HTML. | Attach the report to a ticket before starting a diagnosis |
| [`Test-NetworkHealth.ps1`](./powershell/Test-NetworkHealth.ps1) | Tests adapter, IP (detects APIPA), gateway, DNS, internet and HTTPS in order, then points to the first failure and the next action. | "I have no internet" calls |
| [`New-LabUsersFromCsv.ps1`](./powershell/New-LabUsersFromCsv.ps1) | Creates Active Directory users and department OUs in bulk from a CSV, with `-WhatIf` preview. | Onboarding in the [AD lab](../labs/active-directory-helpdesk) |
| [`subnet_calc.py`](./python/subnet_calc.py) | Subnet calculator, equal split and VLSM planner. 17 automated tests. | Planning an IP addressing scheme |

## PowerShell

Run from a PowerShell window in the `scripts/powershell` folder. If script execution is blocked, allow it for the current window only:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
Get-Help .\Get-WorkstationInventory.ps1 -Detailed      # every script has built-in help

.\Get-WorkstationInventory.ps1 -ExportPath C:\Reports -Format Html
.\Test-NetworkHealth.ps1
.\New-LabUsersFromCsv.ps1 -CsvPath .\lab-users.sample.csv -BaseOU "OU=Company,DC=lab,DC=local" -WhatIf
```

Example output of `Test-NetworkHealth.ps1` when the DHCP server does not answer:

```
===== NETWORK HEALTH CHECK - PC-FIN-01 =====

[PASS] 1. Network adapter - Ethernet is up
[FAIL] 2. IPv4 address - 169.254.23.110

Diagnosis: first failure at '2. IPv4 address'.
Next action: APIPA address: the DHCP server did not answer. Run ipconfig /release and /renew,
then check the DHCP server or router. See KB-001.
```

Version 1 of the inventory script, written in Portuguese, produced this output:

<img src="../assets/inventory-v1-output.png" alt="Inventory script version 1 output" width="720">

## Python

```bash
cd scripts/python
python subnet_calc.py 192.168.10.37 255.255.255.224
python subnet_calc.py 192.168.0.0/24 --split 4
python subnet_calc.py 10.0.0.0/24 --vlsm Financeiro=50 TI=20 Diretoria=10 Links=2
python -m pytest -q tests
```

VLSM output:

```
Segment     Needed  Subnet         Mask             Host range               Usable
----------  ------  -------------  ---------------  -----------------------  ------
Financeiro  50      10.0.0.0/26    255.255.255.192  10.0.0.1 - 10.0.0.62     62
TI          20      10.0.0.64/27   255.255.255.224  10.0.0.65 - 10.0.0.94    30
Diretoria   10      10.0.0.96/28   255.255.255.240  10.0.0.97 - 10.0.0.110   14
Links       2       10.0.0.112/30  255.255.255.252  10.0.0.113 - 10.0.0.114  2
```

## Quality checks

Every push runs [GitHub Actions](../.github/workflows/ci.yml): `pytest` and `pyflakes` for Python, and `PSScriptAnalyzer` for the PowerShell scripts.
