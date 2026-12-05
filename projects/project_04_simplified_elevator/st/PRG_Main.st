(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Project 04
* Brief		: Main Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Main Program

PROGRAM PRG_Main

VAR
	
	udiRequestedFloor	: UDINT;	// Requested Floor
	udiIndex			: UDINT;	// Index
	
END_VAR


// --- Buttons Scan ---

FOR udiIndex := UDINT#0 TO UDINT#10 DO
	
	IF FloorButtons[udiIndex] THEN
		
		udiRequestedFloor := udiIndex;
		
	END_IF
	
END_FOR



// --- Elevator Controls ---

IF CurrentElevatorFloor < udiRequestedFloor THEN
	
	g_xCmdElevatorUp := TRUE;
	g_xCmdElevatorDown := FALSE;
	
ELSIF CurrentElevatorFloor > udiRequestedFloor THEN
	
	g_xCmdElevatorUp := FALSE;
	g_xCmdElevatorDown := TRUE;
	
ELSIF CurrentElevatorFloor = udiRequestedFloor AND g_xOnFloor THEN
	
	g_xCmdElevatorUp := FALSE;
	g_xCmdElevatorDown := FALSE;
	
END_IF
