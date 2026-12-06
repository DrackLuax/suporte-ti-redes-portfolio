import ipaddress
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import subnet_calc as sc  # noqa: E402


def net(text):
    return ipaddress.IPv4Network(text)


def test_parse_accepts_prefix_and_mask():
    assert sc.parse_network("192.168.10.37/24") == net("192.168.10.0/24")
    assert sc.parse_network("192.168.10.37", "255.255.255.224") == net("192.168.10.32/27")


def test_parse_requires_mask():
    with pytest.raises(ValueError):
        sc.parse_network("192.168.10.1")


def test_describe_slash_24():
    info = sc.describe(net("192.168.10.0/24"))
    assert str(info.first_host) == "192.168.10.1"
    assert str(info.last_host) == "192.168.10.254"
    assert str(info.broadcast) == "192.168.10.255"
    assert str(info.wildcard) == "0.0.0.255"
    assert info.usable_hosts == 254


def test_describe_point_to_point_links():
    assert sc.describe(net("10.0.0.0/30")).usable_hosts == 2
    assert sc.describe(net("10.0.0.0/31")).usable_hosts == 2
    assert sc.describe(net("10.0.0.1/32")).usable_hosts == 1


@pytest.mark.parametrize("hosts, prefix", [(1, 32), (2, 30), (3, 29), (6, 29), (14, 28), (50, 26), (254, 24), (255, 23)])
def test_prefix_for_hosts(hosts, prefix):
    assert sc.prefix_for_hosts(hosts) == prefix


def test_split_rounds_up_to_power_of_two():
    subnets = sc.split(net("192.168.0.0/24"), 3)
    assert len(subnets) == 4
    assert subnets[0] == net("192.168.0.0/26")


def test_split_too_small():
    with pytest.raises(ValueError):
        sc.split(net("192.168.0.0/31"), 4)


def test_vlsm_largest_first_and_aligned():
    plan = sc.vlsm(net("10.0.0.0/24"), {"Links": 2, "Financeiro": 50, "TI": 20})
    names = [name for name, _, _ in plan]
    subnets = [str(info.network) for _, _, info in plan]
    assert names == ["Financeiro", "TI", "Links"]
    assert subnets == ["10.0.0.0/26", "10.0.0.64/27", "10.0.0.96/30"]


def test_vlsm_out_of_space():
    with pytest.raises(ValueError):
        sc.vlsm(net("192.168.1.0/26"), {"A": 50, "B": 50})


def test_cli_outputs(capsys):
    assert sc.main(["192.168.10.0/24"]) == 0
    assert "192.168.10.254" in capsys.readouterr().out
    assert sc.main(["10.0.0.0/24", "--vlsm", "TI=20", "Links=2"]) == 0
    assert "10.0.0.0/27" in capsys.readouterr().out
    assert sc.main(["10.0.0.1"]) == 1
