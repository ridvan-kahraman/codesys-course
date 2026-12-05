(*******************************************************************************
* Name		: PRG_ST
* Project	: Codesys Course Project 01
* Brief		: ST Program
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// ST Program

PROGRAM PRG_ST


// --- Main Logic ---

IF start THEN
	
	conveyor1:=TRUE;
	conveyor2:=TRUE;
	conveyor3:=TRUE;
	
END_IF

IF stop THEN
	
	conveyor1:=FALSE;
	conveyor2:=FALSE;
	conveyor3:=FALSE;
	
END_IF

C1(CU:=sensor1, reset:=stop OR piston, pv:=3);
val1:=C1.CV;

C2(CU:=sensor2, reset:=stop OR piston, pv:=5);
val2:=C2.CV;

C3(CU:=sensor3, reset:=stop OR piston, pv:=8);
val3:=C3.CV;

T1(IN:=piston, PT:=T#5S);
elapsedTime:=T1.ET;

IF val1=WORD#3 THEN
	
	conveyor1:=FALSE;
	
END_IF

IF val2=WORD#5 THEN
	
	conveyor2:=FALSE;
	
END_IF

IF val3=WORD#8 THEN
	
	conveyor3:=FALSE;
	
END_IF

IF C1.Q AND C2.Q AND C3.Q THEN
	
	piston:=TRUE;
	
ELSIF T1.Q THEN
	
	piston:=FALSE;
	
END_IF
