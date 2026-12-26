# 1. Cell description and risk assessment

The cell needs five safety functions, all with a required performance level of PLr d.

The cell is a fictional example. Its dimensions, rates and masses are design assumptions, and this is not a conformity assessment of a real machine. Transport, installation and decommissioning are out of scope.

## Cell

A robot picks cartons from an infeed conveyor and stacks them on a pallet inside a fenced area. Full pallets leave through the only opening large enough to walk through.

![Plan view of the cell](layout.svg)

| Parameter | Design assumption |
| --- | --- |
| Robot | ABB IRB 460, 4 axes, 2.4 m reach, OmniCore V250XT controller, vacuum gripper |
| Carton | 400 × 300 × 250 mm, up to 15 kg |
| Rate | 8 cartons per minute, 64 per pallet, so one pallet every 8 minutes |
| Operation | 2 shifts of 8 hours, 250 days per year |
| Door openings | 4 per shift, 2,000 per year |
| Pallets through the exit | 120 per day, 30,000 per year |
| Pallet collection | At the far end of a 3-pallet buffer, away from the light curtain |

**Operating modes**

- **Automatic:** full speed, door closed, light curtain active, nobody inside.
- **Manual reduced speed:** up to 250 mm/s with the enabling device held, for teaching and recovery. The robot is protected by SF4. The conveyors and dispenser stay stopped.

The mode is selected at the robot controller, outside the fence.

**People**

- **Operator:** loads pallets into the dispenser with the cell stopped, clears jams and resets the cell.
- **Pallet truck driver:** collects pallets from the buffer and has no task inside the fence.
- **Maintenance technician:** teaches positions, repairs and tests; trained on the robot.

**Foreseeable misuse:** walking in beside a pallet during muting, defeating the door switch, and resetting without checking that the cell is empty.

## Risks

S, F and P are rated before any safety function acts.

| ID | Task and hazard | S | F | P | Risk graph | Risk reduction |
| --- | --- | --- | --- | --- | --- | --- |
| H1 | Operator opens the door to clear a jam while the robot runs: impact, crushing | S2 | F1 | P2 | d | Perimeter fence, SF1 |
| H2 | Person walks in through the pallet exit: impact, crushing | S2 | F1 | P2 | d | Light curtain, SF2 |
| H3 | Cell is restarted while someone is still inside: impact, crushing | S2 | F1 | P2 | d | Reset outside the fence with a full view, SF5 |
| H4 | Technician teaches positions inside the fence: impact, crushing | S2 | F1 | P1 | c | Reduced speed and enabling device, SF4 |
| H5 | Hand caught in conveyor or dispenser drives during jam clearing | S2 | F1 | P1 | c | Fixed guards on drives; SF1 stops them too |
| H6 | Arm reaches the robot through the carton infeed opening | S2 | F1 | P2 | d | Infeed tunnel sized so the hazard is out of reach |
| H7 | Carton is thrown or dropped on vacuum loss | S2 | F1 | P2 | d | Fence rated to contain the carton, vacuum reservoir and check valve |
| H8 | Contact with live parts or stored energy during maintenance | S2 | F1 | P2 | d | Lockable isolators, pressure release, lockout procedure |

H6, H7 and H8 are reduced by design and guarding, so they do not lead to a safety function.

**How the parameters were chosen**

- **S2** throughout: the robot, its load and the drives can cause irreversible injury or death.
- **F1:** 4 door openings per shift of about 3 minutes each is 12 minutes in 480, or 2.5% of operating time. The [limits for F1](https://www.safeli.ch/en/blog/iso-13849-1-performance-level/) are 1/20 of operating time and one exposure every 15 minutes.
- **P2** in automatic mode: the robot moves too fast for a person to avoid reliably.
- **P1** in teaching: the technician is trained, watches the robot and works at no more than 250 mm/s.

## Safety functions

| ID | Safety function | PLr | Basis |
| --- | --- | --- | --- |
| SF1 | Guard door interlock | d | Risk graph, H1 |
| SF2 | Pallet exit light curtain with muting | d | Risk graph, H2 |
| SF3 | Emergency stop | d | Raised from c |
| SF4 | Enabling device and reduced speed in manual mode | d | Raised from c |
| SF5 | Manual reset and restart prevention | d | Risk graph, H3 |

- **SF3** is a complementary measure and does not replace the others. ISO 13850 asks for at least PL c. The target is d because the emergency stop shares its logic and outputs with SF1 and SF2.
- **SF4** gets c from the risk graph. The target is d, in line with the PL d baseline of the 2011 edition of ISO 10218.
