(*******************************************************************************
* Name		: Simulation
* Project	: Codesys Course Project 04
* Brief		: Simulation Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Simulation Program

PROGRAM Simulation

VAR
	
	CurrentElevatorPosition	: UDINT := 0;	// Current Elevator Position
	uiElevatorVelocity		: UINT := 2;	// Elevator Velocity
	
END_VAR

VAR CONSTANT
	
	c_uiLowerPositionLimit	: UINT := 0;	// Lower Position Limit
	c_uiUpperPositionLimit	: UINT := 1000;	// Upper Position Limit
	
END_VAR


// --- Main Logic ---

IF g_xCmdElevatorUp AND CurrentElevatorPosition < c_uiUpperPositionLimit THEN
	
	CurrentElevatorPosition := CurrentElevatorPosition + uiElevatorVelocity;
	
END_IF

IF g_xCmdElevatorDown AND CurrentElevatorPosition > c_uiLowerPositionLimit THEN
	
	CurrentElevatorPosition := CurrentElevatorPosition - uiElevatorVelocity;
	
END_IF

g_xOnFloor := CurrentElevatorposition MOD UDINT#100 = UDINT#0;

IF g_xOnFloor THEN
	
	CurrentElevatorFloor := CurrentElevatorPosition / UDINT#100;
	
END_IF
