# IP addressing plan template

Filled in with the example office from [Lab 3](../../labs/packet-tracer/README.md). Subnets were sized with [`subnet_calc.py`](../../scripts/python/subnet_calc.py).

## Subnets

| VLAN | Name | Subnet | Gateway | DHCP range | Reserved (static) |
|---|---|---|---|---|---|
| 10 | Financeiro | 192.168.10.0/24 | 192.168.10.1 | .11 - .254 | .2 - .10 |
| 20 | TI | 192.168.20.0/24 | 192.168.20.1 | .11 - .254 | .2 - .10 |
| 30 | Servidores | 192.168.30.0/24 | 192.168.30.1 | none | .2 - .254 |
| 99 | Gerência | 192.168.99.0/24 | 192.168.99.1 | none | .2 - .254 |

## Static and reserved addresses

| Address | Device | Type | Location | Notes |
|---|---|---|---|---|
| 192.168.10.1 | R1 subinterface G0/0.10 | Gateway | Rack | |
| 192.168.10.5 | Printer Financeiro | DHCP reservation | Room 2 | MAC aa:bb:cc:dd:ee:01 |
| 192.168.30.10 | SRV01 | Static | Rack | DNS and file server |
| 192.168.30.20 | SRV02 | Static | Rack | Help desk system |
| 192.168.99.2 | SW1 | Static | Rack | Management |

## Rules

- Static addresses and reservations always outside the DHCP range (avoids KB-002)
- Every change to this table is recorded in the ticket that caused it
- Printers and servers never get a dynamic address
