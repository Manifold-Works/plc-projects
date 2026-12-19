PROGRAM PLC_PRG
VAR
	// State
	iState : INT := 0;
	// Lights
	xRed : BOOL;
	xAmber : BOOL;
	xGreen : BOOL;
	// Pedestrian Lights
	xRedMan : BOOL;
	xGreenMan : BOOL;
	// Button Press Handling
	xRequest : BOOL;
	xButton : BOOL;
	rtButton : R_TRIG;
	xWaiting : BOOL;
	// Timers
	tStepTime : TIME := T#5S;
	tStep : TON;
	// Green light timer
	tGreen : TON;
	xStateChanged : BOOL;
END_VAR

// Step timer resets after every state change
tStep(IN := NOT xStateChanged, PT := tStepTime);
tGreen(IN := iState >= 2 AND iState <= 4, PT := T#8S);
xStateChanged := FALSE;

// Button sets request except during green man
rtButton(CLK := xButton);
IF rtButton.Q AND iState <> 7 THEN
	xRequest := TRUE;
END_IF

xWaiting := xRequest;

CASE iState OF
	0: // Red ON, Red Man ON, Wait for 5s
		xRed := TRUE; xAmber := FALSE; xGreen := FALSE;
		xRedMan := TRUE; xGreenMan := FALSE;
		tStepTime := T#5S;
		IF tStep.Q THEN
			iState := 1;
			xStateChanged := TRUE;
		END_IF
	1: // Red and Amber ON, Red Man ON, Wait for 2s
		xRed := TRUE; xAmber := TRUE; xGreen := FALSE;
		xRedMan := TRUE; xGreenMan := FALSE;
		tStepTime := T#2S;
		IF tStep.Q THEN
			iState := 2;
			xStateChanged := TRUE;
		END_IF
	2: // Green ON, Red Man ON, Wait for request from button
		xRed := FALSE; xAmber := FALSE; xGreen := TRUE;
		xRedMan := TRUE; xGreenMan := FALSE;
		IF xRequest THEN
			iState := 3;
			xStateChanged := TRUE;
		END_IF
	3: // Green ON, Red Man ON, Wait for green timer to reach at least 8s
		xRed := FALSE; xAmber := FALSE; xGreen := TRUE;
		xRedMan := TRUE; xGreenMan := FALSE;
		IF tGreen.Q THEN
			iState := 4;
			xStateChanged := TRUE;
		END_IF
	4: // Green ON, Red Man ON, Wait an additional 2s
		xRed := FALSE; xAmber := FALSE; xGreen := TRUE;
		xRedMan := TRUE; xGreenMan := FALSE;
		tStepTime := T#2S;
		IF tStep.Q THEN
			iState := 5;
			xStateChanged := TRUE;
		END_IF
	5: // Amber ON, Red Man ON, Wait 3s
		xRed := FALSE; xAmber := TRUE; xGreen := FALSE;
		xRedMan := TRUE; xGreenMan := FALSE;
		tStepTime := T#3S;
		IF tStep.Q THEN
			iState := 6;
			xStateChanged := TRUE;
		END_IF
	6: // Red ON, Red Man ON, Wait 3s
		xRed := TRUE; xAmber := FALSE; xGreen := FALSE;
		xRedMan := TRUE; xGreenMan := FALSE;
		tStepTime := T#3S;
		IF tStep.Q THEN
			xRequest := FALSE;
			iState := 7;
			xStateChanged := TRUE;
		END_IF
	7: // Red ON, Green Man ON, Wait 6s
		xRed := TRUE; xAmber := FALSE; xGreen := FALSE;
		xRedMan := FALSE; xGreenMan := TRUE;
		tStepTime := T#6S;
		IF tStep.Q THEN
			iState := 0;
			xStateChanged := TRUE;
		END_IF
	ELSE
		// Go safe immediately
		xRed := TRUE; xAmber := FALSE; xGreen := FALSE;
		xRedMan := TRUE; xGreenMan := FALSE;
		xWaiting := FALSE;
		iState := 0;
		xRequest := FALSE;
		tStepTime := T#5S;
		xStateChanged := TRUE;
END_CASE
END_PROGRAM
