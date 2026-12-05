(*******************************************************************************
* Name		: FB_SignalMonitor
* Project	: Codesys Course Project 09
* Brief		: Signal Monitor Function Block
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Signal Monitor Function Block

FUNCTION_BLOCK FB_SignalMonitor

VAR_INPUT
	
	i_xEnable			: BOOL;	// Enable
	i_xSignalToMonitor	: BOOL;	// Signal To Monitor
	Reset				: BOOL;	// Reset
	
END_VAR

VAR_OUTPUT
	
	o_xFault	: BOOL;	// Fault
	
END_VAR

VAR
	
	l_xSignalOk	: BOOL;	// Signal Ok
	l_uiState	: UINT;	// State
	
END_VAR


// --- Main Logic ---

CASE (l_uiState) OF
	
	0:	// Disabled
		
		IF i_xEnable THEN
			
			l_uiState := 10;
			l_xSignalOk := FALSE;
			
		END_IF
		
	10:	// Monitoring
		
		IF i_xSignalToMonitor THEN
			
			l_xSignalOk := TRUE;
			
		END_IF
		
		IF NOT i_xEnable THEN
			
			IF NOT l_xSignalOk THEN
				
				o_xFault := TRUE;
				
			END_IF
			
			l_uiState := 0;
			
		END_IF
	
ELSE
	
	l_uiState := 0;	// Unknown State: Back to 0
	
END_CASE



// --- Reset the Fault ---

IF Reset THEN
	
	o_xFault := FALSE;
	
END_IF
