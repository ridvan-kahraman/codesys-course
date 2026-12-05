(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 04
* Brief		: Up Counter (CTU) Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Up Counter (CTU) Example

PROGRAM PRG_Main

VAR
	
	ctuSensorCount	: CTU;				// Up Counter
	xSensor			: BOOL := FALSE;	// Sensor Input
	xReset			: BOOL := FALSE;	// Counter Reset
	xMotor			: BOOL;				// Motor Output
	wCountingValue	: WORD;				// Current Count
	
END_VAR


// --- Motor Runs After 4 Sensor Pulses ---

ctuSensorCount(CU := xSensor, RESET := xReset, PV := 4);
xMotor := ctuSensorCount.Q;
wCountingValue := ctuSensorCount.CV;
