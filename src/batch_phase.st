// ISA-88-style batch phase with hold/restart and phase parameters
TYPE E_PhaseState : (IDLE, RUNNING, HOLDING, HELD, RESTARTING, COMPLETE, ABORTED); END_TYPE

FUNCTION_BLOCK FB_BatchPhase
VAR_INPUT
    StartCmd, HoldCmd, RestartCmd, AbortCmd, CompleteCondition : BOOL;
    TargetTemperature, ActualTemperature, TemperatureTolerance : REAL;
END_VAR
VAR_OUTPUT
    State : E_PhaseState;
    AtTarget, Held : BOOL;
END_VAR

AtTarget := ABS(TargetTemperature - ActualTemperature) <= TemperatureTolerance;
IF AbortCmd THEN State := ABORTED;
ELSE
    CASE State OF
    IDLE: IF StartCmd THEN State := RUNNING; END_IF;
    RUNNING:
        IF HoldCmd THEN State := HOLDING;
        ELSIF CompleteCondition AND AtTarget THEN State := COMPLETE; END_IF;
    HOLDING: State := HELD;
    HELD: IF RestartCmd THEN State := RESTARTING; END_IF;
    RESTARTING: State := RUNNING;
    COMPLETE, ABORTED: ;
    END_CASE;
END_IF;
Held := State = HELD;
END_FUNCTION_BLOCK
