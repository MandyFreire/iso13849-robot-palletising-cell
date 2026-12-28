"""The saved SISTEMA project agrees with the Python calculation."""

import xml.etree.ElementTree as ET

import pytest

from plcalc.cell import results


def test_same_pl_and_similar_pfh():
    root = ET.parse("sistema/robot-palletising-cell.ssm").getroot()
    rows = root.findall(".//table[@table_name='sfops']/rows/row")
    saved = {row.get("name").split()[0]: row for row in rows}
    assert len(saved) == 10
    for key, _, required, pfh, level in results():
        assert saved[key].get("plr") == f"pl{required.upper()}"
        assert saved[key].get("plcal") == f"pl{level.upper()}"
        value = float(saved[key].get("pfhcal").replace(",", "."))
        assert value == pytest.approx(pfh, rel=0.04)
