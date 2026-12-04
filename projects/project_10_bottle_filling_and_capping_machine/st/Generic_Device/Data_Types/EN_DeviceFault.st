(*******************************************************************************
* Name		: EN_DeviceFault
* Project	: Codesys Course Project 10
* Brief		: Device Fault Enumeration
* Version	: v1.0.0
* Date		: 2026-12-03
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Device Fault Enumeration

{attribute 'strict'}
TYPE EN_DeviceFault :
(
	NoFault 				:= 0,
EnableFeedbackFault		:= 10,
DisableFeedbackFault	:= 20,
ActuatorFault			:= 30,
GenericFault			:= 40
);
END_TYPE
