(*******************************************************************************
* Name		: GVL_Buttons
* Project	: Codesys Course Project 10
* Brief		: Operator Buttons of the Line
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Operator Buttons of the Line

{attribute 'qualified_only'}

VAR_GLOBAL

	g_xStart		: BOOL;				// Start Button (NO)
	g_xStop			: BOOL;				// Stop Button (Pressed = TRUE)
	g_xReset		: BOOL;				// Fault Reset Button (NO)
	g_xEmergencyOk	: BOOL := TRUE;		// Emergency Stop Circuit Closed (NC, TRUE = Safe)

END_VAR
