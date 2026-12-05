(*******************************************************************************
* Name		: EN_ActuationType
* Project	: Codesys Course Project 07
* Brief		: Actuation Type Enumeration
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Actuation Type Enumeration

{attribute 'strict'}
TYPE EN_ActuationType :
(
	NoActuation				:=	0,
SingleActuation			:=	10,
DoubleActuation			:= 	20
);
END_TYPE
