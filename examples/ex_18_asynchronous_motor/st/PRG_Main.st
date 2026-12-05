(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 18
* Brief		: Star-Delta Motor Starter (Ladder)
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Star-Delta Motor Starter (Ladder)

PROGRAM PRG_Main

VAR
	
	start			: BOOL;				// Start Button
	stop			: BOOL;				// Stop Button
	mainContact		: BOOL;				// Main Contactor
	starContact		: BOOL;				// Star Contactor
	deltaContact	: BOOL;				// Delta Contactor
	timer1			: TON;				// Star To Delta Timer
	presetTime		: TIME := T#10S;	// Star To Delta Time
	elapsedTime		: TIME;				// Elapsed Time
	memory			: INT;				// Memory
	
END_VAR
