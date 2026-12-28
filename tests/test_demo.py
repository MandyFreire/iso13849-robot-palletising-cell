"""The automatic demonstration and the screen that shows it."""

import itertools
import json
import re

import pytest

from tools import build_layout
from tools.st import compile_units


@pytest.fixture(scope="module")
def recording():
    """(title, caption, state) of every 20 ms scan of the demonstration."""
    now = [0]
    program = compile_units(lambda: now[0])["PLC_PRG"]()
    program()
    program.xDemo = True
    rows = []
    while not program.fbDemo.xDone:
        now[0] += 20
        assert now[0] < 90_000, f"stuck in step {program.fbDemo.iStep}"
        program()
        rows.append((program.fbDemo.sTitle, program.fbDemo.sCaption, {
            "robot": program.xRobotEnable, "conveyors": program.xConveyors,
            "muting": program.fbCell.xMuting, "fault": program.fbCell.xFault,
            "pallet": program.fbProcess.iPalletOffset}))
    return rows


@pytest.mark.parametrize("caption, robot, conveyors, fault", [
    ("Reset enables the robot, but nothing moves yet.", True, False, False),
    ("Two sensors recognise the pallet. It may pass the light curtain without a stop.",
     True, True, False),
    ("Opening the door stops the robot and the conveyors.", False, False, False),
    ("Closing the door does not restart the cell.", False, False, False),
    ("A person is not a pallet. Without muting, everything stops.", False, False, False),
    ("The cell stays stopped after the person has left.", False, False, False),
    ("The cell is running again.", True, True, False),
    ("The emergency stop overrides every other function.", False, False, False),
    ("Releasing the button does not restart the cell.", False, False, False),
    ("The contactor feedback shows the fault.", False, False, True),
    ("Reset is refused until the contactor is replaced.", False, False, True),
])
def test_captions_are_true(recording, caption, robot, conveyors, fault):
    states = [state for _, text, state in recording if text == caption]
    assert states, "caption not shown"
    for state in states[2:]:             # the first scans still show the change itself
        assert (state["robot"], state["conveyors"], state["fault"]) == (robot, conveyors, fault)


def test_every_caption_can_be_read(recording):
    shown = [(text, len(list(scans))) for text, scans in
             itertools.groupby(text for _, text, _ in recording)]
    assert {text: scans * 0.02 for text, scans in shown if scans * 0.02 < 2.45} == {}


def test_a_pallet_leaves_under_muting(recording):
    crossing = [s for _, _, s in recording if 152 <= s["pallet"] <= 238]
    assert crossing and all(s["muting"] and s["conveyors"] for s in crossing)


def test_screen_is_current_and_uses_existing_variables():
    text = build_layout.OUTPUT.read_text(encoding="utf-8")
    assert text == build_layout.build()
    program = compile_units()["PLC_PRG"]()
    screen = json.loads(text)
    for element in screen["elements"]:
        for key in ("alarm", "hidden", "move_x", "move_y", "rotate", "text_variable",
                    "tap", "toggle"):
            value = program
            for part in element.get(key, "").split(".") if key in element else ():
                name, index = re.fullmatch(r"(\w+)(?:\[(\d+)\])?", part).groups()
                value = getattr(value, name)
                value = value[int(index)] if index else value
