(*******************************************************************************
* Name		: EN_FeedbackType
* Project	: Codesys Course Project 10
* Brief		: Feedback Type Enumeration
* Version	: v1.0.0
* Date		: 2026-12-03
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Feedback Type Enumeration

{attribute 'strict'}
TYPE EN_FeedbackType :
(
	NoFeedback				:=	0,
SingleEnableFeedback	:=	10,
SingleDisableFeedback	:=	20,
DoubleFeedback			:= 	30
);
END_TYPE
