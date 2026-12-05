(*******************************************************************************
* Name		: FB_CapStation
* Project	: Codesys Course Project 10
* Brief		: Capping Station Sequence: Stop, Screw the Cap On, Release
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Capping Station Sequence: Stop, Screw the Cap On, Release

(*
	New Bottles Only While i_xEnable; A Bottle In Work Is Finished First
	The Stopper Stays Out Except In Release, So No Bottle Passes Unworked
	Emergency Stop (i_xSafe FALSE): Spindle Off, Head Up at Once
*)

FUNCTION_BLOCK FB_CapStation

VAR_INPUT

	i_xEnable		: BOOL;		// Take New Bottles (Line Running)
	i_xSafe			: BOOL;		// Emergency Stop Circuit Closed
	i_xReset		: BOOL;		// Fault Reset (Rising Edge)
	i_xBottle		: BOOL;		// Bottle at the Stopper (Photo Eye)
	i_xCapperUp		: BOOL;		// Capping Head In Upper End Position
	i_xCapperDown	: BOOL;		// Capping Head In Lower End Position
	i_xCapAvailable	: BOOL;		// Cap Ready In the Capping Head

END_VAR

VAR_OUTPUT

	o_xStopper		: BOOL;				// Stopper Out
	o_xCapperLower	: BOOL;				// Lower the Capping Head
	o_xTwist		: BOOL;				// Capping Spindle Turns
	o_xIdle			: BOOL;				// No Bottle In Work
	o_xFault		: BOOL;				// Station Fault
	o_eFault		: EN_LineFault;		// Fault Code
	o_eStep			: EN_CapStep;		// Active Step
	o_udiCapped		: UDINT;			// Bottles Capped

END_VAR

VAR

	l_eStep			: EN_CapStep;		// Active Step
	l_tonSettle		: TON;				// Bottle Settle Time Against the Stopper
	l_tonStep		: TON;				// Step Watchdog
	l_rtReset		: R_TRIG;			// Reset Edge
	l_eLastStep		: EN_CapStep;		// Step In the Last Cycle (Restarts the Watchdog)

END_VAR


// --- Inputs ---

l_rtReset(CLK := i_xReset);

// Watchdog Restarts on Every Step Change
l_tonStep(IN := l_eStep = l_eLastStep, PT := T#1H);
l_eLastStep := l_eStep;



// --- Emergency Stop ---

IF NOT i_xSafe AND l_eStep <> EN_CapStep.Idle THEN

	l_eStep := EN_CapStep.Fault;
	o_eFault := EN_LineFault.EmergencyStop;

END_IF



// --- Sequence ---

CASE l_eStep OF

	EN_CapStep.Idle:

		IF i_xEnable AND i_xSafe THEN

			l_eStep := EN_CapStep.WaitBottle;

		END_IF

	EN_CapStep.WaitBottle:

		l_tonSettle(IN := i_xBottle, PT := GVL_LineCfg.c_tBottleSettle);
		IF NOT i_xEnable THEN

			l_eStep := EN_CapStep.Idle;

		ELSIF l_tonSettle.Q AND NOT i_xCapAvailable THEN

			o_eFault := EN_LineFault.NoCap;
			l_eStep := EN_CapStep.Fault;

		ELSIF l_tonSettle.Q THEN

			l_tonSettle(IN := FALSE);
			l_eStep := EN_CapStep.LowerCapper;

		END_IF

	EN_CapStep.LowerCapper:

		IF i_xCapperDown THEN

			l_eStep := EN_CapStep.Twist;

		ELSIF l_tonStep.ET >= GVL_LineCfg.c_tMoveTimeout THEN

			o_eFault := EN_LineFault.CapperTimeout;
			l_eStep := EN_CapStep.Fault;

		END_IF

	EN_CapStep.Twist:

		IF l_tonStep.ET >= GVL_LineCfg.c_tTwist THEN

			l_eStep := EN_CapStep.RaiseCapper;

		END_IF

	EN_CapStep.RaiseCapper:

		IF i_xCapperUp THEN

			l_eStep := EN_CapStep.Release;

		ELSIF l_tonStep.ET >= GVL_LineCfg.c_tMoveTimeout THEN

			o_eFault := EN_LineFault.CapperTimeout;
			l_eStep := EN_CapStep.Fault;

		END_IF

	EN_CapStep.Release:

		IF NOT i_xBottle THEN

			o_udiCapped := o_udiCapped + UDINT#1;
			l_eStep := EN_CapStep.WaitBottle;

		ELSIF l_tonStep.ET >= GVL_LineCfg.c_tLeaveTimeout THEN

			o_eFault := EN_LineFault.BottleJam;
			l_eStep := EN_CapStep.Fault;

		END_IF

	EN_CapStep.Fault:

		IF l_rtReset.Q AND i_xSafe THEN

			o_eFault := EN_LineFault.NoFault;
			l_eStep := EN_CapStep.Idle;

		END_IF

ELSE

	l_eStep := EN_CapStep.Fault;

END_CASE



// --- Outputs ---

o_xStopper		:= l_eStep <> EN_CapStep.Release;	// Stopper Out Except to Let A Bottle Go
o_xCapperLower	:= l_eStep = EN_CapStep.LowerCapper OR l_eStep = EN_CapStep.Twist;
o_xTwist		:= l_eStep = EN_CapStep.Twist AND i_xCapperDown AND i_xSafe;
o_xIdle			:= l_eStep = EN_CapStep.Idle OR l_eStep = EN_CapStep.WaitBottle OR l_eStep = EN_CapStep.Fault;
o_xFault		:= l_eStep = EN_CapStep.Fault;
o_eStep			:= l_eStep;
