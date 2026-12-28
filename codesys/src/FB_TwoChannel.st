FUNCTION_BLOCK FB_TwoChannel
(* Two redundant channels. Channels that disagree too long latch a fault,
   which clears only after both channels have opened. *)
VAR_INPUT
    xChannelA : BOOL;
    xChannelB : BOOL;
    lrCycle : LREAL; (* seconds since the last call *)
END_VAR
VAR_OUTPUT
    xOk : BOOL;
    xFault : BOOL;
END_VAR
VAR
    lrDiscrepancy : LREAL;
END_VAR
VAR CONSTANT
    lrDiscrepancyMax : LREAL := 0.5;
END_VAR

IF xChannelA <> xChannelB THEN
    lrDiscrepancy := lrDiscrepancy + lrCycle;
ELSE
    lrDiscrepancy := 0.0;
END_IF

IF lrDiscrepancy > lrDiscrepancyMax THEN
    xFault := TRUE;
ELSIF NOT xChannelA AND NOT xChannelB THEN
    xFault := FALSE;
END_IF

xOk := xChannelA AND xChannelB AND NOT xFault;
END_FUNCTION_BLOCK
