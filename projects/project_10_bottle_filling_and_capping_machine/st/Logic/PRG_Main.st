(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Project 10
* Brief		: Bottle Filling and Capping Line Control
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Bottle Filling and Capping Line Control

(*
	Conveyor -> Filling Station (Stopper, Nozzle, Valve, Level Sensor)
	-> Capping Station (Stopper, Capping Head, Spindle) -> Line Exit
*)

PROGRAM PRG_Main

VAR

	fbFill			: FB_FillStation;	// Filling Station Sequence
	fbCap			: FB_CapStation;	// Capping Station Sequence
	rtStart			: R_TRIG;			// Start Button Edge
	fbBlink			: BLINK;			// Fault Lamp Blinker
	xStationsEnable	: BOOL;				// Stations May Take New Bottles
	xStationsIdle	: BOOL;				// Both Stations Have No Bottle In Work
	xStationFault	: BOOL;				// One of the Stations Is In Fault

END_VAR


// --- Inputs ---

rtStart(CLK := GVL_Buttons.g_xStart);



// --- Machine State ---

CASE GVL_Line.g_eMachineState OF

	EN_MachineState.Stopped:

		IF rtStart.Q AND GVL_Buttons.g_xEmergencyOk AND NOT GVL_Buttons.g_xStop THEN

			GVL_Line.g_eMachineState := EN_MachineState.Running;

		END_IF

	EN_MachineState.Running:

		IF GVL_Buttons.g_xStop THEN

			GVL_Line.g_eMachineState := EN_MachineState.Stopping;

		END_IF

	EN_MachineState.Stopping:

		IF xStationsIdle THEN

			GVL_Line.g_eMachineState := EN_MachineState.Stopped;

		END_IF

	EN_MachineState.Fault:

		// Reset Is Read as A Level: the Stations Clear Their Faults on the Edge First
		IF	GVL_Buttons.g_xReset			AND
			GVL_Buttons.g_xEmergencyOk		AND
			NOT fbFill.o_xFault				AND
			NOT fbCap.o_xFault				THEN

			GVL_Line.g_eFault := EN_LineFault.NoFault;
			GVL_Line.g_eMachineState := EN_MachineState.Stopped;

		END_IF

ELSE

	GVL_Line.g_eMachineState := EN_MachineState.Fault;

END_CASE

// Emergency Stop and Station Faults Win Over Every State
xStationFault := fbFill.o_xFault OR fbCap.o_xFault;
IF NOT GVL_Buttons.g_xEmergencyOk OR xStationFault THEN

	IF GVL_Line.g_eFault = EN_LineFault.NoFault THEN

		IF NOT GVL_Buttons.g_xEmergencyOk THEN

			GVL_Line.g_eFault := EN_LineFault.EmergencyStop;

		ELSIF fbFill.o_xFault THEN

			GVL_Line.g_eFault := fbFill.o_eFault;

		ELSE

			GVL_Line.g_eFault := fbCap.o_eFault;

		END_IF

	END_IF
	GVL_Line.g_eMachineState := EN_MachineState.Fault;

END_IF



// --- Stations ---

xStationsEnable := GVL_Line.g_eMachineState = EN_MachineState.Running;

fbFill(
	i_xEnable		:= xStationsEnable,
	i_xSafe			:= GVL_Buttons.g_xEmergencyOk,
	i_xReset		:= GVL_Buttons.g_xReset,
	i_xBottle		:= GVL_Sensors.g_xBottleAtFill,
	i_xNozzleUp		:= GVL_Sensors.g_xNozzleUp,
	i_xNozzleDown	:= GVL_Sensors.g_xNozzleDown,
	i_xLevelHigh	:= GVL_Sensors.g_xLevelHigh);

fbCap(
	i_xEnable		:= xStationsEnable,
	i_xSafe			:= GVL_Buttons.g_xEmergencyOk,
	i_xReset		:= GVL_Buttons.g_xReset,
	i_xBottle		:= GVL_Sensors.g_xBottleAtCap,
	i_xCapperUp		:= GVL_Sensors.g_xCapperUp,
	i_xCapperDown	:= GVL_Sensors.g_xCapperDown,
	i_xCapAvailable	:= GVL_Sensors.g_xCapAvailable);

xStationsIdle := fbFill.o_xIdle AND fbCap.o_xIdle;



// --- Outputs ---

// Conveyor Runs While Bottles Are Worked; It Stops on A Fault
GVL_Actuators.g_xConveyorRun	:= GVL_Line.g_eMachineState = EN_MachineState.Running OR
								   GVL_Line.g_eMachineState = EN_MachineState.Stopping;
GVL_Actuators.g_xFillStopper	:= fbFill.o_xStopper;
GVL_Actuators.g_xNozzleLower	:= fbFill.o_xNozzleLower;
GVL_Actuators.g_xFillValve		:= fbFill.o_xValve;
GVL_Actuators.g_xCapStopper		:= fbCap.o_xStopper;
GVL_Actuators.g_xCapperLower	:= fbCap.o_xCapperLower;
GVL_Actuators.g_xCapperTwist	:= fbCap.o_xTwist;

fbBlink(ENABLE := GVL_Line.g_eMachineState = EN_MachineState.Fault, TIMELOW := T#500MS, TIMEHIGH := T#500MS);
GVL_Actuators.g_xLampRun	:= GVL_Line.g_eMachineState = EN_MachineState.Running;
GVL_Actuators.g_xLampFault	:= fbBlink.OUT;

// Status for the HMI
GVL_Line.g_xLineRunning			:= GVL_Line.g_eMachineState = EN_MachineState.Running;
GVL_Line.g_xLineStopping		:= GVL_Line.g_eMachineState = EN_MachineState.Stopping;
GVL_Line.g_xLineFault			:= GVL_Line.g_eMachineState = EN_MachineState.Fault;
GVL_Line.g_eFillStep			:= fbFill.o_eStep;
GVL_Line.g_eCapStep				:= fbCap.o_eStep;
GVL_Line.g_udiBottlesFilled		:= fbFill.o_udiFilled;
GVL_Line.g_udiBottlesCapped		:= fbCap.o_udiCapped;
