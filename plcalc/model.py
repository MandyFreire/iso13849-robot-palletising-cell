"""ISO 13849-1 quantities: MTTFD, DCavg, PFH and PL.

PFH of redundant subsystems (Category 3 and 4) is computed with the closed-form
equation for a two-channel subsystem with diagnostics (IEC 62061, architecture D)
and a common cause factor of 2 %. ISO 13849-1 gives the same quantity as a table
derived from Markov models. The equation was chosen because it is public, easy to
audit and reproduces published table values within 5 % (see tests/test_model.py).
"""

from dataclasses import dataclass
from math import inf

HOURS_PER_YEAR = 8760.0
MISSION_TIME_YEARS = 20.0
BETA = 0.02
MTTFD_CAP = {"3": 100.0, "4": 2500.0}
PL_LIMITS = (("e", 1e-7), ("d", 1e-6), ("c", 3e-6), ("b", 1e-5), ("a", 1e-4))
PL_ORDER = "abcde"
CCF_MINIMUM = 65


def b10d(b10, dangerous_fraction):
    """Cycles until 10 % of components have failed dangerously."""
    return b10 / dangerous_fraction


def mttfd_from_b10d(b10d_cycles, cycles_per_year):
    """MTTFD in years of a component that wears with use."""
    return b10d_cycles / (0.1 * cycles_per_year)


def t10d(b10d_cycles, cycles_per_year):
    """Years after which a wearing component must be replaced."""
    return b10d_cycles / cycles_per_year


def channel_mttfd(parts):
    """MTTFD of components in series, by the parts count method."""
    return 1.0 / sum(1.0 / m for m in parts)


def symmetrise(a, b):
    """Single MTTFD representing two different channels."""
    return 2.0 / 3.0 * (a + b - 1.0 / (1.0 / a + 1.0 / b))


def dc_average(parts):
    """Average diagnostic coverage from (dc, mttfd) pairs."""
    return sum(dc / m for dc, m in parts) / sum(1.0 / m for _, m in parts)


def pfh_two_channel(mttfd_years, dc, test_interval_hours):
    """PFH of a symmetrical two-channel subsystem with diagnostics."""
    rate = 1.0 / (mttfd_years * HOURS_PER_YEAR)
    mission = MISSION_TIME_YEARS * HOURS_PER_YEAR
    detected = rate**2 * dc * test_interval_hours
    undetected = rate**2 * (1.0 - dc) * mission
    return (1.0 - BETA) ** 2 * (detected + undetected) + BETA * rate


def pl_from_pfh(pfh):
    for level, limit in PL_LIMITS:
        if pfh < limit:
            return level
    return None


def lowest_pl(levels):
    return min(levels, key=PL_ORDER.index)


@dataclass(frozen=True)
class Subsystem:
    name: str
    category: str
    pfh: float
    pl: str
    mttfd: float = inf
    dc: float = 0.0
    source: str = ""


def encapsulated(name, category, pl, pfh, source):
    """Subsystem whose PFH and PL are declared by its manufacturer."""
    return Subsystem(name, category, pfh, pl, source=source)


def two_channel(name, category, mttfd, dc, ccf, test_interval_hours, source=""):
    """Subsystem designed for this cell. Rejects data the category does not allow."""
    if category not in MTTFD_CAP:
        raise ValueError(f"{name}: category {category} is not a two-channel category")
    if ccf < CCF_MINIMUM:
        raise ValueError(f"{name}: CCF score {ccf} is below {CCF_MINIMUM}")
    if dc < (0.99 if category == "4" else 0.60):
        raise ValueError(f"{name}: DC {dc:.0%} is too low for category {category}")
    if mttfd < (30.0 if category == "4" else 3.0):
        raise ValueError(f"{name}: MTTFD {mttfd:.0f} y is too low for category {category}")
    used = min(mttfd, MTTFD_CAP[category])
    pfh = pfh_two_channel(used, dc, test_interval_hours)
    return Subsystem(name, category, pfh, pl_from_pfh(pfh), mttfd, dc, source)


def combine(subsystems):
    """PFH and PL of subsystems in series.

    The PL is limited by the total PFH and by the lowest PL of any subsystem.
    """
    total = sum(s.pfh for s in subsystems)
    return total, lowest_pl([pl_from_pfh(total)] + [s.pl for s in subsystems])
