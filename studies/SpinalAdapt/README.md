# SpinalAdapt

Measures spinal-level H-reflex adaptation to split-belt treadmill
walking alongside prefrontal cortex oxygenation (fNIRS). H-reflex
responses are elicited by Arduino-triggered Digitimer DS8R
stimulators at a fixed phase of the gait cycle.

## Status

**Rebooting (as of 2026-12);** the protocol design is still being
refined, and the files in this folder are templates: check every
parameter against the approved protocol before collection. The first
outside participant, who has stroke, completed a visit on 2026-09-29.
The internal 2026-09 pilots (`SAYA##`) validated the H-reflex timing
path; open items are under
[Validation Before Collection](#validation-before-collection).

## Experimenters

| Role | Name |
|---|---|
| Lead | Chase Rock (post-doctoral fellow) |
| Key | Shuqi Liu |
| Key | Nate Brantly |

## Participant IDs

| Format | Population |
|---|---|
| `SAYA##` | Neurologically intact young adults |
| `SAST##` | Participants with stroke |
| `SAMC##` | Matched controls |
| `SABH##` | Pilot Study 2 and earlier data (healthy); not used in the rebooted study |

Every participant completes two visits. The **visit participant ID**
adds the visit suffix, `_V01` or `_V02` (e.g., `SAST01_V01`); the Vicon
Nexus and Oxysoft visit folders and the server folders are named
`Visit01`/`Visit02`, inside a folder named with the participant ID
(e.g., `SAST01\Visit01`).

## Protocol Notes

**Speeds** all derive from the overground 6-minute walk test (6MWT)
comfortable speed (`speedNMWT`, from `utils.extractSpeedsNMWT()` right
after the walk test): slow = 0.5×, fast = 1.0×, fastest = 1.25×
(`speedProportion` / `speedProportionFastest` in
`RunProtocol_SpinalAdaptBouts.m`; fastest was 1.5× through the
2026-09-24 pilot). `extractSpeedsNMWT` defaults to the 10 m lab walkway;
earlier data used 12.2 m (Schenley Place gym) and 11.5824 m (an earlier
lab walkway). Pilot Study 2 used a 0.7 slow:fast ratio (0.5 until
participant SABH16, July 2024) and an abrupt tied-to-split switch; the
current design's split is also abrupt, apart from the 3-stride ramp
from rest that starts every bout.

**Current protocol design (revised 2026-09-18):**

| Condition | # | Structure |
|---|---|---|
| Tied Fastest (tied, 125% of 6MWT, 3 ramp + 47 SS) | 1 | 50 strides |
| Pre-Adaptation Fast (tied, 100% of 6MWT, 10 bouts × 3 ramp + 10 SS) | 1 | 130 strides |
| Pre-Adaptation Slow (tied, 50% of 6MWT, 10 bouts × 3 ramp + 10 SS) | 1 | 130 strides |
| Adaptation Split (100%/50% split, 10 bouts × 3 ramp + 10 SS per trial) | 5 | 130 strides each |
| Post-Adaptation Slow (tied, 50% of 6MWT, 10 bouts × 3 ramp + 10 SS) | 5 | 130 strides each |

Total: 50 + 130 + 130 + 5×130 + 5×130 = **1,610 strides**. Profile
files: `TiedFastest.mat`, `PreAdaptFast.mat`, `PreAdaptSlow.mat`,
`AdaptSplitFastR.mat`, `AdaptSplitFastL.mat`, `PostAdaptSlow.mat`.
Familiarization trials (`FamBoutsSlow.mat`/`FamBoutsFast.mat`, part of
the 2026-08-13 design) were removed. H-reflex walking calibration
(`CalibrationFast.mat`, `CalibrationSlow.mat`, 400 strides each) runs
separately before and after the main protocol via
`runWalkingCalibrations`, not as a numbered condition — the
start-of-visit loop defaults to slow first, then fast, matching the
protocol's own speed order. There are no TM/OG baseline conditions or
profiles in the current design — the previous protocol version used
the TM baseline step length asymmetry to determine each stroke
participant's fast/slow leg assignment; the current design takes the
fast leg as a direct experimenter entry instead (see Two-Visit Protocol
below).

**Protocol Versions 3.0 and 4.0 (added 2026-11-09):** two variants
of the design above, each with its own run script; the files above are
untouched for participants already collected on them. Both keep the
6MWT, the walking calibrations, the Tied Fastest trial, the Pre-
Adaptation Fast trial, the 2.5 min breaks, the two-visit leg flip, and
`transferData_SpinalAdaptBouts`, and both use the shared
per-participant profile folder.

| Condition | Current | V3.0 | V4.0 |
|---|---|---|---|
| Tied Fastest | 1 | 1 | 1 |
| Pre-Adaptation Fast | 1 | 1 | 1 (unchanged bouts) |
| Pre-Adaptation Slow | 1 | 3 | 3 (fast-start bouts) |
| Adaptation Split | 5 | 3 | 3 (fast-start bouts) |
| Post-Adaptation Slow | 5 | 3 | 3 (fast-start bouts) |
| Conditions in all | 13 | 11 | 11 |

- **Version 3.0** (`RunProtocol_SpinalAdaptBoutsV3.m`) changes only
  the number of trials per condition (conditions 1 = Tied Fastest, 2 =
  Pre-Adapt Fast, 3-5 = Pre-Adapt Slow, 6-8 = Adaptation Split, 9-11 =
  Post-Adapt Slow). Its bouts and profile files are those of the
  current design, so it reuses `generateProfiles_SpinalAdaptBouts`.
- **Version 4.0** (`RunProtocol_SpinalAdaptBoutsV4.m`,
  `generateProfiles_SpinalAdaptBoutsV4.m`) uses the same 11 conditions,
  but every Pre-Adapt Slow, Adaptation Split, and Post-Adapt Slow bout
  is: a 3-stride tied ramp to the fast speed (the 3rd ramp stride is
  already at fast) | 1 more tied-fast stride (one step on each leg) |
  an abrupt switch to tied-slow or split walking for 10 strides | the
  30-stride rest pad (stand and count) — 14 walking strides per bout,
  140 per trial. Stim is on all 10 post-switch strides only (none
  during the ramp or the fast stride). The switch happens at the
  controller's normal 1500 mm/s² belt acceleration (about 0.4 s for a
  0.6 m/s drop), so the first post-switch stride is partly spent
  slowing down. Its changed profiles carry `V4` in the file name
  (`PreAdaptSlowV4.mat`, `AdaptSplitV4FastR.mat`/`AdaptSplitV4FastL.mat`,
  `PostAdaptSlowV4.mat`), so Visit 2's profile check refuses a folder
  generated by another version's Visit 1, and the datlog names and
  fNIRS event prefixes (e.g. `PreAdaptSlowV4_Rest01`) identify the
  version.
