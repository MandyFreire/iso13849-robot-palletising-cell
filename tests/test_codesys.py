"""Checks of the CODESYS sources: same behaviour as the reference model."""

import random
import xml.etree.ElementTree as ET

import pytest

from safety_logic.controller import Controller, Inputs
from tools.build_plcopen import NAMESPACE, OUTPUT, build
from tools.st import UNITS, compile_units, load

DT = 0.05


@pytest.fixture(scope="module")
def units():
    return compile_units()


def test_plc_test_program_passes(units):
    program = units["PRG_Tests"]()
    program()
    failures = [text for text in program.fbCheck.asFailures.values() if text]
    assert failures == [] and program.iFailed == 0
    assert program.xDone and program.xAllPassed and program.iPassed == load("PRG_Tests").body.count("fbCheck(")


def test_plc_test_program_detects_a_defect(units, monkeypatch):
    original = units["FB_TwoChannel"]._run

    def ignore_channel_b(self):
        self.xChannelB = self.xChannelA
        original(self)

    monkeypatch.setattr(units["FB_TwoChannel"], "_run", ignore_channel_b)
    program = units["PRG_Tests"]()
    program()
    assert program.iFailed > 0 and not program.xAllPassed


@pytest.mark.parametrize("seed", range(4))
def test_structured_text_equals_the_reference_model(units, seed):
    """Both versions get the same random inputs and must agree in every scan."""
    rng = random.Random(seed)
    model, plc = Controller(), units["FB_SafetyCell"]()
    pairs = dict.fromkeys(("door", "curtain", "estop"), (True, True))
    reset, feedback = (False, True), True
    bits = dict.fromkeys(("muting_1", "muting_2", "start", "override"), False)
    automatic, seen = True, dict.fromkeys(("robot", "contactors", "muting", "fault"), 0)
    pallet = [("muting_1", True), ("muting_2", True), ("curtain", (False, False)),
              ("muting_1", False), ("muting_2", False), ("curtain", (True, True))]
    recover = [("door", (False, False)), ("curtain", (False, False)), ("estop", (False, False)),
               ("door", (True, True)), ("curtain", (True, True)), ("estop", (True, True)),
               ("muting_1", False), ("muting_2", False), ("override", False),
               ("automatic", True), ("reset", (False, True)), ("reset", (True, False)),
               ("reset", (False, True)), ("start", False), ("start", True)]
    queue = []                                   # normal operation, disturbed at random
    for _ in range(30_000):
        if not queue and rng.random() < 0.1:
            queue = list(rng.choice([pallet, pallet, recover]))
        change = None
        if queue and rng.random() < 0.2:
            change = queue.pop(0)
        elif rng.random() < 0.01:
            name = rng.choice([*pairs, *bits, "reset", "automatic"])
            values = [True, False]
            if name in pairs or name == "reset":
                values = [(a, b) for a in values for b in values]
            change = name, rng.choice(values)
        if change:
            name, value = change
            if name in pairs:
                pairs[name] = value
            elif name in bits:
                bits[name] = value
            elif name == "reset":
                reset = value
            else:
                automatic = value
        expected = model.step(Inputs(**pairs, **bits, reset=reset, automatic=automatic,
                                     feedback=feedback), DT)
        plc(xDoorA=pairs["door"][0], xDoorB=pairs["door"][1],
            xCurtainA=pairs["curtain"][0], xCurtainB=pairs["curtain"][1],
            xEstopA=pairs["estop"][0], xEstopB=pairs["estop"][1],
            xMuting1=bits["muting_1"], xMuting2=bits["muting_2"],
            xResetNO=reset[0], xResetNC=reset[1], xStart=bits["start"],
            xOverride=bits["override"], xAutomatic=automatic, xFeedback=feedback, lrCycle=DT)
        assert (plc.xRobotEnable, plc.xRobotEstopOk, plc.xContactors, plc.xMuting, plc.xFault) \
            == (expected.robot_protective_stop_ok, expected.robot_estop_ok,
                expected.contactors, expected.muting, bool(model.faults))
        feedback = not plc.xContactors and rng.random() > 0.002
        for key, value in zip(seen, (plc.xRobotEnable, plc.xContactors, plc.xMuting, plc.xFault)):
            seen[key] += value
    assert min(seen.values()) > 300, seen


def test_import_file_is_current():
    assert OUTPUT.read_text(encoding="utf-8") == build()


def test_import_file_contains_the_sources():
    root = ET.parse(OUTPUT).getroot()
    pous = {p.get("name"): p for p in root.iter(f"{{{NAMESPACE}}}pou")}
    assert list(pous) == list(UNITS)
    for name, pou in pous.items():
        body = pou.find(f"{{{NAMESPACE}}}body/{{{NAMESPACE}}}ST")[0]
        assert body.text == load(name).body
