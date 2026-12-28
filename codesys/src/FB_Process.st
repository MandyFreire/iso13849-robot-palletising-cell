FUNCTION_BLOCK FB_Process
(* Animated process for the visualization: cartons, robot and pallets. The
   muting sensors and the light curtain follow the pallet position. *)
VAR_INPUT
    xRobotRun : BOOL;
    xConveyorsOn : BOOL;
    lrCycle : LREAL;
END_VAR
VAR_OUTPUT
    xSensor1 : BOOL;
    xSensor2 : BOOL;
    xInCurtain : BOOL;
    iPalletOffset : INT; (* pixels from the loading position *)
    iInfeedX : INT := 340;
    iGripperX : INT;
    iGripperY : INT;
    lrArmAngle : LREAL := 222.8; (* degrees *)
    xCarrying : BOOL;
    xInfeedEmpty : BOOL;
    xGripperEmpty : BOOL := TRUE;
    iCartons : INT := 3;
    iPalletsDone : INT;
END_VAR
VAR
    lrPallet : LREAL;
    lrInfeed : LREAL := 340.0;
    lrFront : LREAL;
    lrBack : LREAL;
END_VAR
VAR CONSTANT
    lrPickAngle : LREAL := 222.8;
    lrPlaceAngle : LREAL := 107.9;
    lrArmSpeed : LREAL := 130.0;
    lrBeltSpeed : LREAL := 70.0;
    lrInfeedSpeed : LREAL := 170.0;
    lrInfeedEnd : LREAL := 370.0;
    lrRadius : LREAL := 130.0;
    lrRadians : LREAL := 0.0174532925;
    iFull : INT := 6;
END_VAR

(* Robot swings between the infeed and the pallet *)
IF xRobotRun THEN
    IF xCarrying THEN
        IF iCartons < iFull AND lrPallet = 0.0 THEN
            lrArmAngle := MAX(lrArmAngle - lrArmSpeed * lrCycle, lrPlaceAngle);
            IF lrArmAngle <= lrPlaceAngle THEN
                xCarrying := FALSE;
                iCartons := iCartons + 1;
            END_IF
        END_IF
    ELSE
        lrArmAngle := MIN(lrArmAngle + lrArmSpeed * lrCycle, lrPickAngle);
        IF lrArmAngle >= lrPickAngle AND lrInfeed >= lrInfeedEnd THEN
            xCarrying := TRUE;
            lrInfeed := 40.0;
        END_IF
    END_IF
END_IF

IF xConveyorsOn THEN
    lrInfeed := MIN(lrInfeed + lrInfeedSpeed * lrCycle, lrInfeedEnd);
    IF iCartons >= iFull AND lrArmAngle > 150.0 THEN
        lrPallet := lrPallet + lrBeltSpeed * lrCycle;      (* full pallet leaves *)
    ELSIF lrPallet < 0.0 THEN
        lrPallet := MIN(lrPallet + lrBeltSpeed * lrCycle, 0.0);  (* empty pallet arrives *)
    END_IF
    IF lrPallet > 360.0 THEN
        lrPallet := -60.0;
        iCartons := 0;
        iPalletsDone := iPalletsDone + 1;
    END_IF
END_IF

(* Sensors at 540 and 590, light curtain at 640; the pallet is 90 long *)
lrBack := 400.0 + lrPallet;
lrFront := lrBack + 90.0;
xSensor1 := lrFront >= 540.0 AND lrBack <= 540.0;
xSensor2 := lrFront >= 590.0 AND lrBack <= 590.0;
xInCurtain := lrFront >= 640.0 AND lrBack <= 640.0;

iPalletOffset := LREAL_TO_INT(lrPallet);
iInfeedX := LREAL_TO_INT(lrInfeed);
xInfeedEmpty := lrInfeed <= 40.0;
xGripperEmpty := NOT xCarrying;
iGripperX := LREAL_TO_INT(480.0 + lrRadius * COS(lrArmAngle * lrRadians));
iGripperY := LREAL_TO_INT(310.0 + lrRadius * SIN(lrArmAngle * lrRadians));
END_FUNCTION_BLOCK
