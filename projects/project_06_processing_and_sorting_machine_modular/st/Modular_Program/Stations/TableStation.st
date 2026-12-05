(*******************************************************************************
* Name		: TableStation
* Project	: Codesys Course Project 06
* Brief		: Table Station Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Table Station Program

PROGRAM TableStation

VAR
	
	uiState			: UINT;	// State
	uiHoldState		: UINT;	// Hold State
	xHoldRequest	: BOOL;	// Hold Request
	tonGenericTimer	: TON;	// Generic Timer
	xColor			: BOOL;	// Color
	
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

CASE (uiState) OF
	
	0:	// Disabled
		
		TableGripper := FALSE;
		g_xMoveTable := FALSE;
		IF i_xStart AND NOT i_xStop AND NOT Emergency AND NOT i_xHold THEN
			
			uiState := 10;
			
		END_IF
		
	10:	// Move Table to Pickup Position
		
		g_xMoveTable := TRUE;
		IF TablePickupPositionSensor THEN
			
			g_xMoveTable := FALSE;
			uiState := 20;
			
		END_IF
		
	20:	// Wait for Product
		
		IF ProductOnTableEntry THEN
			
			uiState := 30;
			
		END_IF
		
	30:	// Wait for Color Read
		
		tonGenericTimer.IN := TRUE;
		tonGenericTimer.PT := T#0.5S;
		IF tonGenericTimer.Q THEN
			
			tonGenericTimer.IN := FALSE;
			xColor := g_xColorSensor;
			uiState := 40;
			
		END_IF
		
	40:	// Move Table
		
		TableGripper := TRUE;
		g_xMoveTable := TRUE;
		
		IF (NOT xColor AND TableRedDropPositionSensor) OR (xColor AND TableBlueDropPositionSensor) THEN
			
			g_xMoveTable := FALSE;
			TableGripper := FALSE;
			uiState := 50;
			
		END_IF
		
	50:	// Wait for Product to Drop
		
		tonGenericTimer.IN := TRUE;
		tonGenericTimer.PT := T#0.5S;
		IF tonGenericTimer.Q THEN
			
			tonGenericTimer.IN := FALSE;
			uiState := 10;
			
		END_IF
		
	500:	// Hold State
		
		IF NOT i_xHold THEN
			
			uiState := uiHoldState;
			uiHoldState := 0;
			
		END_IF
		
	1000:	// Stopping State
		
		IF (TablePickupPositionSensor OR TableBlueDropPositionSensor OR TableRedDropPositionSensor) THEN
			
			uiState := 0;
			
		END_IF
	
ELSE
	
	uiState := 0;	// Unknown State: Back to 0
	
END_CASE

tonGenericTimer();



// --- Emergency Management ---

IF uiState <> UINT#0 AND Emergency THEN
	
	uiState := 0;
	g_xMoveTable := FALSE;
	TableGripper := FALSE;
	
END_IF



// --- Stop Management ---

IF uiState <> UINT#0 AND uiState <> UINT#1000 AND i_xStop THEN
	
	uiState := 1000;
	
END_IF



// --- Hold Management ---

IF uiState <> UINT#0 AND uiState <> UINT#500 AND uiState <> UINT#1000 AND i_xHold THEN
	
	xHoldRequest := TRUE;
	
END_IF

IF uiState <> UINT#500 AND uiState <> UINT#10 AND uiState <> UINT#40 AND xHoldRequest THEN
	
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
