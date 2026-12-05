(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 02
* Brief		: Exclusive OR (XOR) Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Exclusive OR (XOR) Example

PROGRAM PRG_Main

VAR
	
	xButton1	: BOOL;	// Button 1
	xButton2	: BOOL;	// Button 2
	xMotor		: BOOL;	// Motor Output
	
END_VAR


// --- Motor Runs When Exactly One Button Is Pressed ---

IF (xButton1 AND NOT xButton2) OR (NOT xButton1 AND xButton2) THEN
	
	xMotor := TRUE;
	
ELSE
	
	xMotor := FALSE;
	
END_IF

(*
	Same Logic In One Line: xMotor := xButton1 XOR xButton2;
*)
