# KB-004 - Websites do not open, but the network works (DNS)

| Field | Value |
|---|---|
| Category | Network - DNS |
| Applies to | Windows 10/11, domain and home networks |
| Typical priority | High |
| Average time to solve | 10-15 min |

## Symptoms

- The browser shows "DNS_PROBE_FINISHED_NXDOMAIN" or "server not found"
- `ping 8.8.8.8` works, `ping google.com` does not
- In a domain, the user cannot log on or open shares by name, only by IP

## Diagnosis

1. `ipconfig /all`: which DNS servers is the adapter using? In a domain they must be the domain controllers, never a public DNS.
2. `nslookup google.com`: does the configured server answer?
3. `nslookup google.com 8.8.8.8`: if this works and step 2 does not, the problem is the configured DNS server.
4. `nslookup dc01.lab.local`: in a domain, check that internal names resolve.

## Resolution

- **Wrong DNS server on the adapter:** set the correct one (or return to DHCP) and run `ipconfig /flushdns`.
- **Old record in the cache:** `ipconfig /flushdns`, then try again.
- **Internal DNS server down:** check the DNS service on the server; in the meantime, do not point domain clients to public DNS, as that breaks logon and GPOs.
- **Single site fails:** check the hosts file at `C:\Windows\System32\drivers\etc\hosts`.

## Commands

```cmd
ipconfig /all
ipconfig /flushdns
ipconfig /registerdns
nslookup google.com
nslookup google.com 8.8.8.8
```

```powershell
Resolve-DnsName google.com
Get-DnsClientServerAddress -AddressFamily IPv4
```
