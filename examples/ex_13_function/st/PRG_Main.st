(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 13
* Brief		: Function Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Function Example

PROGRAM PRG_Main

VAR
	
	rVoltage	: REAL;	// Scaled Voltage (V)
	iInput		: INT;	// Raw Analog Input
	
END_VAR


// --- Convert The Raw Analog Input To Volts ---

rVoltage := FN_ScaleVoltage(i_iRawValue := iInput);
