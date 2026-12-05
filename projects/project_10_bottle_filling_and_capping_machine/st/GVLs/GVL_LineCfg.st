(*******************************************************************************
* Name		: GVL_LineCfg
* Project	: Codesys Course Project 10
* Brief		: Times and Limits of the Filling and Capping Line
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Times and Limits of the Filling and Capping Line

{attribute 'qualified_only'}

VAR_GLOBAL CONSTANT

	c_tBottleSettle		: TIME := T#300MS;	// Bottle Settles Against the Stopper
	c_tMoveTimeout		: TIME := T#3S;		// Nozzle or Capping Head Travel Limit
	c_tFillTimeout		: TIME := T#10S;	// Longest Filling Time for One Bottle
	c_tTwist			: TIME := T#1500MS;	// Spindle Time to Screw One Cap On
	c_tLeaveTimeout		: TIME := T#3S;		// Bottle Must Leave the Station In This Time
	c_uiMagazineSize	: UINT := 50;		// Caps In A Full Magazine

END_VAR
