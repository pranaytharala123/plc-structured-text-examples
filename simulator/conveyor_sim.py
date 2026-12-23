"""Executable model of src/conveyor_sequence.st for offline sequence testing."""
from dataclasses import dataclass
from enum import Enum, auto

class State(Enum):
    IDLE=auto(); STARTING=auto(); RUNNING=auto(); STOPPING=auto(); FAULT=auto(); RECOVERY=auto()

@dataclass
class Conveyor:
    state: State = State.IDLE
    fault_code: int = 0
    jam_seconds: float = 0.0

    @property
    def motor_run(self):
        return self.state in (State.STARTING, State.RUNNING)

    def scan(self, dt=0.1, start=False, stop=False, reset=False, estop_ok=True,
             guard_closed=True, downstream_ready=True, jam=False,
             motor_feedback=False, motor_fault=False):
        if not estop_ok:
            self.state, self.fault_code = State.FAULT, 100
        elif motor_fault:
            self.state, self.fault_code = State.FAULT, 101
        elif self.state == State.RUNNING and jam:
            self.jam_seconds += dt
            if self.jam_seconds >= 3.0:
                self.state, self.fault_code = State.FAULT, 102
        else:
            self.jam_seconds = 0.0

        if self.state == State.IDLE and start and guard_closed and downstream_ready:
            self.state = State.STARTING
        elif self.state == State.STARTING:
            self.state = State.RUNNING if motor_feedback else (State.STOPPING if stop else self.state)
        elif self.state == State.RUNNING and (stop or not downstream_ready):
            self.state = State.STOPPING
        elif self.state == State.STOPPING and not motor_feedback:
            self.state = State.IDLE
        elif self.state == State.FAULT and reset and estop_ok and not motor_fault and not jam:
            self.fault_code, self.state = 0, State.RECOVERY
        elif self.state == State.RECOVERY and guard_closed and downstream_ready:
            self.state = State.IDLE
        return self.state
