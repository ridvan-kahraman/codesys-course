(*******************************************************************************
* Name		: GVL_SignalManagement
* Project	: Codesys Course Project 09
* Brief		: Signal Management Global Variables
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Signal Management Global Variables

VAR_GLOBAL
	
	GlobalSignalList	: ST_SignalList;		// Global Signal List
	SignalManagement	: FB_SignalManagement;	// Signal Management
	
END_VAR

VAR_GLOBAL CONSTANT
	
	c_uiMaximumNumberOfSimultaneousSignals	: UINT := 10;	// Maximum Number Of Simultaneous Signals
	c_uiMaximumNumberOfConfigurableSignals	: UINT := 1000;	// Maximum Number Of Configurable Signals
	
END_VAR
