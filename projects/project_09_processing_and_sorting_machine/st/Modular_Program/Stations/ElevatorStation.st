(*******************************************************************************
* Name		: ElevatorStation
* Project	: Codesys Course Project 09
* Brief		: Elevator Station Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Elevator Station Program

PROGRAM ElevatorStation

VAR_INPUT
	
	i_xStart	: BOOL;	// Start
	i_xStop		: BOOL;	// Stop
	i_xHold		: BOOL;	// Hold
	Emergency	: BOOL;	// Emergency
	
END_VAR

VAR_OUTPUT
	
	o_eStationState	: EnumStationState;	// Station State
	
END_VAR

VAR
	
	uiState			: UINT;	// State
	uiHoldState		: UINT;	// Hold State
	xHoldRequest	: BOOL;	// Hold Request
	
	tonFaultTimer	: TON;	// Timer for Fault Detection
	
END_VAR


// --- Main Logic ---

CASE (uiState) OF
	
	0:	// Disabled
		
		tonFaultTimer.IN := FALSE;
		IF i_xStart AND NOT i_xStop AND NOT Emergency AND NOT i_xHold THEN
			
			uiState := 10;
			
		END_IF
		
	10:	// Wait for Lever Left
		
		IF LeverDevice.o_eDeviceState = Disabled THEN
			
			ElevatorDevice.i_xEnableGenericDevice := TRUE;
			uiState := 20;
			
		END_IF
		
	20:	// Move Elevator Down to Bottom Sensor
		
		ElevatorDevice.i_xDeviceCmd := FALSE;
		IF ElevatorDevice.o_eDeviceState = Disabled THEN
			
			uiState := 30;
			
		END_IF
		
	30:	// Wait for Product and Elevator Ready
		
		IF ProductOnElevator AND LeverDevice.o_eDeviceState = Disabled AND NOT ProductOnDrillingStation THEN
			
			uiState := 40;
			
		END_IF
		
	40:	// Move Elevator Up
		
		ElevatorDevice.i_xDeviceCmd := TRUE;
		IF ElevatorDevice.o_eDeviceState = Enabled THEN
			
			uiState := 50;
			tonFaultTimer.IN := TRUE;
			
		END_IF
		
	50:	// Wait for Product to Be Unloaded Onto the Drilling Station
		
		IF NOT ProductOnElevator AND ProductOnDrillingStation THEN
			
			uiState := 10;
			tonFaultTimer.IN := FALSE;
			
		END_IF
		
	500:	// Hold State
		
		IF NOT i_xHold THEN
			
			uiState := uiHoldState;
			uiHoldState := 0;
			
		END_IF
		
	1000:	// Stopping State
		
		IF ElevatorDevice.o_eDeviceState = Disabled OR ElevatorDevice.o_eDeviceState = Enabled THEN
			
			uiState := 0;
			
		END_IF
	
ELSE
	
	uiState := 0;	// Unknown State: Back to 0
	
END_CASE

tonFaultTimer(PT:= T#0.2S );



// --- Emergency Management ---

IF uiState <> UINT#0 AND Emergency THEN
	
	uiState := 0;
	ElevatorDevice.i_xEnableGenericDevice := FALSE;
	
END_IF



// --- Stop Management ---

IF uiState <> UINT#0 AND uiState <> UINT#1000 AND i_xStop THEN
	
	uiState := 1000;
	
END_IF



// --- Hold Management ---

IF uiState <> UINT#0 AND uiState <> UINT#500 AND uiState <> UINT#1000 AND i_xHold THEN
	
	xHoldRequest := TRUE;
	
END_IF

IF uiState <> UINT#500 AND uiState <> UINT#20 AND uiState <> UINT#40 AND xHoldRequest THEN
	
	xHoldRequest := FALSE;
	uiHoldState := uiState;
	uiState := 500;
	
END_IF

// Station State Management
IF (uiState = UINT#0)	 	THEN
	
	o_eStationState := EnumStationState.NotRunning;
	
ELSIF (uiState = UINT#500)	THEN
	
	o_eStationState := EnumStationState.Holding;
	
ELSIF (uiState = UINT#1000) 	THEN
	
	o_eStationState := EnumStationState.Stopping;
	
ELSE
	
	o_eStationState := EnumStationState.Running;
	
END_IF



// --- Station Fault Management ---

// Product on Elevator Sensor Fault
SignalManagement(
	SignalActive	:= tonFaultTimer.Q AND ProductOnElevator,
	SignalName		:= 'Product on Elevator Sensor Fault',
	SignalId		:= 40,
	SignalType		:= Alarm,
	AutoReset		:= FALSE,
	Reset			:= ResetButton,
	SignalList		:= GlobalSignalList);



// --- Product on Drilling Station Sensor OR Air Actuation Fault ---

SignalManagement(
	SignalActive	:= tonFaultTimer.Q AND NOT ProductOnDrillingStation,
	SignalName		:= 'Product on Drilling Station Sensor OR Air Actuation Fault',
	SignalId		:= 41,
	SignalType		:= Alarm,
	AutoReset		:= FALSE,
	Reset			:= ResetButton,
	SignalList		:= GlobalSignalList);
