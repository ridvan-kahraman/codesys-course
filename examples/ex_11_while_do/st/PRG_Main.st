(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 11
* Brief		: WHILE DO Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// WHILE DO Example

PROGRAM PRG_Main

VAR
	
	xDecrease		: BOOL;		// Decrease Enable
	xDecreaseButton	: BOOL;		// Decrease Button
	xIncrease		: BOOL;		// Increase Enable
	xIncreaseButton	: BOOL;		// Increase Button
	iValue			: INT := 0;	// Value (0..100)
	
END_VAR


// --- Increase Or Decrease The Value In Steps Of 10 Within 0..100 ---

WHILE xIncrease AND xIncreaseButton AND iValue < INT#100 DO
	
	iValue := iValue + INT#10;
	xIncreaseButton := FALSE;
	EXIT;
	
END_WHILE

WHILE xDecrease AND xDecreaseButton AND iValue > INT#0 DO
	
	iValue := iValue - INT#10;
	xDecreaseButton := FALSE;
	EXIT;
	
END_WHILE
