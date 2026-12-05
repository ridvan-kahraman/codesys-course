(*******************************************************************************
* Name		: PRG_Simulation
* Project	: Codesys Course Project 10
* Brief		: Plant Model: Bottles on the Conveyor, Nozzle, Level and Capper
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Plant Model: Bottles on the Conveyor, Nozzle, Level and Capper

(*
	Writes the Sensors From the Actuators; Remove It From MainTask on A Real Line
*)

PROGRAM PRG_Simulation

VAR

	tonFeed			: TON;		// Next Empty Bottle Reaches the Fill Stopper
	tonToCap		: TON;		// Filled Bottle Travels to the Cap Stopper
	tonToExit		: TON;		// Capped Bottle Travels to the Line Exit
	tonExit			: TON;		// Bottle Leaves the Exit Photo Eye
	tonNozzle		: TON;		// Nozzle Travel Time
	tonCapper		: TON;		// Capping Head Travel Time
	xBottleToCap	: BOOL;		// A Filled Bottle Is Between Filler and Capper
	xBottleToExit	: BOOL;		// A Capped Bottle Is Between Capper and Exit
	xCapTaken		: BOOL;		// Cap of This Bottle Taken From the Magazine
	rtReset			: R_TRIG;	// Reset Button Edge (Refills the Magazine)
	xInit			: BOOL;		// First Cycle Done

END_VAR

VAR CONSTANT

	c_rFillRate		: REAL := 1.5;		// Level Rise Per Cycle In % (MainTask Cycle)
	c_tTravel		: TIME := T#1500MS;	// Conveyor Time Between Two Positions
	c_tStroke		: TIME := T#600MS;	// Nozzle and Capping Head Stroke Time

END_VAR


// --- Start Values ---

IF NOT xInit THEN

	GVL_Line.g_uiCapsInMagazine := GVL_LineCfg.c_uiMagazineSize;
	xInit := TRUE;

END_IF

rtReset(CLK := GVL_Buttons.g_xReset);
IF rtReset.Q THEN

	GVL_Line.g_uiCapsInMagazine := GVL_LineCfg.c_uiMagazineSize;

END_IF



// --- Conveyor and Bottles ---

// Empty Bottles Arrive One After Another While the Conveyor Runs
tonFeed(IN := GVL_Actuators.g_xConveyorRun AND NOT GVL_Sensors.g_xBottleAtFill, PT := c_tTravel);
IF tonFeed.Q THEN

	GVL_Sensors.g_xBottleAtFill := TRUE;
	GVL_Line.g_rFillLevel := REAL#0.0;

END_IF

// Fill Stopper Retracted: the Bottle Moves on to the Capper
IF	GVL_Sensors.g_xBottleAtFill			AND
	GVL_Actuators.g_xConveyorRun		AND
	NOT GVL_Actuators.g_xFillStopper	THEN

	GVL_Sensors.g_xBottleAtFill := FALSE;
	xBottleToCap := TRUE;

END_IF

tonToCap(IN := xBottleToCap AND GVL_Actuators.g_xConveyorRun AND NOT GVL_Sensors.g_xBottleAtCap, PT := c_tTravel);
IF tonToCap.Q THEN

	xBottleToCap := FALSE;
	GVL_Sensors.g_xBottleAtCap := TRUE;
	xCapTaken := FALSE;

END_IF

// Cap Stopper Retracted: the Bottle Moves on to the Exit
IF	GVL_Sensors.g_xBottleAtCap			AND
	GVL_Actuators.g_xConveyorRun		AND
	NOT GVL_Actuators.g_xCapStopper		THEN

	GVL_Sensors.g_xBottleAtCap := FALSE;
	xBottleToExit := TRUE;

END_IF

tonToExit(IN := xBottleToExit AND GVL_Actuators.g_xConveyorRun, PT := c_tTravel);
IF tonToExit.Q THEN

	xBottleToExit := FALSE;
	GVL_Sensors.g_xBottleAtExit := TRUE;

END_IF

tonExit(IN := GVL_Sensors.g_xBottleAtExit, PT := T#500MS);
IF tonExit.Q THEN

	GVL_Sensors.g_xBottleAtExit := FALSE;

END_IF



// --- Filling Nozzle and Level ---

tonNozzle(IN := GVL_Actuators.g_xNozzleLower XOR GVL_Sensors.g_xNozzleDown, PT := c_tStroke);
IF tonNozzle.Q THEN

	GVL_Sensors.g_xNozzleDown := GVL_Actuators.g_xNozzleLower;

END_IF
GVL_Sensors.g_xNozzleUp := NOT GVL_Sensors.g_xNozzleDown AND NOT GVL_Actuators.g_xNozzleLower;

IF GVL_Actuators.g_xFillValve AND GVL_Sensors.g_xBottleAtFill THEN

	GVL_Line.g_rFillLevel := MIN(GVL_Line.g_rFillLevel + c_rFillRate, REAL#100.0);

END_IF
GVL_Sensors.g_xLevelHigh := GVL_Sensors.g_xBottleAtFill AND GVL_Line.g_rFillLevel >= REAL#100.0;



// --- Capping Head and Magazine ---

tonCapper(IN := GVL_Actuators.g_xCapperLower XOR GVL_Sensors.g_xCapperDown, PT := c_tStroke);
IF tonCapper.Q THEN

	GVL_Sensors.g_xCapperDown := GVL_Actuators.g_xCapperLower;

END_IF
GVL_Sensors.g_xCapperUp := NOT GVL_Sensors.g_xCapperDown AND NOT GVL_Actuators.g_xCapperLower;

// One Cap Leaves the Magazine When the Spindle Starts on A Bottle
IF	GVL_Actuators.g_xCapperTwist			AND
	NOT xCapTaken							AND
	GVL_Line.g_uiCapsInMagazine > UINT#0	THEN

	GVL_Line.g_uiCapsInMagazine := GVL_Line.g_uiCapsInMagazine - UINT#1;
	xCapTaken := TRUE;

END_IF
GVL_Sensors.g_xCapAvailable := GVL_Line.g_uiCapsInMagazine > UINT#0;
