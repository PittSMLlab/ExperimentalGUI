# HreflexStimArduino

Arduino firmware and companion MATLAB tools for H-reflex stimulation in the
SpinalAdapt study. The Arduino controls a pair of Digitimer DS8R constant-
current stimulators to deliver tibial nerve stimuli at a precise phase of
the gait cycle during split-belt treadmill walking.

---

## Sketch Directory

| Path | Purpose | Status |
|---|---|---|
| `triggerStimWithGaitStateMachine_SpeedIndependent/` | Autonomous gait-event detection with per-stride MATLAB gating | **Current production** |
| `Dual_Stim_Matlab/` | MATLAB sends explicit per-stride trigger commands; no on-board gait detection | Alternative (MATLAB-driven) |
| `deprecated/Working_triggerStimWithGaitStateMachine/` | Earlier state-machine iteration (superseded Dec 2025) | Deprecated |
| `deprecated/Dual_Stims*.ino` | Early bilateral-stimulation sketches | Deprecated |

The current production sketch is
`triggerStimWithGaitStateMachine_SpeedIndependent.ino`. Use
`Dual_Stim_Matlab` when you want MATLAB to control the stimulation timing
directly rather than delegating gait-event detection to the Arduino.

Each sketch has exactly one matching MATLAB controller — using the wrong
pairing means either the Arduino's state machine never starts (no `0`/`3`
handshake) or stims fire at the wrong point in stance (gate timed for the
wrong firmware):

| Sketch | MATLAB controller |
|---|---|
| `triggerStimWithGaitStateMachine_SpeedIndependent` | `controllers/NirsHreflexArduinoOpenLoopWithAudio.m` |
| `Dual_Stim_Matlab` | `controllers/Deprecated/NirsHreflexOpenLoopWithAudio.m` (fallback only) |

---

## How the System Works

### Gait-State-Machine Mode (current production)

1. MATLAB sends command `0` over serial to reset and start the gait-event
   state machine.
2. The Arduino monitors force-plate Z-axis voltage on analog inputs A0
   (left) and A1 (right). It detects heel strikes and toe-offs by
   threshold-crossing (Schmitt-trigger hysteresis: `threshFzUp` to enter
   stance, the lower `threshFzDown` to remain in stance) on the raw analog
   reading, with a 100 ms **per-leg** debounce (each leg's
   `timeSinceStanceChange` is checked against its own prior transition only;
   a cross-leg term was removed 2026-09 — see
   `studies/SpinalAdapt/README.md`'s 2026-09-14 fix for why it was blanking
   genuine toe-offs at fast walking speed).
3. After each toe-off the Arduino updates an exponentially smoothed estimate
   of single-stance duration (α = 0.7) for that leg. An **outlier clamp**
   rejects physiologically implausible single-stance durations (outside
   `durSSMinValid`–`durSSMaxValid`, currently 100–1000 ms) before the
   update, so a single mis-detected gait event (a missed toe-off, a spurious
   stance change during a rest, or a doubled detection) cannot pull the α =
   0.7 estimate by ~70% in one stride; rejected strides keep the previous
   estimate. It then schedules the stimulus at 50% of the estimated
   single-stance phase. The bounds are starting values anchored on normative
   gait data and widened for clinical populations — re-check against pilot
   data (see Future Improvements).
4. Each stride, MATLAB sends command `1` (stimulate left) or `2` (stimulate
   right) to gate whether stimulation is delivered on that stride. If no
   command is sent, the Arduino does not stimulate even if the timing
   condition is met. **The Arduino owns the precise 50%-single-stance
   timing**, so MATLAB should send this gate byte during the *double support
   phase immediately preceding* single-stance onset, not at onset or
   mid-stance: the latch (`shouldStimL/R`) is held until the Arduino reaches
   its 50% trigger and fires, so arriving a full double-support period early
   only widens the margin and is otherwise a no-op. Sending the gate late
   (e.g., waiting until onset or mid-stance in MATLAB) leaves too little
   margin before the trigger and causes missed or mistimed stims under
   MATLAB control-loop jitter.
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
and wrong-stride stims in the 2026-08-05 pilot; see
`studies/SpinalAdapt/README.md`'s H-reflex timing history for the root
cause.

Baud rate: **115200**. Both `LogForcesArduinoSerial.m` and the SpinalAdapt
controllers use this rate; no changes are needed on the MATLAB side when
switching between sketches.

### Device Stim Echo (outbound, SpeedIndependent only)

