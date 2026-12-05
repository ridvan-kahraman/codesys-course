(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Example 17
* Brief		: Global Variables Example
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Global Variables Example

PROGRAM PRG_Main

VAR
	
	xCountUp	: BOOL;	// Count Up Button
	xCountDown	: BOOL;	// Count Down Button
	iNum		: INT;	// Counter Value
	
END_VAR


// --- Count Up Or Down (Not Below Zero) On Each Button Press ---

IF xCountUp THEN
	
	iNum := iNum + INT#1;
	xCountUp := FALSE;
	
ELSIF xCountDown AND iNum > INT#0 THEN
	
	iNum := iNum - INT#1;
	xCountDown := FALSE;
	
END_IF



// --- Copy The Counter To The Global Variable ---

g_iNum1 := iNum;



// --- Call The CFC Program ---

PRG_AddOffset();
