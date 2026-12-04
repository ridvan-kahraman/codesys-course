(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 07
* Brief		: FOR Loop Example
* Version	: v1.0.0
* Date		: 2026-12-02
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// FOR Loop Example

PROGRAM PRG_Main

VAR
	
	arValues	: ARRAY[0..4] OF REAL := [10, 20, 30, 40, 50];	// Values To Average
	iIndex		: INT := 0;										// Loop Index
	rAverage	: REAL := 0;									// Average Value
	
END_VAR


// Average Of The Array Values

rAverage := 0;

FOR iIndex := 0 TO 4 DO
	
	rAverage := rAverage + arValues[iIndex];
	
END_FOR

rAverage := rAverage / 5;
