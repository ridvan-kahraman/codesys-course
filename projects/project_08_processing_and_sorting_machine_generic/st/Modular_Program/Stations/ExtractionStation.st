(*******************************************************************************
* Name		: ExtractionStation
* Project	: Codesys Course Project 08
* Brief		: Extraction Station Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Extraction Station Program

PROGRAM ExtractionStation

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

CASE (uiState) OF
	
	0:	// Disabled
		
		ProductsInFeedEnable := FALSE;
		IF i_xStart AND NOT i_xStop AND NOT Emergency AND NOT i_xHold THEN
			
			PistonDevice.i_xEnableGenericDevice := TRUE;
			uiState := 10;
			
		END_IF
		
	10:	// Move Piston Back
		
		PistonDevice.i_xDeviceCmd := FALSE;
		IF PistonDevice.o_eDeviceState = Disabled THEN
			
			uiState := 20;
			
		END_IF
		
	20:	// Wait for Product
		
		ProductsInFeedEnable := TRUE;
		IF ProductOnPistonStartSensor AND NOT ProductForLeverPickup THEN
			
			uiState := 30;
			
		END_IF
		
	30:	// Move Product Forward
		
		PistonDevice.i_xDeviceCmd := TRUE;
		IF PistonDevice.o_eDeviceState = Enabled THEN
			
			uiState := 10;
			
		END_IF
		
	500:	// Hold State
		
		IF NOT i_xHold THEN
			
			uiState := uiHoldState;
			uiHoldState := 0;
			
		END_IF
		
	1000:	// Stopping State
		
		IF PistonDevice.o_eDeviceState = Enabled OR PistonDevice.o_eDeviceState = Disabled THEN
			
			uiState := 0;
			
		END_IF
	
ELSE
	
	uiState := 0;	// Unknown State: Back to 0
	
END_CASE



// --- Emergency Management ---

IF uiState <> UINT#0 AND Emergency THEN
	
	uiState := 0;
	PistonDevice.i_xEnableGenericDevice := FALSE;
	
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
