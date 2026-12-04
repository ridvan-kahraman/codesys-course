(*******************************************************************************
* Name		: GVL_Main
* Project	: Codesys Course Project 01
* Brief		: Main Global Variables
* Version	: v1.0.0
* Date		: 2026-12-03
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Main Global Variables

VAR_GLOBAL
	
	start		: BOOL;	// Start
	stop		: BOOL;	// Stop
	
	sensor1		: BOOL;	// Sensor1
	sensor2		: BOOL;	// Sensor2
	sensor3		: BOOL;	// Sensor3
	
	conveyor1	: BOOL;	// Conveyor1
	conveyor2	: BOOL;	// Conveyor2
	conveyor3	: BOOL;	// Conveyor3
	
	piston		: BOOL;	// Piston
	
	C1			: CTU;	// C1
	C2			: CTU;	// C2
	C3			: CTU;	// C3
	
	val1		: WORD;	// Val1
	val2		: WORD;	// Val2
	val3		: WORD;	// Val3
	
	T1			: TON;	// T1
	elapsedTime	: TIME;	// Elapsed Time
	
END_VAR
