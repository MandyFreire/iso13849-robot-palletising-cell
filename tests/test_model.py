import pytest

from plcalc.__main__ import report
from plcalc.cell import MUTING_SENSORS, SAFETY_FUNCTIONS, replacement_years, results
from plcalc.model import (
    MISSION_TIME_YEARS, b10d, channel_mttfd, combine, dc_average, encapsulated,
    mttfd_from_b10d, pfh_two_channel, pl_from_pfh, symmetrise, two_channel)


# Published results that this code did not produce. Sources are in docs/03.
@pytest.mark.parametrize("mttfd, dc, published", [
    (2500, 0.99, 9.06e-10),                                        # Siemens, emergency stop
    (mttfd_from_b10d(b10d(1_000_000, 0.73), 8760), 0.99, 1.45e-9),  # Siemens, contactors
    (100, 0.90, 4.29e-8),                                          # GT Engineering, category 3
    (100, 0.99, 2.47e-8),                                          # Omron, category 4
])
def test_matches_published_values(mttfd, dc, published):
    assert pfh_two_channel(mttfd, dc, 1) == pytest.approx(published, rel=0.05)


def test_b10d_and_mttfd():
    assert b10d(100_000, 0.2) == 500_000
    assert mttfd_from_b10d(500_000, 5_000) == pytest.approx(1000)


def test_series_symmetry_and_average_dc():
    assert channel_mttfd([100, 100]) == pytest.approx(50)
    assert symmetrise(80, 80) == pytest.approx(80)
    assert symmetrise(3, 100) == pytest.approx(66.7, abs=0.1)
    assert dc_average([(0.99, 100), (0.60, 100)]) == pytest.approx(0.795)


@pytest.mark.parametrize("pfh, level", [
    (9.99e-8, "e"), (1e-7, "d"), (9.99e-7, "d"), (1e-6, "c"),
    (3e-6, "b"), (1e-5, "a"), (1e-4, None)])
def test_pl_boundaries(pfh, level):
    assert pl_from_pfh(pfh) == level


def test_lowest_subsystem_limits_the_result():
    chain = [encapsulated("x", "3", "d", 1e-9, ""), encapsulated("y", "4", "e", 1e-9, "")]
    assert combine(chain)[1] == "d"


@pytest.mark.parametrize("change", [
    {"ccf": 60}, {"dc": 0.90}, {"mttfd": 20}, {"category": "2"}])
def test_category_4_rejects_weak_data(change):
    data = {"category": "4", "mttfd": 100, "dc": 0.99, "ccf": 65, "test_interval_hours": 1}
    two_channel("valid", **data)
    with pytest.raises(ValueError):
        two_channel("invalid", **(data | change))


def test_category_3_caps_mttfd_at_100_years():
    assert MUTING_SENSORS.mttfd == 690
    assert MUTING_SENSORS.pfh == pfh_two_channel(100, 0.90, 1)


def test_every_function_reaches_its_plr():
    assert len(results()) == len(SAFETY_FUNCTIONS) == 10
    for key, _, required, _, level in results():
        assert level >= required, key


def test_no_part_wears_out_before_the_mission_time():
    assert min(replacement_years().values()) > MISSION_TIME_YEARS


def test_calculation_document_is_current():
    with open("docs/03-pl-calculation.md", encoding="utf-8") as f:
        text = f.read()
    for table in report().split("\n\n"):
        assert table in text
