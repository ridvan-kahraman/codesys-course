(*******************************************************************************
* Name		: TableStation
* Project	: Codesys Course Project 08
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
		
		IF i_xStart AND NOT i_xStop AND NOT Emergency AND NOT i_xHold THEN
			
			TableGripperDevice.i_xEnableGenericDevice := TRUE;
			TableDevice.i_xEnableGenericDevice := TRUE;
			TableGripperDevice.i_xDeviceCmd := FALSE;
			TableDevice.i_xDeviceCmd := FALSE;
			uiState := 10;
			
		END_IF
		
	10:	// Evaluate the Pickup Position Sensor
		
		IF TablePickupPositionSensor THEN
			
			uiState := 50;
			
		ELSE
			
			uiState := 20;
			
		END_IF
		
	20:	// Start Moving Table
		
		TableDevice.i_xDeviceCmd := TRUE;
		IF TableDevice.o_eDeviceState = Enabled THEN
			
			uiState := 30;
			
		END_IF
		
	30:	// Wait for Pickup Position Sensor
		
		IF TablePickupPositionSensor THEN
			
			TableDevice.i_xDeviceCmd := FALSE;
			uiState := 40;
			
		END_IF
		
	40:	// Check If the Table Stopped
		
		IF TableDevice.o_eDeviceState = Disabled THEN
			
			uiState := 50;
			
		END_IF
		
	50:	// Wait for Product
		
		IF ProductOnTableEntry THEN
			
			uiState := 60;
			
		END_IF
		
	60:	// Wait for Color Read
		
		TableGripperDevice.i_xDeviceCmd := TRUE;
		IF TableGripperDevice.o_eDeviceState = Enabled THEN
			
			xColor := g_xColorSensor;
			uiState := 70;
			
		END_IF
		
	70:	// Move Table
		
		TableDevice.i_xDeviceCmd := TRUE;
		IF TableDevice.o_eDeviceState = Enabled THEN
			
			uiState := 80;
			
		END_IF
		
	80:	// Wait for the Sensor
		
		IF (NOT xColor AND TableRedDropPositionSensor) OR (xColor AND TableBlueDropPositionSensor) THEN
			
			TableDevice.i_xDeviceCmd := FALSE;
			uiState := 90;
			
		END_IF
		
	90:	// Wait for Table to Stop
		
		IF TableDevice.o_eDeviceState = Disabled THEN
			
			uiState := 100;
			
		END_IF
		
	100:	// Wait for Product to Drop
		
		TableGripperDevice.i_xDeviceCmd := FALSE;
		IF TableGripperDevice.o_eDeviceState = Disabled THEN
			
			uiState := 20;
			
		END_IF
		
	500:	// Hold State
		
		IF NOT i_xHold THEN
			
			uiState := uiHoldState;
			uiHoldState := 0;
			
		END_IF
		
	1000:	// Stopping State
		
		IF (TablePickupPositionSensor OR (xColor AND TableBlueDropPositionSensor) OR (NOT xColor AND TableRedDropPositionSensor)) THEN
			
			TableDevice.i_xDeviceCmd := FALSE;
			TableGripperDevice.i_xDeviceCmd := FALSE;
			IF TableDevice.o_eDeviceState = Disabled AND TableGripperDevice.o_eDeviceState = Disabled THEN
				
				uiState := 0;
				
			END_IF
			
		END_IF
	
ELSE
	
	uiState := 0;	// Unknown State: Back to 0
	
END_CASE



// --- Emergency Management ---

IF uiState <> UINT#0 AND Emergency THEN
	
	uiState := 0;
	TableDevice.i_xEnableGenericDevice := FALSE;
	TableGripperDevice.i_xEnableGenericDevice := FALSE;
	
END_IF



// --- Stop Management ---

IF uiState <> UINT#0 AND uiState <> UINT#1000 AND i_xStop THEN
	
	uiState := 1000;
	
END_IF



// --- Hold Management ---

IF uiState <> UINT#0 AND uiState <> UINT#500 AND uiState <> UINT#1000 AND i_xHold THEN
	
	xHoldRequest := TRUE;
	
END_IF

IF uiState <> UINT#500 AND uiState <> UINT#20 AND uiState <> UINT#30 AND uiState <> UINT#70 AND uiState <> UINT#80 AND xHoldRequest THEN
	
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
