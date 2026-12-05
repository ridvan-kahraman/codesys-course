(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 08
* Brief		: Struct (DUT) Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Struct (DUT) Example

PROGRAM PRG_Main

VAR
	
	// stMotor1 : ST_Motor;
	// stMotor2 : ST_Motor;
	astMotors	: ARRAY[1..10] OF ST_Motor;	// Motor Array
	
END_VAR


// --- Main Logic ---

(*
	Single Struct Variant:
	IF stMotor1.xManualStart AND stMotor2.xManualStart THEN
	
		stMotor1.xAutomaticStart := TRUE;
	
	END_IF
*)



// --- Motor 5 Starts Automatically When Motors 3 And 4 Are Started Manually ---

IF astMotors[3].xManualStart AND astMotors[4].xManualStart THEN
	
	astMotors[5].xAutomaticStart := TRUE;
	
END_IF
