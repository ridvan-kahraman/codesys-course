(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 06
* Brief		: Self-Holding (Sealing) Circuit Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Self-Holding (Sealing) Circuit Example

PROGRAM PRG_Main

VAR
	
	xCircuitBreaker	: BOOL;	// Circuit Breaker (NC)
	xStop			: BOOL;	// Stop Button (NC)
	xStart			: BOOL;	// Start Button
	xMotor			: BOOL;	// Motor Output
	
END_VAR


// --- Start Latches The Motor, Stop Or Circuit Breaker Releases It ---

xMotor := (xCircuitBreaker AND xStop) AND (xStart OR xMotor);
