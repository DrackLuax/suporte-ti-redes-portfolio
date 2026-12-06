# Support commands cheat sheet

## Windows - network

| Command | What it shows or does |
|---|---|
| `ipconfig /all` | IP, mask, gateway, DNS, MAC, DHCP server and lease |
| `ipconfig /release` and `/renew` | Requests a new DHCP lease |
| `ipconfig /flushdns` | Clears the DNS cache |
| `ping <host>` | Basic reachability |
| `tracert <host>` | Path to the destination, hop by hop |
| `pathping <host>` | Path plus packet loss per hop |
| `nslookup <name> [server]` | DNS resolution, optionally against a specific server |
| `arp -a` | IP to MAC table (finds IP conflicts) |
| `netstat -ano` | Open connections and the process ID using each port |
| `Test-NetConnection <host> -Port 443` | Tests a TCP port from PowerShell |
| `netsh wlan show interfaces` | Wi-Fi signal, channel and speed |

## Windows - system and accounts

| Command | What it shows or does |
|---|---|
| `systeminfo` | OS, uptime, installed updates, domain |
| `whoami /all` | Current user, groups and privileges |
| `gpupdate /force` | Applies group policies now |
| `gpresult /r` | Which GPOs are applied to the user and computer |
| `sfc /scannow` | Checks and repairs system files |
| `DISM /Online /Cleanup-Image /RestoreHealth` | Repairs the Windows image used by sfc |
| `chkdsk C: /scan` | Checks the disk for errors online |
| `eventvwr.msc` | Event Viewer |

## Cisco IOS

| Command | What it shows |
|---|---|
| `show ip interface brief` | Interfaces, IPs and status |
| `show vlan brief` | VLANs and their access ports |
| `show interfaces trunk` | Trunk ports and allowed VLANs |
| `show mac address-table` | Which MAC is on which port |
| `show ip route` | Routing table |
| `show ip dhcp binding` | DHCP leases handed out by the router |
| `show access-lists` | ACL rules and match counters |
| `show running-config` | Current configuration |

## Linux

| Command | What it shows |
|---|---|
| `ip a` | Interfaces and addresses |
| `ip r` | Routes and default gateway |
| `ss -tulpn` | Listening ports and processes |
| `dig <name>` | DNS resolution |
| `journalctl -u <service> -e` | Service logs |
| `systemctl status <service>` | Service state |
