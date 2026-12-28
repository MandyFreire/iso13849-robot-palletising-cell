FUNCTION_BLOCK FB_CellSimulation
(* Runs the safety logic for a simulated time, with contactors that follow one
   cycle later. Inputs that are not given in a call keep their last value. *)
VAR_INPUT
    lrSeconds : LREAL;
    xDoorA : BOOL := TRUE;
    xDoorB : BOOL := TRUE;
    xCurtainA : BOOL := TRUE;
    xCurtainB : BOOL := TRUE;
    xEstopA : BOOL := TRUE;
    xEstopB : BOOL := TRUE;
    xMuting1 : BOOL;
    xMuting2 : BOOL;
    xResetNO : BOOL;
    xResetNC : BOOL := TRUE;
    xStart : BOOL;
    xOverride : BOOL;
    xAutomatic : BOOL := TRUE;
    xWelded : BOOL; (* simulates a contactor that does not open *)
END_VAR
VAR_OUTPUT
    xRobot : BOOL;
    xRobotEstopOk : BOOL;
    xConveyors : BOOL;
    xMuting : BOOL;
    xFault : BOOL;
    xStopped : BOOL;
END_VAR
VAR
    fbCell : FB_SafetyCell;
    xFeedback : BOOL := TRUE;
    diCycle : DINT;
    diCycles : DINT;
END_VAR
VAR CONSTANT
    lrStep : LREAL := 0.05;
END_VAR

diCycles := MAX(1, LREAL_TO_DINT(lrSeconds / lrStep));
FOR diCycle := 1 TO diCycles DO
    fbCell(xDoorA := xDoorA, xDoorB := xDoorB, xCurtainA := xCurtainA, xCurtainB := xCurtainB,
        xEstopA := xEstopA, xEstopB := xEstopB, xMuting1 := xMuting1, xMuting2 := xMuting2,
        xResetNO := xResetNO, xResetNC := xResetNC, xStart := xStart, xOverride := xOverride,
        xAutomatic := xAutomatic, xFeedback := xFeedback, lrCycle := lrStep);
    xFeedback := NOT fbCell.xContactors AND NOT xWelded;
END_FOR

xRobot := fbCell.xRobotEnable;
xRobotEstopOk := fbCell.xRobotEstopOk;
xConveyors := fbCell.xContactors;
xMuting := fbCell.xMuting;
xFault := fbCell.xFault;
xStopped := NOT xRobot AND NOT xConveyors;
END_FUNCTION_BLOCK
