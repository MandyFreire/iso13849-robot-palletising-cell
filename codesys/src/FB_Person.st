FUNCTION_BLOCK FB_Person
(* Animated person for the visualization. Walks to the guard door or to the
   pallet exit on request, and back. Positions are screen pixels. *)
VAR_INPUT
    xToDoor : BOOL;
    xToExit : BOOL;
    lrCycle : LREAL;
END_VAR
VAR_OUTPUT
    xDoorOpen : BOOL;
    xInCurtain : BOOL;
    iX : INT := 420;
    iY : INT := 592;
END_VAR
VAR
    lrDoorPath : LREAL; (* distance walked towards the door *)
    lrExitPath : LREAL; (* distance walked towards the exit *)
    lrStep : LREAL;
END_VAR
VAR CONSTANT
    lrSpeed : LREAL := 200.0;
    lrDoorEnd : LREAL := 212.0;
    lrExitEnd : LREAL := 532.0;
END_VAR

lrStep := lrSpeed * lrCycle;
IF xToDoor AND lrExitPath <= 0.0 THEN
    lrDoorPath := MIN(lrDoorPath + lrStep, lrDoorEnd);
ELSE
    lrDoorPath := MAX(lrDoorPath - lrStep, 0.0);
END_IF
IF xToExit AND NOT xToDoor AND lrDoorPath <= 0.0 THEN
    lrExitPath := MIN(lrExitPath + lrStep, lrExitEnd);
ELSE
    lrExitPath := MAX(lrExitPath - lrStep, 0.0);
END_IF

IF lrDoorPath > 0.0 THEN
    (* left along the fence, then up through the door *)
    iX := LREAL_TO_INT(420.0 - MIN(lrDoorPath, 120.0));
    iY := LREAL_TO_INT(592.0 - MAX(lrDoorPath - 120.0, 0.0));
ELSE
    (* right along the fence, up to the conveyor, then left into the light curtain *)
    iX := LREAL_TO_INT(420.0 + MIN(lrExitPath, 300.0) - MAX(lrExitPath - 452.0, 0.0));
    iY := LREAL_TO_INT(592.0 - MIN(MAX(lrExitPath - 300.0, 0.0), 152.0));
END_IF

xDoorOpen := lrDoorPath > 125.0;
xInCurtain := lrExitPath > 512.0;
END_FUNCTION_BLOCK