The inbound `0/1/2/3` command set above is **fixed**. Separately, the
SpeedIndependent firmware reports each delivered pulse — and each gate it
dropped instead of firing — back to MATLAB on an **additive outbound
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
stride, when it is still pending more than `pctSSLateTolerance` past its 50%
target (the acceptance window, ±5% by default) or when its expected
single-stance onset never arrives within `durGateMaxAgeFactor × estSS`
(1.5× the live single-stance estimate — e.g., a missed contralateral
toe-off; a fixed 2000 ms bound before 2026-09-14 risked expiring a
legitimate gate in slow clinical gait while also being long enough to
carry a gate across two stalled strides — see
`studies/SpinalAdapt/README.md`'s 2026-09-14 fix) — see
`triggerStimulation()` in the sketch. A dropped gate is a **safe skipped
stim**, never a mistimed one. As of 2026-09-14, a gate still pending when
command `3` stops the state machine is also echoed as a `D` record
instead of being silently cleared, so `studies/SpinalAdapt/README.md`'s
accounting identity (check 2 in the dry-run acceptance list) holds even
for a trial stopped mid-stance. This guard only fires once a gate is
*pending*; it does not, by itself, protect against the gait-event state
machine silently missing a toe-off and stalling `phase` for a stride,
which is a different failure mode with the same symptom (a
carried-forward, wrong-stride stim) — see `studies/SpinalAdapt/README.md`'s
2026-09-14 fix for that root cause and the per-leg debounce fix.

`NirsHreflexArduinoOpenLoopWithAudio.m` drains these **non-blocking** off
its control loop (reads only bytes already buffered; a serial hiccup is
caught and ignored — a dropped echo read is a non-event, distinct from a `D`
record) and appends one row per record to `datlog.stim.deviceEcho.data`
(`S`) or `datlog.stim.deviceDrop.data` (`D`), both sharing the same
10-column schema (see the doc comment at that assignment for the full column
list, including `matTimeSerial`, a MATLAB-side timestamp added so the
Arduino `millis()` clock can be regressed onto the MATLAB/Vicon clock
offline). From `stimMs − toRefMs` (elapsed time into single stance) over the
MATLAB-measured single-stance duration, it computes the actual
**%-single-stance** per stim and prints it live, flagging anything outside
50 ± 5% (or, for a `D` record, flagging the drop itself). This echo requires
a **matched firmware re-upload**: old firmware simply sends nothing and the
MATLAB side is a clean no-op. Remaining future work: also use the echoed
step/timestamp to align H-reflex events during post-processing.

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
> slowly) — the 2026-09-08 pilot's failure mode (see
> `studies/SpinalAdapt/README.md`'s 2026-09-14 fix). A separate
> stride-count-deficit watchdog added then compares each leg's `ardStep`
> increment against MATLAB's own ipsilateral step-count increment between
> consecutive echoes and warns if the Arduino falls behind;
> `diagnostics/auditHreflexStimTiming.m` runs the equivalent check offline
> against the matching C3D, which is the more sensitive ground-truth version
> of the same test.

---

## Validating Stim Timing (Acceptance Test)

Run this once back in the lab after any firmware re-upload, before
participants. The **Vicon analog sync pulses** (pins 11/12 → Vicon) mark the
exact stim instant on the *same clock* as the force-plate gait events, so
they are the ground truth for the ±5% acceptance criterion.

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
3. **MATLAB dry run (no participant):** run a short dummy profile with
   `hreflex_present = true` and the Arduino reading bench force input.
   Confirm the console prints `Stim L/R step N: ...% SS` lines, that
   `datlog.stim.deviceEcho.data` is populated with `ardStep` climbing
   monotonically per leg, that `datlog.stim.deviceDrop.data` is empty, and
   that `datlog.diagnostics.loopSegMs` per-iteration timing is unchanged
   versus a run with the echo firmware absent (the drain must add no
   measurable hot-path latency).
4. **Representative trial:** collect ≥1 trial with a participant (or a
   walking stand-in). Offline, for each stim compute
   `100 × (stimVsync − RTO) / (RHS − RTO)` for left (and the LHS/LTO analog
   for right) using **Vicon** force-plate events and the analog sync-pulse
   channel, all on the Vicon clock.
5. **Acceptance:** the Vicon-derived %-single-stance should cluster at **50%
   ± 5%**. The MATLAB-echoed `pctSS` column should track it within the
   cross-detector error; large divergence between the two points to a
   gait-event detection mismatch (threshold/debounce), not a stimulator
   fault.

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
`triggerStimWithGaitStateMachine_SpeedIndependent.ino` (currently line 297),
so this script receives nothing against the production build. Before running
it: uncomment that one line (**not** the differently named, argument-less
`logForceCSV()` stub near the top of `loop()`, which does not exist as a
function and will not compile) and re-flash. **Re-comment the line and
re-flash the production build again before any participant session** — left
streaming on, `logForceData()` sends a record every `intervalLog` (5 ms)
from inside the stim control loop, and `Serial.print` blocks once the
64-byte UART TX buffer fills, which can stall `loop()` and
`triggerStimulation()` — the same failure class as the timing incidents
above. Run with the DS8R disconnected or at zero output current.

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

