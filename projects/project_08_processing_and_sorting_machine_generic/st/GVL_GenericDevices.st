(*******************************************************************************
* Name		: GVL_GenericDevices
* Project	: Codesys Course Project 08
* Brief		: Generic Devices Global Variables
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Generic Devices Global Variables

VAR_GLOBAL
	
	// Extraction Station Devices
	PistonDevice			: FB_GenericDevice;	// Piston Device
	
	// Lever Station Devices
	LeverDevice				: FB_GenericDevice;	// Lever Device
	LeverGripperDevice		: FB_GenericDevice;	// Lever Gripper Device
	
	// Elevator Station Devices
	ElevatorDevice			: FB_GenericDevice;	// Elevator Device
	
	// Drilling Station Devices
	DrillMovementDevice		: FB_GenericDevice;	// Drill Movement Device
	DrillActuationDevice	: FB_GenericDevice;	// Drill Actuation Device
	AirActuationDevice		: FB_GenericDevice;	// Air Actuation Device
	
	// Table Station Devices
	TableDevice				: FB_GenericDevice;	// Table Device
	TableGripperDevice		: FB_GenericDevice;	// Table Gripper Device
	
END_VAR
