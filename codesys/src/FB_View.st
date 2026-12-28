FUNCTION_BLOCK FB_View
(* Values for the visualization only: texts and visibility of the elements. *)
VAR_INPUT
    xRobotEnable : BOOL;
    xConveyors : BOOL;
    xDoorOk : BOOL;
    xCurtainOk : BOOL;
    xMuting : BOOL;
    xEstopOk : BOOL;
    xAutomatic : BOOL;
    xFault : BOOL;
    iCartons : INT;
    iFunction : INT;
END_VAR
VAR_OUTPUT
    xRunning : BOOL;
    xSF1Trip : BOOL;
    xSF2Trip : BOOL;
    xSF3Trip : BOOL;
    xSF5Trip : BOOL;
    xNotRunning : BOOL;
    xNotReady : BOOL;
    xNotStopped : BOOL;
    xNoMuting : BOOL;
    xNoBeam : BOOL;
    xNoInterruption : BOOL;
    xNoFault : BOOL;
    axNoCarton : ARRAY[1..6] OF BOOL;
    axNoFocus : ARRAY[1..5] OF BOOL;
    sSF1 : STRING(40);
    sSF2 : STRING(40);
    sSF3 : STRING(40);
    sSF4 : STRING(40);
    sSF5 : STRING(40);
END_VAR
VAR
    diIndex : DINT;
END_VAR

xRunning := xRobotEnable AND xConveyors;
xNotRunning := NOT xRunning;
xNotReady := NOT xRobotEnable OR xConveyors;
xNotStopped := xRobotEnable;

xSF1Trip := NOT xDoorOk;
xSF2Trip := NOT xCurtainOk AND NOT xMuting;
xSF3Trip := NOT xEstopOk;
xSF5Trip := NOT xRobotEnable;

xNoMuting := NOT xMuting;
xNoInterruption := NOT xSF2Trip;
xNoBeam := xMuting OR xSF2Trip;
xNoFault := NOT xFault;

FOR diIndex := 1 TO 6 DO
    axNoCarton[diIndex] := iCartons < diIndex;
END_FOR
FOR diIndex := 1 TO 5 DO
    axNoFocus[diIndex] := iFunction <> diIndex;
END_FOR

sSF1 := 'Door closed';
IF xSF1Trip THEN
    sSF1 := 'DOOR OPEN';
END_IF
sSF2 := 'Light curtain clear';
IF xMuting THEN
    sSF2 := 'Muting active';
ELSIF xSF2Trip THEN
    sSF2 := 'INTERRUPTED';
END_IF
sSF3 := 'Released';
IF xSF3Trip THEN
    sSF3 := 'PRESSED';
END_IF
sSF4 := 'In the robot controller';
sSF5 := 'Robot enabled';
IF xFault THEN
    sSF5 := 'FAULT, reset refused';
ELSIF xSF5Trip THEN
    sSF5 := 'Waiting for reset';
END_IF
END_FUNCTION_BLOCK
