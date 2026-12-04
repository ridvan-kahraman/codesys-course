(*******************************************************************************
* Name		: GVL_Actuators
* Project	: Codesys Course Project 09
* Brief		: Actuators Global Variables
* Version	: v1.0.0
* Date		: 2026-12-03
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Actuators Global Variables

VAR_GLOBAL
	
	ProductsInfeedEnable	: BOOL;	// Command to Enable the Product Production
	
	MovePistonForward		: BOOL;	// Command to Move the Piston Forward
	
	LeverGripper			: BOOL;	// Command to Grab Products on the Lever
	MoveLeverRight			: BOOL;	// Command to Move the Lever Toward the Left
	
	MoveElevatorUp			: BOOL;	// Command to Move the Elevator Up
	MoveElevatorDown		: BOOL;	// Command to Move the Elevator Down
	
	MoveDrillUp				: BOOL;	// Command to Move the Drill Up
	MoveDrillDown			: BOOL;	// Command to Move the Drill Down
	
	DrillActuation			: BOOL;	// Command to Run the Drill
	AirActuation			: BOOL;	// Command to Run the Air Actuator
	
	MoveTable				: BOOL;	// Command to Move the Rotating Table
	TableGripper			: BOOL;	// Command to Grab Products on the Table
	
END_VAR
