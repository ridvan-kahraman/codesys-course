(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 01
* Brief		: Button and Motor Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Button and Motor Example

PROGRAM PRG_Main

VAR
	
	xStart	: BOOL;	// Start Button
	xMotor	: BOOL;	// Motor Output
	
END_VAR


// --- Motor Runs While Start Button Is Pressed ---

IF xStart THEN
	
	xMotor := TRUE;
	
ELSE
	
	xMotor := FALSE;
	
END_IF

(*
	Same Logic In One Line: xMotor := xStart;
*)
