# Ticket template

Use this structure for every ticket, from opening to closing. A ticket written this way can be picked up by any technician and becomes material for the knowledge base.

```text
TICKET #     : 2027-0001
Opened       : 2027-01-12 09:14        Channel: phone / e-mail / portal
Requester    : Ana Souza - Financeiro - ext. 2041
Asset        : PC-FIN-01 (inventory report attached)
Category     : Network > No internet
Priority     : High - user cannot work          SLA: 4 h
Impact       : 1 user  /  department  /  whole company

DESCRIPTION (user's words)
"Since this morning the internet does not work on my computer, the others are fine."

DIAGNOSIS (what was tested, in order)
1. Test-NetworkHealth.ps1 -> step 2 failed: IP 169.254.23.110 (APIPA)
2. Cable and switch port OK, link light on
3. Other PCs on the same switch receive IP -> DHCP server is up
4. ipconfig /renew -> no answer; adapter driver showing error 10 in Device Manager

ROOT CAUSE
Network adapter driver stopped responding after a Windows update.

SOLUTION
Reinstalled the network adapter driver, ipconfig /renew -> 192.168.10.57.
Confirmed with the user: internet and shared folders working.

TIME SPENT   : 25 min
KB           : KB-001
CLOSED       : 2027-01-12 09:41 - confirmed by the user
```

## Priority guide

| Priority | When | Target time |
|---|---|---|
| Critical | Whole company or a critical system stopped | 1 h |
| High | One user or department cannot work | 4 h |
| Normal | Work continues with a workaround | 24 h |
| Low | Requests and questions | 3 business days |
