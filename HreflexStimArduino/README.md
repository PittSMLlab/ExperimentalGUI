# HreflexStimArduino

Arduino firmware and companion MATLAB tools for H-reflex stimulation. The
Arduino drives a pair of Digitimer DS8R constant-current stimulators to
deliver tibial nerve stimuli at a set phase of the gait cycle during
split-belt walking. SpinalAdapt is the only current user. This file is
the home of the MATLAB–firmware timing contract.

---

## Sketch Directory

| Path | Purpose | Status |
|---|---|---|
| `triggerStimWithGaitStateMachine_SpeedIndependent/` | Autonomous gait-event detection with per-stride MATLAB gating | **Current production** |
| `Dual_Stim_Matlab/` | MATLAB sends explicit per-stride trigger commands; no on-board gait detection | Frozen fallback (MATLAB-driven) |
| `deprecated/Working_triggerStimWithGaitStateMachine/` | Earlier state-machine iteration (superseded Dec 2025) | Deprecated |
| `deprecated/Dual_Stims*.ino` | Early bilateral-stimulation sketches | Deprecated |

The current production sketch is
`triggerStimWithGaitStateMachine_SpeedIndependent.ino`. `Dual_Stim_Matlab`,
in which MATLAB controls the stimulation timing directly, is a frozen
bench/emergency fallback only; do not extend it.

Each sketch has exactly one matching MATLAB controller — using the wrong
pairing means either the Arduino's state machine never starts (no `0`/`3`
handshake) or stims fire at the wrong point in stance (gate timed for the
wrong firmware):

| Sketch | MATLAB controller |
|---|---|
| `triggerStimWithGaitStateMachine_SpeedIndependent` | `controllers/NirsHreflexArduinoOpenLoopWithAudio.m` |
| `Dual_Stim_Matlab` | `controllers/Deprecated/NirsHreflexOpenLoopWithAudio.m` (fallback only) |

---

## Timing Contract

`NirsHreflexArduinoOpenLoopWithAudio` (slot 14) paired with
`triggerStimWithGaitStateMachine_SpeedIndependent` is the authoritative,
Arduino-timed path.

- **The Arduino owns timing.** It runs its own gait state machine and
  fires at 50% of an EWMA single-stance estimate (α = 0.70), each
  candidate duration clamped to 100–1000 ms before the update. MATLAB
  mirrors the same α and clamp in its diagnostic estimate; change
  neither without re-validating in the lab.
- **MATLAB only gates.** Per stride it sends `1` (left) or `2` (right)
  during the double support immediately before single-stance onset,
  never at onset or mid-stance: early is always safe, late risks a
  missed or mistimed stim. MATLAB also owns the start (`0`) and stop
  (`3`) handshake.
