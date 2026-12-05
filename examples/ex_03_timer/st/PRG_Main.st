(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 03
* Brief		: On-Delay Timer (TON) Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// On-Delay Timer (TON) Example

PROGRAM PRG_Main

VAR
	
	tonMotorDelay	: TON;	// On-Delay Timer
	xStart			: BOOL;	// Start Button
	xMotor			: BOOL;	// Motor Output
	tElapsedTime	: TIME;	// Elapsed Time
	
END_VAR


// --- Motor Starts 10 s After The Start Button Is Pressed ---

tonMotorDelay(IN := xStart, PT := T#10S);
tElapsedTime := tonMotorDelay.ET;
xMotor := tonMotorDelay.Q;

IF xStart THEN
	
	tonMotorDelay.IN := TRUE;
	
ELSE
	
	tonMotorDelay.IN := FALSE;
	
END_IF
