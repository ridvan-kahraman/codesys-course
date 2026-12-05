(*******************************************************************************
* Name		: FB_GenericDevice
* Project	: Codesys Course Project 07
* Brief		: Generic Device Function Block
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Generic Device Function Block

FUNCTION_BLOCK FB_GenericDevice

VAR
	
	l_xInternalDisableFeedback	: BOOL;	// Internal Disable Feedback
	l_xInternalEnableFeedback	: BOOL;	// Internal Enable Feedback
	
	l_tonInternalTimer			: TON;	// Internal Timer
	l_xTimeOut					: BOOL;	// Time Out
	
END_VAR

VAR_INPUT
	
	EnableGenericDevice		: BOOL;				// Enable The FB
	
	DeviceCmd				: BOOL;				// TRUE --> Enable Request, FALSE --> Disable Request
	
	DeviceEnabledSensor		: BOOL;				// Device Enabled Sensor
	DeviceDisabledSensor	: BOOL;				// Device Disabled Sensor
	
	FeedbackType			: EN_FeedbackType;	// Feedback Type
	ActuationType			: EN_ActuationType;	// Actuation Type
	
	DeviceActivationTime	: TIME;				// Device Activation Time
	DeviceDeactivationTime	: TIME;				// Device Deactivation Time
	
END_VAR

VAR_OUTPUT
	
	EnableDeviceActuator	: BOOL;				// Enable Device Actuator
	DisableDeviceActuator	: BOOL;				// Disable Device Actuator
	DeviceState				: EN_DeviceState;	// Device State
	DeviceFault				: EN_DeviceFault;	// Device Fault
	
END_VAR


// --- Main Logic ---

l_tonInternalTimer(Q=> l_xTimeOut);



// --- Feedback Mapping ---

CASE (FeedbackType) OF
	
	NoFeedback:
		
		l_xInternalDisableFeedback	:= (DeviceState = Disabled) OR (DeviceState = Disabling AND l_xTimeOut);
		l_xInternalEnableFeedback	:= (DeviceState = Enabled) OR (DeviceState = Enabling AND l_xTimeOut);
		
	SingleEnableFeedback:
		
		l_xInternalDisableFeedback	:= (DeviceState = Disabled) OR (DeviceState = Disabling AND l_xTimeOut);
		l_xInternalEnableFeedback	:= DeviceEnabledSensor;
		
	SingleDisableFeedback:
		
		l_xInternalDisableFeedback	:= DeviceDisabledSensor;
		l_xInternalEnableFeedback	:= (DeviceState = Enabled) OR (DeviceState = Enabling AND l_xTimeOut);
		
	DoubleFeedback:
		
		l_xInternalDisableFeedback	:= DeviceDisabledSensor;
		l_xInternalEnableFeedback	:= DeviceEnabledSensor;
	
ELSE
	
	// No Action for Other Values
	
END_CASE



// --- Generic Device State Machine ---

CASE (DeviceState) OF
	
	Off:
		
		IF EnableGenericDevice THEN
			
			IF DeviceCmd THEN
				
				DeviceState := Enabling;
				
			ELSE
				
				DeviceState := Disabling;
				
			END_IF
			
		END_IF
		
	Disabled:
		
		// Reset The Timer
		l_tonInternalTimer.IN := FALSE;
		l_tonInternalTimer.PT := T#0S;
		
		// Enable Request
		IF DeviceCmd THEN
			
			// Reset The Timer
			l_tonInternalTimer.IN := FALSE;
			l_tonInternalTimer.PT := T#0S;
			
			DeviceState := Enabling;
			
		END_IF
		
	Enabling:
		
		// Start The Timer With The Activation Time
		l_tonInternalTimer.IN := TRUE;
		l_tonInternalTimer.PT := DeviceActivationTime;
		
		IF l_xInternalEnableFeedback THEN
			
			DeviceState := Enabled;
			
		END_IF
		
		// Disable Request
		IF NOT DeviceCmd THEN
			
			// Reset The Timer
			l_tonInternalTimer.IN := FALSE;
			l_tonInternalTimer.PT := T#0S;
			
			DeviceState := Disabling;
			
		END_IF
		
	Enabled:
		
		// Reset The Timer
		l_tonInternalTimer.IN := FALSE;
		l_tonInternalTimer.PT := T#0S;
		
		// Disable Request
		IF NOT DeviceCmd THEN
			
			// Reset The Timer
			l_tonInternalTimer.IN := FALSE;
			l_tonInternalTimer.PT := T#0S;
			
			DeviceState := Disabling;
			
		END_IF
		
	Disabling:
		
		// Start The Timer With The Deactivation Time
		l_tonInternalTimer.IN := TRUE;
		l_tonInternalTimer.PT := DeviceDeactivationTime;
		
		IF l_xInternalDisableFeedback THEN
			
			DeviceState := Disabled;
			
		END_IF
		
		// Enable Request
		IF DeviceCmd THEN
			
			// Reset The Timer
			l_tonInternalTimer.IN := FALSE;
			l_tonInternalTimer.PT := T#0S;
			
			DeviceState := Enabling;
			
		END_IF
	
ELSE
	
	DeviceState := Off;	// Unknown State: Back to Off
	
END_CASE

IF NOT EnableGenericDevice THEN
	
	DeviceState := Off;
	
END_IF



// --- Actuation Mapping ---

CASE (ActuationType) OF
	
	SingleActuation:
		
		EnableDeviceActuator	:= (DeviceState = Enabling) OR (DeviceState = Enabled);
		
	DoubleActuation:
		
		EnableDeviceActuator	:= (DeviceState = Enabling);
		DisableDeviceActuator	:= (DeviceState = Disabling);
	
ELSE
	
	// No Action for Other Values
	
END_CASE



// --- Fault Detection ---

CASE (FeedbackType) OF
	
	NoFeedback:
		
		DeviceFault := NoFault;
		
	SingleDisableFeedback:
		
		IF	(DeviceState = Disabled AND NOT DeviceDisabledSensor)					OR
			(DeviceState = Enabling AND DeviceDisabledSensor AND l_xTimeOut)		OR
			(DeviceState = Enabled AND DeviceDisabledSensor)						OR
			(DeviceState = Disabling AND NOT DeviceDisabledSensor AND l_xTimeOut)	THEN
			
			DeviceFault := GenericFault;
			
		ELSE
			
			DeviceFault := NoFault;
			
		END_IF
		
	SingleEnableFeedback:
		
		IF	(DeviceState = Disabled AND DeviceEnabledSensor)					OR
			(DeviceState = Enabling AND NOT DeviceEnabledSensor AND l_xTimeOut)	OR
			(DeviceState = Enabled AND NOT DeviceEnabledSensor)					OR
			(DeviceState = Disabling AND DeviceEnabledSensor AND l_xTimeOut)	THEN
			
			DeviceFault := GenericFault;
			
		ELSE
			
			DeviceFault := NoFault;
			
		END_IF
		
	DoubleFeedback:
		
		IF	(DeviceState = Disabled AND NOT DeviceDisabledSensor AND NOT DeviceEnabledSensor)					OR
			(DeviceState = Enabled AND DeviceDisabledSensor AND DeviceEnabledSensor)							OR
			(DeviceState = Disabling AND NOT DeviceDisabledSensor AND NOT DeviceEnabledSensor AND l_xTimeOut)	THEN
			
			DeviceFault := DisableFeedbackFault;
			
		ELSIF	(DeviceState = Disabled AND DeviceDisabledSensor AND DeviceEnabledSensor)							OR
				(DeviceState = Enabled AND NOT DeviceDisabledSensor AND NOT DeviceEnabledSensor)					OR
				(DeviceState = Enabling AND NOT DeviceDisabledSensor AND NOT DeviceEnabledSensor AND l_xTimeOut)	THEN
			
			DeviceFault := EnableFeedbackFault;
			
		ELSIF	(DeviceState = Disabled AND NOT DeviceDisabledSensor AND DeviceEnabledSensor)					OR
				(DeviceState = Enabling AND DeviceDisabledSensor AND NOT DeviceEnabledSensor AND l_xTimeOut)	OR
				(DeviceState = Enabled AND DeviceDisabledSensor AND NOT DeviceEnabledSensor)					OR
				(DeviceState = Disabling AND NOT DeviceDisabledSensor AND DeviceEnabledSensor AND l_xTimeOut)	THEN
			
			DeviceFault := ActuatorFault;
			
		ELSE
			
			DeviceFault := NoFault;
			
		END_IF
	
ELSE
	
	// No Action for Other Values
	
END_CASE
