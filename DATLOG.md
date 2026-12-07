# The datlog Contract (ExperimentalGUI ↔ labTools)

Every controller saves a trial log, the `datlog` struct, which labTools
reads when it imports a session. This file is the contract between the
two repositories: what the file is called and where it goes, what each
field holds, which strings labTools parses, and what must change in both
repositories together. Other outputs are listed in
[DATA_OUTPUTS.md](DATA_OUTPUTS.md). Planned fixes are in
[FUTURE.md](FUTURE.md) (IDs in brackets below).

Checked against ExperimentalGUI `cleanup/2026-12` and labTools
`ef114b27` (every labTools file named here is committed there).

## Contents

1. [File](#file)
2. [Time Bases](#time-bases)
3. [Fields](#fields)
4. [Variants Between Controllers](#variants-between-controllers)
5. [Event Strings](#event-strings)
6. [labTools Consumers](#labtools-consumers)
7. [labTools Functions This Repository Calls](#labtools-functions-this-repository-calls)
8. [Known Contract Defects](#known-contract-defects)
9. [Changing the Contract](#changing-the-contract)

Controller abbreviations (GUI slot in brackets): E1
`controlSpeedWithSteps_edit1` [1], SS `controlSpeedWithSteps_selfSelect`
[2–4], OC `controlSpeedWithSteps_selfSelect_OneClick` [7], HOG
`HreflexOGWithAudio` [8, 16], PA `controlSpeedWithSteps_PercAdap` [9],
NAA `NirsAutomaticityAssessment` [10], ACD
`controlSpeedWithSteps_edit1_AudioCountDown` [11], NB `OGNBackTask` [13],
NHA `NirsHreflexArduinoOpenLoopWithAudio` [14], WB
`controlSpeedWithSteps_WeberPerceptionFaster` [15]. Slots 5, 6 and 12
cannot run and save no datlog.

## File

- **Folder:** `<repo>\datlogs\`, built from the controller's own location
  (`fileparts(which(mfilename))` then `..\datlogs`), not from the current
  folder. The folder is git-ignored and nothing creates it: without it
  every `save` fails inside a `try/catch` that only prints the error, so
  the trial's datlog is lost (K-1).
- **Name:** `<timestamp>_<profile>.mat`, where `<profile>` is the loaded
  profile's base name. The timestamp format differs by controller:

  | Controllers | Timestamp | Example |
  |---|---|---|
  | SS, OC, PA, WB, HOG, NAA, NB | `datestr(now,30)` | `20260918T101500` |
  | E1 | `char(buildTime,'dd_MMM_yyyy_HH_mm_ss')` | `18_Sep_2026_10_15_00` |
  | ACD | default `datestr(now)` with `-`, `:` and spaces → `_` | `18_Sep_2026_10_15_00` |
  | NHA | `char(buildTime,'yyyy_MM_dd_HH_mm_ss')` | `2026_09_18_10_15_00` |

- **Contents:** one variable, `datlog`, in MATLAB's default MAT format
  (no `-v7.3`).
- **When written:** at start-up, every 0.2 s while paused, at the start
  of the closing routine, and once more after the closing conversion.
  Within a run the same file is overwritten; a new run gets a new name
  (unique to the second).
- **`lastDatlog.mat`:** SS, OC, PA, WB, HOG, NAA and NB also save a copy
  to `datlogs\lastDatlog.mat`, overwritten every run. labTools'
  `autoRenameDatlog` does not skip it, so a copied `datlogs` folder can
  match it to a trial (L-1); `ValidateSpinalAdaptBoutSplitOnServer`
  skips it explicitly.
- **After the session:** study transfer scripts copy the folder to the
  server (`DataLogs`). labTools finds the datlog folder by name (exactly
  `datalog`, `datalogs`, `datlog` or `datlogs`, any case) in the Vicon or
  save folder, and loads `<basename>NN.mat` (e.g. `Trial01.mat`). Missing
  files are matched to `Trial##.x1d` by modification time (within 60 s)
  and renamed by `autoRenameDatlog`, after copying the originals to
  `datlog-original\`.
- **Transfer path:** `transferData_SpinalAdaptBouts` reads
  `C:\Users\Public\Documents\MATLAB\ExperimentalGUI\datlogs`, which
  matches the controllers' folder only when the repository is checked out
  there (K-6).

## Time Bases

- **U Time** columns hold `now` (a datenum) and are never converted.
- **Relative Time** columns are seconds, added in the closing routine as
  `etime(datevec(t), datevec(t0))` (or `(t - t0)*86400` where noted),
  with `t0 = datlog.framenumbers.data(1,2)`.
- **Exception:** `datlog.forces.data` column 5 counts from the first force
  sample, `forces.data(1,2)`, not from `t0` (D-3).
- These storage formats are deliberate. The hot-path fields keep raw
  datenums because building a `datetime` per frame would add cost to the
  stim control loop, and the relative-time columns keep
  `etime(datevec(...))` because a `datetime` subtraction differs by up to
  about 5e-5 s, which would change what `SyncDatalog` reads. Modernizing
  either is a coordinated change in both repositories (C-12).

## Fields

Units: speeds in **mm/s** (the GUI passes `round(vel*1000)`; profiles on
disk are m/s), forces in N, times as above. "All" means all ten
controllers. The last column names the labTools reader (see
[labTools Consumers](#labtools-consumers)); "—" means labTools never
reads it.

| Field | Columns / shape | Units | Written by | labTools reads |
|---|---|---|---|---|
| `datlog.buildtime` | datenum during the run; a date string after close | — | all | — |
| `datlog.session_name` | `savename` (full path, no `.mat`) | — | all | — |
| `datlog.errormsgs` | cell of strings and `MException` objects | — | all | — |
| `datlog.messages` | see [Variants](#variants-between-controllers) | — | all | — |
| `datlog.framenumbers.data` | `'frame #'`, `'U Time'`, `'Relative Time'` (header in `.header`) | —, datenum, s | all | — |
| `datlog.forces.data` | `'frame #'`, `'U time'`, `'Rfz'`, `'Lfz'`, `'Relative Time'` | —, datenum, N, N, s | E1, ACD, PA, WB, NHA | `SyncDatalog` (cols 3–5) |
| `datlog.stepdata.RHSdata`, `.LHSdata`, `.RTOdata`, `.LTOdata` | `'Step#'`, `'U Time'`, `'frame #'`, `'Relative Time'` | —, datenum, —, s | all but NB (NAA never fills them) | `ValidateSpinalAdaptBoutSplitOnServer` (`*HSdata` cols 2, 4) |
| `datlog.stepdata.paramRHS`, `.paramLHS` | one column per stride | output of the compute function | SS, OC, PA, WB (HOG, NAA allocate only) | — |
| `datlog.stepdata.paramComputeFunc`, `.paramCalibFunc` | function name strings | — | SS, HOG, NAA (`paramCalibFunc` also OC, PA, WB in mode 4) | — |
| `datlog.inclineang` | scalar | treadmill units | E1, ACD, SS, OC, PA, WB, NHA | — |
| `datlog.speedprofile.velL`, `.velR` | stride vectors as passed | mm/s; `NaN` = self-paced | all but NB | `computePercParameters` (`velR - velL`), validation script |
| `datlog.speedprofile.signListForNullTrials` | sign list | — | SS, OC, PA, WB, HOG, NAA | — |
| `datlog.TreadmillCommands.read`, `.sent` | `'RBS'`, `'LBS'`, `'angle'`, `'U Time'`, `'Relative Time'`; see Variants | mm/s, —, datenum, s | E1, ACD, SS, OC, PA, WB, NHA (HOG, NAA leave all-NaN) | — |
| `datlog.TreadmillCommands.firstSent` | `[velR velL accR accL incline datenum]`, no header | mm/s, mm/s² | E1, ACD, SS, OC, PA, WB, NHA | — |
| `datlog.audioCues.start`, `.stop` | one entry per cue; see Variants | s or datenum | `start`: SS, OC, PA, WB, NAA, NB, NHA; `stop`: SS, OC, PA, WB | `getEvents` perceptual branch (`start`, `stop`) |
| `datlog.audioCues.audio_instruction_message` | cell column of event strings | — | NAA, NB, NHA | `getSpinalAdaptBoutSegments`, `SepCondsInExpByAudioCue` |
| `datlog.audioCues.startInRelativeTime` | `(start - t0)*86400` | s | NAA, NB, NHA | same two |
| `datlog.audioCues.startInDateTime` | `datetime` of `start` | — | NAA, NB, NHA | — |
| `datlog.audioCues.startTime`, `.stopTime` | cell of `datetime`, not trimmed | — | OC, PA, WB | — |
| `datlog.Markers` | `.header` `{'x','y','z'}`; `.LHIP` etc. N×3, never trimmed | mm | SS, WB, HOG, NAA (OC, PA all-NaN) | — |
| `datlog.addLog` | copy of the GUI's keypress log: `.keypress`, `.keypressHeader`, `.keyTime` | s (see D-2) | SS, OC, PA, WB, HOG, NAA, NB | — |
| `datlog.walkTime` | walkway lap durations | s | HOG | — |
| `datlog.OGspeed` | `.header` `{'RStep#','Time','Frame#','Performance'}`, `.labels`, `.Performance` | —, datenum | HOG | — |
| `datlog.stim.L`, `.R` | see Variants | — | HOG, NHA | — |
| `datlog.stim.deviceEcho.data`, `datlog.stim.deviceDrop.data` | `'leg'`, `'ardStep'`, `'matStep'`, `'stimMs'`, `'toRefMs'`, `'estSSms'`, `'dtStimMs'`, `'durSSms'`, `'pctSS'`, `'matTimeSerial'` | 1 = L, 2 = R; Arduino `millis()` ms; %; datenum | NHA | — |
| `datlog.diagnostics.loopSegMs` | `'iterTotalMs'`, `'guiMs'`, `'viconMs'`, `'ctrlMs'` per loop pass | ms | NHA | — |
| `datlog.diagnostics.gateLeadMsL`, `.gateLeadMsR` | lead of each gate before single-stance onset | ms | NHA | — |
| `datlog.protocolVersion` | `commit`, `branch`, `isDirty`, `isStaleSession`, `newestSourceFile`, … | strings | NHA | — |
| `datlog.response`, `datlog.stimulus` | N-back responses and sequences (`response.dataheader` lists the columns) | datenum, s | NB | — |

`deviceEcho`/`deviceDrop` rows come from the firmware's echo record
(format in
[HreflexStimArduino/README.md](HreflexStimArduino/README.md#device-stim-echo-outbound-speedindependent-only));
`diagnostics/auditHreflexStimTiming.m` and `utils.buildDatlogFrameTable`
read them. Neither those nor any other `stim` field is read by labTools.

Controller return values (e.g. `RTOTime`, `commSendTime`) are separate
from the datlog; they are not datlog fields.

**Written by labTools, not by any controller:**
`datlog.dataLogTimeOffsetL`, `datlog.dataLogTimeOffsetR` and
`datlog.dataLogTimeOffsetBest` (seconds; positive = the datlog started
later). `SyncDatalog` adds them to the in-memory copy in the trial
metadata; they reach disk only inside `<ID>RAW.mat`, `<ID>.mat` and
`<ID>params.mat`, never in the datlog file.

## Variants Between Controllers

- **`TreadmillCommands` layouts** (same five-label header in all):

  | Controllers | Column 4 | Column 5 |
  |---|---|---|
  | SS, OC, PA, WB | overwritten with relative seconds at close (the datenum is lost) | absent |
  | E1, ACD | datenum | relative seconds in `.sent` only; `.read` stays 4 columns (C-2) |
  | NHA | datenum | relative seconds |

- **`audioCues.start`:** seconds after close in SS, OC, PA and WB (per
  stride, converted in place); a datenum in NAA, NB and NHA, which store
  the seconds in `startInRelativeTime` instead (D-4).
- **`stim.L`/`stim.R`:** in HOG, `'Step#'`, `'HipAnklePosDiff'`,
  `'HipPos'`, `'AnklePos'` (marker geometry, mm); in NHA, `'Step#'`,
  `'StimDelayTarget(ms)'`, `'GateSendTime(SerialDate#)'` (D-4).
- **`messages`:** a 1×N cell of strings in E1, SS, OC, PA, WB and NB; an
  N×2 `{text, datenum}` cell in ACD, HOG, NAA and NHA.
- **Frame logging:** E1, ACD and NHA log a `framenumbers` row every loop
  pass (frame numbers repeat); the others only when the frame changes.

## Event Strings

`nirsEvent` (in `controllers/`) plays the cue keyed by its first argument,
appends its third argument (the display string) to
`audioCues.audio_instruction_message` with the time in `audioCues.start`,
and, with fNIRS present, sends the string to Oxysoft. Only the display
string may carry a composed prefix: the audio key is looked up with
`isKey`, so a prefixed key silently plays nothing.

**NHA (SpinalAdapt).** Every row is `<profile>_<Event><NN>`, composed by
the controller's local `nirsEventName`, with `<profile>` the loaded
profile's base name and `<NN>` the bout number (`%02d`). Event names come
from `parseEventsFromSpeeds`: `AccRamp`, `DccRamp2Split`, `Mid`,
`Split`, `PostTied`, `ChangeSpeedToSlow`, `Rest`; the controller adds
`Rest<NN>_CountForward` (bout end), `TMStopAudioCountDown_Train<NN>` and
`TrialEnd` (no number), and relabels a `DccRamp2Split` whose previous
stride is tied and moving as `ChangeSpeedToSplit` (a mid-bout switch, as
in SpinalAdapt Version 4.0: silent, Oxysoft code `C`, no "walk" cue or
pause). Names are underscore-free CamelCase so the profile prefix is the
only `_` before the bout number. The spoken "stop" has no row.

**NAA and NB (BrainWalk, NirsAutomaticity).** Unprefixed rows:
`Connected<N>` (NAA) or `Connected <trialType>` (NB) at start;
`Rest_Before_<task>` and `LastRest` (from `generateNirsRestEventString`
and `generateNbackRestEventString`); task audio keys; `walk`; n-back
stimulus numbers; `Trial_End`. labTools parses none of these.

**Perceptual (SS, OC, PA, WB).** No strings: `audioCues.start`/`.stop`
hold the response-window times.

**What labTools requires of NHA rows** (`getSpinalAdaptBoutSegments`):

```text
^(?<prefix>[A-Za-z0-9]+)_(?<event>[A-Za-z0-9]+?)(?<bout>\d{2})(?<suffix>_CountForward)?$
trial end: _Trial_?End$
```

- The profile name must be letters and digits only; bout numbers exactly
  two digits.
- Ramp = `AccRamp`/`DccRamp2Split`, steady state = `Mid`/`Split`, rest
  = `Rest`; a bout ends at `Rest<NN>_CountForward`, else `Rest<NN>`, else
  (last bout) the trial-end row. Bout 1 opens at a pre-loop `Mid<NN>`.
- Other rows (`PostTied`, `ChangeSpeedToSlow`, `ChangeSpeedToSplit`,
  un-prefixed Pilot Study 2 rows such as `AccRamp1`) are ignored.
- Do not rename, reorder or duplicate the ramp, `Mid`/`Split` or
  `_CountForward` rows: a duplicate ramp bout number, a bout missing its
  steady-state or end row, or out-of-order times raise
  `getSpinalAdaptBoutSegments:malformedBout`.

## labTools Consumers

| labTools file › function | Reads | Requires / raises |
|---|---|---|
| `gui/importc3d/getTrialMetaData.m` | `load(<datlog folder>/<basename>NN.mat)` | folder named as in [File](#file); calls `autoRenameDatlog` per missing trial, then errors if still missing |
| `gui/importc3d/autoRenameDatlog.m` | file names and modification times only | `Trial*.x1d` files; renames to `Trial##.mat` |
| `gui/importc3d/loadSubject.m` | collects each trial's datlog, calls `SyncDatalog`, dispatches on `ExpDescription` | `'SpinalAdapt'` → `splitSpinalAdaptBoutConds`; contains `'SpinalAdaptation'` → `SepCondsInExpByAudioCue` |
| `gui/importc3d/SyncDatalog.m` | `forces.data` cols 3 (Rfz), 4 (Lfz), 5 (Relative Time), TM trials only | warns and skips without col 5; a correlation ≤ 0.90 on both legs asks, and "None" errors; writes the offsets |
| `gui/importc3d/getSpinalAdaptBoutSegments.m` | `audioCues.audio_instruction_message`, `audioCues.startInRelativeTime` | `:cueTimes`, `:malformedBout` |
| `gui/importc3d/splitSpinalAdaptBoutConds.m` | the segments above + `dataLogTimeOffsetBest` | `:notSynced`, `:alreadySplit`, `:mixedCondition`, `:duplicateBout` |
| `gui/importc3d/SepCondsInExpByAudioCue.m` (legacy `SpinalAdaptation`) | same two `audioCues` fields + `dataLogTimeOffsetBest`; `contains` matches on `Mid`, `DccRamp2Split`, `Split`, `Rest` | 9 conditions; its exact-match exclusions (`Rest4`, `Mid1`) do not match prefixed names |
| `classes/dataStructs/@labData/getEvents.m` (perceptual branch) | `audioCues.start`, `audioCues.stop`, `dataLogTimeOffsetBest` | warns when the offset is missing |
| `fun/parameterCalculation/computePercParameters.m` | `speedprofile.velR - speedprofile.velL` | mm/s |
| `trialMetaData`, `experimentMetaData`, `derivedMetaData`, `adaptationData.createGroupAdaptData` | store, copy or clear the whole struct (a `load` result's `.datlog` is unwrapped) | — |
| `testing/ValidateSpinalAdaptBoutSplitOnServer.m`, `testing/TestSpinalAdaptBoutSegments.m` | as the split functions; the server check also reads `speedprofile` and `stepdata.*HSdata` | expects `<ID>\Visit01\DataLogs` |

`fun/eventExtraction/getPerceptualEventsFromCues.m` reads the perceptual
fields too, but its only call is commented out. Nothing in labTools reads
`stim`, `diagnostics`, `protocolVersion`, `TreadmillCommands`,
`framenumbers` or `messages`.

## labTools Functions This Repository Calls

labTools calls nothing in this repository by name.

| labTools function | Called from | Arguments |
|---|---|---|
| `dataMotion.processAndFillMarkerGapsSession(pathSess, indsTrials, vicon)` | `transferDataAndSaveC3D_BrainWalk`, `transferDataAndSaveC3D_AutoStudy`; the end-of-session sections of `RunProtocol_C3`, `RunProtocol_C3_Session2Bouts`, `RunProtocol_SpinalAdaptBouts` (and its Pilot Study 2 copy) | Vicon session folder, optional trial indices |
| `dataMotion.exportSessionToC3D(pathSess, indsTrials, vicon)` | `transferDataAndSaveC3D_BrainWalk`, `transferDataAndSaveC3D_AutoStudy`, `transferDataAndSaveC3D_PC2_C3` | `PC2` session folder, trial indices |
| `Hreflex.extractSnippets`, `Hreflex.computeAmplitudes` | `hreflexMonitor.stepHreflexMonitor`; monitor replay tests | cell arrays per leg (see the monitor's README) |
| `Hreflex.extractStimArtifactIndsFromTrigger` | monitor tests (parity with `detectStimArtifactOnline`) | times, EMG and trigger cells |

The monitor's C3D replay and `diagnostics/auditHreflexStimTiming.m` also
call BTK (`btk*`), which labTools no longer ships (M-9).

## Known Contract Defects

| ID | Defect |
|---|---|
| D-1 | NHA never trims `stepdata`: the four arrays keep their preallocated zero rows, whose column 4 is a large negative relative time |
| C-2 | E1 and ACD: `TreadmillCommands.read` gets no column 5 |
| C-3 | SS, OC, PA, WB: `TreadmillCommands` column 4 holds relative time under a 5-label header |
| D-2 | `addLog.keypress` times are converted again at every trial's close in one GUI session (twice per trial in NB) |
| D-3 | `forces` column 5 and the cue/step times use different zeros, so `dataLogTimeOffsetBest` (forces) is applied to cue times (frames) |
| D-4 | `audioCues.start` and `stim.L/R` change meaning between controllers |

## Changing the Contract

Change both repositories in the same piece of work, then load one real
datlog of each affected controller through the labTools import.

**In ExperimentalGUI**
- [ ] Every controller that writes the field (see [Fields](#fields)); for
      SpinalAdapt rows also `nirsEventName`, `nirsEvent` and
      `parseEventsFromSpeeds`.
- [ ] `utils.buildDatlogFrameTable` and `testBuildDatlogFrameTable.m`;
      `diagnostics/auditHreflexStimTiming.m` for `stim`/`diagnostics`.
- [ ] Profile generators, if a profile name or event becomes part of a
      parsed string (letters and digits only).
- [ ] This file, [DATA_OUTPUTS.md](DATA_OUTPUTS.md) for a name or folder
      change, and the datlog field list in [CLAUDE.md](CLAUDE.md).
- [ ] BrainWalk controllers (NAA, NB, HOG, ACD) change only after a
      BrainWalk plan gate
      ([studies/BrainWalk/README.md](studies/BrainWalk/README.md)).

**In labTools**
- [ ] `SyncDatalog` (forces columns, time base), `getTrialMetaData` and
      `autoRenameDatlog` (folder or file name).
- [ ] `getSpinalAdaptBoutSegments`, `splitSpinalAdaptBoutConds`,
      `TestSpinalAdaptBoutSegments`, `ValidateSpinalAdaptBoutSplitOnServer`
      (event strings); `SepCondsInExpByAudioCue` for legacy studies.
- [ ] `getEvents` and `computePercParameters` (perceptual fields).
- [ ] labTools' `FEATURES.md` (SpinalAdapt bout splitting) and
      `DATA_OUTPUTS.md`.
- [ ] Split SpinalAdapt files are never recomputed: re-split from
      `<ID>OriginalCondName*.mat`.
