(*******************************************************************************
* Name		: EN_SignalType
* Project	: Codesys Course Project 09
* Brief		: Signal Type Enumeration
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Signal Type Enumeration

{attribute 'strict'}
TYPE EN_SignalType :
(
	None	:=	0,
Message	:= 10,
Warning	:= 20,
Alarm	:= 30
);
END_TYPE