- **fNIRS events in Version 4.0 bouts:** `AccRamp` at the ramp (with
  the "walk" cue), `Mid` at the fast stride, then the switch:
  `ChangeSpeedToSlow` (tied-slow) or `ChangeSpeedToSplit` (split), both
  silent (Oxysoft code `C`). The parser labels the tied-to-split switch
  `DccRamp2Split`; `NirsHreflexArduinoOpenLoopWithAudio` relabels it
  `ChangeSpeedToSplit` whenever the stride before it is tied and
  moving (added 2026-11-09). Without that, it would play "walk" and
  pause the control loop ~1+ s while the participant walked, and give
  each bout a second ramp row, which `splitSpinalAdaptBoutConds`
  rejects. Bout-start split ramps (current design and Version 3.0) are
  unaffected. In labTools' split, each Version 4.0 bout's `Ramp` is the
  3 ramp strides and its `SS` starts at `Mid`, so `SS` includes the
  tied-fast stride before the switch. The ramp, fast-stride, and switch
  events fall on consecutive strides, so the switch marker may log up
  to one stride late. **Lab check before the first Version 4.0 visit:**
  run the dummy-profile dry run below on a short
  `AdaptSplitV4FastR`-style profile and confirm no "walk" plays at the
  switch, every marker reaches Oxysoft, the stim accounting checks
  pass, and `splitSpinalAdaptBoutConds` splits the datlog.

