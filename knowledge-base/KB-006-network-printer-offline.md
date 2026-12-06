# KB-006 - Network printer offline or jobs stuck in the queue

| Field | Value |
|---|---|
| Category | Printing |
| Applies to | Windows 10/11 with network printers |
| Typical priority | Medium (High if a whole department is affected) |
| Average time to solve | 10-20 min |

## Symptoms

- The printer shows "Offline" in Windows
- Documents stay in the queue and nothing prints
- Only one user or the whole department is affected (this tells you where to look)

## Diagnosis

1. **Scope:** one user or everyone? Everyone points to the printer or the network; one user points to the workstation.
2. **Physical:** printer on, no paper jam, no error on its display, network cable or Wi-Fi connected.
3. **Network:** print the configuration page and check the IP address. `ping <printer IP>` from the workstation.
4. **Port:** the Windows printer port must point to the current IP. If the printer received a new IP by DHCP, the port is wrong.
5. **Queue:** a single stuck job blocks every job behind it.

## Resolution

- **IP changed:** update the printer port in Windows and create a DHCP reservation for the printer so it does not change again.
- **Stuck queue:** stop the spooler, clear the queue folder, start the spooler (commands below).
- **Driver problem:** remove and reinstall the printer with the manufacturer's current driver.

## Commands

```cmd
ping <printer IP>
net stop spooler
del /Q /F %systemroot%\System32\spool\PRINTERS\*
net start spooler
```

```powershell
Get-Printer | Select-Object Name, PortName, PrinterStatus
Get-PrintJob -PrinterName "<printer name>"
Restart-Service -Name Spooler
```
