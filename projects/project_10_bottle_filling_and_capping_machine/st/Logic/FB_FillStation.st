(*******************************************************************************
* Name		: FB_FillStation
* Project	: Codesys Course Project 10
* Brief		: Filling Station Sequence: Stop, Fill to Level, Release
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Filling Station Sequence: Stop, Fill to Level, Release

(*
	New Bottles Only While i_xEnable; A Bottle In Work Is Finished First
	The Stopper Stays Out Except In Release, So No Bottle Passes Unworked
	Emergency Stop (i_xSafe FALSE): Valve Closed, Nozzle Up at Once
*)

FUNCTION_BLOCK FB_FillStation

VAR_INPUT

	i_xEnable		: BOOL;		// Take New Bottles (Line Running)
	i_xSafe			: BOOL;		// Emergency Stop Circuit Closed
	i_xReset		: BOOL;		// Fault Reset (Rising Edge)
	i_xBottle		: BOOL;		// Bottle at the Stopper (Photo Eye)
	i_xNozzleUp		: BOOL;		// Nozzle In Upper End Position
	i_xNozzleDown	: BOOL;		// Nozzle In Lower End Position
	i_xLevelHigh	: BOOL;		// Bottle Full

END_VAR

VAR_OUTPUT

	o_xStopper		: BOOL;				// Stopper Out
	o_xNozzleLower	: BOOL;				// Lower the Nozzle
	o_xValve		: BOOL;				// Fill Valve Open
	o_xIdle			: BOOL;				// No Bottle In Work
	o_xFault		: BOOL;				// Station Fault
	o_eFault		: EN_LineFault;		// Fault Code
	o_eStep			: EN_FillStep;		// Active Step
	o_udiFilled		: UDINT;			// Bottles Filled

END_VAR

VAR

	l_eStep			: EN_FillStep;		// Active Step
	l_tonSettle		: TON;				// Bottle Settle Time Against the Stopper
	l_tonStep		: TON;				// Step Watchdog
	l_rtReset		: R_TRIG;			// Reset Edge
	l_eLastStep		: EN_FillStep;		// Step In the Last Cycle (Restarts the Watchdog)

END_VAR


// --- Inputs ---

l_rtReset(CLK := i_xReset);

// Watchdog Restarts on Every Step Change
l_tonStep(IN := l_eStep = l_eLastStep, PT := T#1H);
l_eLastStep := l_eStep;



// --- Emergency Stop ---

IF NOT i_xSafe AND l_eStep <> EN_FillStep.Idle THEN

	l_eStep := EN_FillStep.Fault;
	o_eFault := EN_LineFault.EmergencyStop;

END_IF



// --- Sequence ---

CASE l_eStep OF

	EN_FillStep.Idle:

		IF i_xEnable AND i_xSafe THEN

			l_eStep := EN_FillStep.WaitBottle;

		END_IF

	EN_FillStep.WaitBottle:

		l_tonSettle(IN := i_xBottle, PT := GVL_LineCfg.c_tBottleSettle);
		IF NOT i_xEnable THEN

			l_eStep := EN_FillStep.Idle;

		ELSIF l_tonSettle.Q THEN

			l_tonSettle(IN := FALSE);
			l_eStep := EN_FillStep.LowerNozzle;

		END_IF

	EN_FillStep.LowerNozzle:

		IF i_xNozzleDown THEN

			l_eStep := EN_FillStep.Fill;

		ELSIF l_tonStep.ET >= GVL_LineCfg.c_tMoveTimeout THEN

			o_eFault := EN_LineFault.NozzleTimeout;
			l_eStep := EN_FillStep.Fault;

		END_IF

	EN_FillStep.Fill:

		IF i_xLevelHigh THEN

			l_eStep := EN_FillStep.RaiseNozzle;

		ELSIF l_tonStep.ET >= GVL_LineCfg.c_tFillTimeout THEN

			o_eFault := EN_LineFault.FillTimeout;
			l_eStep := EN_FillStep.Fault;

		END_IF

	EN_FillStep.RaiseNozzle:

		IF i_xNozzleUp THEN

			l_eStep := EN_FillStep.Release;

		ELSIF l_tonStep.ET >= GVL_LineCfg.c_tMoveTimeout THEN

			o_eFault := EN_LineFault.NozzleTimeout;
			l_eStep := EN_FillStep.Fault;

		END_IF

	EN_FillStep.Release:

		IF NOT i_xBottle THEN

			o_udiFilled := o_udiFilled + UDINT#1;
			l_eStep := EN_FillStep.WaitBottle;

		ELSIF l_tonStep.ET >= GVL_LineCfg.c_tLeaveTimeout THEN

			o_eFault := EN_LineFault.BottleJam;
			l_eStep := EN_FillStep.Fault;

		END_IF

	EN_FillStep.Fault:

		IF l_rtReset.Q AND i_xSafe THEN

			o_eFault := EN_LineFault.NoFault;
			l_eStep := EN_FillStep.Idle;

		END_IF

ELSE

	l_eStep := EN_FillStep.Fault;

END_CASE



// --- Outputs ---

o_xStopper		:= l_eStep <> EN_FillStep.Release;	// Stopper Out Except to Let A Bottle Go
o_xNozzleLower	:= l_eStep = EN_FillStep.LowerNozzle OR l_eStep = EN_FillStep.Fill;
o_xValve		:= l_eStep = EN_FillStep.Fill AND i_xNozzleDown AND i_xSafe;
o_xIdle			:= l_eStep = EN_FillStep.Idle OR l_eStep = EN_FillStep.WaitBottle OR l_eStep = EN_FillStep.Fault;
o_xFault		:= l_eStep = EN_FillStep.Fault;
o_eStep			:= l_eStep;
