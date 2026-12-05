(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 20
* Brief		: Hysteresis Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Hysteresis Example

PROGRAM PRG_Main

VAR
	
	iCurrentTemp	: INT;			// Current Temperature
	iLowTemp		: INT := 23;	// Lower Limit
	iHighTemp		: INT := 27;	// Upper Limit
	xHeaterOnOff	: BOOL;			// Heater (Simple On/Off)
	xHeaterHyst		: BOOL;			// Heater (With Hysteresis)
	fbHysteresis	: HYSTERESIS;	// Hysteresis Block
	
END_VAR


// --- Simple On/Off: Heater On At Or Below The Midpoint ---

IF iCurrentTemp <= (iLowTemp + iHighTemp) / INT#2 THEN
	
	xHeaterOnOff := TRUE;
	
ELSE
	
	xHeaterOnOff := FALSE;
	
END_IF



// --- Same Task With Hysteresis Between 23 And 27 ---

fbHysteresis(IN := iCurrentTemp, HIGH := 27, LOW := 23, OUT => xHeaterHyst);
