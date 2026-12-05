(*******************************************************************************
* Name		: FB_ScaleVoltage
* Project	: Codesys Course Example 14
* Brief		: Scale Raw Analog Input And Check Limits
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Scale Raw Analog Input And Check Limits

FUNCTION_BLOCK FB_ScaleVoltage

VAR_INPUT
	
	i_iRawValue	: INT;	// Raw Analog Value (0..32767)
	
END_VAR

VAR_OUTPUT
	
	o_rVoltage	: REAL;	// Scaled Voltage (V)
	o_xUpLimit	: BOOL;	// Above 8 V
	o_xLowLimit	: BOOL;	// Below 2 V
	
END_VAR


// --- Scale The Raw Value To 0..10 V And Check The Limits ---

o_rVoltage := REAL#10.0 * INT_TO_REAL(i_iRawValue) / REAL#32767.0;

IF o_rVoltage > REAL#8.0 THEN
	
	o_xUpLimit := TRUE;
	
ELSIF o_rVoltage < REAL#2.0 THEN
	
	o_xLowLimit := TRUE;
	
ELSE
	
	o_xUpLimit := FALSE;
	o_xLowLimit := FALSE;
	
END_IF
