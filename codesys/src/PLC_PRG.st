PROGRAM PLC_PRG
(* Interactive cell. Write the inputs online and watch the outputs. *)
VAR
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
    xRobotEnable : BOOL;
    xConveyors : BOOL;
    fbCell : FB_SafetyCell;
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

fbCell(xDoorA := xDoorClosed, xDoorB := xDoorClosed,
    xCurtainA := xCurtainClear, xCurtainB := xCurtainClear,
    xEstopA := xEstopReleased, xEstopB := xEstopReleased,
    xMuting1 := xMutingSensor1, xMuting2 := xMutingSensor2,
    xResetNO := xResetButton, xResetNC := NOT xResetButton,
    xStart := xStartButton, xOverride := xOverrideButton,
    xAutomatic := xAutomatic, xFeedback := xFeedback, lrCycle := lrCycle);
xFeedback := NOT fbCell.xContactors AND NOT xContactorWelded;

xRobotEnable := fbCell.xRobotEnable;
xConveyors := fbCell.xContactors;
END_PROGRAM
