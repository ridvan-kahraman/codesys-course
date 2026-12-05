(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 09
* Brief		: Visualization Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Visualization Example

PROGRAM PRG_Main

VAR
	
	astMotors	: ARRAY[1..3] OF ST_Motor;	// Motor Array
	
END_VAR


// --- Motor 3 Runs Automatically While Motors 1 And 2 Are Started Manually ---

IF astMotors[1].xManualStart AND astMotors[2].xManualStart THEN
	
	astMotors[3].xAutomaticStart := TRUE;
	
ELSE
	
	astMotors[3].xAutomaticStart := FALSE;
	
END_IF
