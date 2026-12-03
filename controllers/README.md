# controllers/

Active real-time speed controllers called by `AdaptationGUI` and the utility
functions they depend on. See [EXPERIMENT_SETUP.md](../EXPERIMENT_SETUP.md)
for full descriptions, study-usage details, and protocol-creation guidance.

## Key Controllers for New Development

**Primary starting points** for new experimental protocols:

- `controlSpeedWithSteps_edit1_AudioCountDown` (slot 11) — split-belt
  treadmill with audio countdown; recommended base for new treadmill
  protocols
- `HreflexOGWithAudio` (slots 8/16) — overground walking with audio
  speed feedback; slot 16 adds H-reflex triggers and slot 8 does not.
  Recommended base for new overground protocols

**Use-case-specific** key controllers:

| Controller | Slot | Use when the protocol needs |
|---|---|---|
| `NirsHreflexArduinoOpenLoopWithAudio` | 14 | fNIRS event markers + H-reflex stimulation |
| `NirsAutomaticityAssessment` | 10 | Overground fNIRS dual-task assessment |
| `OGNBackTask` | 13 | Overground N-back cognitive dual-task |

All other controllers in the [Active Controllers](#active-controllers)
table below are study-specific or legacy variants and are not
recommended as starting points for new protocols.

## Active Controllers

| GUI Slot(s) | File | Summary |
|---|---|---|
| 1 | `controlSpeedWithSteps_edit1.m` | Basic split-belt; fixed profile, no self-selected calibration |
| 2–4 | `controlSpeedWithSteps_selfSelect.m` | Split-belt; stride-synchronized updates, self-selected `NaN` strides |
| 5 | `SelfSelectedSpeed.m` | Treadmill; participant sets belt speed by position (cannot run) |
| 6 | `SelfSelectedSpeed_NumPad.m` | Treadmill; experimenter sets belt speed by key (cannot run) |
| 7 | `controlSpeedWithSteps_selfSelect_OneClick.m` | One-click perception trial; length set by strides |
| 8, 16 | `HreflexOGWithAudio.m` | Overground with audio speed feedback; H-reflex triggers in slot 16 only |
| 9 | `controlSpeedWithSteps_PercAdap.m` | Perception trial with a time-limited response window |
| 10 | `NirsAutomaticityAssessment.m` | Overground alphabet dual-task with fNIRS event logging |
| 11 | `controlSpeedWithSteps_edit1_AudioCountDown.m` | Split-belt with audio countdown cue at trial start |
| 12 | `Dulce_grad_betarev2.m` | Speed profile with step-geometry computation (grad project; cannot run) |
| 13 | `OGNBackTask.m` | Overground N-back cognitive dual-task (Wii remote input) |
| 14 | `NirsHreflexArduinoOpenLoopWithAudio.m` | Split-belt with fNIRS events, Arduino-timed H-reflex, and audio feedback |
| 15 | `controlSpeedWithSteps_WeberPerceptionFaster.m` | Weber perception; 9 s response window, 3-stride ramp back |

Slots 5, 6, and 12 cannot run: they call `openNexusIface` and
`NexusGetFrame`, which exist neither in this repository nor in labTools.

## Utility Helpers

| File | Called By |
|---|---|
| `generateNbackRestEventString.m` | `OGNBackTask` |
| `generateNirsRestEventString.m` | `NirsAutomaticityAssessment` |
| `nirsEvent.m` | `OGNBackTask`, `NirsAutomaticityAssessment`, `NirsHreflexArduinoOpenLoopWithAudio` |
| `parseStimEcho.m` | `NirsHreflexArduinoOpenLoopWithAudio` |

`testParseStimEcho.m` holds the unit tests for `parseStimEcho`.

`nirsEvent(eventAudioKey, eventIdNirs, eventDisplayString, ...)` plays
the audio cue keyed by `eventAudioKey`, logs `eventDisplayString` to
`datlog.audioCues`, and (if fNIRS is present) sends it to Oxysoft.
Only `eventDisplayString` (argument 3) should ever carry a
caller-composed prefix — `eventAudioKey` (argument 1) is looked up
with `isKey` against the fixed `instructions` map, and a prefixed key
silently fails to match, so no cue plays.
`NirsHreflexArduinoOpenLoopWithAudio` composes its condition-qualified
display strings (e.g., `PreAdaptSlow_Rest01`, `PreAdaptSlow_TrialEnd`)
via its own local `nirsEventName` helper before calling `nirsEvent`, so
every fNIRS marker is attributable to a protocol condition and epoch;
event names are underscore-free CamelCase (`TrialEnd`, not
`Trial_End`) so the condition prefix stays the only `_` separator.
SpinalAdapt's `TiedFastest` trial has no fNIRS or H-reflex, so it does
not use this controller at all — it runs on the plain
`controlSpeedWithSteps_edit1_AudioCountDown` (slot 11) instead (see
`studies/SpinalAdapt/RunProtocol_SpinalAdaptBouts.m`).

## Deprecated/

Inactive backup variants and experimental branches. Files are preserved here
for reference and git history but are not part of the active controller set.

- `NirsHreflexOpenLoopWithAudio.m` — MATLAB-timed H-reflex variant; pairs
  with `HreflexStimArduino/Dual_Stim_Matlab/Dual_Stim_Matlab.ino`
  (immediate-fire, no on-board gait detection), not the current
  production firmware. Kept as the fallback if the lab ever reverts to
  that firmware.
