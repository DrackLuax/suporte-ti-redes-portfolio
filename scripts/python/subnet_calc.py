#!/usr/bin/env python3
"""Subnet calculator and VLSM planner for network support work.

Usage:
    python subnet_calc.py 192.168.10.0/24
    python subnet_calc.py 192.168.10.37 255.255.255.224
    python subnet_calc.py 192.168.10.0/24 --split 4
    python subnet_calc.py 10.0.0.0/24 --vlsm Financeiro=50 TI=20 Diretoria=10 Links=2

Only the Python standard library is used (ipaddress, argparse).
Author: Leonardo Picanço Queiroz Fontinele
"""

from __future__ import annotations

import argparse
import ipaddress
import math
import sys
from dataclasses import dataclass


@dataclass(frozen=True)
class SubnetInfo:
    network: ipaddress.IPv4Network
    first_host: ipaddress.IPv4Address | None
    last_host: ipaddress.IPv4Address | None
    usable_hosts: int

    @property
    def mask(self) -> ipaddress.IPv4Address:
        return self.network.netmask

    @property
    def wildcard(self) -> ipaddress.IPv4Address:
        return self.network.hostmask

    @property
    def broadcast(self) -> ipaddress.IPv4Address:
        return self.network.broadcast_address


def parse_network(address: str, mask: str | None = None) -> ipaddress.IPv4Network:
    """Accepts '192.168.1.10/24', '192.168.1.10 255.255.255.0' or '192.168.1.10/255.255.255.0'.

    The host bits are ignored, so 192.168.1.10/24 becomes 192.168.1.0/24.
    """
    text = f"{address}/{mask}" if mask else address
    if "/" not in text:
        raise ValueError("inform a prefix (/24) or a subnet mask (255.255.255.0)")
    return ipaddress.IPv4Network(text, strict=False)


def describe(network: ipaddress.IPv4Network) -> SubnetInfo:
    """Returns the addressing details of a subnet, including /31 and /32 special cases."""
    if network.prefixlen == 32:
        return SubnetInfo(network, network.network_address, network.network_address, 1)
    if network.prefixlen == 31:
        # RFC 3021: point-to-point links use both addresses.
        return SubnetInfo(network, network.network_address, network.broadcast_address, 2)
    first = network.network_address + 1
    last = network.broadcast_address - 1
    return SubnetInfo(network, first, last, network.num_addresses - 2)


def prefix_for_hosts(hosts: int) -> int:
    """Smallest IPv4 prefix that fits the number of usable hosts (network and broadcast reserved)."""
    if hosts < 1:
        raise ValueError("hosts must be at least 1")
    if hosts == 1:
        return 32
    # 2 hosts -> /30, the classic point-to-point link (works on every IOS version)
    host_bits = math.ceil(math.log2(hosts + 2))
    return 32 - host_bits


def split(network: ipaddress.IPv4Network, parts: int) -> list[ipaddress.IPv4Network]:
    """Splits a network into the smallest power of two of equal subnets that is >= parts."""
    if parts < 1:
        raise ValueError("parts must be at least 1")
    extra_bits = math.ceil(math.log2(parts)) if parts > 1 else 0
    new_prefix = network.prefixlen + extra_bits
    if new_prefix > 32:
        raise ValueError(f"{network} cannot be split into {parts} subnets")
    return list(network.subnets(new_prefix=new_prefix))


def vlsm(network: ipaddress.IPv4Network, demands: dict[str, int]) -> list[tuple[str, int, SubnetInfo]]:
    """Allocates subnets largest-first (VLSM). Raises ValueError when the space runs out."""
    allocations: list[tuple[str, int, SubnetInfo]] = []
    cursor = int(network.network_address)
    end = int(network.broadcast_address)

    for name, hosts in sorted(demands.items(), key=lambda item: item[1], reverse=True):
        prefix = prefix_for_hosts(hosts)
        if prefix < network.prefixlen:
            raise ValueError(f"{name} needs {hosts} hosts, more than {network} can hold")
        block = 2 ** (32 - prefix)
        cursor = math.ceil(cursor / block) * block  # align to the block boundary
        if cursor + block - 1 > end:
            raise ValueError(f"not enough space in {network} for {name} ({hosts} hosts)")
        subnet = ipaddress.IPv4Network((cursor, prefix))
        allocations.append((name, hosts, describe(subnet)))
        cursor += block

    return allocations


def format_info(info: SubnetInfo) -> str:
    rows = [
        ("Network", f"{info.network.network_address}/{info.network.prefixlen}"),
        ("Subnet mask", str(info.mask)),
        ("Wildcard (ACL/OSPF)", str(info.wildcard)),
        ("First host", str(info.first_host)),
        ("Last host", str(info.last_host)),
        ("Broadcast", str(info.broadcast) if info.network.prefixlen < 31 else "n/a"),
        ("Usable hosts", str(info.usable_hosts)),
        ("Private range", "yes" if info.network.is_private else "no"),
    ]
    width = max(len(label) for label, _ in rows)
    return "\n".join(f"{label:<{width}}  {value}" for label, value in rows)


def format_table(rows: list[list[str]], headers: list[str]) -> str:
    widths = [max(len(str(cell)) for cell in column) for column in zip(headers, *rows)]
    line = "  ".join("-" * w for w in widths)
    out = ["  ".join(h.ljust(w) for h, w in zip(headers, widths)), line]
    out += ["  ".join(str(c).ljust(w) for c, w in zip(row, widths)) for row in rows]
    return "\n".join(row.rstrip() for row in out)


def parse_demands(items: list[str]) -> dict[str, int]:
    demands: dict[str, int] = {}
    for item in items:
        if "=" not in item:
            raise ValueError(f"use NAME=HOSTS, got '{item}'")
        name, value = item.split("=", 1)
        demands[name] = int(value)
    return demands


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="IPv4 subnet calculator and VLSM planner")
    parser.add_argument("address", help="IP with prefix (192.168.1.0/24) or IP followed by a mask")
    parser.add_argument("mask", nargs="?", help="subnet mask, when not using a prefix")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--split", type=int, metavar="N", help="split the network into N equal subnets")
    group.add_argument("--vlsm", nargs="+", metavar="NAME=HOSTS", help="plan subnets by host demand")
    args = parser.parse_args(argv)

    try:
        network = parse_network(args.address, args.mask)
        if args.split:
            rows = []
            for subnet in split(network, args.split):
                info = describe(subnet)
                rows.append([str(subnet), str(info.mask), f"{info.first_host} - {info.last_host}",
                             str(info.broadcast), str(info.usable_hosts)])
            print(format_table(rows, ["Subnet", "Mask", "Host range", "Broadcast", "Hosts"]))
        elif args.vlsm:
            rows = []
            for name, hosts, info in vlsm(network, parse_demands(args.vlsm)):
                rows.append([name, str(hosts), str(info.network), str(info.mask),
                             f"{info.first_host} - {info.last_host}", str(info.usable_hosts)])
            print(format_table(rows, ["Segment", "Needed", "Subnet", "Mask", "Host range", "Usable"]))
        else:
            print(format_info(describe(network)))
    except ValueError as error:
        print(f"Error: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
