# KB-002 - IP address conflict on the network

| Field | Value |
|---|---|
| Category | Network - addressing |
| Applies to | Windows clients, printers, any IP device |
| Typical priority | Medium |
| Average time to solve | 15-30 min |

## Symptoms

- Windows warns "There is an IP address conflict with another system on the network"
- One or more devices lose the connection from time to time while the rest of the network works

## Likely causes

- A static IP set by hand inside the DHCP range
- Two DHCP servers on the same network, usually an extra home router plugged in with its DHCP enabled

## Diagnosis

1. Find the duplicated address and which MAC addresses answer for it: `arp -a` right after the conflict.
2. Check whether the device in conflict has a static or a dynamic address (`ipconfig /all`).
3. Look for a second DHCP server: the "DHCP Server" field in `ipconfig /all` shows which server gave the lease. A different address from the official one means a rogue DHCP.

## Resolution

- **Static IP inside the DHCP range:** move it outside the range, or create a DHCP reservation for that device.
- **Second DHCP server:** disable DHCP on the extra router or remove it from the network. On managed switches, enable DHCP snooping to prevent it.
- Renew the address on the affected devices after the fix.

## Commands

```cmd
arp -a
ipconfig /all
ipconfig /release
ipconfig /renew
ping -a <IP in conflict>
```

## Prevention

Keep an [IP addressing plan](../docs/templates/ip-addressing-plan.md) with the reserved ranges, and use DHCP reservations for printers and servers.
