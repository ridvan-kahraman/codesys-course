(*******************************************************************************
* Name		: EnumStationState
* Project	: Codesys Course Project 06
* Brief		: Enum Station State Enumeration
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Enum Station State Enumeration

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EnumStationState :
(
	NotRunning		:= 0,
Running 		:= 10,
Stopping	 	:= 20,
Holding			:= 30,
Fault			:= 40
);
END_TYPE
