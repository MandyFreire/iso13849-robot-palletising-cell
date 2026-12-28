# 3. Performance level calculation

Every safety function reaches its required PL d. The robot controller sets the limit: it accounts for at least 74% of the PFH in every robot stop, and its declared PL d caps the result.

These values come from the Python tool in this repository. SISTEMA 3.0.5 gives the same PL for every function, and a PFH within 4% ([Section 5](05-sistema-guide.md)).

## Results

| ID | Function | PLr | PFH (1/h) | PL | Largest contributor |
| --- | --- | --- | --- | --- | --- |
| SF1a | Door open stops the robot | d | 1.93e-07 | d | OmniCore V250XT protective stop (97%) |
| SF1b | Door open stops the conveyors | d | 6.19e-09 | e | CPU 1512SP F-1 PN with PROFIsafe (32%) |
| SF2a | Light curtain stops the robot | d | 2.53e-07 | d | OmniCore V250XT protective stop (74%) |
| SF2b | Light curtain stops the conveyors | d | 6.60e-08 | e | Muting sensors 2 x WLA16P (68%) |
| SF3a | Emergency stop of the robot | d | 1.94e-07 | d | OmniCore V250XT emergency stop input (97%) |
| SF3b | Emergency stop of the conveyors | d | 6.83e-09 | e | CPU 1512SP F-1 PN with PROFIsafe (29%) |
| SF4a | Enabling device stops the robot | d | 1.88e-07 | d | OmniCore V250XT enabling device (100%) |
| SF4b | Reduced speed limit of the robot | d | 1.88e-07 | d | OmniCore V250XT tool speed supervision (100%) |
| SF5a | Restart prevention of the robot | d | 2.38e-07 | d | OmniCore V250XT protective stop (79%) |
| SF5b | Restart prevention of the conveyors | d | 5.07e-08 | e | Reset button, NO and NC contacts (88%) |

PFH is the average frequency of a dangerous failure per hour. PL d covers 1e-07 up to 1e-06, and PL e is below 1e-07.

## Subsystems

| Subsystem | Category | MTTFD per channel (y) | DC | PFH (1/h) | PL |
| --- | --- | --- | --- | --- | --- |
| Door switch 3SE6315 | 4 | declared | declared | 2.70e-10 | e |
| F-DI 8x24VDC HF | 4 | declared | declared | 1.00e-09 | e |
| CPU 1512SP F-1 PN with PROFIsafe | 4 | declared | declared | 2.00e-09 | e |
| F-DQ 8x24VDC/0.5A PP HF | 4 | declared | declared | 2.00e-09 | e |
| OmniCore V250XT protective stop | 3 | declared | declared | 1.88e-07 | d |
| Contactors 2 x 3RT2 in series | 4 | 3425 | 99% | 9.17e-10 | e |
| Light curtain deTec4 | 4 | declared | declared | 1.53e-08 | e |
| Muting sensors 2 x WLA16P | 3 | 690 | 90% | 4.48e-08 | e |
| Emergency stop 3SU1, 2 NC contacts | 4 | 96154 | 99% | 9.17e-10 | e |
| OmniCore V250XT emergency stop input | 3 | declared | declared | 1.88e-07 | d |
| OmniCore V250XT enabling device | 3 | declared | declared | 1.88e-07 | d |
| OmniCore V250XT tool speed supervision | 3 | declared | declared | 1.88e-07 | d |
| Reset button, NO and NC contacts | 3 | 400 | 90% | 4.48e-08 | e |

"Declared" means the manufacturer gives the PFH and PL for the whole device. The others were calculated from these inputs:

| Subsystem | Data | Cycles per year | DC basis | CCF |
| --- | --- | --- | --- | --- |
| Muting sensors | MTTFD 690 years | not cycle-based | 90%: sequence, time limits and comparison of both sensors | 75 |
| Emergency stop | B10 100,000, 20% dangerous | 52 | 99%: two-channel comparison and short-circuit test in the F-DI | 70 |
| Reset button | B10D 100,000, assumed | 2,500 | 90%: NO and NC contacts compared | 70 |
| Contactors | B10 1,000,000, 73% dangerous | 4,000 | 99%: mirror contacts read back | 75 |

Category 3 uses at most 100 years of MTTFD per channel, and category 4 at most 2,500 years.

**CCF score.** At least 65 points are needed.

