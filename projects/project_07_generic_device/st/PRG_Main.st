(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Project 07
* Brief		: Main Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Main Program

PROGRAM PRG_Main

VAR
	
	Piston1	: FB_GenericDevice;	// Piston1
	Piston2	: FB_GenericDevice;	// Piston2
	Piston3	: FB_GenericDevice;	// Piston3
	Piston4	: FB_GenericDevice;	// Piston4
	Piston5	: FB_GenericDevice;	// Piston5
	Piston6	: FB_GenericDevice;	// Piston6
	Piston7	: FB_GenericDevice;	// Piston7
	
END_VAR


// --- Main Logic ---

GenericDevices_Call();
