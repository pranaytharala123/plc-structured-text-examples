import sys, unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parents[1] / "simulator"))
from conveyor_sim import Conveyor, State

class ConveyorTests(unittest.TestCase):
    def test_start_requires_permissives(self):
        c=Conveyor(); self.assertEqual(c.scan(start=True, guard_closed=False), State.IDLE)
        self.assertEqual(c.scan(start=True), State.STARTING)
    def test_run_and_stop(self):
        c=Conveyor(); c.scan(start=True); self.assertEqual(c.scan(motor_feedback=True), State.RUNNING)
        self.assertEqual(c.scan(stop=True, motor_feedback=True), State.STOPPING)
        self.assertEqual(c.scan(motor_feedback=False), State.IDLE)
    def test_jam_fault_and_manual_recovery(self):
        c=Conveyor(); c.scan(start=True); c.scan(motor_feedback=True)
        for _ in range(30): c.scan(dt=.1, jam=True, motor_feedback=True)
        self.assertEqual((c.state,c.fault_code,c.motor_run),(State.FAULT,102,False))
        self.assertEqual(c.scan(reset=True), State.RECOVERY)
        self.assertEqual(c.scan(), State.IDLE)
    def test_estop_forces_safe_state(self):
        c=Conveyor(); c.scan(start=True); c.scan(motor_feedback=True)
        self.assertEqual(c.scan(estop_ok=False), State.FAULT); self.assertFalse(c.motor_run)
if __name__=="__main__": unittest.main()
