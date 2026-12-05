(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 14
* Brief		: Function Block Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Function Block Example

PROGRAM PRG_Main

VAR
	
	iInput			: INT;				// Raw Analog Input
	rVoltage		: REAL;				// Scaled Voltage (V)
	xUpLimit		: BOOL;				// Upper Limit Reached
	xLowLimit		: BOOL;				// Lower Limit Reached
	fbVoltageRead	: FB_ScaleVoltage;	// Voltage Scaling Block
	
END_VAR


// --- Read The Analog Input Through The Function Block ---

fbVoltageRead(
	i_iRawValue	:= iInput,
	o_rVoltage	=> rVoltage,
	o_xUpLimit	=> xUpLimit,
	o_xLowLimit	=> xLowLimit);
