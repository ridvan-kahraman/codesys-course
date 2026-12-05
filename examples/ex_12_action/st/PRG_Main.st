(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 12
* Brief		: Action Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Action Example

PROGRAM PRG_Main

VAR
	
	iNum	: INT := 0;	// Selected Lamp Number
	xLamp1	: BOOL;		// Lamp 1 Output
	xLamp2	: BOOL;		// Lamp 2 Output
	xLamp3	: BOOL;		// Lamp 3 Output
	start	: BOOL;		// Start Button (Used In Ladder Action ACT)
	motor	: BOOL;		// Motor Output (Used In Ladder Action ACT)
	
END_VAR


// --- Turn On The Lamp Selected By iNum, All Others Off ---

CASE iNum OF
	
	0:
		
		xLamp1 := FALSE;
		xLamp2 := FALSE;
		xLamp3 := FALSE;
		
	1:
		
		xLamp1 := TRUE;
		xLamp2 := FALSE;
		xLamp3 := FALSE;
		
	2:
		
		xLamp1 := FALSE;
		xLamp2 := TRUE;
		xLamp3 := FALSE;
		
	3:
		
		xLamp1 := FALSE;
		xLamp2 := FALSE;
		xLamp3 := TRUE;
	
ELSE
	
	xLamp1 := FALSE;
	xLamp2 := FALSE;
	xLamp3 := FALSE;
	
END_CASE



// --- Run The Ladder Action: Start Button Drives The Motor ---

ACT();
