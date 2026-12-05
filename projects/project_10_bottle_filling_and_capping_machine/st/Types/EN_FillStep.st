(*******************************************************************************
* Name		: EN_FillStep
* Project	: Codesys Course Project 10
* Brief		: Steps of the Filling Station Sequence
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Steps of the Filling Station Sequence

{attribute 'qualified_only'}
{attribute 'strict'}

TYPE EN_FillStep :
(

	Idle			:= 0,	// Station Off
	WaitBottle		:= 1,	// Stopper Out, Wait for A Bottle
	LowerNozzle		:= 2,	// Lower the Filling Nozzle Into the Bottle
	Fill			:= 3,	// Fill Valve Open Until Level High
	RaiseNozzle		:= 4,	// Close the Valve and Raise the Nozzle
	Release			:= 5,	// Retract the Stopper, Let the Bottle Go
	Fault			:= 6	// Station Fault, Reset Needed

)USINT;
END_TYPE
