FUNCTION_BLOCK FB_ResetButton
(* Reset button with one NO and one NC contact. Acts when the button is
   released, and only after a press of plausible length. *)
VAR_INPUT
    xContactNO : BOOL;
    xContactNC : BOOL := TRUE;
    lrCycle : LREAL;
END_VAR
VAR_OUTPUT
    xReleased : BOOL; (* TRUE for one call *)
    xFault : BOOL;
END_VAR
VAR
    lrDiscrepancy : LREAL;
    lrPress : LREAL;
    lrLongestPress : LREAL;
END_VAR
VAR CONSTANT
    lrDiscrepancyMax : LREAL := 0.5;
    lrPressMin : LREAL := 0.1; (* shorter is contact bounce *)
    lrPressMax : LREAL := 3.0; (* longer is a stuck or taped button *)
END_VAR

IF xContactNO = xContactNC THEN
    lrDiscrepancy := lrDiscrepancy + lrCycle;
ELSE
    lrDiscrepancy := 0.0;
END_IF

IF lrDiscrepancy > lrDiscrepancyMax THEN
    xFault := TRUE;
ELSIF NOT xContactNO AND xContactNC THEN
    xFault := FALSE;
END_IF

IF xContactNO AND NOT xContactNC THEN
    lrPress := lrPress + lrCycle;
    lrLongestPress := MAX(lrLongestPress, lrPress);
ELSE
    lrPress := 0.0;
END_IF

xReleased := FALSE;
IF NOT xContactNO AND xContactNC THEN
    xReleased := lrLongestPress >= lrPressMin AND lrLongestPress <= lrPressMax AND NOT xFault;
    lrLongestPress := 0.0;
END_IF
END_FUNCTION_BLOCK
