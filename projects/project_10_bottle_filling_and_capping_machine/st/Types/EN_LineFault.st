(*******************************************************************************
* Name		: EN_LineFault
* Project	: Codesys Course Project 10
* Brief		: Fault Codes of the Filling and Capping Line
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Fault Codes of the Filling and Capping Line

{attribute 'qualified_only'}
{attribute 'strict'}

TYPE EN_LineFault :
(

	NoFault			:= 0,	// No Fault
	EmergencyStop	:= 1,	// Emergency Stop Circuit Open
	NozzleTimeout	:= 2,	// Filling Nozzle Did Not Reach Its End Position
	FillTimeout		:= 3,	// Level High Not Reached In the Filling Time
	CapperTimeout	:= 4,	// Capping Head Did Not Reach Its End Position
	NoCap			:= 5,	// Cap Magazine Empty
	BottleJam		:= 6	// Bottle Did Not Leave the Station

)USINT;
END_TYPE
