# 5. Check in SISTEMA

All ten calculated chains reach PL d or better in SISTEMA 3.0.5, with the same PL as the Python tool. The PFH differs by less than 4%.

[SISTEMA](https://www.dguv.de/ifa/praxishilfen/practical-solutions-machine-safety/software-sistema/) is the free calculation tool from IFA. Version 3.x follows ISO 13849-1:2023 and runs on Windows.

- [SISTEMA project file](../sistema/robot-palletising-cell.ssm)
- [Report, 118 pages](../sistema/robot-palletising-cell.pdf)

## Open points in the SISTEMA project

SISTEMA marks the project **red**. The PFH and PL values are calculated, but the project lacks confirmations that only a built cell can give:

- No EMI compliance route is selected for any function.
- The category and PL requirements of the muting sensors, emergency stop, reset button and contactors are not ticked.

They were left open on purpose, because nobody has verified them. The qualitative aspects are set to "n/a" and also need an assessment on a real cell.

## How the project was built

The project file was generated from the values below and then opened, calculated and saved by SISTEMA. Its result fields held impossible values before that, so the results shown can only come from SISTEMA.

## Subsystems

| Code | Subsystem | Values |
| --- | --- | --- |
| DS | Door switch 3SE6315 | PFH 2.70e-10, PL e, category 4 |
| LC | Light curtain deTec4 | PFH 1.53e-08, PL e, category 4 |
| IN | F-DI 8x24VDC HF | PFH 1.00e-09, PL e, category 4 |
| CPU | CPU 1512SP F-1 PN | PFH 2.00e-09, PL e, category 4 |
| OUT | F-DQ 8x24VDC/0.5A PP HF | PFH 2.00e-09, PL e, category 4 |
| ROB | OmniCore V250XT | PFH 1.88e-07, PL d, category 3 |
| MUT | Muting sensors | Category 3, two channels, MTTFD 690 years, DC 90%, CCF 75 |
| ES | Emergency stop | Category 4, two channels, B10D 500,000, 52 cycles per year, DC 99%, CCF 70 |
| RST | Reset button | Category 3, two channels, B10D 100,000, 2,500 cycles per year, DC 90%, CCF 70 |
| KM | Contactors | Category 4, two channels, B10D 1,369,863, 4,000 cycles per year, DC 99%, CCF 75 |

Category 4 uses the MTTFD limit of 2,500 years, which is the default in SISTEMA.

## Results

| Function | Subsystems | PFH, Python | PFH, SISTEMA | PL, both |
| --- | --- | --- | --- | --- |
| SF1a | DS + IN + CPU + OUT + ROB | 1.93e-07 | 1.94e-07 | d |
| SF1b | DS + IN + CPU + OUT + KM | 6.19e-09 | 6.18e-09 | e |
| SF2a | LC + MUT + IN + CPU + OUT + ROB | 2.53e-07 | 2.52e-07 | d |
| SF2b | LC + MUT + IN + CPU + OUT + KM | 6.60e-08 | 6.41e-08 | e |
| SF3a | ES + IN + CPU + OUT + ROB | 1.94e-07 | 1.94e-07 | d |
| SF3b | ES + IN + CPU + OUT + KM | 6.83e-09 | 6.82e-09 | e |
| SF4a | ROB | 1.88e-07 | 1.88e-07 | d |
| SF4b | ROB | 1.88e-07 | 1.88e-07 | d |
| SF5a | RST + IN + CPU + OUT + ROB | 2.38e-07 | 2.36e-07 | d |
| SF5b | RST + IN + CPU + OUT + KM | 5.07e-08 | 4.88e-08 | e |

| Calculated subsystem | PFH, Python | PFH, SISTEMA |
| --- | --- | --- |
| Muting sensors | 4.48e-08 | 4.29e-08 |
| Emergency stop | 9.17e-10 | 9.06e-10 |
| Reset button | 4.48e-08 | 4.29e-08 |
| Contactors | 9.17e-10 | 9.06e-10 |

The Python values are slightly higher because they use an equation, while SISTEMA uses the table values of the standard.
