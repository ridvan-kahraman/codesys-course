(*******************************************************************************
* Name		: Simulation
* Project	: Codesys Course Project 07
* Brief		: Simulation Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Simulation Program

PROGRAM Simulation

VAR
	
	alrPistonPosition				: ARRAY [1..7] OF LREAL;	// Piston Position
	
	// Force Variables
	
	Piston1CmdForceTRUE				: BOOL;						// Piston1 Cmd Force TRUE
	Piston1CmdForceFALSE			: BOOL;						// Piston1 Cmd Force FALSE
	Piston2CmdForceTRUE				: BOOL;						// Piston2 Cmd Force TRUE
	Piston2CmdForceFALSE			: BOOL;						// Piston2 Cmd Force FALSE
	Piston3CmdForceTRUE				: BOOL;						// Piston3 Cmd Force TRUE
	Piston3CmdForceFALSE			: BOOL;						// Piston3 Cmd Force FALSE
	Piston4CmdForceTRUE				: BOOL;						// Piston4 Cmd Force TRUE
	Piston4CmdForceFALSE			: BOOL;						// Piston4 Cmd Force FALSE
	Piston5CmdForwardForceTRUE		: BOOL;						// Piston5 Cmd Forward Force TRUE
	Piston5CmdForwardForceFALSE		: BOOL;						// Piston5 Cmd Forward Force FALSE
	Piston5CmdBackwardForceTRUE		: BOOL;						// Piston5 Cmd Backward Force TRUE
	Piston5CmdBackwardForceFALSE	: BOOL;						// Piston5 Cmd Backward Force FALSE
	Piston6CmdForwardForceTRUE		: BOOL;						// Piston6 Cmd Forward Force TRUE
	Piston6CmdForwardForceFALSE		: BOOL;						// Piston6 Cmd Forward Force FALSE
	Piston6CmdBackwardForceTRUE		: BOOL;						// Piston6 Cmd Backward Force TRUE
	Piston6CmdBackwardForceFALSE	: BOOL;						// Piston6 Cmd Backward Force FALSE
	Piston7CmdForwardForceTRUE		: BOOL;						// Piston7 Cmd Forward Force TRUE
	Piston7CmdForwardForceFALSE		: BOOL;						// Piston7 Cmd Forward Force FALSE
	Piston7CmdBackwardForceTRUE		: BOOL;						// Piston7 Cmd Backward Force TRUE
	Piston7CmdBackwardForceFALSE	: BOOL;						// Piston7 Cmd Backward Force FALSE
	
	Piston2PositiveLimitForceTRUE	: BOOL;						// Piston2 Positive Limit Force TRUE
	Piston2PositiveLimitForceFALSE	: BOOL;						// Piston2 Positive Limit Force FALSE
	Piston3NegativeLimitForceTRUE	: BOOL;						// Piston3 Negative Limit Force TRUE
	Piston3NegativeLimitForceFALSE	: BOOL;						// Piston3 Negative Limit Force FALSE
	Piston4PositiveLimitForceTRUE	: BOOL;						// Piston4 Positive Limit Force TRUE
	Piston4PositiveLimitForceFALSE	: BOOL;						// Piston4 Positive Limit Force FALSE
	Piston4NegativeLimitForceTRUE	: BOOL;						// Piston4 Negative Limit Force TRUE
	Piston4NegativeLimitForceFALSE	: BOOL;						// Piston4 Negative Limit Force FALSE
	Piston5PositiveLimitForceTRUE	: BOOL;						// Piston5 Positive Limit Force TRUE
	Piston5PositiveLimitForceFALSE	: BOOL;						// Piston5 Positive Limit Force FALSE
	Piston6NegativeLimitForceTRUE	: BOOL;						// Piston6 Negative Limit Force TRUE
	Piston6NegativeLimitForceFALSE	: BOOL;						// Piston6 Negative Limit Force FALSE
	Piston7PositiveLimitForceTRUE	: BOOL;						// Piston7 Positive Limit Force TRUE
	Piston7PositiveLimitForceFALSE	: BOOL;						// Piston7 Positive Limit Force FALSE
	Piston7NegativeLimitForceTRUE	: BOOL;						// Piston7 Negative Limit Force TRUE
	Piston7NegativeLimitForceFALSE	: BOOL;						// Piston7 Negative Limit Force FALSE
	
	Piston1FaultString				: STRING;					// Piston1 Fault String
	Piston2FaultString				: STRING;					// Piston2 Fault String
	Piston3FaultString				: STRING;					// Piston3 Fault String
	Piston4FaultString				: STRING;					// Piston4 Fault String
	Piston5FaultString				: STRING;					// Piston5 Fault String
	Piston6FaultString				: STRING;					// Piston6 Fault String
	Piston7FaultString				: STRING;					// Piston7 Fault String
	
	Piston1StateString				: STRING;					// Piston1 State String
	Piston2StateString				: STRING;					// Piston2 State String
	Piston3StateString				: STRING;					// Piston3 State String
	Piston4StateString				: STRING;					// Piston4 State String
	Piston5StateString				: STRING;					// Piston5 State String
	Piston6StateString				: STRING;					// Piston6 State String
	Piston7StateString				: STRING;					// Piston7 State String
	
END_VAR

VAR CONSTANT
	
	c_lrPistonLowerLimit	: LREAL := 0;	// Piston Lower Limit
	c_lrPistonUpperLimit	: LREAL := 180;	// Piston Upper Limit
	c_lrPistonIncrement		: LREAL := 2;	// Piston Increment
	
END_VAR


// --- Main Logic ---

IF Piston1CmdForceTRUE 			THEN
	
	Piston1Cmd := TRUE;
	
ELSIF Piston1CmdForceFALSE 			THEN
	
	Piston1Cmd := FALSE;
	
END_IF

IF Piston2CmdForceTRUE 			THEN
	
	Piston2Cmd := TRUE;
	
ELSIF Piston2CmdForceFALSE 			THEN
	
	Piston2Cmd := FALSE;
	
END_IF

IF Piston3CmdForceTRUE 			THEN
	
	Piston3Cmd := TRUE;
	
ELSIF Piston3CmdForceFALSE 			THEN
	
	Piston3Cmd := FALSE;
	
END_IF

IF Piston4CmdForceTRUE 			THEN
	
	Piston4Cmd := TRUE;
	
ELSIF Piston4CmdForceFALSE 			THEN
	
	Piston4Cmd := FALSE;
	
END_IF

IF Piston5CmdForwardForceTRUE 		THEN
	
	Piston5CmdForward := TRUE;
	
ELSIF Piston5CmdForwardForceFALSE 	THEN
	
	Piston5CmdForward := FALSE;
	
END_IF

IF Piston5CmdBackwardForceTRUE 	THEN
	
	Piston5CmdBackward := TRUE;
	
ELSIF Piston5CmdBackwardForceFALSE 	THEN
	
	Piston5CmdBackward := FALSE;
	
END_IF

IF Piston6CmdForwardForceTRUE 		THEN
	
	Piston6CmdForward  := TRUE;
	
ELSIF Piston6CmdForwardForceFALSE 	THEN
	
	Piston6CmdForward  := FALSE;
	
END_IF

IF Piston6CmdBackwardForceTRUE 	THEN
	
	Piston6CmdBackward := TRUE;
	
ELSIF Piston6CmdBackwardForceFALSE 	THEN
	
	Piston6CmdBackward := FALSE;
	
END_IF

IF Piston7CmdForwardForceTRUE 		THEN
	
	Piston7CmdForward  := TRUE;
	
ELSIF Piston7CmdForwardForceFALSE 	THEN
	
	Piston7CmdForward  := FALSE;
	
END_IF

IF Piston7CmdBackwardForceTRUE 	THEN
	
	Piston7CmdBackward := TRUE;
	
ELSIF Piston7CmdBackwardForceFALSE 	THEN
	
	Piston7CmdBackward := FALSE;
	
END_IF



// --- Piston 1 Actuation ---

IF Piston1Cmd AND alrPistonPosition[1] <= c_lrPistonUpperLimit THEN
	
	alrPistonPosition[1] := alrPistonPosition[1] + c_lrPistonIncrement;
	
ELSIF NOT Piston1Cmd AND alrPistonPosition[1] >= c_lrPistonLowerLimit THEN
	
	alrPistonPosition[1] := alrPistonPosition[1] - c_lrPistonIncrement;
	
END_IF



// --- Piston 2 Actuation ---

IF Piston2Cmd AND alrPistonPosition[2] <= c_lrPistonUpperLimit THEN
	
	alrPistonPosition[2] := alrPistonPosition[2] + c_lrPistonIncrement;
	
ELSIF NOT Piston2Cmd AND alrPistonPosition[2] >= c_lrPistonLowerLimit THEN
	
	alrPistonPosition[2] := alrPistonPosition[2] - c_lrPistonIncrement;
	
END_IF



// --- Piston 3 Actuation ---

IF Piston3Cmd AND alrPistonPosition[3] <= c_lrPistonUpperLimit THEN
	
	alrPistonPosition[3] := alrPistonPosition[3] + c_lrPistonIncrement;
	
ELSIF NOT Piston3Cmd AND alrPistonPosition[3] >= c_lrPistonLowerLimit THEN
	
	alrPistonPosition[3] := alrPistonPosition[3] - c_lrPistonIncrement;
	
END_IF



// --- Piston 4 Actuation ---

IF Piston4Cmd AND alrPistonPosition[4] <= c_lrPistonUpperLimit THEN
	
	alrPistonPosition[4] := alrPistonPosition[4] + c_lrPistonIncrement;
	
ELSIF NOT Piston4Cmd AND alrPistonPosition[4] >= c_lrPistonLowerLimit THEN
	
	alrPistonPosition[4] := alrPistonPosition[4] - c_lrPistonIncrement;
	
END_IF



// --- Piston 5 Actuation ---

IF Piston5CmdForward AND alrPistonPosition[5] <= c_lrPistonUpperLimit THEN
	
	alrPistonPosition[5] := alrPistonPosition[5] + c_lrPistonIncrement;
	
ELSIF Piston5CmdBackward AND alrPistonPosition[5] >= c_lrPistonLowerLimit THEN
	
	alrPistonPosition[5] := alrPistonPosition[5] - c_lrPistonIncrement;
	
END_IF



// --- Piston 6 Actuation ---

IF Piston6CmdForward AND alrPistonPosition[6] <= c_lrPistonUpperLimit THEN
	
	alrPistonPosition[6] := alrPistonPosition[6] + c_lrPistonIncrement;
	
ELSIF Piston6CmdBackward AND alrPistonPosition[6] >= c_lrPistonLowerLimit THEN
	
	alrPistonPosition[6] := alrPistonPosition[6] - c_lrPistonIncrement;
	
END_IF



// --- Piston 7 Actuation ---

IF Piston7CmdForward AND alrPistonPosition[7] <= c_lrPistonUpperLimit THEN
	
	alrPistonPosition[7] := alrPistonPosition[7] + c_lrPistonIncrement;
	
ELSIF Piston7CmdBackward AND alrPistonPosition[7] >= c_lrPistonLowerLimit THEN
	
	alrPistonPosition[7] := alrPistonPosition[7] - c_lrPistonIncrement;
	
END_IF

Piston2PositiveLimit := alrPistonPosition[2] >= c_lrPistonUpperLimit;
Piston3NegativeLimit := alrPistonPosition[3] <= c_lrPistonLowerLimit;
Piston4PositiveLimit := alrPistonPosition[4] >= c_lrPistonUpperLimit;
Piston4NegativeLimit := alrPistonPosition[4] <= c_lrPistonLowerLimit;
Piston5PositiveLimit := alrPistonPosition[5] >= c_lrPistonUpperLimit;
Piston6NegativeLimit := alrPistonPosition[6] <= c_lrPistonLowerLimit;
Piston7PositiveLimit := alrPistonPosition[7] >= c_lrPistonUpperLimit;
Piston7NegativeLimit := alrPistonPosition[7] <= c_lrPistonLowerLimit;

IF Piston2PositiveLimitForceTRUE 		THEN
	
	Piston2PositiveLimit := TRUE;
	
ELSIF Piston2PositiveLimitForceFALSE 		THEN
	
	Piston2PositiveLimit := FALSE;
	
END_IF

IF Piston3NegativeLimitForceTRUE 		THEN
	
	Piston3NegativeLimit := TRUE;
	
ELSIF Piston3NegativeLimitForceFALSE 		THEN
	
	Piston3NegativeLimit := FALSE;
	
END_IF

IF Piston4PositiveLimitForceTRUE 		THEN
	
	Piston4PositiveLimit := TRUE;
	
ELSIF Piston4PositiveLimitForceFALSE 		THEN
	
	Piston4PositiveLimit := FALSE;
	
END_IF

IF Piston4NegativeLimitForceTRUE 		THEN
	
	Piston4NegativeLimit := TRUE;
	
ELSIF Piston4NegativeLimitForceFALSE 		THEN
	
	Piston4NegativeLimit := FALSE;
	
END_IF

IF Piston5PositiveLimitForceTRUE 		THEN
	
	Piston5PositiveLimit := TRUE;
	
ELSIF Piston5PositiveLimitForceFALSE 		THEN
	
	Piston5PositiveLimit := FALSE;
	
END_IF

IF Piston6NegativeLimitForceTRUE 		THEN
	
	Piston6NegativeLimit := TRUE;
	
ELSIF Piston6NegativeLimitForceFALSE 		THEN
	
	Piston6NegativeLimit := FALSE;
	
END_IF

IF Piston7PositiveLimitForceTRUE 		THEN
	
	Piston7PositiveLimit := TRUE;
	
ELSIF Piston7PositiveLimitForceFALSE 		THEN
	
	Piston7PositiveLimit := FALSE;
	
END_IF

IF Piston7NegativeLimitForceTRUE 		THEN
	
	Piston7NegativeLimit := TRUE;
	
ELSIF Piston7NegativeLimitForceFALSE 		THEN
	
	Piston7NegativeLimit := FALSE;
	
END_IF

IF Piston1DeviceFault = INT#0 		THEN
	
	Piston1FaultString := '';
	
ELSIF Piston1DeviceFault = INT#10	THEN
	
	Piston1FaultString := '';
	
ELSIF Piston1DeviceFault = INT#20	THEN
	
	Piston1FaultString	:= '';
	
ELSIF Piston1DeviceFault = INT#30	THEN
	
	Piston1FaultString	:= '';
	
ELSIF Piston1DeviceFault = INT#40	THEN
	
	Piston1FaultString	:= '';
	
END_IF

IF Piston2DeviceFault = INT#0 		THEN
	
	Piston2FaultString := '';
	
ELSIF Piston2DeviceFault = INT#10	THEN
	
	Piston2FaultString := '';
	
ELSIF Piston2DeviceFault = INT#20	THEN
	
	Piston2FaultString	:= '';
	
ELSIF Piston2DeviceFault = INT#30	THEN
	
	Piston2FaultString	:= '';
	
ELSIF Piston2DeviceFault = INT#40	THEN
	
	Piston2FaultString	:= '';
	
END_IF

IF Piston3DeviceFault = INT#0 		THEN
	
	Piston3FaultString := '';
	
ELSIF Piston3DeviceFault = INT#10	THEN
	
	Piston3FaultString := '';
	
ELSIF Piston3DeviceFault = INT#20	THEN
	
	Piston3FaultString	:= '';
	
ELSIF Piston3DeviceFault = INT#30	THEN
	
	Piston3FaultString	:= '';
	
ELSIF Piston3DeviceFault = INT#40	THEN
	
	Piston3FaultString	:= '';
	
END_IF

IF Piston4DeviceFault = INT#0 		THEN
	
	Piston4FaultString := '';
	
ELSIF Piston4DeviceFault = INT#10	THEN
	
	Piston4FaultString := '';
	
ELSIF Piston4DeviceFault = INT#20	THEN
	
	Piston4FaultString	:= '';
	
ELSIF Piston4DeviceFault = INT#30	THEN
	
	Piston4FaultString	:= '';
	
ELSIF Piston4DeviceFault = INT#40	THEN
	
	Piston4FaultString	:= '';
	
END_IF

IF Piston5DeviceFault = INT#0 		THEN
	
	Piston5FaultString := '';
	
ELSIF Piston5DeviceFault = INT#10	THEN
	
	Piston5FaultString := '';
	
ELSIF Piston5DeviceFault = INT#20	THEN
	
	Piston5FaultString	:= '';
	
ELSIF Piston5DeviceFault = INT#30	THEN
	
	Piston5FaultString	:= '';
	
ELSIF Piston5DeviceFault = INT#40	THEN
	
	Piston5FaultString	:= '';
	
END_IF

IF Piston6DeviceFault = INT#0 		THEN
	
	Piston6FaultString := '';
	
ELSIF Piston6DeviceFault = INT#10	THEN
	
	Piston6FaultString := '';
	
ELSIF Piston6DeviceFault = INT#20	THEN
	
	Piston6FaultString	:= '';
	
ELSIF Piston6DeviceFault = INT#30	THEN
	
	Piston6FaultString	:= '';
	
ELSIF Piston6DeviceFault = INT#40	THEN
	
	Piston6FaultString	:= '';
	
END_IF

IF Piston7DeviceFault = INT#0 		THEN
	
	Piston7FaultString := '';
	
ELSIF Piston7DeviceFault = INT#10	THEN
	
	Piston7FaultString := '';
	
ELSIF Piston7DeviceFault = INT#20	THEN
	
	Piston7FaultString	:= '';
	
ELSIF Piston7DeviceFault = INT#30	THEN
	
	Piston7FaultString	:= '';
	
ELSIF Piston7DeviceFault = INT#40	THEN
	
	Piston7FaultString	:= '';
	
END_IF

IF Piston1DeviceState = INT#0 		THEN
	
	Piston1StateString := '';
	
ELSIF Piston1DeviceState = INT#10	THEN
	
	Piston1StateString := '';
	
ELSIF Piston1DeviceState = INT#20	THEN
	
	Piston1StateString	:= '';
	
ELSIF Piston1DeviceState = INT#30	THEN
	
	Piston1StateString	:= '';
	
ELSIF Piston1DeviceState = INT#40	THEN
	
	Piston1StateString	:= '';
	
END_IF

IF Piston1DeviceState = INT#0 		THEN
	
	Piston1StateString := '';
	
ELSIF Piston1DeviceState = INT#10	THEN
	
	Piston1StateString := '';
	
ELSIF Piston1DeviceState = INT#20	THEN
	
	Piston1StateString	:= '';
	
ELSIF Piston1DeviceState = INT#30	THEN
	
	Piston1StateString	:= '';
	
ELSIF Piston1DeviceState = INT#40	THEN
	
	Piston1StateString	:= '';
	
END_IF

IF Piston2DeviceState = INT#0 		THEN
	
	Piston2StateString := '';
	
ELSIF Piston2DeviceState = INT#10	THEN
	
	Piston2StateString := '';
	
ELSIF Piston2DeviceState = INT#20	THEN
	
	Piston2StateString	:= '';
	
ELSIF Piston2DeviceState = INT#30	THEN
	
	Piston2StateString	:= '';
	
ELSIF Piston2DeviceState = INT#40	THEN
	
	Piston2StateString	:= '';
	
END_IF

IF Piston3DeviceState = INT#0 		THEN
	
	Piston3StateString := '';
	
ELSIF Piston3DeviceState = INT#10	THEN
	
	Piston3StateString := '';
	
ELSIF Piston3DeviceState = INT#20	THEN
	
	Piston3StateString	:= '';
	
ELSIF Piston3DeviceState = INT#30	THEN
	
	Piston3StateString	:= '';
	
ELSIF Piston3DeviceState = INT#40	THEN
	
	Piston3StateString	:= '';
	
END_IF

IF Piston4DeviceState = INT#0 		THEN
	
	Piston4StateString := '';
	
ELSIF Piston4DeviceState = INT#10	THEN
	
	Piston4StateString := '';
	
ELSIF Piston4DeviceState = INT#20	THEN
	
	Piston4StateString	:= '';
	
ELSIF Piston4DeviceState = INT#30	THEN
	
	Piston4StateString	:= '';
	
ELSIF Piston4DeviceState = INT#40	THEN
	
	Piston4StateString	:= '';
	
END_IF

IF Piston5DeviceState = INT#0 		THEN
	
	Piston5StateString := '';
	
ELSIF Piston5DeviceState = INT#10	THEN
	
	Piston5StateString := '';
	
ELSIF Piston5DeviceState = INT#20	THEN
	
	Piston5StateString	:= '';
	
ELSIF Piston5DeviceState = INT#30	THEN
	
	Piston5StateString	:= '';
	
ELSIF Piston5DeviceState = INT#40	THEN
	
	Piston5StateString	:= '';
	
END_IF

IF Piston6DeviceState = INT#0 		THEN
	
	Piston6StateString := '';
	
ELSIF Piston6DeviceState = INT#10	THEN
	
	Piston6StateString := '';
	
ELSIF Piston6DeviceState = INT#20	THEN
	
	Piston6StateString	:= '';
	
ELSIF Piston6DeviceState = INT#30	THEN
	
	Piston6StateString	:= '';
	
ELSIF Piston6DeviceState = INT#40	THEN
	
	Piston6StateString	:= '';
	
END_IF

IF Piston7DeviceState = INT#0 		THEN
	
	Piston7StateString := '';
	
ELSIF Piston7DeviceState = INT#10	THEN
	
	Piston7StateString := '';
	
ELSIF Piston7DeviceState = INT#20	THEN
	
	Piston7StateString	:= '';
	
ELSIF Piston7DeviceState = INT#30	THEN
	
	Piston7StateString	:= '';
	
ELSIF Piston7DeviceState = INT#40	THEN
	
	Piston7StateString	:= '';
	
END_IF
