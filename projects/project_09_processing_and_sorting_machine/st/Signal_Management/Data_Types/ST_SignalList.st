(*******************************************************************************
* Name		: ST_SignalList
* Project	: Codesys Course Project 09
* Brief		: Signal List Structure
* Version	: v1.0.0
* Date		: 2026-12-03
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Signal List Structure

TYPE ST_SignalList :
STRUCT
	
	AlarmsActive				: BOOL;																// Alarms Active
	xWarningsActive				: BOOL;																// Warnings Active
	xMessagesActive				: BOOL;																// Messages Active
	
	uiNumberOfActiveAlarms		: UINT;																// Number Of Active Alarms
	uiNumberOfActiveWarnings	: UINT;																// Number Of Active Warnings
	uiNumberOfActiveMessages	: UINT;																// Number Of Active Messages
	
	uiNumberOfActiveSignals		: UINT;																// Number Of Active Signals
	
	ActiveSignals				: ARRAY[1..c_uiMaximumNumberOfConfigurableSignals] OF ST_Signal;	// Active Signals
	
END_STRUCT
END_TYPE