| Measure | Points | Muting sensors | Emergency stop | Reset button | Contactors |
| --- | --- | --- | --- | --- | --- |
| Separate signal paths | 15 | 15 | 15 | 15 | 15 |
| Overvoltage and overcurrent protection | 15 | 15 | 15 | 15 | 15 |
| Well-tried components | 5 | 5 | 0 | 0 | 5 |
| Failure analysis considered in the design | 5 | 5 | 5 | 5 | 5 |
| Protection against contamination and EMC | 25 | 25 | 25 | 25 | 25 |
| Temperature, shock, vibration and humidity | 10 | 10 | 10 | 10 | 10 |
| **Total** | | **75** | **70** | **70** | **75** |

These points are design intentions and must be confirmed on the built cell.

## Replacement interval

No wearing part has to be replaced before the 20-year mission time.

| Wearing component | T10D (years) |
| --- | --- |
| Emergency stop button | 9615 |
| Reset button | 40 |
| Contactors | 342 |

## Method and its accuracy

PFH of the two-channel subsystems uses the closed-form equation of IEC 62061 for two channels with diagnostics, with a common cause factor of 2%. ISO 13849-1 and SISTEMA use table values from Markov models instead. The equation agrees with published values within 5% and is slightly higher in each case:

| Case | MTTFD (y) | Published | This tool | Difference |
| --- | --- | --- | --- | --- |
| Emergency stop, category 4, DC 99%, [Siemens](https://cache.industry.siemens.com/dl/files/024/21064024/att_1131467/v2/21064024_E-Stop_SIL3_1500F_DOC_V7_0_1_en.pdf) | 2,500 | 9.06e-10 | 9.17e-10 | +1.2% |
| Contactors, category 4, DC 99%, [Siemens](https://cache.industry.siemens.com/dl/files/024/21064024/att_1131467/v2/21064024_E-Stop_SIL3_1500F_DOC_V7_0_1_en.pdf) | 1,564 | 1.45e-09 | 1.47e-09 | +1.3% |
| Category 3, DC 90%, [GT Engineering](https://www.gt-engineering.it/en/pubblications/in-depth-articles-tuttomisure/pt-11-functional-safety-in-high-demand-categories-3-and-4-according-to-iso-13849-1/) | 100 | 4.29e-08 | 4.48e-08 | +4.3% |
| Category 4, DC 99%, [Omron](https://assets.omron.eu/downloads/latest/catalogue/en/y221_safety_solution_advanced_guide_en.pdf?v=1) | 100 | 2.47e-08 | 2.50e-08 | +1.3% |

## Data sources

| Component | Source |
| --- | --- |
| Door switch, CPU | [Overview of Siemens safety values](https://sf-ag.com/bibliothek/siemens-produkts-iso-13849-1-and-iec-62061/) |
| F-DI 6ES7136-6BA01-0CA0 | [Data sheet](https://dattech.com.vn/wp-content/uploads/2023/04/6ES71366BA010CA0_datasheet_en.pdf), upper limit used |
| F-DQ 6ES7136-6DC00-0CA0 | [Data sheet](https://www.mouser.lt/datasheet/3/5917/9/6ES71366DC000CA0_datasheet_en.pdf), upper limit used |
| Emergency stop, contactors | [Siemens application example](https://cache.industry.siemens.com/dl/files/024/21064024/att_1131467/v2/21064024_E-Stop_SIL3_1500F_DOC_V7_0_1_en.pdf) |
| Light curtain | [SICK deTec4 data sheet](https://www.sick.com/media/pdf/5/95/895/dataSheet_C4P-PA09031S002_1116163_en.pdf) |
| Muting sensors | [SICK WLA16P data sheet](https://www.sick.com/media/pdf/9/59/759/dataSheet_WLA16P-2486A100A00_1125598_en.pdf) |
| Robot controller | [ABB OmniCore V250XT product manual, section 2.3](https://library.e.abb.com/public/28a8dc1e4db24112b6cf15440f61ce0b/3HAC073447%20PM%20OmniCore%20V250XT-en.pdf) |

## Points to confirm

- **Reset button:** no manufacturer value was found, so B10D 100,000 is an assumption.
- **PLC to robot interface:** the F-DQ must be electrically compatible with the robot's safety inputs. Coupling relays, if needed, are one more subsystem.
- **ABB values:** the manual lists them for the controller. ABB must confirm that they apply to the IRB 460.
- **Pendant emergency stop:** the calculation covers the three buttons on the cell. The path from the pendant to the conveyors is not calculated.
- **Component versions:** order numbers must be checked against current manufacturer data before purchase.
