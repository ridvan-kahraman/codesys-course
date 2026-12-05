(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 15
* Brief		: Edge Detection (R_TRIG, F_TRIG) Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Edge Detection (R_TRIG, F_TRIG) Example

PROGRAM PRG_Main

VAR
	
	ftSensor1	: F_TRIG;	// Sensor 1 Falling Edge Detector
	rtSensor2	: R_TRIG;	// Sensor 2 Rising Edge Detector
	xSensor1	: BOOL;		// Sensor 1
	xSensor1Q	: BOOL;		// Sensor 1 Falling Edge
	xSensor2	: BOOL;		// Sensor 2
	xSensor2Q	: BOOL;		// Sensor 2 Rising Edge
	xLamp1		: BOOL;		// Lamp 1 Output
	xLamp2		: BOOL;		// Lamp 2 Output
	xReset		: BOOL;		// Reset Button
	
END_VAR


// --- Falling Edge Of Sensor 1 ---

ftSensor1(CLK := xSensor1);
xSensor1Q := ftSensor1.Q;



// --- Rising Edge Of Sensor 2 ---

rtSensor2(CLK := xSensor2);
xSensor2Q := rtSensor2.Q;



// --- Each Edge Latches Its Lamp ---

IF xSensor1Q THEN
	
	xLamp1 := TRUE;
	
END_IF

IF xSensor2Q THEN
	
	xLamp2 := TRUE;
	
END_IF



// --- Reset Turns Both Lamps Off ---

IF xReset THEN
	
	xLamp1 := FALSE;
	xLamp2 := FALSE;
	
END_IF
