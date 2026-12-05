(*******************************************************************************
* Name		: EN_DeviceState
* Project	: Codesys Course Project 07
* Brief		: Device State Enumeration
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Device State Enumeration

{attribute 'strict'}
TYPE EN_DeviceState :
(
	Off			:=	0,
Disabled	:=	10,
Enabling	:=	20,
Enabled		:=	30,
Disabling	:=	40
);
END_TYPE