**Bits-to-newtons calibration (open, updated 2026-09-17):**
`threshFzUp = 30` bits is **not** "~30 bits above baseline" — analysis of
the archived bench log `Troubleshooting_Arduino/force_data.csv` (July 2025,
42/43 clean stances) puts it at **~25.5% of that log's median peak stance
force** (117-119 bits; 30/118 = 25.4%), with negligible baseline noise (sd
0.09 bits, so `threshFzDown = 2` sits ~20 sd above it — noise is not the
binding constraint in that log). Converting to newtons needs a scale
estimate: the Arduino Uno's ADC is 10-bit (0-5 V, 1024 counts), and if the
force-plate DAQ's analog conditioning maps its full range to that span, each
count is roughly (range in N) / 1024 — for a ±10 kN Bertec Fz range, ~9.8
N/bit, call it **~10 N/bit**. Applying that scale to the threshold itself
(not to peak stance, which was 118 bits, not 30): `threshFzUp` = 30 bits x
~10 N/bit =~ 300 N, matching the 09-08-pilot- derived estimate below
(280-320 N, from `estSS` bias and miss rate — an independent method) to
within its own uncertainty. Because `threshFzUp` is fixed in bits, the
fraction of peak force at which stance registers scales *inversely* with
participant weight: ~22% of peak for a heavy/fast walker (09-02, 1377 N
peak) up to ~54% for a light one (09-16, 563 N peak) — at ~54% of peak,
heel-strike registration lag grows and perceived double support collapses
(see `studies/SpinalAdapt/README.md`'s 2026-09-14 and 2026-09-17 entries).

Analysis of the 2026-09-08 pilot separately puts the firmware's *effective*
stance-entry threshold at roughly 280-320 N of a ~940-1350 N peak stance
force — inferred from two independent observables in a saved datlog (the
`estSS` bias and the miss rate), not measured directly, but consistent with
the ADC-spec estimate above (9.3-10.7 N/bit implied by 280-320 N over 30
bits, versus ~9.8 N/bit from the ADC range alone). A genuine bits-to-newtons
calibration — step known loads onto each plate while logging raw
`analogRead` bits with this script — is still needed to settle this and to
tune `threshFzUp` with confidence; see `studies/SpinalAdapt/README.md`'s
2026-09-14 fix for the full reasoning and the ~40 ms heel-strike
registration lag this implies. **Decision rule for that calibration pass**
(not yet applied — see `studies/SpinalAdapt/README.md`'s 2026-09-17 entry
for why the change is deferred): target `threshFzUp` at no more than 15% of
the *lightest* expected participant's peak stance force, floored at no less
than 10x the bench-measured baseline sd of the *current* plates (the
0.09-bit figure above is 14 months old; the sketch's own `threshFzUp`
comment warns left-plate noise may now be higher) — then re-check the
`estSS`-vs-measured-single-stance bias after any change.

---

## Future Improvements

The following enhancements are recommended for future development.

1. **Configurable thresholds via serial** — Force thresholds (`threshFzUp`,
   `threshFzDown`), the exponential smoothing factor (α), and the
   single-stance outlier-clamp bounds (`durSSMinValid`, `durSSMaxValid`) are
   currently hard-coded constants. The clamp bounds in particular (100–1000
   ms) are starting values anchored on healthy-adult normative data and
   widened for slower / asymmetric clinical gait (chronic stroke, older
   adults); they should be re-checked against pilot data and may need
   broadening for those populations. The **upper** bound (`durSSMaxValid`)
   is the operative one to verify: it is the only bound that could clip a
   real *steady-state* single stance and thus affect a stim. Rejection of
   the very slow early *ramp* strides is harmless because stims fire only in
   steady state (the estimate for the first steady-state stim is inherited
   from the late ramp strides, which are well under the bound, and
   re-converges via α within ~2 strides). Exposing all of these as
   serial-configurable parameters would allow MATLAB to tune them per
   participant without re-uploading firmware. The matching MATLAB controller
   mirrors α and the clamp bounds (`durSSMinValidMs`, `durSSMaxValidMs`) for
   its diagnostic estimate, so both sides must be kept in sync.

2. **Mid-experiment gating update (partial)** — MATLAB still sends
   per-stride `1`/`2` commands proactively rather than a burst of
   future-stride flags. A burst-ahead mechanism would reduce how often a
   stride is *skipped* under bad MATLAB loop jitter — a skip is always safe
   (see "Device Stim Echo" above for why), never mistimed, so this is a
   throughput improvement, not a correctness one.

3. **Startup handshake** — Add a request/acknowledge exchange at connection
   time so MATLAB can confirm Arduino firmware version and readiness before
   starting the trial, reducing silent miscommunication from stale serial
   buffers.
