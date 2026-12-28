"""Test cases from docs/04-validation-plan.md, run on the reference model.

Test names start with the ID used in the plan.
"""

from dataclasses import replace

import pytest

from safety_logic.controller import Controller, Inputs

DT = 0.05
OPEN, CLOSED = (False, False), (True, True)


class Cell:
    """Controller plus contactors that follow the command one scan later."""

    def __init__(self):
        self.logic = Controller()
        self.inputs = Inputs()
        self.welded = False
        self.run(0.5)

    def run(self, seconds=DT, **changes):
        self.inputs = replace(self.inputs, **changes)
        for _ in range(max(1, round(seconds / DT))):
            self.out = self.logic.step(self.inputs, DT)
            self.inputs = replace(
                self.inputs, feedback=not self.out.contactors and not self.welded)
        return self.out

    def press_reset(self, seconds=0.5):
        self.run(seconds, reset=(True, False))
        return self.run(reset=(False, True))

    def press_start(self):
        self.run(start=True)
        return self.run(start=False)

    def start_up(self):
        self.press_reset()
        out = self.press_start()
        assert out.robot_protective_stop_ok and out.contactors
        return self

    def stopped(self):
        return not self.out.robot_protective_stop_ok and not self.out.contactors


@pytest.fixture
def cell():
    return Cell().start_up()


def test_v01_door_opening_stops_everything(cell):
    cell.run(door=OPEN)
    assert cell.stopped() and cell.out.robot_estop_ok


def test_v02_closing_the_door_does_not_restart(cell):
    cell.run(1, door=OPEN)
    cell.run(1, door=CLOSED)
    assert cell.stopped()


@pytest.mark.parametrize("name", ["door", "curtain", "estop"])
@pytest.mark.parametrize("stuck", [(True, False), (False, True)])
def test_v03_one_stuck_channel_stops_and_blocks_reset(cell, name, stuck):
    cell.run(**{name: stuck})
    assert cell.stopped()
    cell.run(1)
    cell.run(1, **{name: CLOSED})
    cell.press_reset()
    assert cell.stopped()
    cell.run(1, **{name: OPEN})       # both channels open: fault is gone
    cell.run(1, **{name: CLOSED})
    cell.start_up()


def test_v04_person_in_light_curtain_stops_everything(cell):
    cell.run(curtain=OPEN)
    assert cell.stopped()
    cell.run(1, curtain=CLOSED)
    assert cell.stopped()


def test_v05_pallet_leaves_without_a_stop(cell):
    assert not cell.run(1, muting_1=True).muting
    assert cell.run(0.5, muting_2=True).muting
    cell.run(5, curtain=OPEN)
    assert not cell.stopped()
    cell.run(1, muting_1=False)
    cell.run(1, muting_2=False)
    assert not cell.stopped()
    assert not cell.run(curtain=CLOSED).muting
    assert not cell.stopped()


def test_v06_person_behind_the_pallet_is_detected(cell):
    cell.run(1, muting_1=True)
    cell.run(0.5, muting_2=True)
    cell.run(5, curtain=OPEN)
    cell.run(0.5, muting_1=False, muting_2=False)
    cell.run(0.1, curtain=CLOSED)
    cell.run(curtain=OPEN)
    assert cell.stopped()


@pytest.mark.parametrize("sequence", [
    [{"muting_1": True, "muting_2": True}],                 # both at once
    [{"muting_2": True}, {"muting_1": True}],               # wrong order
    [{"muting_1": True}],                                   # one sensor only
    [{"muting_2": True}],
])
def test_v07_invalid_muting_sequence_is_refused(cell, sequence):
    for change in sequence:
        assert not cell.run(1, **change).muting
    cell.run(curtain=OPEN)
    assert cell.stopped()


def test_v07_slow_muting_sequence_is_refused(cell):
    cell.run(3.5, muting_1=True)
    assert not cell.run(0.5, muting_2=True).muting


def test_v07_sensors_almost_together_are_refused(cell):
    cell.run(0.1, muting_1=True)
    out = cell.run(muting_2=True)
    assert out.contactors and not out.muting


def test_v08_muting_sensor_stuck_on_does_not_mute_the_next_person(cell):
    cell.run(20, muting_1=True)
    assert not cell.run(1, muting_2=True).muting
    cell.run(curtain=OPEN)
    assert cell.stopped()


def test_v09_muting_ends_after_its_time_limit(cell):
    cell.run(1, muting_1=True)
    cell.run(1, muting_2=True)
    cell.run(12, curtain=OPEN)
    assert not cell.stopped()
    cell.run(4)
    assert cell.stopped()


def test_v09_muting_ends_when_the_tail_takes_too_long(cell):
    cell.run(1, muting_1=True)
    cell.run(1, muting_2=True)
    cell.run(1, curtain=OPEN)
    cell.run(3.5, muting_1=False)
    assert not cell.stopped()
    cell.run(1)
    assert cell.stopped()


