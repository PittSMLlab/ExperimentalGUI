---
paths:
  - "controllers/NirsHreflexArduinoOpenLoopWithAudio.m"
  - "controllers/Deprecated/NirsHreflexOpenLoopWithAudio.m"
  - "controllers/parseStimEcho.m"
  - "diagnostics/auditHreflexStimTiming.m"
  - "HreflexStimArduino/**"
---

# H-Reflex Timing Contract

Full contract: `HreflexStimArduino/README.md` › Timing Contract. The
pilot incidents behind each rule and the measured stim placement are in
`studies/SpinalAdapt/README.md` (Constraints Learned From the Pilots;
Measured Stim Placement; Dummy-Profile Dry Run).

- **Authoritative pair:** `NirsHreflexArduinoOpenLoopWithAudio` (slot
  14) with firmware
  `HreflexStimArduino/triggerStimWithGaitStateMachine_SpeedIndependent/`
  (upload and wiring: `HreflexStimArduino/README.md`). The deprecated
  `NirsHreflexOpenLoopWithAudio` (`controllers/Deprecated/`, paired with
  `Dual_Stim_Matlab.ino`) is a frozen bench/emergency fallback only — do
  not extend it or treat it as a starting point.
- **The Arduino owns timing.** It runs its own gait state machine and
  fires at 50% of an EWMA-estimated single-stance duration
  (`alpha = 0.70`, each candidate clamped to 100-1000 ms before the
  update). MATLAB mirrors the same alpha and clamp in its diagnostics
  EWMA — do not change either without re-validating in the lab.
- **MATLAB only gates.** Per stride it sends `1` (stim left) or `2`
  (stim right) during the double support immediately preceding
  single-stance onset — never at onset or mid-stance (early is always
  safe; late risks a missed or mistimed stim) — and owns the start
  (`0`) / stop (`3`) handshake.
- **The serial protocol is frozen:** the `0`/`1`/`2`/`3` values and one
  byte (`uint8`) per command. Send with
  `write(portArduino,cmd,'uint8')`: a wider precision pads a trailing
  zero byte that the firmware reads as a spurious command `0`
  (`resetStateMachine()`) one loop pass later, causing missed and
  wrong-stride stims. Do not change the protocol in a MATLAB controller
  without re-uploading compatible firmware.
- **Echoes are informational.** The firmware drops (does not fire) a
  gate still pending well past its target or whose single-stance onset
  never arrives, and echoes each delivered pulse or dropped gate
  (`echoStimRecord`, `S`/`D`). MATLAB logs them to
  `datlog.stim.deviceEcho` / `datlog.stim.deviceDrop`; neither feeds the
  firing decision.
- **Watchdogs:** MATLAB warns once per leg into `datlog.errormsgs` when
  the echoed `ardStep` decreases (an unintended reset). At teardown it
  drains waiting echoes before flushing the port, so gates = delivered
  + dropped echoes.
- **Stim schedule:** an explicit all-zero `stimL`/`stimR` means no
  stimulation; only a profile with no stim variables at all gets the
  legacy every-10th-stride default.
- **Keep display work off the control loop's hot path.**
- **Firmware edits:** without `arduino-cli` to compare compiled output,
  `.ino` changes are limited to comments and leading indentation.
- **`LogForcesArduinoSerial.m`** needs `logForceData()` uncommented and
  re-flashed; re-comment it and re-flash the production build before
  any participant. Extend its parser only against the current
  firmware's `Serial.print` calls. Do not add COM-port auto-detection:
  COM1 and COM14 are live Nexus/EMGWorks trigger lines.
