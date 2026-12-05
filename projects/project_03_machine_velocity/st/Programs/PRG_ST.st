(*******************************************************************************
* Name		: PRG_ST
* Project	: Codesys Course Project 03
* Brief		: ST Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// ST Program

PROGRAM PRG_ST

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


// --- Inıtialization Procedure ---

IF lowVelocityValue <> INT#0 THEN
	
	machineVelocity:=lowVelocityValue;
	machineReady:=TRUE;
	
ELSIF lowVelocityValue = INT#0 THEN
	
	machineVelocity:=lowVelocityValue;
	machineReady:=FALSE;
	
END_IF



// --- Machine Activation Condition ---

startTimer(
	IN	:= machineReady AND safetyBarrierClosed AND emergencyOk AND startButton AND NOT stopButton,
	PT	:= machineStartTime);

IF startTimer.Q THEN
	
	machineRunning:=TRUE;



// --- Machine Deactivation Condition ---

ELSIF stopButton OR NOT emergencyOk OR NOT safetyBarrierClosed OR NOT machineReady THEN
	
	machineRunning:=FALSE;
	
END_IF



// --- Machine Velocity Management ---

IF highVelocityButton AND NOT lowVelocityButton THEN
	
	machineVelocity:=lowVelocityValue;
	
ELSIF lowVelocityButton AND NOT highVelocityButton THEN
	
	machineVelocity:=highVelocityValue;
	
END_IF



// --- Piece Counting ---

pieceProductCount(
	CU		:= blinkPieceProduct.OUT,
	PV		:= 0,
	RESET	:= NOT machineRunning,
	CV		=> piecesNumber);
blinkPieceProduct(
	ENABLE		:= machineRunning,
	TIMELOW		:= pieceProductiontime/DINT#2,
	TIMEHIGH	:= pieceProductiontime/DINT#2);