def test_v10_emergency_stop_stops_everything(cell):
    cell.run(estop=OPEN)
    assert cell.stopped() and not cell.out.robot_estop_ok
    cell.run(1, estop=CLOSED)
    assert cell.stopped()


def test_v11_emergency_stop_works_during_muting(cell):
    cell.run(1, muting_1=True)
    cell.run(1, muting_2=True)
    cell.run(1, curtain=OPEN)
    cell.run(estop=OPEN)
    assert cell.stopped() and not cell.out.robot_estop_ok


def test_v13_manual_mode_keeps_conveyors_stopped(cell):
    cell.run(automatic=False)
    assert not cell.out.contactors
    cell.press_start()
    assert not cell.out.contactors
    cell.run(1, automatic=True)
    assert not cell.out.contactors


def test_v14_reset_acts_on_release_and_does_not_start():
    cell = Cell()
    assert not cell.run(1, reset=(True, False)).robot_protective_stop_ok
    out = cell.run(reset=(False, True))
    assert out.robot_protective_stop_ok and not out.contactors


@pytest.mark.parametrize("seconds", [0.05, 5])
def test_v15_bounce_or_stuck_reset_is_ignored(seconds):
    cell = Cell()
    cell.press_reset(seconds)
    assert cell.stopped()


def test_v15_single_reset_contact_is_ignored():
    cell = Cell()
    cell.run(1, reset=(True, True))
    cell.run(1, reset=(False, True))
    assert cell.stopped()


@pytest.mark.parametrize("name", ["door", "curtain", "estop"])
def test_v16_reset_is_refused_while_a_safeguard_is_open(name):
    cell = Cell()
    cell.run(1, **{name: OPEN})
    cell.press_reset()
    assert cell.stopped()
    cell.run(1, **{name: CLOSED})
    assert cell.stopped()


def test_v17_start_held_during_reset_does_not_start():
    cell = Cell()
    cell.run(0.5, start=True)
    cell.press_reset()
    assert not cell.run(1).contactors


def test_v17_start_pressed_as_reset_is_released_does_not_start():
    cell = Cell()
    cell.run(0.5, reset=(True, False))
    assert not cell.run(reset=(False, True), start=True).contactors
    assert not cell.run(1).contactors


def test_v18_welded_contactor_blocks_restart(cell):
    cell.welded = True
    cell.run(1, door=OPEN)
    cell.run(1, door=CLOSED)
    cell.press_reset()
    assert cell.stopped()
    cell.welded = False
    cell.run(1)
    cell.start_up()


def test_v19_override_moves_only_the_conveyors(cell):
    cell.run(1, muting_1=True, muting_2=True, curtain=OPEN)
    assert cell.stopped()
    out = cell.run(1, override=True)
    assert out.contactors and not out.robot_protective_stop_ok
    assert not cell.run(override=False).contactors
    assert not cell.run(11, override=True).contactors


def test_v18_quick_reset_with_a_welded_contactor_is_refused(cell):
    cell.welded = True
    cell.run(door=OPEN)
    cell.run(door=CLOSED)
    cell.press_reset(0.1)             # done before the feedback fault latches
    assert not cell.logic.faults and cell.stopped()


@pytest.mark.parametrize("name", ["door", "estop"])
def test_v20_override_does_not_bypass_other_functions(cell, name):
    cell.run(1, muting_1=True, curtain=OPEN)
    cell.run(1, override=True)
    assert not cell.run(**{name: OPEN}).contactors


def test_v20_override_is_refused_with_a_welded_contactor(cell):
    cell.welded = True
    cell.run(1, muting_1=True, curtain=OPEN)
    assert not cell.run(1, override=True).contactors


def test_v21_no_input_combination_runs_with_an_open_door_or_emergency_stop():
    """Random inputs for 200 000 scans: the two unconditional stops always win."""
    import random
    rng = random.Random(1)
    logic, seen_running = Controller(), 0
    inputs = Inputs()
    for _ in range(200_000):
        if rng.random() < 0.3:
            name = rng.choice(["door", "estop", "curtain", "muting_1", "muting_2",
                               "reset", "start", "override", "automatic"])
            if name in ("door", "estop", "curtain"):
                value = rng.choices([CLOSED, OPEN, (True, False)], [8, 2, 1])[0]
            elif name == "reset":
                value = rng.choice([(True, False), (False, True)])
            else:
                value = rng.random() < 0.5
            inputs = replace(inputs, **{name: value})
        out = logic.step(inputs, DT)
        inputs = replace(inputs, feedback=not out.contactors)
        moving = out.contactors or out.robot_protective_stop_ok
        seen_running += out.contactors
        if inputs.door != CLOSED or inputs.estop != CLOSED:
            assert not moving
        if inputs.curtain != CLOSED and not out.muting:
            assert not out.robot_protective_stop_ok
    assert seen_running > 100
