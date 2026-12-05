(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Project 08
* Brief		: Main Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Main Program

PROGRAM PRG_Main

VAR
	
	uiState	: UINT;	// State
	Fault	: BOOL;	// Fault
	
END_VAR


// --- Main Logic ---

StationCall_Action();
GenericDevicesCall_Action();

IF	PistonDevice.o_eDeviceFault <> NoFault			OR
	LeverDevice.o_eDeviceFault <> NoFault			OR
	LeverGripperDevice.o_eDeviceFault <> NoFault	OR
	ElevatorDevice.o_eDeviceFault <> NoFault		OR
	DrillMovementDevice.o_eDeviceFault <> NoFault	OR
	DrillActuationDevice.o_eDeviceFault <> NoFault	OR
	AirActuationDevice.o_eDeviceFault <> NoFault	OR
	TableDevice.o_eDeviceFault <> NoFault			OR
	TableGripperDevice.o_eDeviceFault <> NoFault	THEN
	
	Fault := TRUE;
	
END_IF

IF ResetButton THEN
	
	Fault := FALSE;
	
END_IF

CASE (uiState) OF
	
	0:	// Machine Not Running
		
		ExtractionStation.i_xStart := FALSE;
		LeverStation.i_xStart 		:= FALSE;
		ElevatorStation.i_xStart 	:= FALSE;
		DrillingStation.i_xStart 	:= FALSE;
		TableStation.i_xStart 		:= FALSE;
		
		ExtractionStation.i_xStop	:= FALSE;
		LeverStation.i_xStop 		:= FALSE;
		ElevatorStation.i_xStop 	:= FALSE;
		DrillingStation.i_xStop 	:= FALSE;
		TableStation.i_xStop 		:= FALSE;
		
		IF StartButton AND NOT StopButton AND NOT HoldButton AND NOT EmergencyButton THEN
			
			ExtractionStation.i_xStart := TRUE;
			LeverStation.i_xStart 		:= TRUE;
			ElevatorStation.i_xStart	:= TRUE;
			DrillingStation.i_xStart	:= TRUE;
			TableStation.i_xStart		:= TRUE;
			
			uiState := 10;
			
		END_IF
		
	10:	// Wait for All Stations to Be Running
		
		IF	ExtractionStation.o_eStationState = EnumStationState.Running	AND
			LeverStation.o_eStationState = EnumStationState.Running			AND
			ElevatorStation.o_eStationState = EnumStationState.Running		AND
			DrillingStation.o_eStationState = EnumStationState.Running		AND
			TableStation.o_eStationState = EnumStationState.Running			THEN
			
			ExtractionStation.i_xStart	:= FALSE;
			LeverStation.i_xStart 		:= FALSE;
			ElevatorStation.i_xStart	:= FALSE;
			DrillingStation.i_xStart	:= FALSE;
			TableStation.i_xStart		:= FALSE;
			
			uiState := 20;
			
		END_IF
		
	20:	// Machine Running
		
	500:	// Hold State
		
		IF	ExtractionStation.o_eStationState = EnumStationState.Holding	AND
			LeverStation.o_eStationState = EnumStationState.Holding			AND
			ElevatorStation.o_eStationState = EnumStationState.Holding		AND
			DrillingStation.o_eStationState = EnumStationState.Holding		AND
			TableStation.o_eStationState = EnumStationState.Holding			AND
			NOT HoldButton													THEN
			
			ExtractionStation.i_xHold	:= FALSE;
			LeverStation.i_xHold		:= FALSE;
			ElevatorStation.i_xHold	:= FALSE;
			DrillingStation.i_xHold	:= FALSE;
			TableStation.i_xHold		:= FALSE;
			
			uiState := 10;
			
		END_IF
		
	1000:	// Stop State
		
		IF	ExtractionStation.o_eStationState = EnumStationState.NotRunning	AND
			LeverStation.o_eStationState = EnumStationState.NotRunning		AND
			ElevatorStation.o_eStationState = EnumStationState.NotRunning	AND
			DrillingStation.o_eStationState = EnumStationState.NotRunning	AND
			TableStation.o_eStationState = EnumStationState.NotRunning		THEN
			
			uiState := 0;
			
		END_IF
	
ELSE
	
	uiState := 0;	// Unknown State: Back to 0
	
END_CASE



// --- Emergency Management ---

IF EmergencyButton OR Fault THEN
	
	uiState := 0;
	
END_IF



// --- Stop Management ---

IF StopButton AND uiState <> UINT#0 AND uiState <> UINT#1000 THEN
	
	ExtractionStation.i_xStop := TRUE;
	LeverStation.i_xStop := TRUE;
	ElevatorStation.i_xStop := TRUE;
	DrillingStation.i_xStop := TRUE;
	TableStation.i_xStop := TRUE;
	
	uiState := 1000;
	
END_IF



// --- Hold Management ---

IF HoldButton AND uiState <> UINT#0 AND uiState <> UINT#1000 AND uiState <> UINT#500 THEN
	
	ExtractionStation.i_xHold	:= TRUE;
	LeverStation.i_xHold		:= TRUE;
	ElevatorStation.i_xHold	:= TRUE;
	DrillingStation.i_xHold	:= TRUE;
	TableStation.i_xHold		:= TRUE;
	
	uiState := 500;
	
END_IF
