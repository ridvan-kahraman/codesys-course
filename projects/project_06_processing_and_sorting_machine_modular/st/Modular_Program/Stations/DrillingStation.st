(*******************************************************************************
* Name		: DrillingStation
* Project	: Codesys Course Project 06
* Brief		: Drilling Station Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Drilling Station Program

PROGRAM DrillingStation

VAR
	
	uiState				: UINT;	// State
	uiHoldState			: UINT;	// Hold State
	xHoldRequest		: BOOL;	// Hold Request
	tonDrillingTimer	: TON;	// Drilling Timer
	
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
		
		g_xDrillActuation := FALSE;
		AirActuation := FALSE;
		tonDrillingTimer.IN := FALSE;
		IF i_xStart AND NOT i_xStop AND NOT Emergency AND NOT i_xHold THEN
			
			uiState := 10;
			
		END_IF
		
	10:	// Move Drill Up
		
		g_xMoveDrillUp := TRUE;
		g_xMoveDrillDown := FALSE;
		
		IF DrillTopSensor THEN
			
			g_xMoveDrillUp := FALSE;
			g_xMoveDrillDown := FALSE;
			uiState := 20;
			
		END_IF
		
	20:	// Wait for Product
		
		IF ProductOnDrillingStation THEN
			
			uiState := 30;
			
		END_IF
		
	30:	// Start Drill and Move Drill Down
		
		g_xDrillActuation := TRUE;
		g_xMoveDrillUp := FALSE;
		g_xMoveDrillDown := TRUE;
		
		IF DrillBottomSensor THEN
			
			g_xMoveDrillUp := FALSE;
			g_xMoveDrillDown := FALSE;
			uiState := 40;
			
		END_IF
		
	40:	// Wait for Drilling
		
		tonDrillingTimer.IN := TRUE;
		tonDrillingTimer.PT := T#2S;
		IF tonDrillingTimer.Q THEN
			
			tonDrillingTimer.IN := FALSE;
			g_xDrillActuation := FALSE;
			uiState := 50;
			
		END_IF
		
	50:	// Move Drill Up
		
		g_xMoveDrillUp := TRUE;
		g_xMoveDrillDown := FALSE;
		
		IF DrillTopSensor THEN
			
			g_xMoveDrillUp := FALSE;
			g_xMoveDrillDown := FALSE;
			uiState := 60;
			
		END_IF
		
	60:	// Wait for Table Ready
		
		IF NOT ProductOnTableEntry THEN
			
			uiState := 70;
			
		END_IF
		
	70:	// Move Product With Air
		
		AirActuation := TRUE;
		IF ProductOnTableEntry THEN
			
			AirActuation := FALSE;
			uiState := 20;
			
		END_IF
		
	500:	// Hold State
		
		IF NOT i_xHold THEN
			
			uiState := uiHoldState;
			uiHoldState := 0;
			
		END_IF
		
	1000:	// Stopping State
		
		IF DrillTopSensor OR DrillBottomSensor THEN
			
			g_xMoveDrillUp := FALSE;
			g_xMoveDrillDown := FALSE;
			uiState := 0;
			
		END_IF
	
ELSE
	
	uiState := 0;	// Unknown State: Back to 0
	
END_CASE

tonDrillingTimer();



// --- Emergency Management ---

IF uiState <> UINT#0 AND Emergency THEN
	
	uiState := 0;
	g_xMoveDrillUp := FALSE;
	g_xMoveDrillDown := FALSE;
	
END_IF



// --- Stop Management ---

IF uiState <> UINT#0 AND uiState <> UINT#1000 AND i_xStop THEN
	
	uiState := 1000;
	
END_IF



// --- Hold Management ---

IF uiState <> UINT#0 AND uiState <> UINT#500 AND uiState <> UINT#1000 AND i_xHold THEN
	
	xHoldRequest := TRUE;
	
END_IF

IF uiState <> UINT#500 AND uiState <> UINT#10 AND uiState <> UINT#30 AND uiState <> UINT#40 AND uiState <> UINT#50 AND uiState <> UINT#70 AND xHoldRequest THEN
	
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
