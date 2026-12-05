(*******************************************************************************
* Name		: FB_GenericDevice
* Project	: Codesys Course Project 08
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
	
	i_xEnableGenericDevice	: BOOL;				// Enable The FB
	
	i_xDeviceCmd			: BOOL;				// TRUE --> Enable Request, FALSE --> Disable Request
	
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
	o_eDeviceState			: EN_DeviceState;	// Device State
	o_eDeviceFault			: EN_DeviceFault;	// Device Fault
	
END_VAR


// --- Main Logic ---

l_tonInternalTimer(Q=> l_xTimeOut);



// --- Feedback Mapping ---

CASE (FeedbackType) OF
	
	NoFeedback:
		
		l_xInternalDisableFeedback	:= (o_eDeviceState = Disabled) OR (o_eDeviceState = Disabling AND l_xTimeOut);
		l_xInternalEnableFeedback	:= (o_eDeviceState = Enabled) OR (o_eDeviceState = Enabling AND l_xTimeOut);
		
	SingleEnableFeedback:
		
		l_xInternalDisableFeedback	:= (o_eDeviceState = Disabled) OR (o_eDeviceState = Disabling AND l_xTimeOut);
		l_xInternalEnableFeedback	:= DeviceEnabledSensor;
		
	SingleDisableFeedback:
		
		l_xInternalDisableFeedback	:= DeviceDisabledSensor;
		l_xInternalEnableFeedback	:= (o_eDeviceState = Enabled) OR (o_eDeviceState = Enabling AND l_xTimeOut);
		
	DoubleFeedback:
		
		l_xInternalDisableFeedback	:= DeviceDisabledSensor;
		l_xInternalEnableFeedback	:= DeviceEnabledSensor;
	
ELSE
	
	// No Action for Other Values
	
END_CASE



// --- Generic Device State Machine ---

CASE (o_eDeviceState) OF
	
	Off:
		
		IF i_xEnableGenericDevice THEN
			
			IF i_xDeviceCmd THEN
				
				o_eDeviceState := Enabling;
				
			ELSE
				
				o_eDeviceState := Disabling;
				
			END_IF
			
		END_IF
		
	Disabled:
		
		// Reset The Timer
		l_tonInternalTimer.IN := FALSE;
		l_tonInternalTimer.PT := T#0S;
		
		// Enable Request
		IF i_xDeviceCmd THEN
			
			// Reset The Timer
			l_tonInternalTimer.IN := FALSE;
			l_tonInternalTimer.PT := T#0S;
			
			o_eDeviceState := Enabling;
			
		END_IF
		
	Enabling:
		
		// Start The Timer With The Activation Time
		l_tonInternalTimer.IN := TRUE;
		l_tonInternalTimer.PT := DeviceActivationTime;
		
		IF l_xInternalEnableFeedback THEN
			
			o_eDeviceState := Enabled;
			
		END_IF
		
		// Disable Request
		IF NOT i_xDeviceCmd THEN
			
			// Reset The Timer
			l_tonInternalTimer.IN := FALSE;
			l_tonInternalTimer.PT := T#0S;
			
			o_eDeviceState := Disabling;
			
		END_IF
		
	Enabled:
		
		// Reset The Timer
		l_tonInternalTimer.IN := FALSE;
		l_tonInternalTimer.PT := T#0S;
		
		// Disable Request
		IF NOT i_xDeviceCmd THEN
			
			// Reset The Timer
			l_tonInternalTimer.IN := FALSE;
			l_tonInternalTimer.PT := T#0S;
			
			o_eDeviceState := Disabling;
			
		END_IF
		
	Disabling:
		
		// Start The Timer With The Deactivation Time
		l_tonInternalTimer.IN := TRUE;
		l_tonInternalTimer.PT := DeviceDeactivationTime;
		
		IF l_xInternalDisableFeedback THEN
			
			o_eDeviceState := Disabled;
			
		END_IF
		
		// Enable Request
		IF i_xDeviceCmd THEN
			
			// Reset The Timer
			l_tonInternalTimer.IN := FALSE;
			l_tonInternalTimer.PT := T#0S;
			
			o_eDeviceState := Enabling;
			
		END_IF
	
ELSE
	
	o_eDeviceState := Off;	// Unknown State: Back to Off
	
END_CASE

IF NOT i_xEnableGenericDevice THEN
	
	o_eDeviceState := Off;
	
END_IF



// --- Actuation Mapping ---

CASE (ActuationType) OF
	
	SingleActuation:
		
		EnableDeviceActuator	:= (o_eDeviceState = Enabling) OR (o_eDeviceState = Enabled);
		
	DoubleActuation:
		
		EnableDeviceActuator	:= (o_eDeviceState = Enabling);
		DisableDeviceActuator	:= (o_eDeviceState = Disabling);
	
ELSE
	
	// No Action for Other Values
	
END_CASE



// --- Fault Detection ---

CASE (FeedbackType) OF
	
	NoFeedback:
		
		o_eDeviceFault := NoFault;
		
	SingleDisableFeedback:
		
		IF	(o_eDeviceState = Disabled AND NOT DeviceDisabledSensor)					OR
			(o_eDeviceState = Enabling AND DeviceDisabledSensor AND l_xTimeOut)			OR
			(o_eDeviceState = Enabled AND DeviceDisabledSensor)							OR
			(o_eDeviceState = Disabling AND NOT DeviceDisabledSensor AND l_xTimeOut)	THEN
			
			o_eDeviceFault := GenericFault;
			
		ELSE
			
			o_eDeviceFault := NoFault;
			
		END_IF
		
	SingleEnableFeedback:
		
		IF	(o_eDeviceState = Disabled AND DeviceEnabledSensor)						OR
			(o_eDeviceState = Enabling AND NOT DeviceEnabledSensor AND l_xTimeOut)	OR
			(o_eDeviceState = Enabled AND NOT DeviceEnabledSensor)					OR
			(o_eDeviceState = Disabling AND DeviceEnabledSensor AND l_xTimeOut)		THEN
			
			o_eDeviceFault := GenericFault;
			
		ELSE
			
			o_eDeviceFault := NoFault;
			
		END_IF
		
	DoubleFeedback:
		
		IF	(o_eDeviceState = Disabled AND NOT DeviceDisabledSensor AND NOT DeviceEnabledSensor)					OR
			(o_eDeviceState = Enabled AND DeviceDisabledSensor AND DeviceEnabledSensor)								OR
			(o_eDeviceState = Disabling AND NOT DeviceDisabledSensor AND NOT DeviceEnabledSensor AND l_xTimeOut)	THEN
			
			o_eDeviceFault := DisableFeedbackFault;
			
		ELSIF	(o_eDeviceState = Disabled AND DeviceDisabledSensor AND DeviceEnabledSensor)						OR
				(o_eDeviceState = Enabled AND NOT DeviceDisabledSensor AND NOT DeviceEnabledSensor)					OR
				(o_eDeviceState = Enabling AND NOT DeviceDisabledSensor AND NOT DeviceEnabledSensor AND l_xTimeOut)	THEN
			
			o_eDeviceFault := EnableFeedbackFault;
			
		ELSIF	(o_eDeviceState = Disabled AND NOT DeviceDisabledSensor AND DeviceEnabledSensor)					OR
				(o_eDeviceState = Enabling AND DeviceDisabledSensor AND NOT DeviceEnabledSensor AND l_xTimeOut)		OR
				(o_eDeviceState = Enabled AND DeviceDisabledSensor AND NOT DeviceEnabledSensor)						OR
				(o_eDeviceState = Disabling AND NOT DeviceDisabledSensor AND DeviceEnabledSensor AND l_xTimeOut)	THEN
			
			o_eDeviceFault := ActuatorFault;
			
		ELSE
			
			o_eDeviceFault := NoFault;
			
		END_IF
	
ELSE
	
	// No Action for Other Values
	
END_CASE
