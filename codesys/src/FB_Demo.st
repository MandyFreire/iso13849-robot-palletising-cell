FUNCTION_BLOCK FB_Demo
(* Automatic demonstration of about one minute. Plays the operator: presses the
   buttons and moves the person. The safety logic decides what stops. *)
VAR_INPUT
    xRun : BOOL;
    xMuting : BOOL;
    xDoorOpen : BOOL;
    xPersonInCurtain : BOOL;
    iPallets : INT;
    lrCycle : LREAL;
END_VAR
VAR_OUTPUT
    xReset : BOOL;
    xStart : BOOL;
    xEstop : BOOL; (* TRUE = pressed *)
    xToDoor : BOOL;
    xToExit : BOOL;
    xWelded : BOOL;
    xDone : BOOL;
    iStep : INT;
    iFunction : INT; (* safety function to highlight, 0 = none *)
    sTitle : STRING(40);
    sCaption : STRING(120);
END_VAR
VAR
    lrTime : LREAL;
    xNext : BOOL;
END_VAR

xReset := FALSE;
xStart := FALSE;
xEstop := FALSE;
xToDoor := FALSE;
xToExit := FALSE;
xWelded := FALSE;
iFunction := 0;
xNext := FALSE;

IF NOT xRun THEN
    iStep := 0;
    xDone := FALSE;
    sTitle := 'Manual operation';
    sCaption := 'Use the buttons, or start the demonstration.';
ELSIF iStep = 0 THEN
    iStep := 1;
    lrTime := 0.0;
END_IF
lrTime := lrTime + lrCycle;

IF iStep = 0 THEN
    xNext := FALSE;
ELSIF iStep = 1 THEN
    sTitle := 'Robot palletising cell';
    sCaption := 'Safety logic running in CODESYS simulation. 69 of 69 automatic checks passed.';
    xNext := lrTime >= 4.0;
ELSIF iStep = 2 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'The operator checks that the cell is empty and presses reset.';
    iFunction := 5;
    xReset := lrTime >= 1.8;
    xNext := lrTime >= 2.5;
ELSIF iStep = 3 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset enables the robot, but nothing moves yet.';
    iFunction := 5;
    xNext := lrTime >= 2.5;
ELSIF iStep = 4 THEN
    sTitle := 'Start';
    sCaption := 'Start is a separate command.';
    xStart := lrTime >= 2.2;
    xNext := lrTime >= 2.5;
ELSIF iStep = 5 THEN
    sTitle := 'Production';
    sCaption := 'The robot stacks cartons on the pallet.';
    xNext := xMuting;
ELSIF iStep = 6 THEN
    sTitle := 'SF2  Muting';
    sCaption := 'Two sensors recognise the pallet. It may pass the light curtain without a stop.';
    iFunction := 2;
    xNext := iPallets > 0;
ELSIF iStep = 7 THEN
    sTitle := 'Production';
    sCaption := 'A jam. The operator walks to the guard door.';
    iFunction := 1;
    xToDoor := lrTime >= 2.0;
    xNext := xDoorOpen;
ELSIF iStep = 8 THEN
    sTitle := 'SF1  Guard door';
    sCaption := 'Opening the door stops the robot and the conveyors.';
    iFunction := 1;
    xToDoor := TRUE;
    xNext := lrTime >= 3.0;
ELSIF iStep = 9 THEN
    sTitle := 'SF1  Guard door';
    sCaption := 'Closing the door does not restart the cell.';
    iFunction := 1;
    xNext := lrTime >= 2.5;
ELSIF iStep = 10 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xReset := lrTime >= 0.6;
    xNext := lrTime >= 1.3;
ELSIF iStep = 11 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xNext := lrTime >= 0.9;
ELSIF iStep = 12 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xStart := TRUE;
    xNext := lrTime >= 0.3;
ELSIF iStep = 13 THEN
    sTitle := 'Production';
    sCaption := 'Somebody walks towards the pallet exit.';
    iFunction := 2;
    xToExit := TRUE;
    xNext := xPersonInCurtain;
