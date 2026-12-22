(* IEC 61131-3 Structured Text - Equipment State Machine Example *)
(* States: Idle, Starting, Running, Stopping, Faulted *)

TYPE E_State :
(
    Idle := 0,
    Starting := 10,
    Running := 20,
    Stopping := 30,
    Faulted := 40
);
END_TYPE

PROGRAM StateMachineExample
VAR
    State : E_State := Idle;
    StartCmd : BOOL;
    StopCmd : BOOL;
    ResetCmd : BOOL;
    InterlockOK : BOOL := TRUE;
    RunFeedback : BOOL;
    MotorRun : BOOL;
    AlarmActive : BOOL;
    StartTimer : TON;
END_VAR

CASE State OF
    Idle:
        MotorRun := FALSE;
        IF StartCmd AND InterlockOK THEN
            State := Starting;
        ELSIF StartCmd AND NOT InterlockOK THEN
            AlarmActive := TRUE;
            State := Faulted;
        END_IF;

    Starting:
        MotorRun := TRUE;
        StartTimer(IN := TRUE, PT := T#5S);
        IF RunFeedback THEN
            StartTimer(IN := FALSE);
            State := Running;
        ELSIF StartTimer.Q THEN
            AlarmActive := TRUE;
            State := Faulted;
        END_IF;

    Running:
        MotorRun := TRUE;
        IF NOT InterlockOK THEN
            AlarmActive := TRUE;
            State := Faulted;
        ELSIF StopCmd THEN
            State := Stopping;
        END_IF;

    Stopping:
        MotorRun := FALSE;
        IF NOT RunFeedback THEN
            State := Idle;
        END_IF;

    Faulted:
        MotorRun := FALSE;
        IF ResetCmd AND InterlockOK THEN
            AlarmActive := FALSE;
            State := Idle;
        END_IF;
END_CASE;
END_PROGRAM
