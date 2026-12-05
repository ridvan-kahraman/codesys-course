(*******************************************************************************
* Name		: DrillingStation
* Project	: Codesys Course Project 09
* Brief		: Drilling Station Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Drilling Station Program

PROGRAM DrillingStation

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
	
	uiState				: UINT;				// State
	uiHoldState			: UINT;				// Hold State
	xHoldRequest		: BOOL;				// Hold Request
	tonDrillingTimer	: TON;				// Drilling Timer
	
	tonFaultTimer		: TON;				// Timer for Air Actuation Fault
	fbSignalMonitor		: FB_SignalMonitor;	// Product on Table Entry Sensor Fault
	
END_VAR


// --- Main Logic ---

CASE (uiState) OF
	
	0:	// Disabled
		
		tonFaultTimer.IN := FALSE;
		tonDrillingTimer.IN := FALSE;
		IF i_xStart AND NOT i_xStop AND NOT Emergency AND NOT i_xHold THEN
			
			DrillMovementDevice.i_xEnableGenericDevice := TRUE;
			DrillActuationDevice.i_xEnableGenericDevice := TRUE;
			AirActuationDevice.i_xEnableGenericDevice := TRUE;
			
			DrillActuationDevice.i_xDeviceCmd := FALSE;
			AirActuationDevice.i_xDeviceCmd := FALSE;
			
			uiState := 10;
			
		END_IF
		
	10:	// Move Drill Up
		
		DrillMovementDevice.i_xDeviceCmd := FALSE;
		IF DrillMovementDevice.o_eDeviceState = Disabled THEN
			
			uiState := 20;
			
		END_IF
		
	20:	// Wait for Product
		
		IF ProductOnDrillingStation THEN
			
			uiState := 30;
			
		END_IF
		
	30:	// Start the Drill
		
		DrillActuationDevice.i_xDeviceCmd := TRUE;
		IF DrillActuationDevice.o_eDeviceState = Enabled THEN
			
			uiState := 40;
			
		END_IF
		
	40:	// Move Drill Down
		
		DrillMovementDevice.i_xDeviceCmd := TRUE;
		IF DrillMovementDevice.o_eDeviceState = Enabled THEN
			
			uiState := 50;
			
		END_IF
		
	50:	// Wait for Drilling
		
		tonDrillingTimer.IN := TRUE;
		tonDrillingTimer.PT := T#2S;
		IF tonDrillingTimer.Q THEN
			
			tonDrillingTimer.IN := FALSE;
			uiState := 60;
			
		END_IF
		
	60:	// Stop the Drill
		
		DrillActuationDevice.i_xDeviceCmd := FALSE;
		IF DrillActuationDevice.o_eDeviceState = Disabled THEN
			
			uiState := 70;
			
		END_IF
		
	70:	// Move Drill Up
		
		DrillMovementDevice.i_xDeviceCmd := FALSE;
		IF DrillMovementDevice.o_eDeviceState = Disabled THEN
			
			uiState := 80;
			
		END_IF
		
	80:	// Wait for Table Ready
		
		IF NOT ProductOnTableEntry THEN
			
			uiState := 90;
			
		END_IF
		
	90:	// Activate the Air Actuation
		
		tonFaultTimer.IN := TRUE;
		AirActuationDevice.i_xDeviceCmd := TRUE;
		IF AirActuationDevice.o_eDeviceState = Enabled THEN
			
			uiState := 100;
			
		END_IF
		
	100:	// Wait for Product on Table
		
		fbSignalMonitor.i_xEnable := TRUE;
		fbSignalMonitor.i_xSignalToMonitor := NOT ProductOnDrillingStation;
		IF ProductOnTableEntry THEN
			
			tonFaultTimer.IN := FALSE;
			fbSignalMonitor.i_xEnable := FALSE;
			uiState := 110;
			
		END_IF
		
	110:	// Deactivate the Air Actuation
		
		AirActuationDevice.i_xDeviceCmd := FALSE;
		IF AirActuationDevice.o_eDeviceState = Disabled THEN
			
			uiState := 20;
			
		END_IF
		
	500:	// Hold State
		
		IF NOT i_xHold THEN
			
			uiState := uiHoldState;
			uiHoldState := 0;
			
		END_IF
		
	1000:	// Stopping State
		
		DrillActuationDevice.i_xEnableGenericDevice := FALSE;
		AirActuationDevice.i_xEnableGenericDevice := FALSE;
		IF	DrillActuationDevice.o_eDeviceState = Disabled AND AirActuationDevice.o_eDeviceState = Disabled		AND
			(DrillMovementDevice.o_eDeviceState = Enabled  OR DrillMovementDevice.o_eDeviceState = Disabled)	THEN
			
			uiState := 0;
			
		END_IF
	
ELSE
	
	uiState := 0;	// Unknown State: Back to 0
	
END_CASE

tonDrillingTimer();
tonFaultTimer(PT:= T#6S);



// --- Emergency Management ---

IF uiState <> UINT#0 AND Emergency THEN
	
	uiState := 0;
	DrillMovementDevice.i_xEnableGenericDevice := FALSE;
	DrillActuationDevice.i_xEnableGenericDevice := FALSE;
	AirActuationDevice.i_xEnableGenericDevice := FALSE;
	
END_IF



// --- Stop Management ---

IF uiState <> UINT#0 AND uiState <> UINT#1000 AND i_xStop THEN
	
	uiState := 1000;
	
END_IF



// --- Hold Management ---

IF uiState <> UINT#0 AND uiState <> UINT#500 AND uiState <> UINT#1000 AND i_xHold THEN
	
	xHoldRequest := TRUE;
	
END_IF

IF	uiState <> UINT#500 AND uiState <> UINT#10 AND uiState <> UINT#30 AND uiState <> UINT#40 AND uiState <> UINT#50 AND uiState <> UINT#60 AND uiState <> UINT#70	AND
	uiState <> UINT#90 AND uiState <> UINT#100 AND uiState <> UINT#110 AND xHoldRequest																				THEN
	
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



// --- Station Fault Management ---

// Air Actuation Fault
SignalManagement(
	SignalActive	:= tonFaultTimer.Q AND ProductOnDrillingStation,
	SignalName		:= 'Air Actuation Fault',
	SignalId		:= 42,
	SignalType		:= Alarm,
	AutoReset		:= FALSE,
	Reset			:= ResetButton,
	SignalList		:= GlobalSignalList);



// --- Product on Table Entry Sensor Fault ---

SignalManagement(
	SignalActive	:= tonFaultTimer.Q AND NOT ProductOnDrillingStation,
	SignalName		:= 'Product on Table Entry Sensor Fault',
	SignalId		:= 43,
	SignalType		:= Alarm,
	AutoReset		:= FALSE,
	Reset			:= ResetButton,
	SignalList		:= GlobalSignalList);



// --- Product on Drilling Station Sensor Fault ---

fbSignalMonitor(
	Reset	:= ResetButton);

SignalManagement(
	SignalActive	:= fbSignalMonitor.o_xFault,
	SignalName		:= 'Product on Drilling Station Sensor Fault',
	SignalId		:= 44,
	SignalType		:= Alarm,
	AutoReset		:= FALSE,
	Reset			:= ResetButton,
	SignalList		:= GlobalSignalList);



// --- Air Actuation Always On OR Product on Drilling Station Sensor Fault ---

SignalManagement(
	SignalActive	:= NOT ProductOnDrillingStation AND (uiState=UINT#30 OR uiState=UINT#40 OR uiState=UINT#50 OR uiState=UINT#60 OR uiState=UINT#70 OR uiState=UINT#80),
	SignalName		:= 'Air Actuation Always On OR Product on Drilling Station Sensor Fault',
	SignalId		:= 45,
	SignalType		:= Alarm,
	AutoReset		:= FALSE,
	Reset			:= ResetButton,
	SignalList		:= GlobalSignalList);
