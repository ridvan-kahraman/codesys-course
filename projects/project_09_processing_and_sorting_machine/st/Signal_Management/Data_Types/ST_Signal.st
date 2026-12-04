(*******************************************************************************
* Name		: ST_Signal
* Project	: Codesys Course Project 09
* Brief		: Signal Structure
* Version	: v1.0.0
* Date		: 2026-12-03
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Signal Structure

TYPE ST_Signal :
STRUCT
	
	SignalName	: STRING;			// Signal Name
	SignalId	: UINT;				// Signal Id
	SignalType	: EN_SignalType;	// Signal Type
	xActive		: BOOL;				// Active
	
END_STRUCT
END_TYPE
