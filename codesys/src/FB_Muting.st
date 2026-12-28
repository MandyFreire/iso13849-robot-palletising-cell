FUNCTION_BLOCK FB_Muting
(* Exit-only muting with two sensors inside the cell. *)
VAR_INPUT
    xSensor1 : BOOL;
    xSensor2 : BOOL;
    xCurtainClear : BOOL;
    xConveyorOn : BOOL;
    lrCycle : LREAL;
END_VAR
VAR_OUTPUT
    xMuting : BOOL;
END_VAR
VAR
    xSensor1Old : BOOL;
    xSensor2Old : BOOL;
    xGapRunning : BOOL;
    xPalletSeen : BOOL;
    lrGap : LREAL;
    lrTotal : LREAL;
    lrTail : LREAL;
END_VAR
VAR CONSTANT
    lrGapMin : LREAL := 0.2;    (* both sensors at once is not a pallet *)
    lrGapMax : LREAL := 3.0;
    lrTotalMax : LREAL := 15.0;
    lrTailMax : LREAL := 4.0;   (* pallet tail between sensor 1 and the light curtain *)
END_VAR

(* Time between sensor 1 and sensor 2 *)
IF xSensor1 AND NOT xSensor1Old THEN
    lrGap := 0.0;
    xGapRunning := NOT xSensor2 AND xCurtainClear;
ELSIF xGapRunning THEN
    lrGap := lrGap + lrCycle;
END_IF
IF NOT xSensor1 THEN
    xGapRunning := FALSE;
END_IF

IF NOT xMuting THEN
    xMuting := xSensor2 AND NOT xSensor2Old AND xGapRunning AND xCurtainClear
        AND xConveyorOn AND lrGap >= lrGapMin AND lrGap <= lrGapMax;
    xPalletSeen := FALSE;
    lrTotal := 0.0;
    lrTail := 0.0;
ELSE
    xPalletSeen := xPalletSeen OR NOT xCurtainClear;
    lrTotal := lrTotal + lrCycle;
    IF xSensor1 THEN
        lrTail := 0.0;
    ELSE
        lrTail := lrTail + lrCycle;
    END_IF

    IF (xPalletSeen AND xCurtainClear)                           (* pallet has passed *)
        OR (NOT xPalletSeen AND NOT xSensor1 AND NOT xSensor2)   (* pallet never came *)
        OR NOT xConveyorOn
        OR lrTotal > lrTotalMax
        OR lrTail > lrTailMax THEN
        xMuting := FALSE;
    END_IF
END_IF

xSensor1Old := xSensor1;
xSensor2Old := xSensor2;
END_FUNCTION_BLOCK
