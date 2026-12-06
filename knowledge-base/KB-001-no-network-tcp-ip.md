# KB-001 - Workstation without network or internet (TCP/IP)

| Field | Value |
|---|---|
| Category | Network - client |
| Applies to | Windows 10/11 |
| Typical priority | High (user cannot work) |
| Average time to solve | 10-20 min |

## Symptoms

- Windows shows "No internet access" even with the cable connected or Wi-Fi on
- IP address in the `169.254.x.x` range (APIPA)
- The user cannot reach shared folders, printers or websites

## Diagnosis

Work from the bottom up. The first test that fails shows where the problem is.

| Step | Command | If it fails |
|---|---|---|
| 1. Adapter and cable | `ipconfig /all` | Adapter disabled, cable loose, switch port down |
| 2. Local TCP/IP stack | `ping 127.0.0.1` | TCP/IP stack damaged: `netsh int ip reset` |
| 3. Valid IP address | `ipconfig` | `169.254.x.x` = DHCP did not answer; wrong static IP |
| 4. Gateway | `ping <gateway>` | Local network: VLAN, switch, IP conflict (KB-002) |
| 5. Internet by IP | `ping 8.8.8.8` | Modem/ONT, provider link, firewall |
| 6. Name resolution | `nslookup google.com` | DNS problem (KB-004) |

The script [`Test-NetworkHealth.ps1`](../scripts/powershell/Test-NetworkHealth.ps1) runs these steps automatically.

## Resolution

- **APIPA address:** renew the lease (`ipconfig /release`, `ipconfig /renew`). If it persists, check the DHCP server or router and whether the scope is full.
- **Wrong static IP:** correct the address, mask, gateway and DNS in the adapter properties, or switch to DHCP.
- **Ping by IP works, names do not:** fix the DNS server on the adapter and flush the cache (`ipconfig /flushdns`).
- **Driver stuck:** disable and enable the adapter, or update the driver.

## Commands

```cmd
ipconfig /all
ipconfig /release
ipconfig /renew
ipconfig /flushdns
ping 127.0.0.1
ping <gateway>
ping 8.8.8.8
nslookup google.com
netsh int ip reset
```

## Prevention

Monitor DHCP scope usage, document static addresses outside the DHCP range (see the [IP addressing plan template](../docs/templates/ip-addressing-plan.md)).
