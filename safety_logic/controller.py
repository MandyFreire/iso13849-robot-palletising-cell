"""Safety logic of the palletising cell, evaluated once per scan.

This is a reference model for checking the specification. It is not PLC code and
does not run on a safety controller.
"""

from dataclasses import dataclass, field

DISCREPANCY_S = 0.5       # two channels may disagree this long
FEEDBACK_S = 0.3          # contactors must follow the command within this time
RESET_MIN_S = 0.1         # shorter presses are contact bounce
RESET_MAX_S = 3.0         # longer presses are a stuck or taped button
MUTING_GAP_MIN_S = 0.2    # both sensors at once is not a pallet
MUTING_GAP_MAX_S = 3.0
MUTING_TOTAL_S = 15.0
MUTING_TAIL_S = 4.0       # pallet tail between the first sensor and the curtain
OVERRIDE_MAX_S = 10.0


@dataclass
class Inputs:
    """Healthy, idle cell in automatic mode. Pairs are the two channels."""
    door: tuple = (True, True)
    curtain: tuple = (True, True)
    estop: tuple = (True, True)
    muting_1: bool = False
    muting_2: bool = False
    reset: tuple = (False, True)     # NO contact, NC contact
    start: bool = False
    override: bool = False
    automatic: bool = True
    feedback: bool = True            # closed only when both contactors are open


@dataclass
class Outputs:
    robot_protective_stop_ok: bool = False
    robot_estop_ok: bool = False
    contactors: bool = False
    muting: bool = False


@dataclass
class Controller:
    ready: bool = False
    running: bool = False
    faults: set = field(default_factory=set)
    muting: bool = False
    _timers: dict = field(default_factory=dict)
    _previous: Inputs = field(default_factory=Inputs)
    _gap: float | None = None
    _pallet_seen: bool = False
    _contactors: bool = False

    def _held(self, name, condition, dt):
        """Seconds for which a condition has been true without a break."""
        self._timers[name] = self._timers.get(name, 0.0) + dt if condition else 0.0
        return self._timers[name]

    def _pair(self, name, channels, dt):
        """True when both channels are on. Disagreement latches a fault."""
        if self._held(name, channels[0] != channels[1], dt) > DISCREPANCY_S:
            self.faults.add(name)
        elif not any(channels):
            self.faults.discard(name)   # both channels proved that they can open
        return all(channels) and name not in self.faults

    def _reset_released(self, contacts, dt):
        """True on the scan in which a valid press ends."""
        normally_open, normally_closed = contacts
        if self._held("reset", normally_open == normally_closed, dt) > DISCREPANCY_S:
            self.faults.add("reset")
        elif (normally_open, normally_closed) == (False, True):
            self.faults.discard("reset")
        before = self._timers.get("press", 0.0)
        self._held("press", (normally_open, normally_closed) == (True, False), dt)
        released = (normally_open, normally_closed) == (False, True)
        if released:
            self._timers["armed"], armed = 0.0, max(before, self._timers.get("armed", 0.0))
            return RESET_MIN_S <= armed <= RESET_MAX_S and "reset" not in self.faults
        self._timers["armed"] = max(before, self._timers.get("armed", 0.0),
                                    self._timers["press"])
        return False

    def _update_muting(self, i, curtain_clear, dt):
        rising_1 = i.muting_1 and not self._previous.muting_1
        rising_2 = i.muting_2 and not self._previous.muting_2
        if rising_1:
            self._gap = 0.0 if not i.muting_2 and curtain_clear else None
        elif self._gap is not None:
            self._gap += dt
        if not i.muting_1:
            self._gap = None

        if not self.muting:
            valid = (rising_2 and i.muting_1 and curtain_clear and self._contactors
                     and self._gap is not None
                     and MUTING_GAP_MIN_S <= self._gap <= MUTING_GAP_MAX_S)
            self.muting, self._pallet_seen = valid, False
            self._held("muting", False, dt)
            self._held("tail", False, dt)
            return

        self._pallet_seen |= not curtain_clear
        total = self._held("muting", True, dt)
        tail = self._held("tail", not i.muting_1, dt)
        pallet_gone = self._pallet_seen and curtain_clear
        never_came = not self._pallet_seen and not (i.muting_1 or i.muting_2)
        if (pallet_gone or never_came or not self._contactors
                or total > MUTING_TOTAL_S or tail > MUTING_TAIL_S):
            self.muting = False

    def step(self, i, dt=0.05):
        door = self._pair("door", i.door, dt)
        estop = self._pair("estop", i.estop, dt)
        curtain = self._pair("curtain", i.curtain, dt)
        self._update_muting(i, curtain, dt)

        # Feedback is compared with the command of the previous scan.
        if self._held("feedback", i.feedback == self._contactors, dt) > FEEDBACK_S:
            self.faults.add("feedback")
        elif i.feedback != self._contactors and not self._contactors:
            self.faults.discard("feedback")

        released = self._reset_released(i.reset, dt)   # may add a fault, so before "safe"
        safe = door and estop and (curtain or self.muting) and not self.faults
        if not safe:
            self.ready = False
        elif released and curtain and i.feedback and not self.ready:
            self.ready = True

        start_pressed = i.start and not self._previous.start
        if not self.ready or not i.automatic:
            self.running = False
        elif start_pressed and not released:
            self.running = True

        # Override moves a stranded pallet out. The robot stays stopped.
        blocked = not curtain or i.muting_1 or i.muting_2
        held = self._held("override", i.override, dt)
        override = (i.override and held <= OVERRIDE_MAX_S and blocked and door and estop
                    and i.automatic and not self.faults and not self.ready)

        self._contactors = self.running or override
        self._previous = i
        return Outputs(self.ready, estop, self._contactors, self.muting)
