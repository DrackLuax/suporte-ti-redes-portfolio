# Cisco Packet Tracer labs

Network topologies built in Cisco Packet Tracer during the Network Technician course at the Instituto Federal do Amapá (IFAP), plus a third lab that extends the first one. Each lab has a goal, the devices used, a reference configuration in [`configs/`](./configs) and the tests that prove it works.

| Lab | Topic | Files |
|---|---|---|
| 1 | VLAN segmentation on a single switch | `topologia-1-vlans.pkt`, [`lab1-sw1-vlans.txt`](./configs/lab1-sw1-vlans.txt) |
| 2 | FTTH access network simulation | `topologia-2-ftth.pkt`, [`lab2-r1-ftth-access.txt`](./configs/lab2-r1-ftth-access.txt) |
| 3 | Inter-VLAN routing (router-on-a-stick), DHCP and ACL | [`lab3-router-on-a-stick-dhcp.txt`](./configs/lab3-router-on-a-stick-dhcp.txt) |

Open the `.pkt` files with Cisco Packet Tracer 8 or later (free with a [Cisco Networking Academy](https://www.netacad.com) account).

---

## Lab 1 - VLAN segmentation

**Goal:** split one physical network into two departments, Financeiro and TI, so that traffic from one department never reaches the other without a router.

**Devices:** 1 Cisco 2960 switch, 4 PCs.

| VLAN | Name | Subnet | Hosts |
|---|---|---|---|
| 10 | FINANCEIRO | 192.168.10.0/24 | PC-FIN-1, PC-FIN-2 |
| 20 | TI | 192.168.20.0/24 | PC-TI-1, PC-TI-2 |

**Configuration:** VLANs created on the CLI, access ports assigned with `switchport access vlan` and static IPv4 addressing per segment. The reference file also moves unused ports to a parking VLAN and shuts them down, a common hardening step.

**Tests:**

| From | To | Result | Why |
|---|---|---|---|
| PC-FIN-1 | PC-FIN-2 | Success | Same VLAN |
| PC-FIN-1 | PC-TI-1 | Fails, as expected | Different VLANs and no router (Lab 3 adds one) |

<img src="./topologia-1-vlans.png" alt="Lab 1 topology" width="420"> <img src="./topologia-1-vlans1.png" alt="Lab 1 ping tests" width="520">

---

## Lab 2 - FTTH access network

**Goal:** model the basic structure of a fiber internet access network: a router as the provider edge, a switch as the distribution layer and PCs as customers.

**Devices:** 1 Cisco 1941 router (provider edge), 1 switch (distribution), 2 PCs (customers).

**Configuration:** router interface at 192.168.1.1/24 and customers in the same subnet with the router as default gateway. The reference file adds console and enable passwords as basic hardening.

**Tests:** ping from each customer to the provider router and between customers - end-to-end connectivity confirmed.

<img src="./topologia-2-ftth.png" alt="Lab 2 topology" width="420"> <img src="./topologia-2-ftth1.png" alt="Lab 2 ping tests" width="520">

---

## Lab 3 - Inter-VLAN routing with DHCP and ACL

**Goal:** take Lab 1 to a real office design. A router connects the VLANs, hands out IP addresses by DHCP and applies a security rule: Financeiro cannot open connections to the TI VLAN, while the TI support team can still reach Financeiro.

```mermaid
flowchart TB
    R1["R1 - Cisco 1941<br/>G0/0.10 .20 .30 .99<br/>DHCP + ACL FIN-RESTRICT"]
    SW1["SW1 - Cisco 2960<br/>trunk G0/1, native VLAN 99"]
    R1 ---|802.1Q trunk| SW1
    SW1 --- FIN["VLAN 10 Financeiro<br/>192.168.10.0/24 (DHCP)"]
    SW1 --- TI["VLAN 20 TI<br/>192.168.20.0/24 (DHCP)"]
    SW1 --- SRV["VLAN 30 Servidores<br/>192.168.30.0/24 (static)"]
```

| VLAN | Subnet | Gateway | Addressing |
|---|---|---|---|
| 10 Financeiro | 192.168.10.0/24 | 192.168.10.1 | DHCP .11 - .254 |
| 20 TI | 192.168.20.0/24 | 192.168.20.1 | DHCP .11 - .254 |
| 30 Servidores | 192.168.30.0/24 | 192.168.30.1 | Static |
| 99 Gerência (native) | 192.168.99.0/24 | 192.168.99.1 | SW1 = .2 |

**Tests:**

| Test | Expected result |
|---|---|
| `ipconfig /renew` on each PC | Address from its own VLAN pool (`show ip dhcp binding` on R1) |
| PC-TI-1 → PC-FIN-1 | Success, routed by R1 |
| PC-FIN-1 → PC-TI-1 | Blocked by `FIN-RESTRICT` (deny counter increases in `show access-lists`) |
| PC-FIN-1 → server 192.168.30.10 | Success |

**Status:** configuration and test plan ready. The `.pkt` file and screenshots will be added after the build.

## Skills shown

VLANs and trunking (802.1Q), access port security basics, router-on-a-stick, DHCP server on IOS, extended ACLs, IPv4 subnetting, structured test plans.