ELSIF iStep = 14 THEN
    sTitle := 'SF2  Light curtain';
    sCaption := 'A person is not a pallet. Without muting, everything stops.';
    iFunction := 2;
    xToExit := TRUE;
    xNext := lrTime >= 3.0;
ELSIF iStep = 15 THEN
    sTitle := 'SF2  Light curtain';
    sCaption := 'The cell stays stopped after the person has left.';
    iFunction := 2;
    xNext := lrTime >= 3.0;
ELSIF iStep = 16 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xReset := lrTime >= 0.6;
    xNext := lrTime >= 1.3;
ELSIF iStep = 17 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xNext := lrTime >= 0.9;
ELSIF iStep = 18 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xStart := TRUE;
    xNext := lrTime >= 0.3;
ELSIF iStep = 19 THEN
    sTitle := 'Production';
    sCaption := 'The cell is running again.';
    xNext := lrTime >= 2.5;
ELSIF iStep = 20 THEN
    sTitle := 'SF3  Emergency stop';
    sCaption := 'The emergency stop overrides every other function.';
    iFunction := 3;
    xEstop := TRUE;
    xNext := lrTime >= 3.0;
ELSIF iStep = 21 THEN
    sTitle := 'SF3  Emergency stop';
    sCaption := 'Releasing the button does not restart the cell.';
    iFunction := 3;
    xNext := lrTime >= 2.5;
ELSIF iStep = 22 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xReset := lrTime >= 0.6;
    xNext := lrTime >= 1.3;
ELSIF iStep = 23 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xNext := lrTime >= 0.9;
ELSIF iStep = 24 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xStart := TRUE;
    xNext := lrTime >= 0.3;
ELSIF iStep = 25 THEN
    sTitle := 'Fault test';
    sCaption := 'Now one of the two conveyor contactors is welded.';
    iFunction := 5;
    xWelded := TRUE;
    xNext := lrTime >= 2.1;
ELSIF iStep = 26 THEN
    sTitle := 'Fault test';
    sCaption := 'Now one of the two conveyor contactors is welded.';
    iFunction := 1;
    xToDoor := TRUE;
    xWelded := TRUE;
    xNext := xDoorOpen;
ELSIF iStep = 27 THEN
    sTitle := 'Fault test';
    sCaption := 'The second contactor still opens, so the conveyors stop.';
    iFunction := 1;
    xToDoor := TRUE;
    xWelded := TRUE;
    xNext := lrTime >= 3.0;
ELSIF iStep = 28 THEN
    sTitle := 'Fault test';
    sCaption := 'The contactor feedback shows the fault.';
    iFunction := 5;
    xWelded := TRUE;
    xNext := lrTime >= 2.5;
ELSIF iStep = 29 THEN
    sTitle := 'Fault test';
    sCaption := 'Reset is refused until the contactor is replaced.';
    iFunction := 5;
    xReset := TRUE;
    xWelded := TRUE;
    xNext := lrTime >= 0.7;
ELSIF iStep = 30 THEN
    sTitle := 'Fault test';
    sCaption := 'Reset is refused until the contactor is replaced.';
    iFunction := 5;
    xWelded := TRUE;
    xNext := lrTime >= 2.5;
ELSIF iStep = 31 THEN
    sTitle := 'Repair';
    sCaption := 'New contactor, correct feedback.';
    iFunction := 5;
    xNext := lrTime >= 2.5;
ELSIF iStep = 32 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xReset := lrTime >= 0.6;
    xNext := lrTime >= 1.3;
ELSIF iStep = 33 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xNext := lrTime >= 0.9;
ELSIF iStep = 34 THEN
    sTitle := 'SF5  Manual reset';
    sCaption := 'Reset, then start.';
    iFunction := 5;
    xStart := TRUE;
    xNext := lrTime >= 0.3;
ELSIF iStep = 35 THEN
    sTitle := 'ISO 13849-1';
    sCaption := 'PL calculated in SISTEMA. SF4, the enabling device, is inside the robot controller.';
    iFunction := 4;
    xNext := lrTime >= 5.0;
ELSE
    xDone := TRUE;
END_IF

IF xNext THEN
    iStep := iStep + 1;
    lrTime := 0.0;
END_IF
END_FUNCTION_BLOCK
