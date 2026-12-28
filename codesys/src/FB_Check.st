FUNCTION_BLOCK FB_Check
(* Counts test results and keeps the first ten failures. *)
VAR_INPUT
    sTest : STRING(80);
    xPass : BOOL;
END_VAR
VAR_OUTPUT
    iPassed : INT;
    iFailed : INT;
    asFailures : ARRAY[1..10] OF STRING(80);
END_VAR

IF xPass THEN
    iPassed := iPassed + 1;
ELSE
    iFailed := iFailed + 1;
    IF iFailed <= 10 THEN
        asFailures[iFailed] := sTest;
    END_IF
END_IF
END_FUNCTION_BLOCK
