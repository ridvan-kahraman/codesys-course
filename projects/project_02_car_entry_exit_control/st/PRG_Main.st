(*******************************************************************************
* Name		: PRG_Main
* Project	: Codesys Course Project 02
* Brief		: Main Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Main Program

PROGRAM PRG_Main

VAR
	
	xSensor1	: BOOL;		// Sensor1
	xSensor2	: BOOL;		// Sensor2
	xRedLight	: BOOL;		// Red Light
	xGreenLight	: BOOL;		// Green Light
	xR01		: BOOL;		// R01
	xR02		: BOOL;		// R02
	
	xReset		: BOOL;		// Reset
	xCarPos		: BOOL;		// Car Pos
	
	rtS01RTrig	: R_Trig;	// S01 R Trig
	rtS02RTrig	: R_Trig;	// S02 R Trig
	ftS01FTrig	: F_Trig;	// S01 F Trig
	ftS02FTrig	: F_Trig;	// S02 F Trig
	
END_VAR


// --- Main Logic ---

rtS01RTrig(CLK:=xSensor1);
rtS02RTrig(CLK:=xSensor2);
ftS01FTrig(CLK:=xSensor1);
ftS02FTrig(CLK:=xSensor2);

xR01 R=xReset;
xR02 R=xReset;

xRedLight	:=	xR01 OR xR02;
xGreenLight	:=	NOT xRedLight;

xR01 S= rtS01RTrig.Q AND xGreenLight;
xR02 S= rtS02RTrig.Q AND xGreenLight;

xR01 R= ftS02FTrig.Q AND NOT xR02;
xR02 R= ftS01FTrig.Q AND NOT xR01;
