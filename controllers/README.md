# controllers/

Real-time controllers called by `AdaptationGUI` and the helpers they use.
The GUI menu slot is the `case` label in `AdaptationGUI` ›
`Execute_button_Callback`; protocol scripts select a slot through
`handles.popupmenu2`. What each controller logs is in
[DATLOG.md](../DATLOG.md).

## Starting Points for New Protocols

- `controlSpeedWithSteps_edit1_AudioCountDown` (slot 11): split-belt
  treadmill with an audio countdown; the base for new treadmill protocols.
- `HreflexOGWithAudio` (slots 8, 16): overground walking with audio speed
  feedback; the base for new overground protocols.
- For fNIRS markers with H-reflex use slot 14; for an overground fNIRS
  dual task, slot 10; for an overground N-back, slot 13.

The others are study-specific or legacy variants. Controllers on the
BrainWalk call graph (slots 8, 10, 11, 13) take no functional change;
see [studies/BrainWalk/README.md](../studies/BrainWalk/README.md).

## Controllers

| Slot | Controller | Description | Used by |
|---|---|---|---|
| 1 | `controlSpeedWithSteps_edit1` | Basic split-belt controller; fixed speed profile, no self-selected calibration phase | No protocol script |
| 2–4 | `controlSpeedWithSteps_selfSelect` | Stride-synchronized belt updates; `NaN` profile entries make a belt self-selected. Slot 2 = signed, 3 = unsigned, 4 = closed-loop | No protocol script |
| 5 | `SelfSelectedSpeed` | Participant sets belt speed by moving forward or back. Cannot run | None |
| 6 | `SelfSelectedSpeed_NumPad` | Experimenter sets belt speed by key. Cannot run | None |
| 7 | `controlSpeedWithSteps_selfSelect_OneClick` | One-click perception trial ("which leg is moving slower"); `NaN` entries mark a response window; length set by strides | Perceptual Adaptation (stride-based) |
| 8 | `HreflexOGWithAudio` | Overground (no belt control) with audio speed feedback; no stimulation | BrainWalk, C3 and NirsAutomaticity (overground trials), SpinalAdapt (6-minute walk test) |
| 9 | `controlSpeedWithSteps_PercAdap` | Perception trial; the response window closes on a click or after a time limit | Perceptual Adaptation |
| 10 | `NirsAutomaticityAssessment` | Overground alphabet dual-task assessment with fNIRS events | BrainWalk, NirsAutomaticity |
| 11 | `controlSpeedWithSteps_edit1_AudioCountDown` | Split-belt controller with a spoken 3-2-1 start and stop countdown | BrainWalk, C3 and NirsAutomaticity (treadmill trials), SpinalAdapt (Tied Fastest trial) |
| 12 | `Dulce_grad_betarev2` | Speed profile with step-geometry computation (grad project). Cannot run | None |
| 13 | `OGNBackTask` | Overground N-back dual task; audio stimuli, Wii-remote responses | BrainWalk |
| 14 | `NirsHreflexArduinoOpenLoopWithAudio` | Split-belt controller with fNIRS events, Arduino-timed H-reflex stimulation and audio cues; records `datlog.protocolVersion` | SpinalAdapt (calibrations and all bout conditions) |
| 15 | `controlSpeedWithSteps_WeberPerceptionFaster` | Timed Weber perception trial: 9 s response window, then a 3-stride ramp back to the profile | Weber Perception |
| 16 | `HreflexOGWithAudio` | Slot 8's controller with H-reflex triggers | SpinalAdapt pilot history scripts only |

Slots 5, 6 and 12 cannot run: they call `openNexusIface` and
`NexusGetFrame`, which exist neither here nor in labTools (Q-4 in
[FUTURE.md](../FUTURE.md)).

**Slot 14 stim schedule.** A profile may carry `stimL`/`stimR` (one flag
per stride). An explicit all-zero schedule means no stimulation; only a
profile with no stim variables at all gets the controller's legacy
default of every 10th stride. The serial and timing rules it shares with
the firmware are in
[HreflexStimArduino/README.md](../HreflexStimArduino/README.md#timing-contract).

## Helpers

| File | Called by |
|---|---|
| `nirsEvent.m` | `OGNBackTask`, `NirsAutomaticityAssessment`, `NirsHreflexArduinoOpenLoopWithAudio` |
| `generateNbackRestEventString.m` | `OGNBackTask` |
| `generateNirsRestEventString.m` | `NirsAutomaticityAssessment` |
| `parseStimEcho.m` (tests: `testParseStimEcho.m`) | `NirsHreflexArduinoOpenLoopWithAudio` |

`nirsEvent` plays a cue, logs the event string and sends it to Oxysoft.
Only its display-string argument may carry a composed prefix; the
strings each controller emits, and what labTools parses, are in
[DATLOG.md](../DATLOG.md#event-strings).

## Deprecated/

Inactive backups and experimental branches, kept for reference and not
part of the controller set. One is a documented fallback:
`NirsHreflexOpenLoopWithAudio.m`, the MATLAB-timed H-reflex variant that
pairs with `HreflexStimArduino/Dual_Stim_Matlab/Dual_Stim_Matlab.ino`
(immediate fire, no on-board gait detection). Use it only if the lab
reverts to that firmware; do not extend it. The rest are listed in
[DEAD_FILES.md](../DEAD_FILES.md).
