(*******************************************************************************
* Name		: GVL_Sensors
* Project	: Codesys Course Project 08
* Brief		: Sensors Global Variables
* Version	: v1.0.0
* Date		: 2026-12-03
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Sensors Global Variables

VAR_GLOBAL
	
	ProductOnPistonStartSensor	: BOOL;	// TRUE: Product Present at the Start Position of the Piston
	PistonStartPositionSensor	: BOOL;	// TRUE: Piston Is at Its Negative Limit
	
	ProductForLeverPickup		: BOOL;	// TRUE: Product Present at the Lever Left Position
	LeverLeftPositionSensor		: BOOL;	// TRUE: The Lever Is at the Left Position
	LeverRightPositionSensor	: BOOL;	// TRUE: The Lever Is at the Right Position
	
	ProductOnElevator			: BOOL;	// TRUE: Product Present on the Elevetor
	ElevatorBottomSensor		: BOOL;	// TRUE: The Elevator Is at Its Bottom Position
	ElevatorTopSensor			: BOOL;	// TRUE: The Elevator Is at Its Top Position
	
	ProductOnDrillingStation	: BOOL;	// TRUE: Product Present Below the Drill
	DrillBottomSensor			: BOOL;	// TRUE: The Drill Is at Its Bottom Position
	DrillTopSensor				: BOOL;	// TRUE: The Drill Is at Its Top Position
	
	ProductOnTableEntry			: BOOL;	// TRUE: Product Present at the Table Entry
	g_xColorSensor				: BOOL;	// Color Detected at the Table Pickup Position - TRUE: Blue, FALSE: Red
	
	TablePickupPositionSensor	: BOOL;	// TRUE: The Rotating Table Grippper Is at the Pickup Position
	TableBlueDropPositionSensor	: BOOL;	// TRUE: The Rotating Table Grippper Is at the Blue Drop Position
	TableRedDropPositionSensor	: BOOL;	// TRUE: The Rotating Table Grippper Is at the Red Drop Position
	
END_VAR
