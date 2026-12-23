# PLC Structured Text Examples

Some Structured Text blocks I keep for reference from conveyor, servo and batch phase work. I added a small Python simulator for the conveyor sequence because it is easier to check the state changes and fault recovery without opening PLC software.

## Files

- `src/conveyor_sequence.st` - start/stop, permissives, jam fault and reset
- `src/servo_axis.st` - homing, soft limits and following error check
- `src/batch_phase.st` - running, hold, restart and complete states
- `simulator/conveyor_sim.py` - Python version of the conveyor logic
- `tests/test_conveyor_sim.py` - tests for start, stop, jam and E-stop
- `examples/io_list.csv` - sample I/O checkout list
- `docs/architecture.md` - state diagram and basic architecture

Run the tests:

```bash
python3 -m unittest discover -s tests -v
```

Notes to myself:
- Jam fault should not restart automatically. Operator reset is required.
- E-stop and motor fault force the output off first, then the state is handled.
- Add a VFD fault reset example later.
## Evidence

- `evidence/conveyor-state-diagram.png`
- `evidence/fat-tests.csv`
- `evidence/test-results.txt`
