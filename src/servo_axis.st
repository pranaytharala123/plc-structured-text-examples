// Servo axis checks: homing, soft limits, following error
FUNCTION_BLOCK FB_ServoAxisCheck
VAR_INPUT
    Enable, HomeCmd, HomeSensor : BOOL;
    ActualPosition, CommandPosition : REAL;
    SoftLimitMin, SoftLimitMax, FollowingErrorLimit : REAL;
END_VAR
VAR_OUTPUT
    Homed, WithinLimits, FollowingErrorAlarm : BOOL;
END_VAR
VAR
    Homing : BOOL;
END_VAR

IF HomeCmd THEN Homing := TRUE; Homed := FALSE; END_IF;
IF Homing AND HomeSensor THEN Homing := FALSE; Homed := TRUE; END_IF;
WithinLimits := (ActualPosition >= SoftLimitMin) AND (ActualPosition <= SoftLimitMax);
FollowingErrorAlarm := Enable AND (ABS(CommandPosition - ActualPosition) > FollowingErrorLimit);
END_FUNCTION_BLOCK
