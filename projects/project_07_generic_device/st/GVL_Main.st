(*******************************************************************************
* Name		: GVL_Main
* Project	: Codesys Course Project 07
* Brief		: Main Global Variables
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Main Global Variables

VAR_GLOBAL
	
	// Piston 1 - Single Actuation - No Feedback
	Piston1Cmd				: BOOL;			// Piston1 Cmd
	
	// Piston 2 - Single Actuation - Single Enable Feedback
	Piston2Cmd				: BOOL;			// Piston2 Cmd
	Piston2PositiveLimit	: BOOL;			// Piston2 Positive Limit
	
	// Piston 3 - Single Actuation - Single Disable Feedback
	Piston3Cmd				: BOOL;			// Piston3 Cmd
	Piston3NegativeLimit	: BOOL;			// Piston3 Negative Limit
	
	// Piston 4 - Single Actuation - Double Feedback
	Piston4Cmd				: BOOL;			// Piston4 Cmd
	Piston4NegativeLimit	: BOOL;			// Piston4 Negative Limit
	Piston4PositiveLimit	: BOOL;			// Piston4 Positive Limit
	
	// Piston 5 - Double Actuation - Single Enable Feedback
	Piston5CmdForward		: BOOL;			// Piston5 Cmd Forward
	Piston5CmdBackward		: BOOL;			// Piston5 Cmd Backward
	Piston5PositiveLimit	: BOOL;			// Piston5 Positive Limit
	
	// Piston 6 - Double Actuation - Single Disable Feedback
	Piston6CmdForward		: BOOL;			// Piston6 Cmd Forward
	Piston6CmdBackward		: BOOL;			// Piston6 Cmd Backward
	Piston6NegativeLimit	: BOOL;			// Piston6 Negative Limit
	
	// Piston 7 - Double Actuation - Double Feedback
	Piston7CmdForward		: BOOL;			// Piston7 Cmd Forward
	Piston7CmdBackward		: BOOL;			// Piston7 Cmd Backward
	Piston7NegativeLimit	: BOOL;			// Piston7 Negative Limit
	Piston7PositiveLimit	: BOOL;			// Piston7 Positive Limit
	
	// Generic Device Variables
	EnablePiston1			: BOOL := TRUE;	// Enable Piston1
	EnablePiston2			: BOOL := TRUE;	// Enable Piston2
	EnablePiston3			: BOOL := TRUE;	// Enable Piston3
	EnablePiston4			: BOOL := TRUE;	// Enable Piston4
	EnablePiston5			: BOOL := TRUE;	// Enable Piston5
	EnablePiston6			: BOOL := TRUE;	// Enable Piston6
	EnablePiston7			: BOOL := TRUE;	// Enable Piston7
	
	Piston1DeviceCmd		: BOOL;			// Piston1 Device Cmd
	Piston2DeviceCmd		: BOOL;			// Piston2 Device Cmd
	Piston3DeviceCmd		: BOOL;			// Piston3 Device Cmd
	Piston4DeviceCmd		: BOOL;			// Piston4 Device Cmd
	Piston5DeviceCmd		: BOOL;			// Piston5 Device Cmd
	Piston6DeviceCmd		: BOOL;			// Piston6 Device Cmd
	Piston7DeviceCmd		: BOOL;			// Piston7 Device Cmd
	
	Piston1DeviceState		: INT;			// Piston1 Device State
	Piston2DeviceState		: INT;			// Piston2 Device State
	Piston3DeviceState		: INT;			// Piston3 Device State
	Piston4DeviceState		: INT;			// Piston4 Device State
	Piston5DeviceState		: INT;			// Piston5 Device State
	Piston6DeviceState		: INT;			// Piston6 Device State
	Piston7DeviceState		: INT;			// Piston7 Device State
	
	Piston1DeviceFault		: INT;			// Piston1 Device Fault
	Piston2DeviceFault		: INT;			// Piston2 Device Fault
	Piston3DeviceFault		: INT;			// Piston3 Device Fault
	Piston4DeviceFault		: INT;			// Piston4 Device Fault
	Piston5DeviceFault		: INT;			// Piston5 Device Fault
	Piston6DeviceFault		: INT;			// Piston6 Device Fault
	Piston7DeviceFault		: INT;			// Piston7 Device Fault
	
END_VAR