**Breaks (added 2026-09-18):** a fixed ~2.5 min break
(`pauseBetweenTrials = 115` s, plus the ~35 s Vicon stop/start delay)
follows every bout-based condition (2, 3, and the numbered Adaptation
Split / Post-Adaptation Slow blocks) except the very last condition of
the visit. There is no break between the 6MWT, the start-of-visit
H-reflex calibration trials, or after the Tied Fastest trial (condition
1) — the protocol proceeds straight into condition 2 after it.

**Adaptation split profile (2026-09-18):** Visit 1 generates both
fast-leg files, `AdaptSplitFastR.mat` and `AdaptSplitFastL.mat`;
`RunProtocol_SpinalAdaptBouts.m` loads the one matching each visit's
confirmed fast leg, so Visit 2 regenerates nothing.

**Two-Visit Protocol (all participants; revised 2026-09-25):** every
participant — young adult (`SAYA##`), participant with stroke
(`SAST##`), or matched control (`SAMC##`) — completes two visits with
the leg on the fast belt flipped between them: Visit 1 puts the
dominant (young adult), non-paretic (stroke), or matched (matched
control) leg on the fast belt, and Visit 2 the other leg.

- **Entry.** `RunProtocol_SpinalAdaptBouts.m` opens with a dialog for
  the visit participant ID (e.g., `SAST01_V01`) and the leg on the fast
  belt this visit (R/L); nothing is edited in the script (an edited-in
  ID was forgotten during a 2026-09 pilot, and editing a tracked file
  also blocks `git pull` on the lab PC). A malformed ID or leg stops
  the script with an error. A confirmation dialog then spells out which
  leg belongs on the fast belt for that participant type and visit
  (e.g., "Visit 2 (stroke): the fast belt should carry the paretic
  leg").
- **Visit 1** runs the 6-minute walk test, computes speeds, and
  generates every profile (both split variants above) into the
  participant's profile folder,
  `profiles\SpinalAdaptNirsStudy\<participant ID>`, which both visits
  share.
- **Visit 2** skips the walk test and profile generation, verifies the
  Visit 1 profiles exist in that folder (error otherwise, rather than
  silently running an empty folder), and loads the split file for its
  flipped fast leg.
- **Folders.** Name the Vicon Nexus and Oxysoft visit folders `Visit01`/
  `Visit02` inside the participant folder (e.g.,
  `...\SpinalAdaptStudy\SAST01\Visit01`). At the end of each visit
  `transferData_SpinalAdaptBouts(participantID, visitNum, threshTime)`
  copies files newer than the visit's start to the server,
  `W:\Chase\SpinalAdapt\`, laid out as for `SAYA90`:
  `Data\<ID>\SpeedProfiles\` (shared, transferred once, at Visit 1),
  `Data\<ID>\Visit0N\{Vicon, NIRS, DataLogs, Results}`, and
  `RawBackupData\<ID>\Visit0N\{Vicon, NIRS, DataLogs}`. Post-hoc
  outputs (`DatlogSyncRes`, `TrajectoryFigures`, the `c3d2mat` files,
  renamed `DataLogs\TrialNN.mat`) are not the helper's job.

**Overground 6-minute walk test:** the first trial of Visit 1, skipped
in Visit 2, and not one of the numbered conditions. It runs on
`HreflexOGWithAudio` (slot 8, `hreflex_present = false`, no stim) with
`SixMinuteWalk.mat` (all-`NaN`, 1,000 strides as a safety margin; the
experimenter ends the trial with Stop). Answer **No** to "Should audio
feedback on speed be provided?" so the participant walks at their own
pace. `generateProfile_SixMinuteWalk.m` makes the profile, called only
by the protocol script before speeds are known. The walk test and the
profile regeneration are both behind a resume prompt, so a restarted
visit does not repeat them. After the walk-test dialog the script
prints the walk-test arithmetic and every derived belt speed in m/s and
in the integer mm/s commanded, so a unit mismatch with the paper
datasheet shows at entry time.

**Tied Fastest trial** (condition 1): no fNIRS or H-reflex, so it runs on
the plain `controlSpeedWithSteps_edit1_AudioCountDown` (slot 11, shared
with C3 and BrainWalk), not on slot 14. With the default
`numAudioCountDown = -1` that controller speaks its own "treadmill will
start/stop in 3-2-1" countdown; there is no "stop" or silent-counting
cue. `TiedFastest.mat` is 50 strides, the bouts' 3-stride ramp
(`rampStrides`) then 47 steady-state strides, with no rest pad (slot 11
ends after the last stride and needs no rest event). The shared
controller's acceleration is deliberately left alone: it commands
`acc = 3500` mm/s², which `getPayload` clips to 3000 mm/s² (inferred
from SAYA91's ~2.8 m/s² read-back; unconfirmed, X-4 in
[FUTURE.md](../../FUTURE.md)); the ramp softens the start instead. On
2026-09-18 (`SAYA90`) this trial ran on slot 14 and stimulated every
10th stride, which is why the stim-schedule rule in
[controllers/README.md](../../controllers/README.md) now treats an
all-zero schedule as no stimulation.

**fNIRS events and labTools split:** every event slot 14 logs is
prefixed with its condition, the loaded profile's base name (e.g.
`PreAdaptSlow_Rest01`, `AdaptSplitFastR_DccRamp2Split05`). For
`ExpDescription` `'SpinalAdapt'`, labTools' `loadSubject` splits each
bout trial into per-bout conditions (`'<Condition> Ramp01'`,
`'<Condition> SS01'`, …) from the ramp, `Mid`/`Split` and
`Rest##_CountForward` rows; checked on the SAYA90 and SAYA91 datlogs.
The string grammar and what breaks the split are in
[DATLOG.md](../../DATLOG.md#event-strings).

- Calibration trials: `NirsHreflexArduinoOpenLoopWithAudio` (slot 14).
- Bout timing and cues (slot 14 only): the inter-bout rest is a fixed
  ~10 s silent window (`restSilentSec`, belts stopped, padded by the
  `silentlyCountForward` cue's length). Every bout start (`AccRamp`
  tied, `DccRamp2Split` split) says "Walk" once, with no countdown;
  bout 1 gets it from the pre-loop block. The ramp is 3 strides
  (`rampStrides` in `generateProfiles_SpinalAdaptBouts.m`). The "which
  bout to start from" dialog takes its range from the profile's bout
  count. The break between trials is `pauseBetweenTrials` (see Breaks).
- **Belt-stop cues (revised 2026-09-25):** each inter-bout rest and the
  trial end use two short cues, `stop.mp3` ("Stop", 0.72 s) and
  `silentlyCountForward.mp3` ("Silently count forward from one"; both
  from Narakeet — see
  [CONTRIBUTING.md](../../CONTRIBUTING.md#audio-cue-assets)), which
  replaced the too-wordy `stopAndRest.mp3` in 2026-09.
  - **"Stop" is spoken on the bout's penultimate step**, about one
    stride before the belts stop abruptly: each step counter advances
    at its own leg's toe-off and the belts stop at the first toe-off
    that reaches the rest stride, so the controller plays `stop`
    (non-blocking) once *either* leg has started the final stride
    (`max` of the two step counters; revised 2026-11-12). History:
    until 2026-09-22 it played after a 1.5 s settle pause, once the
    belts had already stopped; the 2026-09-24 pilot's version, at the
    zero-speed command, was still too late to be useful; the
    2026-09-29 version, on the last step (once *both* legs had started
    the final stride, ~half a stride ahead), was still heard almost
    exactly as the belts stopped. If missed toe-offs keep both
    counters behind, the rest handler says it at the zero-speed
    command instead. **Lab check:** confirm the new timing by ear in
    the next dry run; if it is still too late, `restSteps(nextRestIdx)
    - 2` with `min` moves it another half stride earlier.
  - **The rest itself is timed as before:** the Rest fNIRS marker
    follows the zero-speed command by 1.5 s and `silentlyCountForward`
    by 1.5 s + the `stop` cue's length, and the 10 s silent counting
    window (`restSilentSec`) begins exactly when
    `silentlyCountForward.mp3` finishes — so rest epochs stay
    comparable across visits.
  - **Analysis note — exclude each bout's final, post-stop pulse:** at
    every rest, one leg's last gated pulse (alternating legs; 10 of 200
    per bout trial) fires 100–300 ms *after* the zero-speed command,
    while the belts decelerate, because that leg's final single stance
    begins about when the belts are commanded to stop (2026-09-18
    datlogs). The spoken "stop" now also precedes the bout's last one or
    two pulses. These pulses are handled by exclusion in analysis; the
    profiles and controller are deliberately unchanged.
- H-reflex stimulation timing follows the shared
  [timing contract](../../HreflexStimArduino/README.md#timing-contract)
  between slot 14 and the `triggerStimWithGaitStateMachine_SpeedIndependent`
  firmware.

### Constraints Learned From the Pilots

Each rule below cost a pilot to learn; the full incident analyses are in
git history (see `CLEANUP_INVENTORY.md`, Removed history, M3 rows).

- **One byte per command.** `'int16'` writes padded a zero byte that the
  firmware read as a reset: the 2026-08-05 pilot's missed and
  wrong-stride stims (signature: `ardStep` stuck at `{0, 1}`).
- **Debounce each leg on its own transitions only.** A cross-leg term
  blanked genuine toe-offs when perceived double support was short (fast,
  light participants): 15% of strides lost on 2026-09-08. A blanked
  transition is now retried, and gate expiry is 1.5 × the live `estSS`
  rather than a fixed 2000 ms.
- **A fix is live only when deployed.** On 2026-09-16 the 09-14 firmware
  fix had never been flashed (131 of 132 gates dropped, all near the old
  2000 ms expiry) and MATLAB had not been restarted. Re-flash after a
  firmware change, restart MATLAB after `git pull`, and confirm from the
  datlog: `protocolVersion` (since 2026-09-29) for MATLAB, and the
  audit tool's firmware fingerprint for the firmware (it needs dropped
  gates; a zero-drop trial reads "inconclusive").
- **Commit a function with its callers, and never treat a fix written
  after a trial as live for it** (the 2026-09-18 Tied Fastest stims).
- **Play cues after the Arduino write**, so audio start latency cannot
  eat the gate lead; drain echoes before the teardown `flush` (one echo
  per bout trial was lost before 2026-09-22).
- **Expect spurious stance changes during rests** (±1–5 per trial, up to
  +11): count stride deficits within bouts only.
- **Watchdogs:** a decrease in `ardStep` and an Arduino step count
  falling behind MATLAB's both warn into `datlog.errormsgs`.

The per-leg debounce was validated on 2026-09-17 (52.5 kg at
1.525 m/s: 120/120 gates delivered, none dropped) and on the Vicon clock
on 2026-09-18 (`SAYA90`: trigger edges matched every gate on all 15 stim
trials, no within-bout deficit, true double support down to 46 ms).

### Measured Stim Placement (2026-09-18, Vicon Clock)

Three measures exist and are not interchangeable:

- *Device-only* `|dtStimMs - estSSms/2|` is 0–1 ms (the `millis()`
  floor) and says nothing about physiological placement.
- *Stored* `pctSS` uses a one-stride-stale denominator and is an upper
  bound on spread only (about twice the true sd).
- *True* placement, `100 × (stim − single-stance onset) / single-stance
  duration` from the Vicon trigger and force-plate channels, is the
  acceptance measure. On `CalibrationFast` (0.988 m/s): L mean 53.8%
  (sd 2.0), R mean 54.0% (sd 2.5, median 54.3), n = 60 each.

Placement is **systematically late**: +2.5 to +6.7 pp across the 15
trials (replicated 2026-09-24), 68–72% of fast-calibration pulses within
50 ± 5% and 33–57% at slow speed, every miss late. The Arduino's `estSS`
exceeds true single stance by 19–71 ms while its toe-off reference is
accurate, which points to heel-strike registration lag from
`threshFzUp` (analysis in
[HreflexStimArduino/README.md](../../HreflexStimArduino/README.md#bits-to-newtons-calibration-open);
the fix is X-1 in [FUTURE.md](../../FUTURE.md)). Lighter paretic-limb
loading and slower belts should enlarge the bias in participants with
stroke.

## Validation Before Collection

Slot 14 logs per-iteration loop timing and gate lead to
`datlog.diagnostics`.

| Check | Criterion | Status |
|---|---|---|
| Missed stims | intended stims (the `1`s in `stimL`/`stimR`) = delivered pulses (Vicon trigger count) | Met 2026-09-18 (15 trials) and 2026-09-24 (14) |
| Stim timing | true placement within 50 ± 5% of single stance (labTools `computeHreflexParameters`, `stimTimeFromSingleStanceSlow/Fast`) | **Open:** late, see above; pending X-1 |
| Loop timing | `diagnostics.loopSegMs` median and p95 stable; `gateLeadMs*` positive, about one double support | Reviewed per pilot |
| Stride-count deficit | each leg's `ardStep` increment between pulses = true strides (C3D), within bouts | Met 2026-09-18 and 2026-09-24 |
| Double support | true double support, reported as a diagnostic only since the per-leg debounce | — |
| Bench check | `HreflexStimArduino/LogForcesArduinoSerial.m`: clean baseline margin to `threshFzUp`, reliable crossings | Before each firmware change |

[`diagnostics/auditHreflexStimTiming.m`](../../diagnostics/auditHreflexStimTiming.m)
runs the missed-stim, timing, loop-timing and (with the matching C3D)
stride-deficit and double-support checks on a saved datlog. It separates
within-bout from rest-spanning gaps, flags the pre-2026-09-22 lost
teardown echo, and needs the Statistics and Machine Learning Toolbox.
The live M-wave monitor has not yet completed a lab run (M-2 in
[FUTURE.md](../../FUTURE.md)).

### Dummy-Profile Dry Run (treadmill only, no participant)

Run this after any change to the serial encoding or firmware timing
guards (see Constraints Learned From the Pilots), before the next
pilot or participant visit. **Re-flash the Arduino first** if the
firmware changed — see `HreflexStimArduino/README.md`'s upload workflow
(COM4).

**Setup**

- [ ] Upload the current firmware; bench-check per
      `HreflexStimArduino/README.md`'s "Validating Stim Timing" step 2,
      including the outlier-clamp and drop-guard checks.
- [ ] DS8R output disconnected or intensity at zero. The Vicon sync
      pins stay live regardless, so echoes and sync pulses are still
      produced — full end-to-end timing validation with nothing
      delivered to a person.
- [ ] Dummy profile: ~40 tied strides at the slow calibration speed,
      stim on every 2nd stride; then repeat with stim on **every**
      stride (the `CtrlBouts` pattern that exposed the original 35%
      loss on the left leg, and the harder test).
- [ ] Repeat both dummy-profile runs at the **fast** calibration speed
      — fast walking is the stress case for double support (the
      per-leg debounce constraint above); the slow-speed runs alone
      would not have caught it.
- [ ] Experimenter walks on the treadmill for each run; for at least one
      fast run, use a **light or short-statured** experimenter (short
      double support) rather than whoever is tallest/heaviest available,
      to reproduce the condition that exposed the 2026-09-14 bug.

**Acceptance** (load the saved `datlogs/*.mat` after each run). Checks 2-3
reference `stim.deviceDrop`, which exists only in datlogs collected with
this fix (2026-08-06 or later) — guard with
`isfield(datlog.stim,'deviceDrop')` if comparing against an older log
(e.g., the 2026-08-05 pilot files), which predate the field entirely.

1. **`ardStep` climbs monotonically per leg into the tens.** The
   load-bearing check: the direct regression test for the encoding bug,
   and proof that exactly one byte went out per command. Any `{0, 1}`
   pattern means the fix did not take.
2. **Full accounting:** `size(stim.L,1) + size(stim.R,1)` equals
   `size(stim.deviceEcho.data,1) + size(stim.deviceDrop.data,1)` — no
   gate unexplained. (Datlogs before 2026-09-22 come up one short on
   every bout trial — the final gate's echo was lost at teardown; the
   audit tool flags that case.)
3. **`stim.deviceDrop` is empty.** If not, the firmware's lateness or
   gate-expiry guard fired — read the dropped rows' `dtStimMs` for how
   late. Empty here isolates the encoding fix (check 1) from the
   firmware guards (this check).
4. **Zero missed pulses:** `size(deviceEcho.data,1)` equals the number
   of `1`s in the profile's `stimL`/`stimR` columns for strides walked.
5. **On-target timing:** `abs(dtStimMs - estSSms/2) <= 5` for every
   delivered row, and `pctSS` within 50 ± 5%.
6. **`gateLeadMs*` all positive**, roughly a double-support duration.
   Negative or near-zero means the gate is arriving at onset rather
   than during the preceding double support.
7. **Loop timing unchanged:** `diagnostics.loopSegMs` median and p95
   comparable to prior pilots (median ~10-11 ms, p95 ~70-90 ms). The
   added logging must not touch the hot path's cost.
8. **Stop actually stops** (new behavior — command `3` previously
   self-cancelled via the same encoding bug): after STOP, confirm no
   further echoes arrive and the Arduino's stim/Vicon pins read LOW.
9. **Arduino stride-count deficit = 0 within bouts**, at both slow and
   fast speed. The direct regression test for the 2026-09-14 fix: run
   `diagnostics/auditHreflexStimTiming.m` against the dry-run datlog
   with the matching C3D and confirm `strideDeficit` (within-bout) is 0
   for both legs.
10. **Report true double support** on the fast-speed runs (same tool,
    `groundTruth.doubleSupportMs`) as a diagnostic; it is no longer an
    acceptance threshold (see Validation Before Collection above).

## Study History

| Archive folder | Description |
|---|---|
| `History-PilotStudy1/` | Original pilot — simpler tied/split structure; no fNIRS bout design. Scripts: `SpinalAdaptProtocol.m`, `GenerateProfileSpinalStudy.m`. |
| `History-PilotStudy2/` | Bout-based protocol — participants SABH01 through at least SABH16+ (July 2023–2025). Speed ratio changed from 0.5 to 0.7 after SABH16 (July 2024); ramp-to-split option added then later removed. Scripts reformatted to CLAUDE.md style (June 2026). |

## Key Scripts

| Script | Status | Purpose |
|---|---|---|
| `RunProtocol_SpinalAdaptBouts.m` | Template | Main protocol runner |
| `generateProfiles_SpinalAdaptBouts.m` | Template | Speed and stim profile generator |
| `RunProtocol_SpinalAdaptBoutsV3.m` | New (2026-11-09) | Version 3.0 runner (fewer trials per condition) |
| `RunProtocol_SpinalAdaptBoutsV4.m` | New (2026-11-09) | Version 4.0 runner (fast-start bouts) |
| `generateProfiles_SpinalAdaptBoutsV4.m` | New (2026-11-09) | Version 4.0 profile generator |
| `generateProfile_SixMinuteWalk.m` | Active | Speed-independent 6MWT profile generator |
| `runWalkingCalibrations.m` | Active | H-reflex walking calibration helper |
| `transferData_SpinalAdaptBouts.m` | Active | Data transfer and archival |

## H-Reflex Electrode Placement

At the start of each visit, before the walking calibrations, find the
bar electrode's site over each leg's tibial nerve with
[`HreflexMappingTool`](../../HreflexMappingTool/README.md), once per
leg, in a MATLAB instance separate from the protocol's. No controller
may be stimulating while it runs. As its parent folder choose this
visit's Vicon Nexus folder (`...\SpinalAdaptStudy\<participant
ID>\Visit0N`), so its logs and figures transfer with the visit (under
`Data\<ID>\Visit0N\Vicon\`). The tool leaves each DS8R's output
disabled and its settings changed: check both DS8Rs and re-enable
their output before the calibrations.

## H-Reflex M-Wave Monitor

The [M-wave monitor](../../HreflexMwaveMonitor/README.md) helps hold each
leg's M-wave within the baseline M-wave ± 25% of M-max (lower edge
floored at 0) during a visit. It runs in its own MATLAB instance so it
cannot perturb slot 14's loop.

## H-Reflex Calibration Processing

After each walking calibration trial, labTools'
`fun/misc/GenerateHreflexRecruitmentCurves.m` (not ExperimentalGUI)
builds the recruitment curves from the saved C3D and writes figures to
the trial folder's `HreflexCalFigs/`. Choose the walking stimulation
current from them (target ≈10–20% of maximum M-wave).

**Run it by hand for now.** The Nexus pipeline
`GenerateHreflexRecruitmentCurve` (**Combined Processing**, **Save
Trial - C3D + VSK**, **Run MatLab Operation**) fails at the last step
(X-2 in [FUTURE.md](../../FUTURE.md) has the diagnosis steps). Run
`GenerateHreflexRecruitmentCurves` in MATLAB after each C3D is saved;
without Nexus it asks for the C3D in a file dialog.

**Entering muscles.** Enter every EMG sensor's muscle, and `NA` only for
unused sensors. The default sensor list is the SpinalAdapt layout,
`LSOL RSOL LLG RLG LPER RPER LTA RTA LBF RBF LVL RVL LRF NA RRF sync1`; a
participant's saved configuration takes precedence after their first
trial. **Leave a leg's amplitude field blank when that leg was not
stimulated**: a leg is analyzed only if amplitudes were entered for it.

### Collection-Side Prerequisite: Trigger Sync Channels

The trial **must** record the two stimulator trigger sync channels
(`Stimulator_Trigger_Sync_Right_Stimulator` and
`Stimulator_Trigger_Sync_Left__Stimulator`, 0 → ~4.3 V). They anchor a
±100 ms search window around each pulse — wide enough to span the
~50 ms Delsys wireless EMG transmission delay — and that anchoring is
what makes artifact localization reliable. Without them the script has
to search the whole trial blind. **Confirm the channels appear in the
Vicon Nexus analog device configuration before collection: the
`HreflexEMGDataCollection` system/pipeline profile must be selected in
Nexus for these trigger channels to be recorded.** The
2026-08-21 dry run's C3D had neither, and the script silently degraded;
it now stops and asks (Abort / Continue with threshold detection)
instead. Before using a transferred C3D as ground truth, confirm its
analog channels span the whole trial (the server copy of SAYA91
`Trial02`, re-saved 2026-09-25, stops at 47.3 s of 283 s).

**Script behavior to know.** The artifact is negative-dominant, so both
localization paths take the largest absolute deflection from the window
median. The artifact muscle defaults to `TA` and resolves per leg
through the tibialis anterior family (the requested name, then `TAP`,
`TA`, `TAD`), printing the channel used. The artifact threshold is a
quality-control floor: a weak stimulus is drawn in red, not discarded.
A per-leg summary prints stimuli located vs. expected, median artifact
and flagged count, which shows a dead leg at a glance. The minimum time
between pulses defaults to 1 s. The M-wave window edge is still open
(X-3 in [FUTURE.md](../../FUTURE.md)).

## Hardware

H-reflex stimulation needs an Arduino Uno running the firmware in
[HreflexStimArduino/](../../HreflexStimArduino/README.md) (upload,
wiring and pre-experiment checklist there).

## See Also

[EXPERIMENT_SETUP.md](../../EXPERIMENT_SETUP.md),
[DATLOG.md](../../DATLOG.md).
