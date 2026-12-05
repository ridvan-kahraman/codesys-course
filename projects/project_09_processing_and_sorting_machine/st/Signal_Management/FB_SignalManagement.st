(*******************************************************************************
* Name		: FB_SignalManagement
* Project	: Codesys Course Project 09
* Brief		: Signal Management Function Block
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Signal Management Function Block

FUNCTION_BLOCK FB_SignalManagement

VAR_INPUT
	
	SignalActive	: BOOL;				// Signal Active
	SignalName		: STRING;			// Signal Name
	SignalId		: UINT;				// Signal Id
	SignalType		: EN_SignalType;	// Signal Type
	AutoReset		: BOOL;				// Auto Reset
	Reset			: BOOL;				// Reset
	
END_VAR

VAR_IN_OUT
	
	SignalList	: ST_SignalList;	// Signal List
	
END_VAR

VAR
	
	l_axActiveSignals			: ARRAY[1..c_uiMaximumNumberOfConfigurableSignals] OF BOOL;	// Active Signals
	l_auiSignalIndexesInList	: ARRAY[1..c_uiMaximumNumberOfConfigurableSignals] OF UINT;	// Signal Indexes In List
	l_uiNewSignalIndex			: UINT;														// New Signal Index
	l_uiIndex					: UINT;														// Index
	
END_VAR


// --- Main Logic ---

IF SignalId < UINT#1 OR SignalId > c_uiMaximumNumberOfConfigurableSignals OR SignalType = None THEN
	
	RETURN;
	
END_IF



// --- New Signal ---

IF SignalActive AND NOT l_axActiveSignals[SignalId] AND SignalList.uiNumberOfActiveSignals < c_uiMaximumNumberOfConfigurableSignals THEN
	
	// Activate Signal
	
	l_axActiveSignals[SignalId]	:= TRUE;
	
	// Update Number of Signals
	
	SignalList.uiNumberOfActiveSignals := SignalList.uiNumberOfActiveSignals + UINT#1;
	
	CASE (SignalType) OF
		
		Alarm:
			
			SignalList.uiNumberOfActiveAlarms := SignalList.uiNumberOfActiveAlarms + UINT#1;
			l_uiNewSignalIndex := SignalList.uiNumberOfActiveAlarms;
			
		Warning:
			
			SignalList.uiNumberOfActiveWarnings := SignalList.uiNumberOfActiveWarnings + UINT#1;
			l_uiNewSignalIndex := SignalList.uiNumberOfActiveAlarms + SignalList.uiNumberOfActiveWarnings;
			
		Message:
			
			SignalList.uiNumberOfActiveMessages := SignalList.uiNumberOfActiveMessages + UINT#1;
			l_uiNewSignalIndex := SignalList.uiNumberOfActiveSignals;
		
	ELSE
		
		// No Action for Other Values
		
	END_CASE
	
	// Reorder List After the New Signal
	
	FOR l_uiIndex := SignalList.uiNumberOfActiveSignals TO l_uiNewSignalIndex + UINT#1 BY INT#-1 DO
		
		SignalList.ActiveSignals[l_uiIndex] := SignalList.ActiveSignals[l_uiIndex - 1];
		l_auiSignalIndexesInList[SignalList.ActiveSignals[l_uiIndex].SignalId] := l_uiIndex;
		
	END_FOR
	
	// Add Signal to the List In the Correct Index
	
	SignalList.ActiveSignals[l_uiNewSignalIndex].SignalName		:= SignalName;
	SignalList.ActiveSignals[l_uiNewSignalIndex].SignalId 		:= SignalId;
	SignalList.ActiveSignals[l_uiNewSignalIndex].SignalType		:= SignalType;
	SignalList.ActiveSignals[l_uiNewSignalIndex].xActive 		:= TRUE;
	
	l_auiSignalIndexesInList[SignalId] := l_uiNewSignalIndex;
	
END_IF



// --- Reset Signal ---

IF NOT SignalActive AND l_axActiveSignals[SignalId] AND (Reset OR AutoReset) THEN
	
	// Reorder the List
	
	FOR l_uiIndex := l_auiSignalIndexesInList[SignalId] TO SignalList.uiNumberOfActiveSignals - UINT#1 DO
		
		SignalList.ActiveSignals[l_uiIndex] := SignalList.ActiveSignals[l_uiIndex + 1];
		l_auiSignalIndexesInList[SignalList.ActiveSignals[l_uiIndex].SignalId] := l_uiIndex;
		
	END_FOR
	
	// Update Number of Signals
	
	SignalList.uiNumberOfActiveSignals := SignalList.uiNumberOfActiveSignals - UINT#1;
	
	CASE (SignalType) OF
		
		Alarm:
			
			SignalList.uiNumberOfActiveAlarms := SignalList.uiNumberOfActiveAlarms - UINT#1;
			l_uiNewSignalIndex := SignalList.uiNumberOfActiveAlarms;
			
		Warning:
			
			SignalList.uiNumberOfActiveWarnings := SignalList.uiNumberOfActiveWarnings - UINT#1;
			l_uiNewSignalIndex := SignalList.uiNumberOfActiveAlarms + SignalList.uiNumberOfActiveWarnings;
			
		Message:
			
			SignalList.uiNumberOfActiveMessages := SignalList.uiNumberOfActiveMessages - UINT#1;
			l_uiNewSignalIndex := SignalList.uiNumberOfActiveSignals;
		
	ELSE
		
		// No Action for Other Values
		
	END_CASE
	
	// Reset Last Signal In the List
	
	SignalList.ActiveSignals[Signallist.uiNumberOfActiveSignals + 1].SignalName	:= '';
	SignalList.ActiveSignals[Signallist.uiNumberOfActiveSignals + 1].SignalId		:= 0;
	SignalList.ActiveSignals[Signallist.uiNumberOfActiveSignals + 1].SignalType	:= None;
	SignalList.ActiveSignals[Signallist.uiNumberOfActiveSignals + 1].xActive		:= FALSE;
	
	// Deactivate the Signal
	
	l_axActiveSignals[SignalId] := FALSE;
	l_auiSignalIndexesInList[SignalId] := 0;
	
END_IF

SignalList.AlarmsActive := Signallist.uiNumberOfActiveAlarms > UINT#0;
SignalList.xWarningsActive := Signallist.uiNumberOfActiveWarnings > UINT#0;
SignalList.xMessagesActive := Signallist.uiNumberOfActiveMessages > UINT#0;