- **The protocol is frozen** at these four values and at one byte
  (`uint8`) per command; see
  [Serial Commands](#serial-commands-both-sketches).
  Change it only together with a compatible firmware upload.
- **Echoes are informational.** Delivered and dropped gates are echoed
  back and logged; they never feed the firing decision.
- **Keep display work off the control loop's hot path** (`drawnow
  limitrate`, reused plot objects, throttled text updates).
- **A change is live only when deployed:** committed, pulled on the lab
  PC, MATLAB restarted, and the firmware re-flashed. Check
  `datlog.protocolVersion` (`commit`, `isDirty`, `isStaleSession`)
  rather than assuming.

The pilot incidents behind these rules are summarized in
[studies/SpinalAdapt/README.md](../studies/SpinalAdapt/README.md#constraints-learned-from-the-pilots).

---

## How the System Works

### Gait-State-Machine Mode (current production)

1. MATLAB sends command `0` over serial to reset and start the gait-event
   state machine.
2. The Arduino monitors force-plate Z-axis voltage on analog inputs A0
   (left) and A1 (right). It detects heel strikes and toe-offs by
   threshold-crossing (Schmitt-trigger hysteresis: `threshFzUp` to enter
   stance, the lower `threshFzDown` to remain in stance) on the raw analog
   reading, with a 100 ms **per-leg** debounce: each leg's
   `timeSinceStanceChange` is checked against its own prior transition
   only. Do not add a cross-leg term; it blanks genuine toe-offs at fast
   walking speed.
3. After each toe-off the Arduino updates that leg's smoothed
   single-stance estimate (α = 0.7). An **outlier clamp** rejects
   durations outside `durSSMinValid`–`durSSMaxValid` (100–1000 ms)
   before the update, so one mis-detected event (a missed toe-off, a
   spurious stance change during a rest, a doubled detection) keeps the
   previous estimate instead of pulling it by ~70%. It then schedules the
   stimulus at 50% of the estimated single stance. The bounds are
   starting values from normative gait data, widened for clinical
   populations (A-1 in [FUTURE.md](../FUTURE.md)).
4. Each stride, MATLAB sends command `1` (stimulate left) or `2` (stimulate
   right) to gate whether stimulation is delivered on that stride. With
   no command the Arduino does not stimulate. The latch (`shouldStimL/R`)
   is held until the Arduino reaches its 50% trigger, so a gate that
   arrives a full double support early only widens the margin.
5. MATLAB sends command `3` to stop the state machine at trial end.

### MATLAB-Driven Mode (`Dual_Stim_Matlab`)

MATLAB sends `1` (left) or `2` (right) at any time; the Arduino immediately
delivers a 20 ms pulse on the corresponding output pin. There is no
gait-event detection — MATLAB is fully responsible for timing.

### Serial Commands (both sketches)

| Command byte | Effect |
|---|---|
| `0` | Start gait-event state machine and reset counters (SpeedIndependent only) |
| `1` | Flag left leg for stimulation on current stride |
| `2` | Flag right leg for stimulation on current stride |
| `3` | Stop gait-event state machine (SpeedIndependent only) |

Each command is **exactly one byte** (`Serial.read()` consumes one byte per
`loop()` pass; MATLAB sends with `write(portArduino,cmd,'uint8')`). Sending
a wider precision (e.g., `'int16'`) pads a trailing `0x00` that the firmware
reads as a spurious command `0` one loop pass later — this caused the missed
and wrong-stride stims in the 2026-08-05 pilot.

Baud rate: **115200**. Both `LogForcesArduinoSerial.m` and the SpinalAdapt
controllers use this rate; no changes are needed on the MATLAB side when
switching between sketches.

### Device Stim Echo (outbound, SpeedIndependent only)

The inbound `0/1/2/3` command set above is **fixed**. Separately, the
SpeedIndependent firmware reports each delivered pulse, and each gate it
dropped instead of firing, back to MATLAB on an **additive outbound
channel** as a newline-terminated CSV record:

```
<kind>,<leg>,<step>,<stimMs>,<toRefMs>,<estSS>
```

| Field | Meaning |
|---|---|
| `kind` | `S` = pulse delivered, `D` = gate dropped (see below) |
| `leg` | `L` or `R` — the leg the record is for |
| `step` | Arduino-side ipsilateral step counter at the record |
| `stimMs` | `millis()` time the pulse fired, or the drop was detected |
| `toRefMs` | `millis()` of the contralateral toe-off used as the 50% reference |
| `estSS` | Arduino single-stance estimate at the record (ms) |

A gate is dropped, rather than fired off-target or carried into a later
stride, when it is still pending more than `pctSSLateTolerance` past its
50% target (±5% by default) or when its expected single-stance onset
never arrives within `durGateMaxAgeFactor × estSS` (1.5× the live
estimate, so the bound tracks slow clinical gait) — see
`triggerStimulation()` in the sketch. A gate still pending when command
`3` stops the state machine is also echoed as a `D` record, so every gate
is accounted for. A dropped gate is a **safe skipped stim**, never a
mistimed one. The guard does not catch the state machine missing a
toe-off and stalling for a stride, which has the same symptom (a
wrong-stride stim); the per-leg debounce above addresses that.

`NirsHreflexArduinoOpenLoopWithAudio.m` drains these records
**non-blocking** off its control loop (a failed read is ignored and is
not a `D` record) and appends them to `datlog.stim.deviceEcho` (`S`) or
`datlog.stim.deviceDrop` (`D`); columns in
[DATLOG.md](../DATLOG.md#fields). From `stimMs − toRefMs` over the
MATLAB-measured single-stance duration it prints the live
%-single-stance per stim, flagging anything outside 50 ± 5% and every
drop. Old firmware sends no echo, and the MATLAB side is then a no-op.

> **Caveat:** the live %SS mixes an Arduino-detected toe-off (numerator)
> with a MATLAB-detected single-stance duration (denominator), so it carries
> a small cross-detector error and is a **gross-error online check**, not
> the acceptance number. The Vicon analog sync pulse is the gold standard —
> see "Validating stim timing" below.

> **Regression sentinel:** the Arduino-side `step` counter (`ardStep` in
> `datlog`) only ever increases within a trial. If it decreases, the
> controller appends a message to `datlog.errormsgs` and warns once per leg
> — this is the direct signature of the state machine resetting mid-trial
> (see the wire-width note above). This sentinel does **not** catch the
> counter falling behind without resetting (still increasing, just too
> slowly, as with the cross-leg debounce). A separate
> stride-count-deficit watchdog compares each leg's `ardStep` increment
> against MATLAB's own ipsilateral step-count increment between consecutive
> echoes and warns if the Arduino falls behind;
> `diagnostics/auditHreflexStimTiming.m` runs the equivalent check offline
> against the matching C3D, which is the more sensitive ground-truth version
> of the same test.

---

## Validating Stim Timing (Acceptance Test)

Run this after any firmware re-upload, before participants. The **Vicon
analog sync pulses** (pins 11/12 → Vicon) mark the stim instant on the
*same clock* as the force-plate gait events, so they are the ground
truth for the ±5% criterion.

1. **Re-upload firmware** (the echo is a firmware change): follow "Arduino
   Upload Workflow" below for
   `triggerStimWithGaitStateMachine_SpeedIndependent`.
2. **Bench-check the echo** without walking: open the Arduino IDE Serial
   Monitor at 115200, send `0`, then `2` (or `1`), and confirm a
   `S,R,...`/`S,L,...` line appears per gated stride while you hand-press
   the force plates, with `step` climbing rather than resetting to 0/1.
   Close the Serial Monitor before running MATLAB (only one process can hold
   the port). **Also bench-check the outlier clamp:** hand-press several
   normal-cadence stances and confirm the echoed `estSS` settles to a stable
   value; then deliberately produce a too-short tap (< 100 ms) and a
   multi-second hold (> 1000 ms) and confirm the echoed `estSS` does **not**
   move across those bad "strides" (the clamp rejected them and kept the
   previous estimate). **Also bench-check the drop guards:** gate a stance
   (`2` or `1`), then wait well past the 50% target before pressing the
   plate — confirm a `D,...` line appears instead of a late `S,...`; and
   gate a stance, then never complete it (release before crossing threshold)
   — confirm a `D,...` line appears once `durGateMaxAgeFactor × estSS` (1.5×
   the current single-stance estimate, typically ~500-750 ms) has elapsed.
3. **System dry run (no participant):** for slot 14, run the
   [dummy-profile dry run](../studies/SpinalAdapt/README.md#dummy-profile-dry-run-treadmill-only-no-participant)
   with the DS8R output at zero; it checks `ardStep`, gate accounting,
   drops, timing and loop cost from the saved datlog.
4. **Acceptance on the Vicon clock:** with a participant (or a walking
   stand-in), compute for each stim `100 × (stimVsync − RTO) / (RHS −
   RTO)` for the left leg (the LHS/LTO analog for the right) from Vicon
   force-plate events and the sync channel. It should cluster at **50%
   ± 5%**. The echoed `pctSS` should track it within the cross-detector
   error; a large divergence points to gait-event detection
   (threshold/debounce), not the stimulator. Latest result:
   [Measured Stim Placement](../studies/SpinalAdapt/README.md#measured-stim-placement-2026-09-18-vicon-clock).

---

## Hardware Pin Map

| Arduino Pin | Signal | Direction |
|---|---|---|
| A0 | Left force-plate Fz (analog voltage from force plate DAQ) | Input |
| A1 | Right force-plate Fz | Input |
| 9 | Left Digitimer DS8R trigger | Output |
| 12 | Left Vicon sync marker | Output |
| 8 | Right Digitimer DS8R trigger | Output |
| 11 | Right Vicon sync marker | Output |

> **TODO:** Document the physical wiring between the force-plate DAQ analog
> outputs and the Arduino analog inputs (cable type, connector, voltage
> range, any required voltage divider), and the wiring from Arduino digital
> outputs to Digitimer DS8R trigger inputs.

---

## Arduino Upload Workflow

The repository stores the Arduino sketches for version control, but the
Arduino IDE requires the project to live locally on the experimental PC.
Follow these steps each time the firmware needs to be updated.

**Prerequisites:** Arduino IDE installed on the experimental PC.

**Step 1 — Locate the sketch folder in the repository.**

```
HreflexStimArduino\triggerStimWithGaitStateMachine_SpeedIndependent\
```

**Step 2 — Copy the entire folder to the Arduino sketchbook.**

The Arduino IDE requires the folder name to match the `.ino` filename
exactly. This is already the case for all sketches in this repository. Copy
the folder to:

```
C:\Users\<username>\Documents\Arduino\
```

After copying, the path should be:

```
C:\Users\<username>\Documents\Arduino\triggerStimWithGaitStateMachine_SpeedIndependent\
    triggerStimWithGaitStateMachine_SpeedIndependent.ino
```

Do not copy just the `.ino` file — copy the entire folder.

**Step 3 — Open the sketch in the Arduino IDE.**

File → Open → navigate to the copied folder and select the `.ino` file.

**Step 4 — Select the correct board.**

Tools → Board → Arduino AVR Boards → **Arduino Uno**

**Step 5 — Select the correct COM port.**

Tools → Port → select the COM port assigned to the Arduino. On the
experimental PC this is always **COM4**. It is easiest to confirm in the
Arduino IDE's own Port dropdown: COM4 is the only entry labeled "Arduino Uno
WiFi" (no need to leave the IDE). If you are unsure, Windows Device Manager
(right-click Start → Device Manager → Ports (COM & LPT)) also lists it as
"Arduino Uno (COM4)".

**Step 6 — Upload.**

Click the Upload button (right-pointing arrow in the toolbar). Wait for the
status bar to show "Done uploading." before closing the IDE.

**Step 7 — Keep the USB cable connected.**

The same USB cable used for uploading is also the serial communication link
between MATLAB and the Arduino during an experiment. Leave it connected to
the experimental PC after uploading.

---

## Pre-Experiment Checklist

- [ ] Arduino firmware uploaded (verify with step-by-step above)
- [ ] USB cable connected; COM port confirmed in Device Manager
- [ ] Force-plate analog outputs connected to Arduino A0 (left) and A1
      (right)
- [ ] Digitimer DS8R trigger cables connected to Arduino pins 8 (right) and
      9 (left)
- [ ] Vicon sync cables connected to Arduino pins 11 (right) and 12 (left)
- [ ] Run `LogForcesArduinoSerial.m` to verify force signal quality before
      running a participant (see Troubleshooting below)
- [ ] Confirm MATLAB serial port setting matches the Arduino COM port.
      Unlike `LogForcesArduinoSerial.m` (a `namePort` variable at the top of
      the file), `NirsHreflexArduinoOpenLoopWithAudio.m` hard-codes the port
      (`serialport('COM4',115200)`, no argument or global) — if the Arduino
      is not on COM4, edit that line directly.

---

## Troubleshooting with `LogForcesArduinoSerial.m`

Run this companion MATLAB script before an experiment to verify that the
Arduino is correctly reading the force-plate signals and that the signal is
clean enough to drive the firmware's gait-event state machine.

**Firmware prerequisite:** in production, `logForceData()` — the function
that streams raw force bits to MATLAB — is commented out at its call site
inside `updateGaitEventStateMachine()` in
`triggerStimWithGaitStateMachine_SpeedIndependent.ino`, so this script
receives nothing against the production build. Before running it: uncomment
that one line (**not** the differently named, argument-less `logForceCSV()`
stub near the top of `loop()`, which does not exist as a function and will
not compile) and re-flash. **Re-comment the line and re-flash the production
build again before any participant session** — left streaming on,
`logForceData()` sends a record every `intervalLog` (5 ms) from inside the
stim control loop, and `Serial.print` blocks once the 64-byte UART TX buffer
fills, which can stall `loop()` and `triggerStimulation()` — the same
failure class as the pilot timing incidents. Run with the DS8R disconnected
or at zero output current.

1. Set the `namePort` variable at the top of the script to match the Arduino
   COM port (e.g., `"COM4"`).
2. Run the script. It prompts for a subject ID (or an experimenter's
   initials for a bench check) to name the output files, then shows a live
   single-axes plot of left and right Fz traces in a rolling 2-second
   window, with `threshFzUp`/`threshFzDown` drawn as reference lines.
3. Walk on the treadmill (or apply hand pressure to the force plates) and
   confirm that the traces cross `threshFzUp` cleanly on stance.
4. On completion the script prints a signal-quality summary — achieved
   sample rate, per-leg baseline noise, and the margin between baseline
   noise and `threshFzUp` — and saves a timestamped, subject-tagged CSV and
   plot PNG to `HreflexStimArduino/forceChecks/`. Review these offline to
   assess signal noise, threshold crossings, and event timing.

If force traces look flat or noisy:
- Check that the force-plate analog output cables are securely seated in the
  Arduino analog input headers.
- Confirm that the Bertec Sync software is running and the force plates are
  zeroed.
- If the signal range is very small, the voltage may need to be amplified
  before reaching the Arduino (10-bit ADC; stances should reach roughly a
  quarter of full peak-stance amplitude above baseline — see the calibration
  note below; do not use a fixed bit count as the target, since the
  equivalent force it represents scales with participant weight).

### Bits-to-Newtons Calibration (Open)

`threshFzUp = 30` bits is not "~30 bits above baseline". The archived
bench log `Troubleshooting_Arduino/force_data.csv` (not in this
repository; July 2025, 42/43 clean stances; most likely the original
default output of `LogForcesArduinoSerial.m`) puts it at **~25.5% of
median peak stance force** (117–119 bits), with negligible baseline noise
(sd 0.09 bits, so `threshFzDown = 2` sits ~20 sd above it). At an
estimated **~10 N/bit** (10-bit ADC over a ±10 kN Fz range, if the DAQ
maps its full range to 0–5 V) the threshold is ≈300 N, consistent with
the 280–320 N inferred independently from the 2026-09-08 pilot's `estSS`
bias and miss rate.

Because the threshold is fixed in bits, the fraction of peak force at
which stance registers scales inversely with body weight: ~22% of peak
for a heavy, fast walker (1377 N peak) to ~54% for a light one (563 N).
High fractions lengthen heel-strike registration lag, which shortens
perceived double support and makes stims late.

**Open:** a bench calibration and threshold change, with its decision
rule, is X-1 in [FUTURE.md](../FUTURE.md).

