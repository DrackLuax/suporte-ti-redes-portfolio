# IT Support & Networking Portfolio

[![CI](https://github.com/DrackLuax/suporte-ti-redes-portfolio/actions/workflows/ci.yml/badge.svg)](https://github.com/DrackLuax/suporte-ti-redes-portfolio/actions/workflows/ci.yml)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)
![Cisco Packet Tracer](https://img.shields.io/badge/Cisco-Packet%20Tracer-1BA0D7?logo=cisco&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)

Hands-on work of a Network Technician (Instituto Federal do Amapá) preparing for IT Support / Service Desk roles: network labs, support automation, a knowledge base written the way Service Desk teams use it, and a home lab with Active Directory and a ticketing system.

**Leonardo Picanço Queiroz Fontinele** · IT Assistant Intern · Goiás, Brazil · [LinkedIn](https://www.linkedin.com/in/leonardofontinele) · leonardoqfontinele@gmail.com

---

## Contents

| Area | What is inside | Highlights |
|---|---|---|
| [Labs - Cisco Packet Tracer](./labs/packet-tracer) | 3 network labs with reference configs and test plans | VLANs, 802.1Q trunk, router-on-a-stick, DHCP on IOS, extended ACL |
| [Lab - Active Directory + Help Desk](./labs/active-directory-helpdesk) | Virtual company network: Windows Server, Windows 11 client, osTicket | AD DS, DNS, DHCP, GPO, NTFS permissions, 6 ticket scenarios |
| [Scripts](./scripts) | PowerShell and Python tools for daily support | Inventory with HTML/JSON export, step-by-step network diagnosis, bulk AD users, VLSM calculator with 17 tests |
| [Knowledge base](./knowledge-base) | 6 support articles plus a template | TCP/IP, IP conflict, DNS, roaming profile, AD lockout, printers |
| [Templates](./docs/templates) | Documents used in real Service Desk work | Ticket, IP addressing plan, onboarding/offboarding checklist |
| [Cheat sheets](./docs/cheatsheets) | Quick reference | Subnetting, Windows, Cisco IOS and Linux commands |

## How the pieces connect

A typical "I have no internet" call goes through this repository from start to finish:

1. **Collect:** [`Get-WorkstationInventory.ps1`](./scripts/powershell/Get-WorkstationInventory.ps1) generates a report to attach to the ticket.
2. **Diagnose:** [`Test-NetworkHealth.ps1`](./scripts/powershell/Test-NetworkHealth.ps1) tests adapter, IP, gateway, DNS and internet, and points to the first failure.
3. **Solve:** the matching article, such as [KB-001](./knowledge-base/KB-001-no-network-tcp-ip.md) or [KB-004](./knowledge-base/KB-004-dns-resolution-failure.md).
4. **Document:** the ticket is closed using the [ticket template](./docs/templates/ticket-template.md), and a new KB article is written if the problem was new.

## Skills

| Area | Skills |
|---|---|
| Support | End-user support, ticket handling with SLA, hardware and software troubleshooting, onboarding/offboarding |
| Windows | Windows 10/11, Windows Server, Active Directory, DNS, DHCP, Group Policy, NTFS permissions |
| Networking | TCP/IP, subnetting and VLSM, VLANs, trunking, inter-VLAN routing, ACLs, structured cabling, FTTH |
| Automation | PowerShell (comment-based help, `-WhatIf`, CSV/JSON/HTML), Python with pytest, GitHub Actions |

## Quick start

```powershell
# Windows - PowerShell
cd scripts/powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\Test-NetworkHealth.ps1
.\Get-WorkstationInventory.ps1 -ExportPath $env:USERPROFILE\Desktop -Format Html
```

```bash
# Any OS - Python 3.10+
cd scripts/python
python subnet_calc.py 10.0.0.0/24 --vlsm Financeiro=50 TI=20 Diretoria=10 Links=2
python -m pytest -q tests
```

## Roadmap

- [x] Packet Tracer labs 1 and 2 (IFAP)
- [x] Support scripts, knowledge base and templates
- [ ] Lab 3 built in Packet Tracer with screenshots
- [ ] Active Directory + Help Desk lab completed with evidence (January 2027)
- [ ] SOC home lab with Wazuh SIEM (April 2027)

## Resumo em português

Portfólio de um Técnico em Redes (IFAP) em busca de vagas de Suporte de TI / Service Desk. Reúne laboratórios no Cisco Packet Tracer (VLANs, roteamento entre VLANs, DHCP e ACL), um laboratório de Active Directory com sistema de chamados (osTicket), scripts em PowerShell e Python para o dia a dia do suporte, uma base de conhecimento com 6 artigos e modelos de chamado, plano de endereçamento IP e checklist de admissão e desligamento.

## License

[MIT](./LICENSE)
