PROGRAM PRG_Tests
(* Runs the test cases of docs/04-validation-plan.md once, in the first cycle.
   Every test uses its own simulated cell. Test V12 needs a real robot. *)
VAR_OUTPUT
    xDone : BOOL;
    xAllPassed : BOOL;
    iPassed : INT;
    iFailed : INT;
END_VAR
VAR
    aCell : ARRAY[1..34] OF FB_CellSimulation;
    fbCheck : FB_Check;
END_VAR

IF NOT xDone THEN
    (* V01: door opening stops everything *)
    aCell[1](lrSeconds := 0.5);
    aCell[1](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[1](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[1](lrSeconds := 0.05, xStart := TRUE);
    aCell[1](lrSeconds := 0.05, xStart := FALSE);
    fbCheck(sTest := 'V01: door opening stops everything', xPass := aCell[1].xRobot AND aCell[1].xConveyors);
    aCell[1](lrSeconds := 0.05, xDoorA := FALSE, xDoorB := FALSE);
    fbCheck(sTest := 'V01: door opening stops everything', xPass := aCell[1].xStopped);
    fbCheck(sTest := 'V01: door opening stops everything', xPass := aCell[1].xRobotEstopOk);

    (* V02: closing the door does not restart *)
    aCell[2](lrSeconds := 0.5);
    aCell[2](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[2](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[2](lrSeconds := 0.05, xStart := TRUE);
    aCell[2](lrSeconds := 0.05, xStart := FALSE);
    aCell[2](lrSeconds := 1.0, xDoorA := FALSE, xDoorB := FALSE);
    aCell[2](lrSeconds := 1.0, xDoorA := TRUE, xDoorB := TRUE);
    fbCheck(sTest := 'V02: closing the door does not restart', xPass := aCell[2].xStopped);

    (* V03: one stuck door channel blocks the reset *)
    aCell[3](lrSeconds := 0.5);
    aCell[3](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[3](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[3](lrSeconds := 0.05, xStart := TRUE);
    aCell[3](lrSeconds := 0.05, xStart := FALSE);
    aCell[3](lrSeconds := 0.05, xDoorB := FALSE);
    fbCheck(sTest := 'V03: one stuck door channel blocks the reset', xPass := aCell[3].xStopped);
    aCell[3](lrSeconds := 1.0);
    aCell[3](lrSeconds := 1.0, xDoorB := TRUE);
    aCell[3](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[3](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V03: one stuck door channel blocks the reset', xPass := aCell[3].xStopped);
    aCell[3](lrSeconds := 1.0, xDoorA := FALSE, xDoorB := FALSE);
    aCell[3](lrSeconds := 1.0, xDoorA := TRUE, xDoorB := TRUE);
    aCell[3](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[3](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V03: one stuck door channel blocks the reset', xPass := aCell[3].xRobot);

    (* V03: one stuck curtain channel blocks the reset *)
    aCell[4](lrSeconds := 0.5);
    aCell[4](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[4](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[4](lrSeconds := 0.05, xStart := TRUE);
    aCell[4](lrSeconds := 0.05, xStart := FALSE);
    aCell[4](lrSeconds := 0.05, xCurtainB := FALSE);
    fbCheck(sTest := 'V03: one stuck curtain channel blocks the reset', xPass := aCell[4].xStopped);
    aCell[4](lrSeconds := 1.0);
    aCell[4](lrSeconds := 1.0, xCurtainB := TRUE);
    aCell[4](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[4](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V03: one stuck curtain channel blocks the reset', xPass := aCell[4].xStopped);
    aCell[4](lrSeconds := 1.0, xCurtainA := FALSE, xCurtainB := FALSE);
    aCell[4](lrSeconds := 1.0, xCurtainA := TRUE, xCurtainB := TRUE);
    aCell[4](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[4](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V03: one stuck curtain channel blocks the reset', xPass := aCell[4].xRobot);

    (* V03: one stuck estop channel blocks the reset *)
    aCell[5](lrSeconds := 0.5);
    aCell[5](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[5](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[5](lrSeconds := 0.05, xStart := TRUE);
    aCell[5](lrSeconds := 0.05, xStart := FALSE);
    aCell[5](lrSeconds := 0.05, xEstopB := FALSE);
    fbCheck(sTest := 'V03: one stuck estop channel blocks the reset', xPass := aCell[5].xStopped);
    aCell[5](lrSeconds := 1.0);
    aCell[5](lrSeconds := 1.0, xEstopB := TRUE);
    aCell[5](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[5](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V03: one stuck estop channel blocks the reset', xPass := aCell[5].xStopped);
    aCell[5](lrSeconds := 1.0, xEstopA := FALSE, xEstopB := FALSE);
    aCell[5](lrSeconds := 1.0, xEstopA := TRUE, xEstopB := TRUE);
    aCell[5](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[5](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V03: one stuck estop channel blocks the reset', xPass := aCell[5].xRobot);

    (* V04: person in the light curtain stops everything *)
    aCell[6](lrSeconds := 0.5);
    aCell[6](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[6](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[6](lrSeconds := 0.05, xStart := TRUE);
    aCell[6](lrSeconds := 0.05, xStart := FALSE);
    aCell[6](lrSeconds := 0.05, xCurtainA := FALSE, xCurtainB := FALSE);
    fbCheck(sTest := 'V04: person in the light curtain stops everything', xPass := aCell[6].xStopped);
    aCell[6](lrSeconds := 1.0, xCurtainA := TRUE, xCurtainB := TRUE);
    fbCheck(sTest := 'V04: person in the light curtain stops everything', xPass := aCell[6].xStopped);

    (* V05: pallet leaves without a stop *)
    aCell[7](lrSeconds := 0.5);
    aCell[7](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[7](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[7](lrSeconds := 0.05, xStart := TRUE);
    aCell[7](lrSeconds := 0.05, xStart := FALSE);
    aCell[7](lrSeconds := 1.0, xMuting1 := TRUE);
    fbCheck(sTest := 'V05: pallet leaves without a stop', xPass := NOT aCell[7].xMuting);
    aCell[7](lrSeconds := 0.5, xMuting2 := TRUE);
    fbCheck(sTest := 'V05: pallet leaves without a stop', xPass := aCell[7].xMuting);
    aCell[7](lrSeconds := 5.0, xCurtainA := FALSE, xCurtainB := FALSE);
    fbCheck(sTest := 'V05: pallet leaves without a stop', xPass := aCell[7].xRobot AND aCell[7].xConveyors);
    aCell[7](lrSeconds := 1.0, xMuting1 := FALSE);
    aCell[7](lrSeconds := 1.0, xMuting2 := FALSE);
    fbCheck(sTest := 'V05: pallet leaves without a stop', xPass := aCell[7].xRobot AND aCell[7].xConveyors);
    aCell[7](lrSeconds := 0.05, xCurtainA := TRUE, xCurtainB := TRUE);
    fbCheck(sTest := 'V05: pallet leaves without a stop', xPass := NOT aCell[7].xMuting);
    fbCheck(sTest := 'V05: pallet leaves without a stop', xPass := aCell[7].xRobot AND aCell[7].xConveyors);

    (* V06: person behind the pallet is detected *)
    aCell[8](lrSeconds := 0.5);
    aCell[8](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[8](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[8](lrSeconds := 0.05, xStart := TRUE);
    aCell[8](lrSeconds := 0.05, xStart := FALSE);
    aCell[8](lrSeconds := 1.0, xMuting1 := TRUE);
    aCell[8](lrSeconds := 0.5, xMuting2 := TRUE);
    aCell[8](lrSeconds := 5.0, xCurtainA := FALSE, xCurtainB := FALSE);
    aCell[8](lrSeconds := 0.5, xMuting1 := FALSE, xMuting2 := FALSE);
    aCell[8](lrSeconds := 0.1, xCurtainA := TRUE, xCurtainB := TRUE);
    fbCheck(sTest := 'V06: person behind the pallet is detected', xPass := aCell[8].xRobot AND aCell[8].xConveyors);
    aCell[8](lrSeconds := 0.05, xCurtainA := FALSE, xCurtainB := FALSE);
    fbCheck(sTest := 'V06: person behind the pallet is detected', xPass := aCell[8].xStopped);

    (* V07: both muting sensors at once *)
    aCell[9](lrSeconds := 0.5);
    aCell[9](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[9](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[9](lrSeconds := 0.05, xStart := TRUE);
    aCell[9](lrSeconds := 0.05, xStart := FALSE);
    aCell[9](lrSeconds := 1.0, xMuting1 := TRUE, xMuting2 := TRUE);
    fbCheck(sTest := 'V07: both muting sensors at once', xPass := NOT aCell[9].xMuting);
    aCell[9](lrSeconds := 0.05, xCurtainA := FALSE, xCurtainB := FALSE);
    fbCheck(sTest := 'V07: both muting sensors at once', xPass := aCell[9].xStopped);

    (* V07: muting sensors in reverse order *)
    aCell[10](lrSeconds := 0.5);
    aCell[10](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[10](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[10](lrSeconds := 0.05, xStart := TRUE);
    aCell[10](lrSeconds := 0.05, xStart := FALSE);
    aCell[10](lrSeconds := 1.0, xMuting2 := TRUE);
    aCell[10](lrSeconds := 1.0, xMuting1 := TRUE);
    fbCheck(sTest := 'V07: muting sensors in reverse order', xPass := NOT aCell[10].xMuting);
    aCell[10](lrSeconds := 0.05, xCurtainA := FALSE, xCurtainB := FALSE);
    fbCheck(sTest := 'V07: muting sensors in reverse order', xPass := aCell[10].xStopped);

    (* V07: one muting sensor only *)
    aCell[11](lrSeconds := 0.5);
    aCell[11](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[11](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[11](lrSeconds := 0.05, xStart := TRUE);
    aCell[11](lrSeconds := 0.05, xStart := FALSE);
    aCell[11](lrSeconds := 1.0, xMuting1 := TRUE);
    aCell[11](lrSeconds := 0.05, xCurtainA := FALSE, xCurtainB := FALSE);
    fbCheck(sTest := 'V07: one muting sensor only', xPass := aCell[11].xStopped);

    (* V07: muting sequence too slow *)
    aCell[12](lrSeconds := 0.5);
    aCell[12](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[12](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[12](lrSeconds := 0.05, xStart := TRUE);
    aCell[12](lrSeconds := 0.05, xStart := FALSE);
    aCell[12](lrSeconds := 3.5, xMuting1 := TRUE);
    aCell[12](lrSeconds := 0.5, xMuting2 := TRUE);
    fbCheck(sTest := 'V07: muting sequence too slow', xPass := NOT aCell[12].xMuting);

    (* V08: muting sensor stuck on *)
    aCell[13](lrSeconds := 0.5);
    aCell[13](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[13](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[13](lrSeconds := 0.05, xStart := TRUE);
    aCell[13](lrSeconds := 0.05, xStart := FALSE);
    aCell[13](lrSeconds := 20.0, xMuting1 := TRUE);
    aCell[13](lrSeconds := 1.0, xMuting2 := TRUE);
    fbCheck(sTest := 'V08: muting sensor stuck on', xPass := NOT aCell[13].xMuting);
    aCell[13](lrSeconds := 0.05, xCurtainA := FALSE, xCurtainB := FALSE);
    fbCheck(sTest := 'V08: muting sensor stuck on', xPass := aCell[13].xStopped);

    (* V09: muting ends after 15 s *)
    aCell[14](lrSeconds := 0.5);
    aCell[14](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[14](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[14](lrSeconds := 0.05, xStart := TRUE);
    aCell[14](lrSeconds := 0.05, xStart := FALSE);
    aCell[14](lrSeconds := 1.0, xMuting1 := TRUE);
    aCell[14](lrSeconds := 1.0, xMuting2 := TRUE);
    aCell[14](lrSeconds := 12.0, xCurtainA := FALSE, xCurtainB := FALSE);
    fbCheck(sTest := 'V09: muting ends after 15 s', xPass := aCell[14].xRobot AND aCell[14].xConveyors);
    aCell[14](lrSeconds := 4.0);
    fbCheck(sTest := 'V09: muting ends after 15 s', xPass := aCell[14].xStopped);

    (* V09: muting ends when the tail takes too long *)
    aCell[15](lrSeconds := 0.5);
    aCell[15](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[15](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[15](lrSeconds := 0.05, xStart := TRUE);
    aCell[15](lrSeconds := 0.05, xStart := FALSE);
    aCell[15](lrSeconds := 1.0, xMuting1 := TRUE);
    aCell[15](lrSeconds := 1.0, xMuting2 := TRUE);
    aCell[15](lrSeconds := 1.0, xCurtainA := FALSE, xCurtainB := FALSE);
    aCell[15](lrSeconds := 3.5, xMuting1 := FALSE);
    fbCheck(sTest := 'V09: muting ends when the tail takes too long', xPass := aCell[15].xRobot AND aCell[15].xConveyors);
    aCell[15](lrSeconds := 1.0);
    fbCheck(sTest := 'V09: muting ends when the tail takes too long', xPass := aCell[15].xStopped);

    (* V10: emergency stop stops everything *)
    aCell[16](lrSeconds := 0.5);
    aCell[16](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[16](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[16](lrSeconds := 0.05, xStart := TRUE);
    aCell[16](lrSeconds := 0.05, xStart := FALSE);
    aCell[16](lrSeconds := 0.05, xEstopA := FALSE, xEstopB := FALSE);
    fbCheck(sTest := 'V10: emergency stop stops everything', xPass := aCell[16].xStopped);
    fbCheck(sTest := 'V10: emergency stop stops everything', xPass := NOT aCell[16].xRobotEstopOk);
    aCell[16](lrSeconds := 1.0, xEstopA := TRUE, xEstopB := TRUE);
    fbCheck(sTest := 'V10: emergency stop stops everything', xPass := aCell[16].xStopped);

    (* V11: emergency stop works during muting *)
    aCell[17](lrSeconds := 0.5);
    aCell[17](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[17](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[17](lrSeconds := 0.05, xStart := TRUE);
    aCell[17](lrSeconds := 0.05, xStart := FALSE);
    aCell[17](lrSeconds := 1.0, xMuting1 := TRUE);
    aCell[17](lrSeconds := 1.0, xMuting2 := TRUE);
    aCell[17](lrSeconds := 1.0, xCurtainA := FALSE, xCurtainB := FALSE);
    fbCheck(sTest := 'V11: emergency stop works during muting', xPass := aCell[17].xRobot AND aCell[17].xConveyors);
    aCell[17](lrSeconds := 0.05, xEstopA := FALSE, xEstopB := FALSE);
    fbCheck(sTest := 'V11: emergency stop works during muting', xPass := aCell[17].xStopped);

    (* V13: manual mode keeps conveyors stopped *)
    aCell[18](lrSeconds := 0.5);
    aCell[18](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[18](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[18](lrSeconds := 0.05, xStart := TRUE);
    aCell[18](lrSeconds := 0.05, xStart := FALSE);
    aCell[18](lrSeconds := 0.05, xAutomatic := FALSE);
    fbCheck(sTest := 'V13: manual mode keeps conveyors stopped', xPass := NOT aCell[18].xConveyors);
    aCell[18](lrSeconds := 0.05, xStart := TRUE);
    aCell[18](lrSeconds := 0.05, xStart := FALSE);
    fbCheck(sTest := 'V13: manual mode keeps conveyors stopped', xPass := NOT aCell[18].xConveyors);
    aCell[18](lrSeconds := 1.0, xAutomatic := TRUE);
    fbCheck(sTest := 'V13: manual mode keeps conveyors stopped', xPass := NOT aCell[18].xConveyors);

    (* V14: reset acts on release and does not start *)
    aCell[19](lrSeconds := 0.5);
    aCell[19](lrSeconds := 1.0, xResetNO := TRUE, xResetNC := FALSE);
    fbCheck(sTest := 'V14: reset acts on release and does not start', xPass := aCell[19].xStopped);
    aCell[19](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V14: reset acts on release and does not start', xPass := aCell[19].xRobot AND NOT aCell[19].xConveyors);

    (* V15: bounce is not a reset *)
    aCell[20](lrSeconds := 0.5);
    aCell[20](lrSeconds := 0.05, xResetNO := TRUE, xResetNC := FALSE);
    aCell[20](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V15: bounce is not a reset', xPass := aCell[20].xStopped);

    (* V15: stuck reset button is ignored *)
    aCell[21](lrSeconds := 0.5);
    aCell[21](lrSeconds := 5.0, xResetNO := TRUE, xResetNC := FALSE);
    aCell[21](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V15: stuck reset button is ignored', xPass := aCell[21].xStopped);

    (* V15: single reset contact is ignored *)
    aCell[22](lrSeconds := 0.5);
    aCell[22](lrSeconds := 1.0, xResetNO := TRUE, xResetNC := TRUE);
    aCell[22](lrSeconds := 1.0, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V15: single reset contact is ignored', xPass := aCell[22].xStopped);

    (* V16: reset refused with door open *)
    aCell[23](lrSeconds := 0.5);
    aCell[23](lrSeconds := 1.0, xDoorA := FALSE, xDoorB := FALSE);
    aCell[23](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[23](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V16: reset refused with door open', xPass := aCell[23].xStopped);
    aCell[23](lrSeconds := 1.0, xDoorA := TRUE, xDoorB := TRUE);
    fbCheck(sTest := 'V16: reset refused with door open', xPass := aCell[23].xStopped);

    (* V16: reset refused with curtain open *)
    aCell[24](lrSeconds := 0.5);
    aCell[24](lrSeconds := 1.0, xCurtainA := FALSE, xCurtainB := FALSE);
    aCell[24](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[24](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V16: reset refused with curtain open', xPass := aCell[24].xStopped);
    aCell[24](lrSeconds := 1.0, xCurtainA := TRUE, xCurtainB := TRUE);
    fbCheck(sTest := 'V16: reset refused with curtain open', xPass := aCell[24].xStopped);

    (* V16: reset refused with estop open *)
    aCell[25](lrSeconds := 0.5);
    aCell[25](lrSeconds := 1.0, xEstopA := FALSE, xEstopB := FALSE);
    aCell[25](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[25](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V16: reset refused with estop open', xPass := aCell[25].xStopped);
    aCell[25](lrSeconds := 1.0, xEstopA := TRUE, xEstopB := TRUE);
    fbCheck(sTest := 'V16: reset refused with estop open', xPass := aCell[25].xStopped);

    (* V17: start held during reset *)
    aCell[26](lrSeconds := 0.5);
    aCell[26](lrSeconds := 0.5, xStart := TRUE);
    aCell[26](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[26](lrSeconds := 1.0, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V17: start held during reset', xPass := NOT aCell[26].xConveyors);

    (* V17: start pressed as reset is released *)
    aCell[27](lrSeconds := 0.5);
    aCell[27](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[27](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE, xStart := TRUE);
    aCell[27](lrSeconds := 1.0);
    fbCheck(sTest := 'V17: start pressed as reset is released', xPass := NOT aCell[27].xConveyors);

    (* V18: welded contactor blocks the restart *)
    aCell[28](lrSeconds := 0.5);
    aCell[28](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[28](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[28](lrSeconds := 0.05, xStart := TRUE);
    aCell[28](lrSeconds := 0.05, xStart := FALSE);
    aCell[28](lrSeconds := 1.0, xDoorA := FALSE, xDoorB := FALSE, xWelded := TRUE);
    aCell[28](lrSeconds := 1.0, xDoorA := TRUE, xDoorB := TRUE);
    aCell[28](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[28](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V18: welded contactor blocks the restart', xPass := aCell[28].xStopped);
    aCell[28](lrSeconds := 1.0, xWelded := FALSE);
    aCell[28](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[28](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V18: welded contactor blocks the restart', xPass := aCell[28].xRobot);

    (* V18: quick reset with a welded contactor *)
    aCell[29](lrSeconds := 0.5);
    aCell[29](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[29](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[29](lrSeconds := 0.05, xStart := TRUE);
    aCell[29](lrSeconds := 0.05, xStart := FALSE);
    aCell[29](lrSeconds := 0.05, xDoorA := FALSE, xDoorB := FALSE, xWelded := TRUE);
    aCell[29](lrSeconds := 0.05, xDoorA := TRUE, xDoorB := TRUE);
    aCell[29](lrSeconds := 0.1, xResetNO := TRUE, xResetNC := FALSE);
    aCell[29](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    fbCheck(sTest := 'V18: quick reset with a welded contactor', xPass := aCell[29].xStopped AND NOT aCell[29].xFault);

    (* V19: override moves only the conveyors *)
    aCell[30](lrSeconds := 0.5);
    aCell[30](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[30](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[30](lrSeconds := 0.05, xStart := TRUE);
    aCell[30](lrSeconds := 0.05, xStart := FALSE);
    aCell[30](lrSeconds := 1.0, xMuting1 := TRUE, xMuting2 := TRUE, xCurtainA := FALSE, xCurtainB := FALSE);
    fbCheck(sTest := 'V19: override moves only the conveyors', xPass := aCell[30].xStopped);
    aCell[30](lrSeconds := 1.0, xOverride := TRUE);
    fbCheck(sTest := 'V19: override moves only the conveyors', xPass := aCell[30].xConveyors AND NOT aCell[30].xRobot);
    aCell[30](lrSeconds := 0.05, xOverride := FALSE);
    fbCheck(sTest := 'V19: override moves only the conveyors', xPass := NOT aCell[30].xConveyors);
    aCell[30](lrSeconds := 11.0, xOverride := TRUE);
    fbCheck(sTest := 'V19: override moves only the conveyors', xPass := NOT aCell[30].xConveyors);

    (* V20: door stops the override *)
    aCell[31](lrSeconds := 0.5);
    aCell[31](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[31](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[31](lrSeconds := 0.05, xStart := TRUE);
    aCell[31](lrSeconds := 0.05, xStart := FALSE);
    aCell[31](lrSeconds := 1.0, xMuting1 := TRUE, xCurtainA := FALSE, xCurtainB := FALSE);
    aCell[31](lrSeconds := 1.0, xOverride := TRUE);
    fbCheck(sTest := 'V20: door stops the override', xPass := aCell[31].xConveyors);
    aCell[31](lrSeconds := 0.05, xDoorA := FALSE, xDoorB := FALSE);
    fbCheck(sTest := 'V20: door stops the override', xPass := NOT aCell[31].xConveyors);

    (* V20: estop stops the override *)
    aCell[32](lrSeconds := 0.5);
    aCell[32](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[32](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[32](lrSeconds := 0.05, xStart := TRUE);
    aCell[32](lrSeconds := 0.05, xStart := FALSE);
    aCell[32](lrSeconds := 1.0, xMuting1 := TRUE, xCurtainA := FALSE, xCurtainB := FALSE);
    aCell[32](lrSeconds := 1.0, xOverride := TRUE);
    fbCheck(sTest := 'V20: estop stops the override', xPass := aCell[32].xConveyors);
    aCell[32](lrSeconds := 0.05, xEstopA := FALSE, xEstopB := FALSE);
    fbCheck(sTest := 'V20: estop stops the override', xPass := NOT aCell[32].xConveyors);

    (* V20: override refused with a welded contactor *)
    aCell[33](lrSeconds := 0.5);
    aCell[33](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[33](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[33](lrSeconds := 0.05, xStart := TRUE);
    aCell[33](lrSeconds := 0.05, xStart := FALSE);
    aCell[33](lrSeconds := 1.0, xMuting1 := TRUE, xCurtainA := FALSE, xCurtainB := FALSE, xWelded := TRUE);
    aCell[33](lrSeconds := 1.0, xOverride := TRUE);
    fbCheck(sTest := 'V20: override refused with a welded contactor', xPass := NOT aCell[33].xConveyors);

    (* V07: muting sensors 0.1 s apart *)
    aCell[34](lrSeconds := 0.5);
    aCell[34](lrSeconds := 0.5, xResetNO := TRUE, xResetNC := FALSE);
    aCell[34](lrSeconds := 0.05, xResetNO := FALSE, xResetNC := TRUE);
    aCell[34](lrSeconds := 0.05, xStart := TRUE);
    aCell[34](lrSeconds := 0.05, xStart := FALSE);
    aCell[34](lrSeconds := 0.1, xMuting1 := TRUE);
    aCell[34](lrSeconds := 0.05, xMuting2 := TRUE);
    fbCheck(sTest := 'V07: muting sensors 0.1 s apart', xPass := aCell[34].xConveyors AND NOT aCell[34].xMuting);

    iPassed := fbCheck.iPassed;
    iFailed := fbCheck.iFailed;
    xAllPassed := (iFailed = 0);
    xDone := TRUE;
END_IF
END_PROGRAM
