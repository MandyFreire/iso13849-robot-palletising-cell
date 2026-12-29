# 6. Safety logic in CODESYS

The safety logic of SF1, SF2, SF3 and SF5 is written in Structured Text and can run in the CODESYS simulator, with no PLC. A test program repeats the logic cases of the [validation plan](04-validation-plan.md) and shows the result as one variable.

**Result on 28 December 2026:** the program compiled in CODESYS V3.5 SP22 Patch 6 with 0 errors and 0 warnings. In simulation on CODESYS Control Win V3 x64, with a 20 ms task, all 69 checks passed. The same source also behaves exactly like the Python reference model with random inputs. The cell was also operated by hand and through the screen described below.

This is a simulation of the logic. Standard CODESYS is not a certified safety controller, so this program must not be used to protect people. SF4 is not included because it sits inside the robot controller.

## Import and run

You need CODESYS V3.5. Only the screen needs the CODESYS Visualization add-on.

1. Create a **Standard project** with the device **CODESYS Control Win V3 x64** and `PLC_PRG` in **Structured Text (ST)**.
2. In the device tree, select **Application**.
3. Choose **Project > Import PLCopenXML** and open [`codesys/palletising_cell.xml`](../codesys/palletising_cell.xml).
4. Select all objects. For `PLC_PRG`, choose to **replace** the existing one.
5. Choose **Build > Generate code** and check that there are no errors.
6. Choose **Online > Simulation**, then **Online > Login**, then **Debug > Start**.

## Automatic tests

Open `PRG_Tests` while online. The tests run in the first cycle.

| Variable | Expected |
| --- | --- |
| `xAllPassed` | TRUE |
| `iPassed` | 69 |
| `iFailed` | 0 |

If a test fails, its name is in `fbCheck.asFailures`. To run the tests again, use **Online > Reset warm** and start the program.

## Operate the cell by hand

Open `PLC_PRG` while online. To change a value, type it in **Prepared value** and press **Ctrl+F7**.

| Try this | What happens |
| --- | --- |
| `xResetButton` to TRUE, wait a second, then FALSE | `xRobotEnable` turns TRUE, conveyors stay off |
| `xStartButton` to TRUE, then FALSE | `xConveyors` turns TRUE |
| `xDoorClosed` to FALSE | Both turn FALSE |
| `xDoorClosed` back to TRUE | Both stay FALSE until reset and start |
| `xContactorWelded` to TRUE while running, then open the door | A later reset is refused |

A press longer than 3 s is treated as a stuck button. To make a short press, prepare the values and write them quickly one after the other.

## Screen and demonstration

![Screen of the cell in CODESYS](media/palletising-cell-screen.png)

[Watch the demonstration](media/palletising-cell-demo.mp4) (about 1.5 minutes, captions, no sound).

The screen shows the cell from above, the state of each safety function, and buttons for the operator. To use it:

1. Import the program as described above.
2. Select **Application**, choose **Project > Import** and open [`codesys/Cell.export`](../codesys/Cell.export).
3. Log in, start the program and open the visualization `Cell`.
4. Set `PLC_PRG.xDemo` to TRUE for the automatic demonstration, or use the buttons.

If the conveyor stops with a pallet between the muting sensors, muting is lost and the light curtain stops the cell at the next start. Hold **OVERRIDE** until the pallet has passed, then press **RESET** and **START**.

For the video, the program clock ran ten times slower and the pictures were joined at normal speed, because the screen refreshes only a few times per second. All times keep their proportions. The cartons and the robot movement are drawn for illustration and do not represent real robot timing.

`codesys/visualization.json` describes the screen. After changing `tools/build_layout.py`, run `python -m tools.build_layout`. The export file is then made again in CODESYS.

## Program structure

| Unit | Task |
| --- | --- |
| `FB_TwoChannel` | Compares two channels and latches a fault |
| `FB_ResetButton` | Accepts a reset only on release |
| `FB_Muting` | Muting sequence and time limits |
| `FB_SafetyCell` | Combines the functions and switches the outputs |
| `FB_CellSimulation` | Simulates the contactors and the passing of time |
| `FB_Check`, `PRG_Tests` | Test program |
| `FB_Process`, `FB_Person` | Moving cartons, robot, pallets and operator |
| `FB_Demo` | Automatic demonstration of a little over one minute, with captions |
| `FB_View` | Texts and visibility for the screen |
| `PLC_PRG` | Runs the tests once, then the interactive cell |

The sources are in `codesys/src`. After changing one, run `python -m tools.build_plcopen` to rebuild the import file.
