(*******************************************************************************
* Name		: FN_ScaleVoltage
* Project	: Codesys Course Example 13
* Brief		: Scale Raw Analog Input To Volts
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Scale Raw Analog Input To Volts

FUNCTION FN_ScaleVoltage : REAL

VAR_INPUT
	
	i_iRawValue	: INT;	// Raw Analog Value (0..32767)
	
END_VAR


// --- Scale The Raw Value To 0..10 V ---

FN_ScaleVoltage := REAL#10.0 * INT_TO_REAL(i_iRawValue) / REAL#32767.0;
