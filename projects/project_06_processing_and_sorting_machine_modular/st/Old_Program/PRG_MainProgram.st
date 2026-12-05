(*******************************************************************************
* Name		: PRG_MainProgram
* Project	: Codesys Course Project 06
* Brief		: Main Program Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Main Program Program

PROGRAM PRG_MainProgram

VAR
	
	uiState			: UINT;	// State
	xMachineHomed	: BOOL;	// Machine Homed
	tonGenericTimer	: TON;	// Generic Timer
	xProductColor	: BOOL;	// Product Color
	uiHoldState		: UINT;	// Hold State
	xHoldRequest	: BOOL;	// Hold Request
	
END_VAR


// --- Main Logic ---

CASE uiState OF
	
	0:	// Machine Not Running
		
		ProductsInFeedEnable:= FALSE;
		g_xMovePistonForward 	:= FALSE;
		g_xMoveLeverRight		:= FALSE;
		LeverGripper 		:= FALSE;
		g_xMoveElevatorUp 		:= FALSE;
		g_xMoveElevatorDown 	:= FALSE;
		g_xMoveDrillUp 		:= FALSE;
		g_xMoveDrillDown 		:= FALSE;
		g_xDrillActuation 		:= FALSE;
		AirActuation 		:= FALSE;
		g_xMoveTable			:= FALSE;
		TableGripper 		:= FALSE;
		xHoldRequest			:= FALSE;
		
		IF StartButton AND NOT EmergencyButton AND NOT StopButton AND NOT HoldButton THEN
			
			uiState := 10;
			
		END_IF
		
	10:	// Machine Homing
		
		xMachineHomed := PistonStartPositionSensor AND LeverLeftPositionSensor AND
			ElevatorBottomSensor AND DrillTopSensor AND TablePickupPositionSensor;
		
		ProductsInFeedEnable := FALSE;
		LeverGripper := FALSE;
		g_xDrillActuation := FALSE;
		AirActuation := FALSE;
		
		IF xMachineHomed THEN
			
			uiState := 20;
			
		ELSE
			
			// Homing Piston
			IF NOT PistonStartPositionSensor THEN
				
				g_xMovePistonForward := FALSE;
				
			END_IF
			
			// Homing Lever
			IF NOT LeverLeftPositionSensor THEN
				
				g_xMoveLeverRight := FALSE;
				
			END_IF
			
			// Homing Elevator
			IF LeverLeftPositionSensor AND NOT ElevatorBottomSensor THEN
				
				g_xMoveElevatorUp := FALSE;
				g_xMoveElevatorDown := TRUE;
				
			ELSE
				
				g_xMoveElevatorUp := FALSE;
				g_xMoveElevatorDown := FALSE;
				
			END_IF
			
			// Homing Drill
			IF NOT DrillTopSensor THEN
				
				g_xMoveDrillUp := TRUE;
				g_xMoveDrillDown := FALSE;
				
			ELSE
				
				g_xMoveDrillUp := FALSE;
				g_xMoveDrillDown := FALSE;
				
			END_IF
			
			// Homing Table
			IF NOT TablePickupPositionSensor THEN
				
				g_xMoveTable := TRUE;
				
			ELSE
				
				g_xMoveTable := FALSE;
				
			END_IF
			
		END_IF
		
	20:	// Wait for Product
		
		ProductsInfeedEnable := TRUE;
		IF ProductOnPistonStartSensor THEN
			
			uiState := 30;
			
		END_IF
		
	30:	// Move Piston
		
		g_xMovePistonForward := TRUE;
		IF ProductForLeverPickup THEN
			
			g_xMovePistonForward := FALSE;
			uiState := 40;
			
		END_IF
		
	40:	// Start Lever Gripper and Move Lever Right
		
		LeverGripper := TRUE;
		g_xMoveLeverRight := TRUE;
		IF LeverRightPositionSensor THEN
			
			LeverGripper := FALSE;
			uiState := 50;
			
		END_IF
		
	50:	// Move Lever Left
		
		g_xMoveLeverRight := FALSE;
		IF LeverLeftPositionSensor THEN
			
			uiState := 60;
			
		END_IF
		
	60:	// Move Elevator Up
		
		g_xMoveElevatorUp := TRUE;
		g_xMoveElevatorDown := FALSE;
		IF ElevatorTopSensor THEN
			
			g_xMoveElevatorUp := FALSE;
			g_xMoveElevatorDown := TRUE;
			uiState := 70;
			
		END_IF
		
	70:	// Move Elevator Down
		
		g_xMoveElevatorUp := FALSE;
		g_xMoveElevatorDown := TRUE;
		IF ElevatorBottomSensor THEN
			
			g_xMoveElevatorUp := FALSE;
			g_xMoveElevatorDown := FALSE;
			uiState := 80;
			
		END_IF
		
	80:	// Move Drill Down and Activate Drill
		
		g_xDrillActuation := TRUE;
		g_xMoveDrillUp := FALSE;
		g_xMoveDrillDown := TRUE;
		IF DrillBottomSensor THEN
			
			g_xMoveDrillUp := FALSE;
			g_xMoveDrillDown := FALSE;
			uiState := 90;
			
		END_IF
		
	90:	// Wait for Drill
		
		tonGenericTimer.IN := TRUE;
		tonGenericTimer.PT := T#2S;
		IF tonGenericTimer.Q THEN
			
			tonGenericTimer.IN := FALSE;
			g_xDrillActuation := FALSE;
			uiState := 100;
			
		END_IF
		
	100:	// Move Drill Up
		
		g_xMoveDrillUp := TRUE;
		g_xMoveDrillDown := FALSE;
		IF DrillTopSensor THEN
			
			g_xMoveDrillUp := FALSE;
			g_xMoveDrillDown := FALSE;
			uiState := 110;
			
		END_IF
		
	110:	// Move Product Forward With Air Actuation
		
		AirActuation := TRUE;
		IF ProductOnTableEntry THEN
			
			AirActuation := FALSE;
			xProductColor := g_xColorSensor;
			uiState := 120;
			
		END_IF
		
	120:	// Gripper for Product and Move Table
		
		TableGripper := TRUE;
		g_xMoveTable := TRUE;
		IF (NOT xProductColor AND TableRedDropPositionSensor) OR (xProductColor AND TableBlueDropPositionSensor) THEN
			
			g_xMoveTable := FALSE;
			uiState := 130;
			
		END_IF
		
	130:	// Wait for Product to Drop
		
		TableGripper := FALSE;
		tonGenericTimer.IN := TRUE;
		tonGenericTimer.PT := T#0.5S;
		IF tonGenericTimer.Q THEN
			
			tonGenericTimer.IN := FALSE;
			uiState := 140;
			
		END_IF
		
	140:	// Move Table to Pickup Position
		
		g_xMoveTable := TRUE;
		IF TablePickupPositionSensor THEN
			
			g_xMoveTable := FALSE;
			uiState := 20;
			
		END_IF
		
	500:	// Hold Sate
		
		IF NOT HoldButton THEN
			
			uiState := uiHoldState;
			uiHoldState := 0;
			
		END_IF
		
	1000:	// Stop State
		
		// Product In Feed
		ProductsInFeedEnable := FALSE;
		
		// Pistons
		g_xMovePistonForward := FALSE;
		
		// Lever
		g_xMoveLeverRight := FALSE;
		IF LeverLeftPositionSensor THEN
			
			LeverGripper :=FALSE;
			
		END_IF
		
		// Elevator
		IF LeverLeftPositionSensor AND NOT ElevatorBottomSensor THEN
			
			g_xMoveElevatorUp := FALSE;
			g_xMoveElevatorDown := TRUE;
			
		ELSE
			
			g_xMoveElevatorUp := FALSE;
			g_xMoveElevatorDown := FALSE;
			
		END_IF
		
		// Drill
		g_xDrillActuation := FALSE;
		IF NOT DrillTopSensor THEN
			
			g_xMoveDrillUp := TRUE;
			g_xMoveDrillDown := FALSE;
			
		ELSE
			
			g_xMoveDrillUp := FALSE;
			g_xMoveDrillDown := FALSE;
			
		END_IF
		
		// Air Actuation
		AirActuation := FALSE;
		
		// Table
		IF NOT TablePickupPositionSensor THEN
			
			g_xMoveTable := TRUE;
			
		ELSE
			
			TableGripper := FALSE;
			g_xMoveTable := FALSE;
			
		END_IF
		
		IF	PistonStartPositionSensor AND LeverLeftPositionSensor AND ElevatorBottomSensor	AND
			DrillTopSensor AND TablePickupPositionSensor									THEN
			
			uiState := 0;
			
		END_IF
	
ELSE
	
	uiState := 0;	// Unknown State: Back to 0
	
END_CASE

IF uiState <> UINT#0 AND StopButton THEN
	
	uiState := 1000;
	
END_IF

IF uiState <> UINT#0 AND EmergencyButton THEN
	
	uiState := 0;
	
END_IF

IF uiState <> UINT#0 AND uiState <> UINT#500 AND uiState <> UINT#1000 AND HoldButton THEN
	
	xHoldRequest := TRUE;
	
END_IF

IF uiState <> UINT#80 AND uiState <> UINT#90 AND uiState <> UINT#110 AND uiState <> UINT#120 AND uiState <> UINT#500 AND xHoldRequest THEN
	
	xHoldRequest := FALSE;
	uiHoldState := uiState;
	uiState := 500;
	
END_IF

tonGenericTimer();
