(*******************************************************************************
* Name		: GlobalVariables
* Project	: Codesys Course Project 04
* Brief		: Global Variables
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Global Variables

VAR_GLOBAL
	
	FloorButtons			: ARRAY[0..10] OF BOOL;	// Floor Buttons
	CurrentElevatorFloor	: UDINT;				// Current Elevator Floor
	g_xOnFloor				: BOOL;					// On Floor
	
	g_xCmdElevatorUp		: BOOL;					// Cmd Elevator Up
	g_xCmdElevatorDown		: BOOL;					// Cmd Elevator Down
	
END_VAR
