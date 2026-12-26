# 2. Safety requirements specification

This specification covers the five safety functions of the cell. It follows the content that ISO 13849-1:2023 asks for: trigger, reaction, PLr, response time, modes, interfaces, loss of energy, demand rate, priority and restart.

## Architecture

```mermaid
flowchart LR
  D[Door switch<br>3SE6315] --> I
  L[Light curtain<br>deTec4] --> I
  M[Muting sensors<br>2 x WLA16P] --> I
  E[Emergency stops<br>3SU1, 2 NC] --> I
  R[Reset button<br>NO + NC] --> I
  I[F-DI] --> C[CPU 1512SP F-1 PN] --> O[F-DQ]
  O -->|protective stop| A[OmniCore V250XT<br>robot]
  O -->|emergency stop| A
  O --> K[Contactors Q1 + Q2<br>conveyors, dispenser]
  K -.->|mirror contacts| I
  P[Teach pendant<br>enabling device] --> A
```

Every function except SF4 stops two hazards through different outputs. Part **a** stops the robot through its controller. Part **b** removes power from the conveyor and dispenser drives with two contactors in series.

The safety PLC is a Siemens ET 200SP because Siemens publishes the reliability data needed for the calculation. Another make can replace it if its data is entered in `plcalc/cell.py`.

## Requirements for all functions

| Item | Requirement |
| --- | --- |
| Safe state | Robot stopped by its controller, contactors Q1 and Q2 open |
| Loss of power or communication | Outputs switch off, which is the safe state |
| Two-channel inputs | Channels that disagree for more than 0.5 s latch a fault; both must then open before it clears |
| Contactor feedback | Must follow the command within 0.3 s, otherwise a fault latches and reset is refused |
| Priority | SF3 over all others; SF1 is never muted or overridden in automatic mode |
| Restart | Reset (SF5), then a separate start command |
| Mission time | 20 years |

## SF1: guard door interlock

| Item | Requirement |
| --- | --- |
| Trigger | Door opens |
| Reaction | a: robot protective stop, category 1. b: contactors open |
| PLr | d |
| Modes | Automatic: a and b. Manual: b only, because SF4 protects the technician from the robot |
| Demand | 2,000 per year |
| Response time | Up to 0.2 s before the robot starts to stop |
| Defeat | RFID-coded switch, fitted out of reach when the door is open. A family-coded version needs further measures against a spare actuator |

## SF2: pallet exit light curtain with muting

| Item | Requirement |
| --- | --- |
| Trigger | Light curtain interrupted while muting is not active |
| Reaction | a: robot protective stop, category 1. b: contactors open |
| PLr | d, muting included |
| Modes | Automatic |
| Demand | Under 1,000 per year; muting 30,000 per year |
| Response time | Up to 0.111 s before the robot starts to stop |

**Muting**

1. Both sensors sit inside the cell, so only a pallet that is leaving can start muting.
2. Sensor 1 then sensor 2 must switch 0.2 to 3 s apart, with the light curtain clear and the conveyor running.
3. Muting ends as soon as the pallet has cleared the light curtain.
4. It also ends after 15 s in total, or 4 s after sensor 1 clears, or when the conveyor stops.
5. The gap on each side of the pallet must be too narrow for a person. The light curtain cannot detect somebody walking beside a pallet.

**Override:** a hold-to-run button moves a stranded pallet out for up to 10 s. It works only with the door closed, no emergency stop, no fault, and an object in the light curtain or at the sensors. The robot stays stopped.

## SF3: emergency stop

| Item | Requirement |
| --- | --- |
| Trigger | Any of three buttons on the cell. The pendant button acts on the robot controller, which must also signal the PLC |
| Reaction | a: robot emergency stop, category 0. b: contactors open |
| PLr | d |
| Modes | All, including during muting and override |
| Demand | 52 per year, assumed as a weekly test |

## SF4: enabling device and reduced speed

| Item | Requirement |
| --- | --- |
| Trigger | a: three-position switch released or fully pressed. b: tool speed above 250 mm/s |
| Reaction | Robot stopped by its own controller |
| PLr | d |
| Modes | Manual reduced speed |
| Interfaces | Inside the robot controller. The PLC keeps the conveyors stopped in this mode |

## SF5: manual reset and restart prevention

| Item | Requirement |
| --- | --- |
| Trigger | Any stop by SF1, SF2 or SF3, and power-up |
| Reaction | Robot and contactors stay off until reset |
| PLr | d |
| Reset conditions | Door closed, light curtain clear, emergency stops released, contactor feedback correct |
| Reset signal | Acts when the button is released after 0.1 to 3 s. Longer or shorter presses are ignored |
| Position | Outside the fence, out of reach from inside, with a full view of the cell |
| Demand | 2,500 per year |

## Safety distances

The formula in ISO 13855:2024 is [S = K × T + D<sub>DS</sub> + Z](https://www.pilz.com/en-IE/support/law-standards-norms/iso-standards/efficiency-guards/en-iso-13855), with K = 1600 mm/s for walking.

| Safeguard | T | Supplement | Minimum distance to the robot's reach |
| --- | --- | --- | --- |
| Light curtain, 30 mm resolution | 0.011 + 0.100 + 0.600 = 0.711 s | 8 × (30 − 14) = 128 mm | 1,266 mm |
| Guard door | 0.100 + 0.100 + 0.600 = 0.800 s | 0 | 1,280 mm |

Only the light curtain response time (11 ms) comes from a data sheet. The door switch (100 ms), the PLC with its modules (100 ms) and the robot stop (600 ms) are assumptions. Z is taken as 0. The supplement of 8 × (d − 14) comes from the 2010 edition and must be checked against the 2024 text. The robot stopping time must be measured on the real cell. If the door cannot be this far away, guard locking has to be added as a further safety function.
