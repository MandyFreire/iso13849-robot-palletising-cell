# Robot palletising cell: machine safety to ISO 13849-1

**Primeira vez por aqui?** Comece pelo [COMECE_AQUI.md](COMECE_AQUI.md). Em 5 minutos, sem instalar nada, você vê a célula parar quando alguém abre a porta. *(First time here? This step-by-step guide is in Portuguese.)*

A worked example of functional safety for a robot palletising cell, from risk assessment to validation plan. It covers five safety functions, calculates their performance levels with real component data, and tests the safety logic in Python and in CODESYS simulation.

**Result:** all five safety functions reach the required PL d, calculated in Python and confirmed in SISTEMA 3.0.5. The cell is fictional and has not been built, so the checks that need real hardware are still open.

[![Screen of the cell in CODESYS simulation](docs/media/palletising-cell-screen.png)](docs/media/palletising-cell-demo.mp4)

[Watch the demonstration video](docs/media/palletising-cell-demo.mp4): production, muting, guard door, light curtain, emergency stop and a welded contactor, all in CODESYS simulation.

| Safety function | PLr | PL, robot stop | PL, conveyor stop |
| --- | --- | --- | --- |
| SF1 Guard door interlock | d | d | e |
| SF2 Light curtain with muting | d | d | e |
| SF3 Emergency stop | d | d | e |
| SF4 Enabling device and reduced speed | d | d | not applicable |
| SF5 Manual reset and restart prevention | d | d | e |

## Documents

1. [Cell description and risk assessment](docs/01-risk-assessment.md)
2. [Safety requirements specification](docs/02-safety-requirements.md)
3. [Performance level calculation](docs/03-pl-calculation.md)
4. [Validation plan](docs/04-validation-plan.md)
5. [Check in SISTEMA](docs/05-sistema-guide.md)
6. [Safety logic in CODESYS](docs/06-codesys-simulation.md)

## What the work showed

- **The robot controller sets the limit.** It causes 74% to 97% of the PFH in the PLC-based robot stops, so better sensors would hardly change the result.
- **Muting has a cost.** The muting sensors contribute about three times as much PFH as the light curtain they suspend.
- **Muting cannot see everything.** Nothing in the logic detects a person walking beside a pallet. The gap has to be too narrow, and that needs a physical test.

## Run it

Python 3.10 or later. The calculation has no dependencies; the tests need pytest.

```
python -m plcalc
python -m pip install pytest
python -m pytest
```

| Folder | Content |
| --- | --- |
| `plcalc` | MTTFD, DC, PFH and PL calculation, with the data of this cell |
| `safety_logic` | Reference model of the logic, one scan at a time |
| `codesys` | The same logic in Structured Text, with import files for the program and the screen |
| `sistema` | SISTEMA project file and report |
| `tools` | Builds the import file and the screen layout, and runs the Structured Text in Python |
| `tests` | Checks against published values, the logic cases of the validation plan, and a comparison of both versions of the logic |

## Limits

- The SISTEMA project has red status. The numbers are calculated, but EMI, category and PL requirements can only be confirmed on a built cell ([details](docs/05-sistema-guide.md)).
- This is a study project, not a conformity assessment. Do not use it to release a machine.
- ISO 10218-2:2025 and EN 415-4:2025 apply to a cell like this. Their full text was not available, so the PLr values still need to be checked against them.
- The logic model and the CODESYS program are simulations. Neither runs on a certified safety controller.
- In the EU, [Regulation 2023/1230](https://osha.europa.eu/en/legislation/directive/regulation-20231230eu-machinery) replaces the Machinery Directive from 20 January 2027.
