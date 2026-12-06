# IPv4 subnetting cheat sheet

## Prefix table

| Prefix | Mask | Wildcard | Addresses | Usable hosts | Typical use |
|---|---|---|---|---|---|
| /24 | 255.255.255.0 | 0.0.0.255 | 256 | 254 | Office VLAN |
| /25 | 255.255.255.128 | 0.0.0.127 | 128 | 126 | |
| /26 | 255.255.255.192 | 0.0.0.63 | 64 | 62 | Department of up to 60 hosts |
| /27 | 255.255.255.224 | 0.0.0.31 | 32 | 30 | |
| /28 | 255.255.255.240 | 0.0.0.15 | 16 | 14 | Small server segment |
| /29 | 255.255.255.248 | 0.0.0.7 | 8 | 6 | Block of public IPs from a provider |
| /30 | 255.255.255.252 | 0.0.0.3 | 4 | 2 | Router-to-router link |
| /32 | 255.255.255.255 | 0.0.0.0 | 1 | 1 | Single host (loopback, ACL) |

Usable hosts = 2^(32 - prefix) - 2 (network and broadcast addresses are reserved).

## Private ranges (RFC 1918)

| Range | Prefix |
|---|---|
| 10.0.0.0 - 10.255.255.255 | 10.0.0.0/8 |
| 172.16.0.0 - 172.31.255.255 | 172.16.0.0/12 |
| 192.168.0.0 - 192.168.255.255 | 192.168.0.0/16 |

`169.254.0.0/16` is APIPA: Windows gives itself this address when no DHCP server answers (see KB-001).

## Worked example

Which network does `192.168.10.37/27` belong to?

1. /27 means blocks of 32 addresses: 0, 32, 64, 96...
2. 37 is inside the block that starts at 32.
3. Network `192.168.10.32`, first host `.33`, last host `.62`, broadcast `.63`.

Check with the calculator:

```bash
python scripts/python/subnet_calc.py 192.168.10.37/27
```
