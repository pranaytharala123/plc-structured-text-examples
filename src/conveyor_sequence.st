// Conveyor sequence: permissives, interlocks, jam detection, recovery
TYPE E_ConveyorState : (IDLE, STARTING, RUNNING, STOPPING, FAULT, RECOVERY); END_TYPE

FUNCTION_BLOCK FB_ConveyorSequence
VAR_INPUT
    StartCmd, StopCmd, ResetCmd : BOOL;
    EStopOK, GuardClosed, DownstreamReady : BOOL;
    JamSensor, MotorFeedback, MotorFault : BOOL;
END_VAR
VAR_OUTPUT
    MotorRun, Running, Faulted : BOOL;
    FaultCode : INT;
END_VAR
VAR
    State : E_ConveyorState := IDLE;
    JamTimer : TON;
END_VAR

JamTimer(IN := (State = RUNNING) AND JamSensor, PT := T#3S);

IF NOT EStopOK THEN
    State := FAULT; FaultCode := 100;
ELSIF MotorFault THEN
    State := FAULT; FaultCode := 101;
ELSIF JamTimer.Q THEN
    State := FAULT; FaultCode := 102;
END_IF;

CASE State OF
IDLE:
    IF StartCmd AND GuardClosed AND DownstreamReady THEN State := STARTING; END_IF;
STARTING:
    IF MotorFeedback THEN State := RUNNING;
    ELSIF StopCmd THEN State := STOPPING; END_IF;
RUNNING:
    IF StopCmd OR NOT DownstreamReady THEN State := STOPPING; END_IF;
STOPPING:
    IF NOT MotorFeedback THEN State := IDLE; END_IF;
FAULT:
    IF ResetCmd AND EStopOK AND NOT MotorFault AND NOT JamSensor THEN
        FaultCode := 0; State := RECOVERY;
    END_IF;
RECOVERY:
    IF GuardClosed AND DownstreamReady THEN State := IDLE; END_IF;
END_CASE;

MotorRun := (State = STARTING OR State = RUNNING) AND EStopOK AND GuardClosed;
Running := State = RUNNING;
Faulted := State = FAULT;
END_FUNCTION_BLOCK
