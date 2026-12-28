PROGRAM PLC_PRG
(* Interactive cell. The visualization or an online write changes the inputs. *)
VAR
    (* Set by hand or by the buttons of the visualization *)
    xDemo : BOOL; (* starts the automatic demonstration *)
    xDoorClosed : BOOL := TRUE;
    xCurtainClear : BOOL := TRUE;
    xEstopReleased : BOOL := TRUE;
    xMutingSensor1 : BOOL;
    xMutingSensor2 : BOOL;
    xResetButton : BOOL;
    xStartButton : BOOL;
    xOverrideButton : BOOL;
    xAutomatic : BOOL := TRUE;
    xContactorWelded : BOOL;
    xPersonToDoor : BOOL;
    xPersonToExit : BOOL;
    (* State *)
    xRobotEnable : BOOL;
    xConveyors : BOOL;
    xDoorOk : BOOL;
    xCurtainOk : BOOL;
    xEstopOk : BOOL;
    xSensor1 : BOOL;
    xSensor2 : BOOL;
    xReset : BOOL;
    xStart : BOOL;
    xWelded : BOOL;
    fbCell : FB_SafetyCell;
    fbProcess : FB_Process;
    fbPerson : FB_Person;
    fbDemo : FB_Demo;
    fbView : FB_View;
    xFeedback : BOOL := TRUE;
    tNow : TIME;
    tLast : TIME;
    xFirstCycleDone : BOOL;
    lrCycle : LREAL;
END_VAR

PRG_Tests();

tNow := TIME();
IF xFirstCycleDone THEN
    lrCycle := TIME_TO_LREAL(tNow - tLast) / 1000.0;
END_IF
tLast := tNow;
xFirstCycleDone := TRUE;

fbDemo(xRun := xDemo, xMuting := fbCell.xMuting, xDoorOpen := fbPerson.xDoorOpen,
    xPersonInCurtain := fbPerson.xInCurtain, iPallets := fbProcess.iPalletsDone, lrCycle := lrCycle);
fbPerson(xToDoor := xPersonToDoor OR fbDemo.xToDoor, xToExit := xPersonToExit OR fbDemo.xToExit,
    lrCycle := lrCycle);

xDoorOk := xDoorClosed AND NOT fbPerson.xDoorOpen;
xCurtainOk := xCurtainClear AND NOT fbPerson.xInCurtain AND NOT fbProcess.xInCurtain;
xEstopOk := xEstopReleased AND NOT fbDemo.xEstop;
xSensor1 := xMutingSensor1 OR fbProcess.xSensor1;
xSensor2 := xMutingSensor2 OR fbProcess.xSensor2;
xReset := xResetButton OR fbDemo.xReset;
xStart := xStartButton OR fbDemo.xStart;
xWelded := xContactorWelded OR fbDemo.xWelded;

fbCell(xDoorA := xDoorOk, xDoorB := xDoorOk, xCurtainA := xCurtainOk, xCurtainB := xCurtainOk,
    xEstopA := xEstopOk, xEstopB := xEstopOk, xMuting1 := xSensor1, xMuting2 := xSensor2,
    xResetNO := xReset, xResetNC := NOT xReset, xStart := xStart, xOverride := xOverrideButton,
    xAutomatic := xAutomatic, xFeedback := xFeedback, lrCycle := lrCycle);
xFeedback := NOT fbCell.xContactors AND NOT xWelded;

xRobotEnable := fbCell.xRobotEnable;
xConveyors := fbCell.xContactors;
fbProcess(xRobotRun := xRobotEnable AND xConveyors, xConveyorsOn := xConveyors, lrCycle := lrCycle);
fbView(xRobotEnable := xRobotEnable, xConveyors := xConveyors, xDoorOk := xDoorOk,
    xCurtainOk := xCurtainOk, xMuting := fbCell.xMuting, xEstopOk := xEstopOk,
    xAutomatic := xAutomatic, xFault := fbCell.xFault, iCartons := fbProcess.iCartons,
    iFunction := fbDemo.iFunction);
END_PROGRAM
