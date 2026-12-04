(*******************************************************************************
* Name		: ST_Motor
* Project	: Codesys Course Example 09
* Brief		: Motor Command Data
* Version	: v1.0.0
* Date		: 2026-12-02
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Motor Command Data

TYPE ST_Motor :
STRUCT
	
	xManualStart		: BOOL;	// Manual Start
	xAutomaticStart		: BOOL;	// Automatic Start
	xStop				: BOOL;	// Stop
	xReset				: BOOL;	// Reset
	
END_STRUCT
END_TYPE
