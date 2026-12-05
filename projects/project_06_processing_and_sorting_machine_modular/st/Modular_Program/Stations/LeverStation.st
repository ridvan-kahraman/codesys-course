(*******************************************************************************
* Name		: LeverStation
* Project	: Codesys Course Project 06
* Brief		: Lever Station Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Lever Station Program

PROGRAM LeverStation

VAR
	
	uiState			: UINT;	// State
	uiHoldState		: UINT;	// Hold State
	xHoldRequest	: BOOL;	// Hold Request
	
END_VAR

VAR_INPUT
	
	i_xStart	: BOOL;	// Start
	i_xStop		: BOOL;	// Stop
	i_xHold		: BOOL;	// Hold
	Emergency	: BOOL;	// Emergency
	
END_VAR

VAR_OUTPUT
	
	o_eStationState	: EnumStationState;	// Station State
	
END_VAR


// --- Main Logic ---

CASE uiState OF
	
	0:	// Disabled
		
		IF i_xStart AND NOT i_xStop AND NOT Emergency AND NOT i_xHold THEN
			
			uiState := 10;
			
		END_IF
		
	10:	// Move Lever Left
		
		LeverGripper   := FALSE;
		g_xMoveLeverRight := FALSE;
		IF LeverLeftPositionSensor THEN
			
			uiState := 20;
			
		END_IF
		
	20:	// Wait for Product
		
		IF ProductForLeverPickup AND NOT ProductOnElevator AND ElevatorBottomSensor THEN
			
			uiState := 30;
			
		END_IF
		
	30:	// Move Lever Right With Gripper Enabled
		
		LeverGripper := TRUE;
		g_xMoveLeverRight := TRUE;
		IF LeverRightPositionSensor THEN
			
			uiState := 10;
			
		END_IF
		
	500:	// Hold State
		
		IF NOT i_xHold THEN
			
			uiState := uiHoldState;
			uiHoldState := 0;
			
		END_IF
		
	1000:	// Stopping State
		
		IF (g_xMoveLeverRight AND LeverRightPositionSensor) OR (NOT g_xMoveLeverRight AND LeverLeftPositionSensor) THEN
			
			LeverGripper := FALSE;
			uiState := 0;
			
		END_IF
	
ELSE
	
	uiState := 0;	// Unknown State: Back to 0
	
END_CASE



// --- Emergency Management ---

IF uiState <> UINT#0 AND Emergency THEN
	
	uiState := 0;
	LeverGripper := FALSE;
	g_xMoveLeverRight := FALSE;
	
END_IF



// --- Stop Management ---

IF uiState <> UINT#0 AND uiState <> UINT#1000 AND i_xStop THEN
	
	uiState := 1000;
	
END_IF



// --- Hold Management ---

IF uiState <> UINT#0 AND uiState <> UINT#500 AND uiState <> UINT#1000 AND i_xHold THEN
	
	xHoldRequest := TRUE;
	
END_IF

IF uiState <> UINT#500 AND xHoldRequest THEN
	
	xHoldRequest := FALSE;
	uiHoldState := uiState;
	uiState := 500;
	
END_IF



// --- Station State Management ---

IF (uiState = UINT#0)	 	THEN
	
	o_eStationState := EnumStationState.NotRunning;
	
ELSIF (uiState = UINT#500)	THEN
	
	o_eStationState := EnumStationState.Holding;
	
ELSIF (uiState = UINT#1000) 	THEN
	
	o_eStationState := EnumStationState.Stopping;
	
ELSE
	
	o_eStationState := EnumStationState.Running;
	
END_IF
