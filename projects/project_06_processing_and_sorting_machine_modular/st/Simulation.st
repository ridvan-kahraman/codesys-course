(*******************************************************************************
* Name		: Simulation
* Project	: Codesys Course Project 06
* Brief		: Simulation Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Simulation Program

PROGRAM Simulation

VAR
	
	tonNewProduct							: TON;				// New Product
	tNewProduct								: TIME := T#2S;		// New Product
	
	tonDrill								: TON;				// Drill
	tDrill									: TIME := T#1.5S;	// Drill
	xNewProduct								: BOOL;				// New Product
	
	xProductOnPistonColor					: BOOL;				// Product On Piston Color
	xProductOnLeverColor					: BOOL;				// Product On Lever Color
	xProductOnElevatorColor					: BOOL;				// Product On Elevator Color
	xProductOnAirColor						: BOOL;				// Product On Air Color
	xProductOnAirDrilled					: BOOL;				// Product On Air Drilled
	xProductOnTableColor					: BOOL;				// Product On Table Color
	xProductOnTableDrilled					: BOOL;				// Product On Table Drilled
	
	xProductOnPiston						: BOOL;				// Product On Piston
	xProductOnLever							: BOOL;				// Product On Lever
	xProductOnElevator						: BOOL;				// Product On Elevator
	xProductOnAir							: BOOL;				// Product On Air
	xProductOnTable							: BOOL;				// Product On Table
	
	xPistonForward							: BOOL;				// Piston Forward
	xPistonBackward							: BOOL;				// Piston Backward
	lrPistonPosition						: LREAL;			// Piston Position
	lrProductOnPistonPosition				: LREAL;			// Product On Piston Position
	
	xLeverForward							: BOOL;				// Lever Forward
	xLeverBackward							: BOOL;				// Lever Backward
	lrLeverPosition							: LREAL;			// Lever Position
	xLeverGripper							: BOOL;				// Lever Gripper
	
	xElevatorForward						: BOOL;				// Elevator Forward
	xElevatorBackward						: BOOL;				// Elevator Backward
	lrElevatorPosition						: LREAL;			// Elevator Position
	
	xDrillingForward						: BOOL;				// Drilling Forward
	xDrillingBackward						: BOOL;				// Drilling Backward
	lrDrillingPosition						: LREAL;			// Drilling Position
	
	xAirForward								: BOOL;				// Air Forward
	lrAirPosition							: LREAL;			// Air Position
	lrProductOnAirPosition					: LREAL;			// Product On Air Position
	
	xTableForward							: BOOL;				// Table Forward
	lrTablePosition							: LREAL;			// Table Position
	xTableGripper							: BOOL;				// Table Gripper
	
	xDrillingActuator						: BOOL;				// Drilling Actuator
	uiProductCounter						: UINT;				// Product Counter
	
	xClearProducts							: BOOL;				// Clear Products
	
	// Actuator Force Variables
	
	MovePistonForwardForceFALSE				: BOOL;				// Move Piston Forward Force FALSE
	MovePistonForwardForceTRUE				: BOOL;				// Move Piston Forward Force TRUE
	LeverGripperForceFALSE					: BOOL;				// Lever Gripper Force FALSE
	LeverGripperForceTRUE					: BOOL;				// Lever Gripper Force TRUE
	MoveLeverRightForceFALSE				: BOOL;				// Move Lever Right Force FALSE
	MoveLeverRightForceTRUE					: BOOL;				// Move Lever Right Force TRUE
	MoveElevatorUpForceFALSE				: BOOL;				// Move Elevator Up Force FALSE
	MoveElevatorUpForceTRUE					: BOOL;				// Move Elevator Up Force TRUE
	MoveElevatorDownForceFALSE				: BOOL;				// Move Elevator Down Force FALSE
	MoveElevatorDownForceTRUE				: BOOL;				// Move Elevator Down Force TRUE
	MoveDrillUpForceFALSE					: BOOL;				// Move Drill Up Force FALSE
	MoveDrillUpForceTRUE					: BOOL;				// Move Drill Up Force TRUE
	MoveDrillDownForceFALSE					: BOOL;				// Move Drill Down Force FALSE
	MoveDrillDownForceTRUE					: BOOL;				// Move Drill Down Force TRUE
	DrillActuationForceFALSE				: BOOL;				// Drill Actuation Force FALSE
	DrillActuationForceTRUE					: BOOL;				// Drill Actuation Force TRUE
	AirActuationForceFALSE					: BOOL;				// Air Actuation Force FALSE
	AirActuationForceTRUE					: BOOL;				// Air Actuation Force TRUE
	MoveTableForceFALSE						: BOOL;				// Move Table Force FALSE
	MoveTableForceTRUE						: BOOL;				// Move Table Force TRUE
	TableGripperForceFALSE					: BOOL;				// Table Gripper Force FALSE
	TableGripperForceTRUE					: BOOL;				// Table Gripper Force TRUE
	
	// Sensor Force Variables
	
	PistonStartPositionSensorForceTRUE		: BOOL;				// Piston Start Position Sensor Force TRUE
	PistonStartPositionSensorForceFALSE		: BOOL;				// Piston Start Position Sensor Force FALSE
	ProductForLeverPickupForceTRUE			: BOOL;				// Product For Lever Pickup Force TRUE
	ProductForLeverPickupForceFALSE			: BOOL;				// Product For Lever Pickup Force FALSE
	LeverLeftPositionSensorForceTRUE		: BOOL;				// Lever Left Position Sensor Force TRUE
	LeverLeftPositionSensorForceFALSE		: BOOL;				// Lever Left Position Sensor Force FALSE
	LeverRightPositionSensorForceTRUE		: BOOL;				// Lever Right Position Sensor Force TRUE
	LeverRightPositionSensorForceFALSE		: BOOL;				// Lever Right Position Sensor Force FALSE
	ProductOnElevatorForceTRUE				: BOOL;				// Product On Elevator Force TRUE
	ProductOnElevatorForceFALSE				: BOOL;				// Product On Elevator Force FALSE
	ElevatorBottomSensorForceTRUE			: BOOL;				// Elevator Bottom Sensor Force TRUE
	ElevatorBottomSensorForceFALSE			: BOOL;				// Elevator Bottom Sensor Force FALSE
	ElevatorTopSensorForceTRUE				: BOOL;				// Elevator Top Sensor Force TRUE
	ElevatorTopSensorForceFALSE				: BOOL;				// Elevator Top Sensor Force FALSE
	DrillBottomSensorForceTRUE				: BOOL;				// Drill Bottom Sensor Force TRUE
	DrillBottomSensorForceFALSE				: BOOL;				// Drill Bottom Sensor Force FALSE
	DrillTopSensorForceTRUE					: BOOL;				// Drill Top Sensor Force TRUE
	DrillTopSensorForceFALSE				: BOOL;				// Drill Top Sensor Force FALSE
	ProductOnDrillingStationForceTRUE		: BOOL;				// Product On Drilling Station Force TRUE
	ProductOnDrillingStationForceFALSE		: BOOL;				// Product On Drilling Station Force FALSE
	ProductOnTableEntryForceTRUE			: BOOL;				// Product On Table Entry Force TRUE
	ProductOnTableEntryForceFALSE			: BOOL;				// Product On Table Entry Force FALSE
	TablePickupPositionSensorForceTRUE		: BOOL;				// Table Pickup Position Sensor Force TRUE
	TablePickupPositionSensorForceFALSE		: BOOL;				// Table Pickup Position Sensor Force FALSE
	TableBlueDropPositionSensorForceTRUE	: BOOL;				// Table Blue Drop Position Sensor Force TRUE
	TableBlueDropPositionSensorForceFALSE	: BOOL;				// Table Blue Drop Position Sensor Force FALSE
	TableRedDropPositionSensorForceTRUE		: BOOL;				// Table Red Drop Position Sensor Force TRUE
	TableRedDropPositionSensorForceFALSE	: BOOL;				// Table Red Drop Position Sensor Force FALSE
	
END_VAR

VAR CONSTANT
	
	c_lrPistonLowerLimit			: LREAL := 0;	// Piston Lower Limit
	c_lrPistonUpperLimit			: LREAL := 170;	// Piston Upper Limit
	c_lrPistonIncrement				: LREAL := 1;	// Piston Increment
	
	c_lrLeverLowerLimit				: LREAL := 0;	// Lever Lower Limit
	c_lrLeverUpperLimit				: LREAL := 180;	// Lever Upper Limit
	c_lrLeverObstructionPosition	: LREAL := 140;	// Lever Obstruction Position
	c_lrLeverIncrement				: LREAL := 1;	// Lever Increment
	
	c_lrElevatorLowerLimit			: LREAL := 0;	// Elevator Lower Limit
	c_lrElevatorUpperLimit			: LREAL := 280;	// Elevator Upper Limit
	c_lrElevatorIncrement			: LREAL := 2;	// Elevator Increment
	
	c_lrDrillingLowerLimit			: LREAL := 0;	// Drilling Lower Limit
	c_lrDrillingUpperLimit			: LREAL := 80;	// Drilling Upper Limit
	c_lrDrillingIncrement			: LREAL := 1;	// Drilling Increment
	
	c_lrAirLowerLimit				: LREAL := 0;	// Air Lower Limit
	c_lrAirUpperLimit				: LREAL := 280;	// Air Upper Limit
	c_lrAirIncrement				: LREAL := 5;	// Air Increment
	
	c_lrTableIncrement				: LREAL := 1.2;	// Table Increment
	
END_VAR


// --- Actuator Forces ---

IF MovePistonForwardForceTRUE THEN
	
	g_xMovePistonForward := TRUE;
	
ELSIF MovePistonForwardForceFALSE THEN
	
	g_xMovePistonForward := FALSE;
	
END_IF

IF LeverGripperForceTRUE THEN
	
	LeverGripper := TRUE;
	
ELSIF LeverGripperForceFALSE THEN
	
	LeverGripper := FALSE;
	
END_IF

IF MoveLeverRightForceTRUE THEN
	
	g_xMoveLeverRight := TRUE;
	
ELSIF MoveLeverRightForceFALSE THEN
	
	g_xMoveLeverRight := FALSE;
	
END_IF

IF MoveElevatorUpForceTRUE THEN
	
	g_xMoveElevatorUp := TRUE;
	
ELSIF MoveElevatorUpForceFALSE THEN
	
	g_xMoveElevatorUp := FALSE;
	
END_IF

IF MoveElevatorDownForceTRUE THEN
	
	g_xMoveElevatorDown := TRUE;
	
ELSIF MoveElevatorDownForceFALSE THEN
	
	g_xMoveElevatorDown := FALSE;
	
END_IF

IF MoveDrillUpForceTRUE THEN
	
	g_xMoveDrillUp := TRUE;
	
ELSIF MoveDrillUpForceFALSE THEN
	
	g_xMoveDrillUp := FALSE;
	
END_IF

IF MoveDrillDownForceTRUE THEN
	
	g_xMoveDrillDown := TRUE;
	
ELSIF MoveDrillDownForceFALSE THEN
	
	g_xMoveDrillDown := FALSE;
	
END_IF

IF DrillActuationForceTRUE THEN
	
	g_xDrillActuation := TRUE;
	
ELSIF DrillActuationForceFALSE THEN
	
	g_xDrillActuation := FALSE;
	
END_IF

IF AirActuationForceTRUE THEN
	
	AirActuation := TRUE;
	
ELSIF AirActuationForceFALSE THEN
	
	AirActuation := FALSE;
	
END_IF

IF MoveTableForceTRUE THEN
	
	g_xMoveTable := TRUE;
	
ELSIF MoveTableForceFALSE THEN
	
	g_xMoveTable := FALSE;
	
END_IF

IF TableGripperForceTRUE THEN
	
	TableGripper := TRUE;
	
ELSIF TableGripperForceFALSE THEN
	
	TableGripper := FALSE;
	
END_IF



// --- Sensors Mapping ---

PistonStartPositionSensor := lrPistonPosition <= c_lrPistonLowerLimit;
ProductOnPistonStartSensor := lrProductOnPistonPosition <= c_lrPistonLowerLimit AND xProductOnPiston;
ProductForLeverPickup := xProductOnPiston AND lrProductOnPistonPosition = c_lrPistonUpperLimit OR xProductOnLever AND lrLeverPosition = c_lrLeverLowerLimit;
LeverLeftPositionSensor := lrLeverPosition <= c_lrLeverLowerLimit;
LeverRightPositionSensor := lrLeverPosition >= c_lrLeverUpperLimit;
ElevatorBottomSensor := lrElevatorPosition <= c_lrElevatorLowerLimit;
ElevatorTopSensor := lrElevatorPosition >= c_lrElevatorUpperLimit;
DrillTopSensor := lrDrillingPosition <= c_lrDrillingLowerLimit;
DrillBottomSensor := lrDrillingPosition >= c_lrDrillingUpperLimit;



// --- Actuators Mapping ---

xPistonForward := g_xMovePistonForward;
xPistonBackward := NOT g_xMovePistonForward;

xLeverForward := g_xMoveLeverRight;
xLeverBackward := NOT g_xMoveLeverRight;
xLeverGripper	 := LeverGripper;

xElevatorForward := g_xMoveElevatorUp;
xElevatorBackward:= g_xMoveElevatorDown;

xDrillingForward := g_xMoveDrillDown;
xDrillingBackward := g_xMoveDrillUp;
xDrillingActuator := g_xDrillActuation;

xAirForward := AirActuation;

xTableGripper := TableGripper;
xTableForward := g_xMoveTable;

IF StartButton AND NOT ProductsInfeedEnable THEN
	
	xClearProducts := TRUE;
	
END_IF



// --- New Product ---

tonNewProduct(IN:= lrPistonPosition <= c_lrPistonLowerLimit AND NOT xProductOnPiston AND ProductsInfeedEnable, PT:= tNewProduct, Q=> xNewProduct);

IF xNewProduct AND lrPistonPosition <= c_lrPistonLowerLimit AND NOT xProductOnPiston THEN
	
	xProductOnPiston := TRUE;
	lrProductOnPistonPosition := 0;
	xProductOnPistonColor := (GetDateTime()/ULINT#1000*GetDateTime()/ULINT#100*GetDateTime()/ULINT#10) MOD ULINT#2 = ULINT#0;
	
END_IF



// --- Piston Movement ---

IF xPistonForward AND lrPistonPosition < c_lrPistonUpperLimit THEN
	
	lrPistonPosition := lrPistonPosition + c_lrPistonIncrement;
	IF ABS(lrPistonPosition - lrProductOnPistonPosition) <= c_lrPistonIncrement THEN
		
		lrProductOnPistonPosition := lrPistonPosition;
		
	END_IF
	
END_IF
IF xPistonBackward AND lrPistonPosition > c_lrPistonLowerLimit THEN
	
	lrPistonPosition := lrPistonPosition - c_lrPistonIncrement;
	
END_IF



// --- Piston To Lever Transition ---

IF xProductOnPiston AND NOT xProductOnLever AND lrProductOnPistonPosition = c_lrPistonUpperLimit AND lrLeverPosition = c_lrLeverLowerLimit AND xLeverGripper THEN
	
	xProductOnPiston := FALSE;
	xProductOnLever := TRUE;
	xProductOnLeverColor := xProductOnPistonColor;
	
END_IF



// --- Lever Movement ---

IF xLeverForward AND lrLeverPosition < c_lrLeverUpperLimit THEN
	
	lrLeverPosition := lrLeverPosition + c_lrLeverIncrement;
	
ELSIF xLeverBackward AND lrLeverPosition > c_lrLeverLowerLimit THEN
	
	lrLeverPosition := lrLeverPosition - c_lrLeverIncrement;
	
END_IF



// --- Lever to Elevator Transition ---

IF xProductOnLever AND NOT xProductOnElevator AND lrLeverPosition >= c_lrLeverUpperLimit-LREAL#2.0 AND lrElevatorPosition = c_lrElevatorLowerLimit AND NOT xLeverGripper THEN
	
	xProductOnLever := FALSE;
	xProductOnElevator := TRUE;
	xProductOnElevatorColor := xProductOnLeverColor;
	
ELSIF xProductOnLever AND NOT xLeverGripper THEN
	
	xProductOnLever := FALSE;
	
END_IF



// --- Elevator Movement ---

IF xElevatorForward AND lrElevatorPosition < c_lrElevatorUpperLimit AND lrLeverPosition <= c_lrLeverObstructionPosition THEN
	
	lrElevatorPosition := lrElevatorPosition + c_lrElevatorIncrement;
	
ELSIF xElevatorBackward AND lrElevatorPosition > c_lrElevatorLowerLimit AND lrLeverPosition <= c_lrLeverObstructionPosition THEN
	
	lrElevatorPosition := lrElevatorPosition - c_lrElevatorIncrement;
	
END_IF



// --- Elevator To Air Transition ---

IF xProductOnElevator AND NOT xProductOnAir AND lrElevatorPosition >= c_lrElevatorUpperLimit-LREAL#2.0 AND lrAirPosition = c_lrAirLowerLimit THEN
	
	xProductOnElevator := FALSE;
	xProductOnAir := TRUE;
	lrProductOnAirPosition := 0;
	xProductOnAirColor := xProductOnElevatorColor;
	
END_IF

// Drilling Movement
IF xDrillingForward AND lrDrillingPosition < c_lrDrillingUpperLimit THEN
	
	lrDrillingPosition := lrDrillingPosition + c_lrDrillingIncrement;
	
END_IF

IF xDrillingBackward AND lrDrillingPosition > c_lrDrillingLowerLimit THEN
	
	lrDrillingPosition := lrDrillingPosition - c_lrDrillingIncrement;
	
END_IF



// --- Drilling Simulation ---

tonDrill(IN:= lrDrillingPosition >= c_lrDrillingUpperLimit AND xDrillingActuator AND xProductOnAir, PT:= tDrill);
IF tonDrill.Q THEN
	
	xProductOnAirDrilled := TRUE;
	
END_IF



// --- Air Movement ---

IF xAirForward AND lrProductOnAirPosition < c_lrAirUpperLimit THEN
	
	lrProductOnAirPosition := lrProductOnAirPosition + LREAL#1.0;
	
END_IF



// --- Air to Table Transition ---

IF xProductOnAir AND NOT xProductOnTable AND lrProductOnAirPosition >= c_lrAirUpperLimit -LREAL#2.0 AND (lrTablePosition <= LREAL#5.0 OR lrTablePosition >= LREAL#355.0) AND xTableGripper THEN
	
	xProductOnTable := TRUE;
	xProductOnAir := FALSE;
	xProductOnTableColor := xProductOnAirColor;
	xProductOnTableDrilled := xProductOnAirDrilled;
	xProductOnAirDrilled := FALSE;
	
END_IF



// --- Table Movement ---

IF xTableForward THEN
	
	lrTablePosition := lrTablePosition + c_lrTableIncrement;
	IF lrTablePosition > LREAL#360.0 THEN
		
		lrTablePosition := lrTablePosition - LREAL#360.0;
		
	ELSIF lrTablePosition < LREAL#0.0 THEN
		
		lrTablePosition := lrTablePosition + LREAL#360.0;
		
	END_IF
	
END_IF

IF xProductOnTable AND NOT xTableGripper THEN
	
	xProductOnTable := FALSE;
	xProductOnTableDrilled := FALSE;
	
END_IF

ProductOnDrillingStation := xProductOnAir AND lrProductOnAirPosition <= c_lrAirLowerLimit;
ProductOnElevator := xProductOnElevator;
ProductOnTableEntry := (xProductOnAir AND (lrProductOnAirPosition >= c_lrAirUpperLimit -LREAL#1.0)) OR (xProductOnTable AND (lrTablePosition <= LREAL#4.0 OR lrTablePosition >= LREAL#356.0));
TablePickupPositionSensor := lrTablePosition <= LREAL#1.0 OR lrTablePosition >= LREAL#359.0;
TableBlueDropPositionSensor := lrTablePosition >= LREAL#118.0 AND lrTablePosition <= LREAL#122.0;
TableRedDropPositionSensor := lrTablePosition >= LREAL#238.0 AND lrTablePosition <= LREAL#242.0;

IF (xProductOnAir AND lrProductOnAirPosition >= c_lrAirUpperLimit-LREAL#4.0) THEN
	
	g_xColorSensor := xProductOnAirColor;
	
ELSIF (xProductOnTable AND TablePickupPositionSensor) THEN
	
	g_xColorSensor := xProductOnTableColor;
	
ELSE
	
	g_xColorSensor := FALSE;
	
END_IF

IF xClearProducts THEN
	
	xProductOnPiston	:= FALSE;
	xProductOnLever		:= FALSE;
	xProductOnElevator	:= FALSE;
	xProductOnAir	:= FALSE;
	xProductOnTable		:= FALSE;
	xProductOnAirDrilled := FALSE;
	xProductOnTableDrilled := FALSE;
	xClearProducts := FALSE;
	
END_IF



// --- Sensor Forces ---

IF PistonStartPositionSensorForceTRUE THEN
	
	PistonStartPositionSensor := TRUE;
	
ELSIF PistonStartPositionSensorForceFALSE THEN
	
	PistonStartPositionSensor := FALSE;
	
END_IF

IF ProductForLeverPickupForceTRUE THEN
	
	ProductForLeverPickup := TRUE;
	
ELSIF ProductForLeverPickupForceFALSE THEN
	
	ProductForLeverPickup := FALSE;
	
END_IF

IF LeverLeftPositionSensorForceTRUE THEN
	
	LeverLeftPositionSensor := TRUE;
	
ELSIF LeverLeftPositionSensorForceFALSE THEN
	
	LeverLeftPositionSensor := FALSE;
	
END_IF

IF LeverRightPositionSensorForceTRUE THEN
	
	LeverRightPositionSensor:= TRUE;
	
ELSIF LeverRightPositionSensorForceFALSE THEN
	
	LeverRightPositionSensor := FALSE;
	
END_IF

IF ProductOnElevatorForceTRUE THEN
	
	ProductOnElevator := TRUE;
	
ELSIF ProductOnElevatorForceFALSE THEN
	
	ProductOnElevator := FALSE;
	
END_IF

IF ElevatorBottomSensorForceTRUE THEN
	
	ElevatorBottomSensor := TRUE;
	
ELSIF ElevatorBottomSensorForceFALSE THEN
	
	ElevatorBottomSensor := FALSE;
	
END_IF

IF ElevatorTopSensorForceTRUE THEN
	
	ElevatorTopSensor := TRUE;
	
ELSIF ElevatorTopSensorForceFALSE THEN
	
	ElevatorTopSensor := FALSE;
	
END_IF

IF DrillBottomSensorForceTRUE THEN
	
	DrillBottomSensor := TRUE;
	
ELSIF DrillBottomSensorForceFALSE THEN
	
	DrillBottomSensor := FALSE;
	
END_IF

IF DrillTopSensorForceTRUE THEN
	
	DrillTopSensor := TRUE;
	
ELSIF DrillTopSensorForceFALSE THEN
	
	DrillTopSensor := FALSE;
	
END_IF

IF ProductOnDrillingStationForceTRUE THEN
	
	ProductOnDrillingStation := TRUE;
	
ELSIF ProductOnDrillingStationForceFALSE THEN
	
	ProductOnDrillingStation := FALSE;
	
END_IF

IF ProductOnTableEntryForceTRUE THEN
	
	ProductOnTableEntry := TRUE;
	
ELSIF ProductOnTableEntryForceFALSE THEN
	
	ProductOnTableEntry := FALSE;
	
END_IF

IF TablePickupPositionSensorForceTRUE THEN
	
	TablePickupPositionSensor := TRUE;
	
ELSIF TablePickupPositionSensorForceFALSE THEN
	
	TablePickupPositionSensor := FALSE;
	
END_IF

IF TableBlueDropPositionSensorForceTRUE THEN
	
	TableBlueDropPositionSensor := TRUE;
	
ELSIF TableBlueDropPositionSensorForceFALSE THEN
	
	TableBlueDropPositionSensor := FALSE;
	
END_IF

IF TableRedDropPositionSensorForceTRUE THEN
	
	TableRedDropPositionSensor := TRUE;
	
ELSIF TableRedDropPositionSensorForceFALSE THEN
	
	TableRedDropPositionSensor := FALSE;
	
END_IF
