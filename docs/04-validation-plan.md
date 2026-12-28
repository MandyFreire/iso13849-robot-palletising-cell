# 4. Validation plan

The logic cases below pass on the reference model. **No test has been run on hardware**, because the cell has not been built. Validation is complete only when the hardware column is filled in.

ISO 13849-1:2023 [moved the validation requirements](https://publikationen.dguv.de/widgets/pdf/download/article/4755) from ISO 13849-2 into its Clause 10. ISO 13849-2 is still used here for its fault lists.

## Validation by analysis

| ID | Check | Evidence | Status |
| --- | --- | --- | --- |
| A1 | Specification covers every hazard assigned to a safety function | [Section 1](01-risk-assessment.md), [Section 2](02-safety-requirements.md) | Needs independent review |
| A2 | PL of each function is at least PLr | [Section 3](03-pl-calculation.md) | Passes in the Python tool |
| A3 | Same result in SISTEMA | [Section 5](05-sistema-guide.md) | PL and PFH agree; EMI, category and PL confirmations open |
| A4 | PLr agrees with ISO 10218-2:2025 Annex C and EN 415-4:2025 | Standards text | Open |
| A5 | CCF points confirmed on drawings and installation | Electrical drawings | Open |
| A6 | PLC program reviewed against Section 2 | Program printout and signature | Open |

## Validation by testing

The model column refers to `tests/test_safety_logic.py`. The cases V01 to V11 and V13 to V20 also pass as a PLC program [in CODESYS simulation](06-codesys-simulation.md). For every hardware test, record the date, tester, instrument and result.

| ID | Function | Action | Expected result | Model | Hardware |
| --- | --- | --- | --- | --- | --- |
| V01 | SF1 | Open the door in automatic | Robot and conveyors stop | Pass | |
| V02 | SF1, SF5 | Close the door again | Nothing moves | Pass | |
| V03 | SF1, SF2, SF3 | Hold one input channel on, then off | Stop; reset refused until both channels open | Pass | |
| V04 | SF2 | Interrupt the light curtain with no pallet | Robot and conveyors stop | Pass | |
| V05 | SF2 | Let a pallet leave | No stop; muting ends when the pallet has passed | Pass | |
| V06 | SF2 | Interrupt the light curtain just after the pallet | Robot and conveyors stop | Pass | |
| V07 | SF2 | Trigger sensors together, reversed, singly or slowly | No muting | Pass | |
| V08 | SF2 | Hold sensor 1 on for 20 s, then trigger sensor 2 | No muting | Pass | |
| V09 | SF2 | Block a pallet in the light curtain; hold its tail | Stop at 15 s in total, or 4 s after sensor 1 clears | Pass | |
| V10 | SF3 | Press each emergency stop in turn, then release | Everything stops; release does not restart | Pass | |
| V11 | SF3 | Press the emergency stop during muting | Everything stops | Pass | |
| V12 | SF4 | Release and fully press the enabling switch; command more than 250 mm/s | Robot stops; speed stays limited | Not modelled | |
| V13 | SF4 | Select manual and press start | Conveyors stay stopped | Pass | |
| V14 | SF5 | Press and release reset | Enabled on release only; no movement | Pass | |
| V15 | SF5 | Tap reset, hold it for 5 s, or fail one contact | Reset ignored | Pass | |
| V16 | SF5 | Press reset with a safeguard open | Reset ignored | Pass | |
| V17 | SF5 | Hold start while resetting | No movement | Pass | |
| V18 | b parts | Simulate a welded contactor by blocking the feedback | Reset refused | Pass | |
| V19 | Override | Use override on a stranded pallet | Conveyors only, up to 10 s | Pass | |
| V20 | Override | Open the door, press emergency stop or block the feedback during override | Conveyors stop | Pass | |
| V21 | SF1, SF2, SF3 | 200,000 scans of random inputs | No movement with an open door or emergency stop | Pass | Model only |

## Tests that need the real cell

| ID | Test | Acceptance |
| --- | --- | --- |
| T1 | Measure the stopping time of the robot at full speed and load, at least 10 times | Longest value gives distances no greater than those installed |
| T2 | Short-circuit and cross-connect the wires of each two-channel input | Fault detected, safe state |
| T3 | Remove 24 V, mains and PROFINET while running | Safe state; no restart when they return |
| T4 | Walk beside a pallet during muting | A person does not fit in the gap |
| T5 | Test the light curtain with the 30 mm test rod across its whole field | Detected everywhere |
| T6 | Check the view from the reset position | No hidden area inside the fence |
| T7 | Try to defeat the door switch with a spare actuator | Not possible with ordinary means |

## Faults considered

| Fault | Detected by | Test |
| --- | --- | --- |
| Input contact or OSSD stuck on | Channel comparison | V03 |
| Cross-circuit between channels | F-DI test pulses or OSSD self-test | T2 |
| Contactor welded | Mirror contact feedback; second contactor still opens | V18 |
| Muting sensor stuck on | Sequence and time limits | V07, V08 |
| Reset button stuck | Release edge and 3 s limit | V15 |
| Loss of power or bus | Outputs switch off | T3 |

No fault exclusion is claimed. Two single mechanical parts still need a justification or a fault exclusion: the actuator shared by both contacts of each emergency stop button, and the mounting of the door switch and its actuator.

## Release

The cell may be released only when A1 to A6, V01 to V20 and T1 to T7 have passed and a person who did not design the system has signed the record. Any change to safety hardware, parameters or software requires the affected tests to be repeated.
