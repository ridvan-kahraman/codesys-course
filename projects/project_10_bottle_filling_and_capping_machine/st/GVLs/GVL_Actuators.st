(*******************************************************************************
* Name		: GVL_Actuators
* Project	: Codesys Course Project 10
* Brief		: Actuators and Lamps of the Filling and Capping Line
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Actuators and Lamps of the Filling and Capping Line

{attribute 'qualified_only'}

VAR_GLOBAL

	// Conveyor
	g_xConveyorRun		: BOOL;		// Conveyor Motor Run

	// Filling Station
	g_xFillStopper		: BOOL;		// Fill Stopper Out (Holds the Bottle)
	g_xNozzleLower		: BOOL;		// Lower the Filling Nozzle (Spring Return Up)
	g_xFillValve		: BOOL;		// Fill Valve Open

	// Capping Station
	g_xCapStopper		: BOOL;		// Cap Stopper Out (Holds the Bottle)
	g_xCapperLower		: BOOL;		// Lower the Capping Head (Spring Return Up)
	g_xCapperTwist		: BOOL;		// Capping Spindle Turns

	// Lamps
	g_xLampRun			: BOOL;		// Green Lamp: Line Running
	g_xLampFault		: BOOL;		// Red Lamp: Line Fault (Blinks Until Reset)

END_VAR
