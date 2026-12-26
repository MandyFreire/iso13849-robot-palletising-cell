# 5. Entering the project in SISTEMA

[SISTEMA](https://www.dguv.de/ifa/praxishilfen/practical-solutions-machine-safety/software-sistema/) is the free calculation tool from IFA. It runs on Windows, and version 3.x follows ISO 13849-1:2023. **This entry has not been done yet**, so the last column of the results table is empty.

1. Create a project named "Robot palletising cell" and select ISO 13849-1:2023.
2. Create the ten safety functions below and set PLr to d for each.
3. Add the subsystems of each function in the order shown.
4. Compare the PFH with the expected value. A difference of about 5% in the calculated subsystems is normal, because SISTEMA uses table values.
5. Export the report as PDF and save it in this folder with the project file.

## Subsystems

| Code | Subsystem | How to enter it |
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

For category 4, enable the MTTFD limit of 2,500 years.

## Expected results

| Function | Subsystems | Expected PFH | Expected PL | SISTEMA |
| --- | --- | --- | --- | --- |
| SF1a | DS + IN + CPU + OUT + ROB | 1.93e-07 | d | |
| SF1b | DS + IN + CPU + OUT + KM | 6.19e-09 | e | |
| SF2a | LC + MUT + IN + CPU + OUT + ROB | 2.53e-07 | d | |
| SF2b | LC + MUT + IN + CPU + OUT + KM | 6.60e-08 | e | |
| SF3a | ES + IN + CPU + OUT + ROB | 1.94e-07 | d | |
| SF3b | ES + IN + CPU + OUT + KM | 6.83e-09 | e | |
| SF4a | ROB | 1.88e-07 | d | |
| SF4b | ROB | 1.88e-07 | d | |
| SF5a | RST + IN + CPU + OUT + ROB | 2.38e-07 | d | |
| SF5b | RST + IN + CPU + OUT + KM | 5.07e-08 | e | |
