(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 05
* Brief		: Set and Reset Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Set and Reset Example

PROGRAM PRG_Main

VAR
	
	xMotor	: BOOL;	// Motor Output
	xStart	: BOOL;	// Start Button
	xStop	: BOOL;	// Stop Button
	
END_VAR


// --- Start Button Sets The Motor, Stop Button Resets It ---

xMotor S= xStart;
xMotor R= xStop;
