(*******************************************************************************
* Name		: GVL_Actuators
* Project	: Codesys Course Project 06
* Brief		: Actuators Global Variables
* Version	: v1.0.0
* Date		: 2026-12-03
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Actuators Global Variables

VAR_GLOBAL
	
	ProductsInfeedEnable	: BOOL;	// Command to Enable the Product Production
	
	g_xMovePistonForward	: BOOL;	// Command to Move the Piston Forward
	
	LeverGripper			: BOOL;	// Command to Grab Products on the Lever
	g_xMoveLeverRight		: BOOL;	// Command to Move the Lever Toward the Left
	
	g_xMoveElevatorUp		: BOOL;	// Command to Move the Elevator Up
	g_xMoveElevatorDown		: BOOL;	// Command to Move the Elevator Down
	
	g_xMoveDrillUp			: BOOL;	// Command to Move the Drill Up
	g_xMoveDrillDown		: BOOL;	// Command to Move the Drill Down
	
	g_xDrillActuation		: BOOL;	// Command to Run the Drill
	AirActuation			: BOOL;	// Command to Run the Air Actuator
	
	g_xMoveTable			: BOOL;	// Command to Move the Rotating Table
	TableGripper			: BOOL;	// Command to Grab Products on the Table
	
END_VAR
