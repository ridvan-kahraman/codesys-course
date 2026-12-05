(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 19
* Brief		: Two Motor Sequence Control (Ladder)
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Two Motor Sequence Control (Ladder)

PROGRAM PRG_Main

VAR
	
	start			: BOOL;				// Start Button
	stop			: BOOL;				// Stop Button
	system			: BOOL;				// System On (Self-Holding)
	timer1			: TON;				// Motor 2 Start Delay
	presetTime1		: TIME := T#10S;	// Delay Before Motor 2
	elapsedTime1	: TIME;				// Elapsed Delay
	motor1			: BOOL;				// Motor 1 Output
	motor2			: BOOL;				// Motor 2 Output
	timer2			: TON;				// System Run Timer
	presetTime2		: TIME := T#15S;	// System Run Time
	elapsedTime2	: TIME;				// Elapsed Run Time
	
END_VAR
