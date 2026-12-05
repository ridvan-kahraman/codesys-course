(*******************************************************************************
* Name		: EN_MachineState
* Project	: Codesys Course Project 10
* Brief		: Machine State of the Bottle Filling and Capping Line
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Machine State of the Bottle Filling and Capping Line

{attribute 'qualified_only'}
{attribute 'strict'}

TYPE EN_MachineState :
(

	Stopped		:= 0,	// Line Stopped, Ready to Start
	Running		:= 1,	// Line Running, Stations Work Bottles
	Stopping	:= 2,	// Stop Requested, Stations Finish Their Bottle
	Fault		:= 3	// Fault or Emergency Stop, Reset Needed

)USINT;
END_TYPE
