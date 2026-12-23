# Conveyor control architecture

```mermaid
flowchart LR
  HMI[PanelView / WinCC] --> PLC[TwinCAT or Studio 5000]
  PLC --> IO[Remote I/O]
  PLC --> VFD[PowerFlex VFD]
  PLC --> SERVO[Kinetix servo axes]
  SAFETY[GuardLogix safety] --> PLC
  IO --> SENSORS[Sensors and feedback]
```

```mermaid
stateDiagram-v2
  IDLE --> STARTING: Start + permissives
  STARTING --> RUNNING: Motor feedback
  RUNNING --> STOPPING: Stop / downstream not ready
  STOPPING --> IDLE: Feedback off
  RUNNING --> FAULT: Jam / motor fault / E-stop
  FAULT --> RECOVERY: Reset + fault clear
  RECOVERY --> IDLE: Permissives healthy
```
