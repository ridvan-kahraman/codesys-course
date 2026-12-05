(*******************************************************************************
* Name		: PRG_FBD
* Project	: Codesys Course Project 03
* Brief		: FBD Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// FBD Program

PROGRAM PRG_FBD

VAR
	
	startButton			: BOOL;			// Start Button
	stopButton			: BOOL;			// Stop Button
	emergencyOk			: BOOL;			// Emergency Ok
	safetyBarrierClosed	: BOOL;			// Safety Barrier Closed
	
	lowVelocityButton	: BOOL;			// Low Velocity Button
	highVelocityButton	: BOOL;			// High Velocity Button
	
	lowVelocityValue	: INT := 200;	// Low Velocity Value
	highVelocityValue	: INT := 1000;	// High Velocity Value
	
	// Internal
	
	machineReady		: BOOL;			// Machine Ready
	startTimer			: TON;			// Start Timer
	machineStartTime	: TIME := T#2S;	// Machine Start Time
	pieceProductionTime	: TIME := T#1S;	// Piece Production Time
	blinkPieceProduct	: BLINK;		// Blink Piece Product
	pieceProductCount	: CTU;			// Piece Product Count
	piecesNumber		: WORD;			// Pieces Number
	
	// Outputs
	
	machineRunning		: BOOL;			// Machine Running
	machineVelocity		: INT := 0;		// Machine Velocity
	
END_VAR
