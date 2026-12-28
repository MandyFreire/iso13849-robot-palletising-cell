FUNCTION_BLOCK FB_SafetyCell
(* Safety logic of the palletising cell, functions SF1, SF2, SF3 and SF5.
   SF4 is inside the robot controller. Call once per cycle.
   For simulation only: standard CODESYS is not a safety controller. *)
VAR_INPUT
    xDoorA : BOOL := TRUE; (* TRUE = closed *)
    xDoorB : BOOL := TRUE;
    xCurtainA : BOOL := TRUE; (* TRUE = clear *)
    xCurtainB : BOOL := TRUE;
    xEstopA : BOOL := TRUE; (* TRUE = released *)
    xEstopB : BOOL := TRUE;
    xMuting1 : BOOL;
    xMuting2 : BOOL;
    xResetNO : BOOL;
    xResetNC : BOOL := TRUE;
    xStart : BOOL;
    xOverride : BOOL;
    xAutomatic : BOOL := TRUE;
    xFeedback : BOOL := TRUE; (* TRUE = both contactors open *)
    lrCycle : LREAL;
END_VAR
VAR_OUTPUT
    xRobotEnable : BOOL; (* FALSE = protective stop *)
    xRobotEstopOk : BOOL; (* FALSE = emergency stop *)
    xContactors : BOOL; (* conveyors and dispenser *)
    xMuting : BOOL;
    xFault : BOOL;
END_VAR
VAR
    fbDoor : FB_TwoChannel;
    fbCurtain : FB_TwoChannel;
    fbEstop : FB_TwoChannel;
    fbReset : FB_ResetButton;
    fbMuting : FB_Muting;
    xRunning : BOOL;
    xStartOld : BOOL;
    xFeedbackFault : BOOL;
    xSafe : BOOL;
    xBlocked : BOOL;
    xOverrideActive : BOOL;
    lrFeedback : LREAL;
    lrOverride : LREAL;
END_VAR
VAR CONSTANT
    lrFeedbackMax : LREAL := 0.3;
    lrOverrideMax : LREAL := 10.0;
END_VAR

fbDoor(xChannelA := xDoorA, xChannelB := xDoorB, lrCycle := lrCycle);
fbEstop(xChannelA := xEstopA, xChannelB := xEstopB, lrCycle := lrCycle);
fbCurtain(xChannelA := xCurtainA, xChannelB := xCurtainB, lrCycle := lrCycle);
fbReset(xContactNO := xResetNO, xContactNC := xResetNC, lrCycle := lrCycle);
fbMuting(xSensor1 := xMuting1, xSensor2 := xMuting2, xCurtainClear := fbCurtain.xOk,
    xConveyorOn := xContactors, lrCycle := lrCycle);

(* Contactor feedback, compared with the command of the previous cycle *)
IF xFeedback = xContactors THEN
    lrFeedback := lrFeedback + lrCycle;
ELSE
    lrFeedback := 0.0;
END_IF
IF lrFeedback > lrFeedbackMax THEN
    xFeedbackFault := TRUE;
ELSIF xFeedback AND NOT xContactors THEN
    xFeedbackFault := FALSE;
END_IF

xFault := fbDoor.xFault OR fbEstop.xFault OR fbCurtain.xFault OR fbReset.xFault OR xFeedbackFault;

(* SF1, SF2 and SF3 switch off. SF5 needs a reset before anything is enabled again. *)
xSafe := fbDoor.xOk AND fbEstop.xOk AND (fbCurtain.xOk OR fbMuting.xMuting) AND NOT xFault;
IF NOT xSafe THEN
    xRobotEnable := FALSE;
ELSIF fbReset.xReleased AND fbCurtain.xOk AND xFeedback THEN
    xRobotEnable := TRUE;
END_IF

(* Start is a separate action after the reset *)
IF NOT xRobotEnable OR NOT xAutomatic THEN
    xRunning := FALSE;
ELSIF xStart AND NOT xStartOld AND NOT fbReset.xReleased THEN
    xRunning := TRUE;
END_IF
xStartOld := xStart;

(* Override moves a stranded pallet out. The robot stays stopped. *)
IF xOverride THEN
    lrOverride := lrOverride + lrCycle;
ELSE
    lrOverride := 0.0;
END_IF
xBlocked := NOT fbCurtain.xOk OR xMuting1 OR xMuting2;
xOverrideActive := xOverride AND lrOverride <= lrOverrideMax AND xBlocked AND fbDoor.xOk
    AND fbEstop.xOk AND xAutomatic AND NOT xFault AND NOT xRobotEnable;

xContactors := xRunning OR xOverrideActive;
xRobotEstopOk := fbEstop.xOk;
xMuting := fbMuting.xMuting;
END_FUNCTION_BLOCK
