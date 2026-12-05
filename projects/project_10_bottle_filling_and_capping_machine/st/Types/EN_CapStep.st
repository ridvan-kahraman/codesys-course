(*******************************************************************************
* Name		: EN_CapStep
* Project	: Codesys Course Project 10
* Brief		: Steps of the Capping Station Sequence
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Steps of the Capping Station Sequence

{attribute 'qualified_only'}
{attribute 'strict'}

TYPE EN_CapStep :
(

	Idle			:= 0,	// Station Off
	WaitBottle		:= 1,	// Stopper Out, Wait for A Filled Bottle
	LowerCapper		:= 2,	// Lower the Capping Head With A Cap
	Twist			:= 3,	// Turn the Spindle to Screw the Cap On
	RaiseCapper		:= 4,	// Stop the Spindle and Raise the Head
	Release			:= 5,	// Retract the Stopper, Let the Bottle Go
	Fault			:= 6	// Station Fault, Reset Needed

)USINT;
END_TYPE
