# Cleanup Inventory (2026-12)

Single source of truth for scope, file tiers and rules in the 2026-12
cleanup milestones. Built in milestone M0 (2026-12-02) on branch
`cleanup/2026-12` from master `7d38294` (local tag
`cleanup-2026-12-base`). M0 made no code or doc edits. Later milestones
update it; see [Style batches](#style-batches) for what has been done.

Labels: **V** = verified from code or git; **U** = unverified.
Anchors are function or `%%` section names; line numbers in this file
are evidence at `7d38294` only and will drift.

## Contents

1. [Rules](#rules)
2. [Branch overlap](#branch-overlap)
3. [Branch doc deltas](#branch-doc-deltas)
4. [BrainWalk call graph](#brainwalk-call-graph)
5. [File tiers](#file-tiers)
6. [Contradictions](#contradictions)
7. [Save sites](#save-sites)
8. [labTools touchpoints](#labtools-touchpoints)
9. [Commented-code seeds](#commented-code-seeds)
10. [Dead-file seeds](#dead-file-seeds)
11. [Baseline checks](#baseline-checks)
12. [Style batches](#style-batches)
13. [Style residue](#style-residue)
14. [Removed history](#removed-history)
15. [Lab verification](#lab-verification)
16. [FUTURE candidates](#future-candidates)
17. [Open questions](#open-questions)

## Rules

```text
TIERS
- F Frozen: the BrainWalk call graph.
  Allowed: full-line comment edits, leading-indentation changes, trailing
  whitespace, blank lines. Nothing else. No in-line spacing, no line
  wraps, no literal rewrites, no renames. Over-long code lines are
  recorded, not fixed.
- D Deferred: touched by either active branch and not F.
  Code files: not edited before the merge.
  Markdown files: may be edited, but log the branch's delta.
- L Live: the data-collection path of C3/SpinalAdapt; shared
  controllers not in F; AdaptationGUI.m; HreflexMappingTool;
  HreflexStimArduino firmware.
  Allowed: doc blocks, comments, the W list. Anything else is
  proposal-only unless I approve the item at a plan gate.
- C Completed studies (NirsAutomaticityProtocol, Perceptual Adaptation,
  Weber Perception): doc blocks, comments, the W list. No compaction.
- O Other maintained code (+utils, HreflexMwaveMonitor, top-level
  helpers not in F or L): full treatment.
- X Excluded: archive/, controllers/Deprecated/, *.fig, binaries and
  assets. Inventory only; never edited.
- .ino files: comments and leading indentation only. Brace or layout
  changes are allowed only if arduino-cli is available AND the compiled
  output hash is unchanged.

W LIST (mechanical, behavior-preserving)
- Base-level de-indentation inside functions.
- Spaces around = and comparison operators, outside [] and {} only.
- 0.5, not .5.
- out = f(), not [out] = f().
- Wrap with ... at token boundaries, outside strings and brackets.
- nanX(x) becomes X(x, 'omitnan').
- [d filesep f] becomes fullfile(d, f), only when both operands are
  char.
- Rename i/j loop indices to ii/jj only if the new name is unused in the
  function AND the old name is not read after the loop. MATLAB keeps the
  loop variable after the loop ends.
- obj.name becomes obj.name() only when name is verifiably a method, not
  a property or field (a function-handle property would be invoked).

HAZARDS (all tiers)
- Inside [] or {}, never add or remove whitespace next to + - or '.
  Doing so changes the element count or starts a string.
- Never change spacing on command-syntax lines (hold on, format long).
- Never rename globals, files, GUIDE callbacks, datlog fields, audio-cue
  or event strings, saved-file fields or columns, or serial command
  bytes.
- Preserve each file's line endings (the repo is CRLF) and its encoding.
  A whole-file diff means line endings were changed.

COMMENTS
- Follow CLAUDE.md "Writing Comments".
- Keep WHY, NOTE and TODO comments, units, and commented-out code.
  Commented-out code is inventoried, not deleted.
- Cut history narratives that git log already holds.
- Keep one clause of history when it explains a constraint that would
  otherwise look arbitrary.

GIT
- One commit per milestone: "cleanup(<milestone>): <summary>".
- Separate style and documentation changes into distinct commits
  for each milestone.
- Never commit to master. Never push.
```

### Decisions recorded at the M0 plan gate (2026-12-02)

- **fix-vicon-probe-sdk-calls is treated as merged.** No file is D because
  of it; its stale `origin/` ref was pruned (it was already deleted on
  origin).
- **`AdaptationGUI.m` is L**, with a frozen BrainWalk interface (see
  [BrainWalk call graph](#brainwalk-call-graph)).
- **`PyAdaptationGUI/` is X** (whole folder) and is a dead-file seed.
- **`studies/C3/` code is C**: C3 data collection is complete.
- **Markdown tier rule:** every `.md` is O unless it is D (branch-touched)
  or X (under `archive/`). F/L/C restrictions are code rules.
- **SpinalAdapt `History-PilotStudy1/2`** scripts are historical pilot
  protocols, treated as C. **Superseded at the batch 6 plan gate
  (2026-12-03):** they are frozen archives of a previous protocol version;
  skip them entirely and never edit them. Their tier rows still read C.
- **Other experimenters' completed studies (batch 7 plan gate,
  2026-12-03):** `studies/NirsAutomaticityProtocol/`,
  `studies/Perceptual Adaptation/` and `studies/Weber Perception/` are
  completed, historical records that have not been approved for updating:
  skip them entirely and never edit them, including their `README.md`
  files in batch 8. Their tier rows still read C or O.
  **Amended at the batch 8 plan gate (2026-12-03):** by user instruction
  the three `README.md` files may be edited; the `.m` files stay skipped.
- **Line-endings hazard, clarified:** the index is LF for every text file
  (`.gitattributes`: `* text=auto`); the working tree is CRLF through
  `core.autocrlf=true`, except the 18 files listed under
  [Baseline checks](#baseline-checks). Because git normalizes on commit,
  an EOL change does **not** show up as a whole-file diff. Check
  `git ls-files --eol` before and after each milestone instead.

### Decisions recorded at the M2 plan gate (2026-12-03)

- **Scope:** all tier O files; tier L only for items approved one by one.
  No L proposal was approved, so they are FUTURE K-1 to K-4 (and M-10).
- **Commits:** one item group per commit, `cleanup(M2-<item>)`; the
  inventory update is a separate `doc(M2-inventory)` commit.
- **Helper rule:** a new helper needs 3 or more call sites, and this
  includes a new local function within one file.

## Branch overlap

Refs as of 2026-12-02 (`git fetch --prune origin`). Neither branch has a
local branch; only `origin/` refs.

| Branch | State | Commits vs master | Files (`git diff --name-only master...<branch>`) |
|---|---|---|---|
| `spinaladapt-v3-v4-protocols` | active, 1 commit `5e7a4ea` (2026-11-12, Chase Rock) on top of master `7d38294` | 0 behind, 1 ahead | `CLAUDE.md`; `EXPERIMENT_SETUP.md`; `controllers/NirsHreflexArduinoOpenLoopWithAudio.m`; `studies/SpinalAdapt/README.md`; new: `studies/SpinalAdapt/RunProtocol_SpinalAdaptBoutsV3.m`, `studies/SpinalAdapt/RunProtocol_SpinalAdaptBoutsV4.m`, `studies/SpinalAdapt/generateProfiles_SpinalAdaptBoutsV4.m` |
| `fix-vicon-probe-sdk-calls` | **merged** (squash, master `7d38294`, PR #16); deleted on origin; stale ref pruned in M0 | tip `252b8e4`; tree `97c948b` identical to master's tree | three-dot listed 16 files, all `HreflexMwaveMonitor/` (README, 11 `+hreflexMonitor/*.m`, 4 tests); two-dot `git diff master 252b8e4` is empty |

**Files touched by both branches:** none.

**D tier:** the 4 master files the spinaladapt branch touches. Its 3 new
`.m` files are not on master; they become **D on merge** (L once merged
and reviewed).

## Branch doc deltas

No `.md` file is touched by both branches. Because the 3 `.md` files below
are D (editable, delta logged), their spinaladapt-branch deltas are
recorded here so later doc edits can be reconciled at merge.

- **`CLAUDE.md`** (SpinalAdapt paragraph). Adds, after "Primary protocol",
  a paragraph naming the two 2026-11-09 variants:
  `RunProtocol_SpinalAdaptBoutsV3.m` (same bouts; 1 pre-adapt fast, 3
  pre-adapt slow, 3 adapt, 3 post-adapt trials) and
  `RunProtocol_SpinalAdaptBoutsV4.m` with
  `generateProfiles_SpinalAdaptBoutsV4.m` (slow/split bouts start tied-fast
  for one stride, then switch abruptly; profile files carry `V4`; the
  switch logs as a silent `ChangeSpeedToSlow`/`ChangeSpeedToSplit` row).
  Changes "stop" cue timing from "each bout's last step" to "each bout's
  penultimate step, about a stride before the belts stop".
- **`EXPERIMENT_SETUP.md`** (SpinalAdapt study section). Same "stop"
  change ("penultimate step, about one stride before the belts stop
  (revised 2026-11-12; it was the last step, which was heard as the
  belts stopped)"), the tied-fastest sentence re-wrapped, and a new
  paragraph describing Protocol Versions 3.0 and 4.0 with a link to the
  SpinalAdapt README.
- **`studies/SpinalAdapt/README.md`**. Adds a "Protocol Versions 3.0 and
  4.0 (added 2026-11-09)" block: a Current/V3.0/V4.0 condition-count
  table (13 / 11 / 11 conditions); V3.0 = fewer trials, reuses current
  profiles; V4.0 = 3-stride tied ramp to fast, 1 tied-fast stride, abrupt
  switch to tied-slow or split for 10 stimulated strides, 30-stride rest
  pad; `V4`-suffixed profile names; V4 fNIRS events (`AccRamp`, `Mid`,
  silent `ChangeSpeedToSlow`/`ChangeSpeedToSplit` with Oxysoft code `C`;
  the controller relabels a tied-and-moving `DccRamp2Split` as
  `ChangeSpeedToSplit`) and a lab check before the first V4 visit.
  Rewrites the "stop" bullet to the penultimate step (`max` of the two
  step counters), with history and a lab check. Adds 3 rows to the file
  table (V3/V4 runners, V4 generator).

### Batch 8 edits to the D files

A trial merge of `5e7a4ea` into the batch 8 tree is clean. The branch's
line ranges and its "stop" cue sentences were not edited.

- **`CLAUDE.md`:** profile vector shape; Processing Pipeline (DataStream
  SDK calls, event detection, no controller-side archiving); the
  `audioCues` subfields labTools reads; C3 and SpinalAdapt status
  sentences; labTools' `GetInfoGUI.m`.
- **`EXPERIMENT_SETUP.md`:** study status rows; BrainWalk Stability Notice
  (4 controllers); controller reference and slot descriptions; protocol
  guide (m/s, run-time loading, script steps); dependency tables and
  toolbox notes; Arduino section; Oxysoft procedure restructured.
- **`studies/SpinalAdapt/README.md`:** status; gate-send and date/time
  history condensed; "after 2026-09-29" wording; line-number references;
  untracked bench log; M-wave monitor live-run status.

At the merge, update the status sentences ("the protocol design is still
being refined") for the V3/V4 protocols (FUTURE W-2).

## BrainWalk call graph

**Dispatch (V).** `studies/BrainWalk/BrainWalkProtocol.m` drives the GUI
for every trial: `handles.popupmenu2.set('Value',N)` →
`manualLoadProfile([],[],handles,profilename)` →
`AdaptationGUI('Execute_button_Callback',handles.Execute_button,[],handles)`.
`AdaptationGUI.m` › `Execute_button_Callback` converts profiles with
`round(velL*1000)` and branches on `switch(selection)`.

| Slot | Controller (`AdaptationGUI.fig` label) | BrainWalkProtocol section |
|---|---|---|
| 8 | `HreflexOGWithAudio(…, strcmp(audioFbBtn,'Yes'), false)` ("Overground audio speed feedback"); `hreflex_present = false`, so the Arduino `serial('COM4')` block is skipped | Visit2 (Pre), `case {1,8,9}` |
| 10 | `NirsAutomaticityAssessment` | "Now run DT" (Visit4) |
| 11 | `controlSpeedWithSteps_edit1_AudioCountDown` | every treadmill trial (Visit2–4, TrailRun) |
| 13 | `OGNBackTask` | "Now run optional DT for N-back" (Visit5); its comment wrongly says `%AutomaticityAssessmentProtocol` |

**Doc reconciliation (V).** The code reaches all **4** controllers.
CLAUDE.md, CONTRIBUTING.md and `studies/BrainWalk/README.md` are right;
EXPERIMENT_SETUP.md "BrainWalk — Stability Notice" (2 controllers) was
wrong (fixed in M1 batch 8).

**Edges (V).**

| Repo file | Reached from | Via |
|---|---|---|
| `AdaptationGUI.m` | `BrainWalkProtocol.m`; all 4 controllers (`guidata(AdaptationGUI)`) | direct call; `str2func` GUIDE dispatch |
| `manualLoadProfile.m` | `BrainWalkProtocol.m` | direct |
| `studies/BrainWalk/transferDataAndSaveC3D_BrainWalk.m` | `BrainWalkProtocol.m` (end) | direct, no arguments |
| `+utils/transferDataSess.m` | `transferDataAndSaveC3D_BrainWalk` | `utils.transferDataSess` |
| `+utils/transferData.m` | `transferDataSess`; itself (recursive) | `utils.transferData` |
| `controllers/HreflexOGWithAudio.m` | `Execute_button_Callback` | slot 8 |
| `controllers/NirsAutomaticityAssessment.m` | `Execute_button_Callback` | slot 10 |
| `controllers/controlSpeedWithSteps_edit1_AudioCountDown.m` | `Execute_button_Callback` | slot 11 (file declares `function controlSpeedWithSteps_edit1`) |
| `controllers/OGNBackTask.m` | `Execute_button_Callback` | slot 13 |
| `smoothStop.m` | slot-11 controller, closing routine | direct (GUI stop checkboxes) |
| `controllers/nirsEvent.m` | `NirsAutomaticityAssessment`, `OGNBackTask` | direct |
| `controllers/generateNirsRestEventString.m` | `NirsAutomaticityAssessment` | direct |
| `controllers/generateNbackRestEventString.m` | `OGNBackTask` | direct |
| `studies/BrainWalk/ISIRandMethod.m` | `OGNBackTask`; `GenerateNBackSequence*` | enumeration class |
| `studies/BrainWalk/NBackHelper.m` | `GenerateNBackSequence*` (offline) | static methods |
| other `studies/BrainWalk/**/*.m` (`DataSheetPageToPrint`, `GenerateAlphabetDTOrder_BrainWalk`, `GenerateNBackCondOrders`, `GenerateNBackSequence`, `GenerateNBackSequence_3back`, `History/*`) | call-graph roots, run by hand | — |

**Not reached by BrainWalk (V):** `FindKinHS`, `FindKinTO`,
`parseEventsFromSpeeds`, `parseStimEcho`, `diagnostics/*`,
`utils.buildDatlogFrameTable`, `utils.extractSpeedsNMWT`.

**F set: 22 files** (all tier-F rows in [File tiers](#file-tiers)).

**Frozen interface inside L `AdaptationGUI.m`.** BrainWalk depends on:
the `Execute_button_Callback(hObject, eventdata, handles)` signature; the
`popupmenu2` slot numbers 8/10/11/13 and their order in the `.fig`; the
`handles` fields `popupmenu2` and `Execute_button`; the case 8/10/11/13
call lines (arguments and order); the `round(velL*1000)` conversion;
`manualLoadProfile`'s signature; and the globals the cases read
(`numAudioCountDown`, `profilename`). None of these change without a
BrainWalk plan gate.

**External dependencies (not in repo; V):** `getPayload`,
`sendTreadmillPacket`, `readTreadmillPacket`, `openTreadmillComm`,
`closeTreadmillComm` (lab-PC treadmill layer; `archive/getPayload_wda.m`
declares `getPayload` but is not resolvable by that name);
`closeNexusIface`; `ViconDataStreamSDK_DotNET.dll`; Oxysoft COM
(`actxserver('OxySoft.OxyApplication')`); labTools
`dataMotion.processAndFillMarkerGapsSession` /
`dataMotion.exportSessionToC3D`.

**Assets loaded by bare name (V; lab-PC path U):** mp3 cues in
`controllers/AudioInstructionsMP3/`; `assets/click.mat` and three
`assets/*.mp3` (`AdaptationGUI_OpeningFcn`, relative to the current
folder); `studies/BrainWalk/BrainWalk-n-back-stimulus/`
`n-back-condOrder-sameWithinAllRep2_OrderedAcrossTrial32100123.mat` and
`uniform-{walk,stand}{0..3}-backSequences.mat` (`OGNBackTask`);
`BrainWalk_AlphabetDT_ParticipantOrders.mat` (`DataSheetPageToPrint`).
Not in repo: `profiles\BrainWalk\…`, `calibrations\lastCalibration.mat`,
`W:\BrainWalk\Data\…`.

## File tiers

Every `git ls-files` entry at `7d38294` (2478 rows), one tier each. This
file (`CLEANUP_INVENTORY.md`) is not in that listing and is not a row.

| Tier | Count |
|---|---|
| F | 22 |
| D | 4 |
| L | 19 |
| C | 26 |
| O | 47 |
| X | 2360 |
| **Total** | **2478** |

Per folder (`studies/*` and `controllers/*` split one level deeper):

| Folder | F | D | L | C | O | X |
|---|---|---|---|---|---|---|
| (root) | 2 | 2 | 2 | | 8 | 1 |
| `+utils` | 2 | | 1 | | 1 | |
| `HreflexMappingTool` | | | 1 | | 1 | |
| `HreflexMwaveMonitor` | | | | | 25 | |
| `HreflexStimArduino` | | | 1 | | 2 | 6 |
| `PyAdaptationGUI` | | | | | | 2155 |
| `archive` | | | | | | 19 |
| `assets` | | | | | | 4 |
| `controllers` (files) | 7 | 1 | 9 | | 2 | 1 |
| `controllers/AudioInstructionsMP3` | | | | | | 64 |
| `controllers/Deprecated` | | | | | | 31 |
| `diagnostics` | | | | | 2 | |
| `studies` (files) | | | | | 1 | |
| `studies/BrainWalk` | 11 | | | | 1 | 79 |
| `studies/C3` | | | | 5 | 1 | |
| `studies/NirsAutomaticityProtocol` | | | | 8 | 1 | |
| `studies/Perceptual Adaptation` | | | | 1 | 1 | |
| `studies/SpinalAdapt` | | 1 | 5 | 4 | | |
| `studies/Weber Perception` | | | | 8 | 1 | |

Branch-new files (not rows): `studies/SpinalAdapt/RunProtocol_SpinalAdaptBoutsV3.m`,
`RunProtocol_SpinalAdaptBoutsV4.m`, `generateProfiles_SpinalAdaptBoutsV4.m`
— D on merge.

| path | tier | reason |
|---|---|---|
| `+utils/buildDatlogFrameTable.m` | O | other maintained code |
| `+utils/extractSpeedsNMWT.m` | L | 6MWT speed for C3/SpinalAdapt protocols |
| `+utils/transferData.m` | F | called via transferDataAndSaveC3D_BrainWalk |
| `+utils/transferDataSess.m` | F | called via transferDataAndSaveC3D_BrainWalk |
| `.claudeignore` | O | repo config |
| `.gitattributes` | O | repo config |
| `.gitignore` | O | repo config |
| `AdaptationGUI.fig` | X | *.fig |
| `AdaptationGUI.m` | L | listed L; BrainWalk interface frozen (Execute_button_Callback, slots 8/10/11/13) |
| `CLAUDE.md` | D | touched by spinaladapt-v3-v4-protocols (markdown: edit allowed, log delta) |
| `CONTRIBUTING.md` | O | documentation (markdown rule: O unless D or X) |
| `EXPERIMENT_SETUP.md` | D | touched by spinaladapt-v3-v4-protocols (markdown: edit allowed, log delta) |
| `FindKinHS.m` | O | other maintained code |
| `FindKinTO.m` | O | other maintained code |
| `HreflexMappingTool/HreflexMappingTool.m` | L | HreflexMappingTool |
| `HreflexMappingTool/README.md` | O | documentation (markdown rule: O unless D or X) |
| `HreflexMwaveMonitor/+hreflexMonitor/assembleLiveChunk.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/computeMwaveAlert.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/computeMwaveTolerance.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/createMonitorFigure.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/detectStimArtifactOnline.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/generateSyntheticHreflexTrial.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/hreflexSourceDataStream.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/hreflexSourceReplayC3D.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/mapHreflexAnalogChannels.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/probeViconDataStreamDevices.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/promptHreflexBaseline.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/promptHreflexMuscle.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/runHreflexMwaveMonitor.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/runHreflexMwaveMonitorLive.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/stepHreflexMonitor.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/trimMonitorBuffers.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/+hreflexMonitor/updateMonitorFigure.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/README.md` | O | documentation (markdown rule: O unless D or X) |
| `HreflexMwaveMonitor/testAssembleLiveChunk.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/testComputeMwaveAlert.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/testComputeMwaveTolerance.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/testDetectStimArtifactOnline.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/testHreflexMwaveMonitorReplay.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/testMapHreflexAnalogChannels.m` | O | HreflexMwaveMonitor |
| `HreflexMwaveMonitor/testRunHreflexMwaveMonitorLive.m` | O | HreflexMwaveMonitor |
| `HreflexStimArduino/Dual_Stim_Matlab/Dual_Stim_Matlab.ino` | X | frozen fallback firmware for the deprecated controller (CLAUDE.md timing contract) |
| `HreflexStimArduino/LogForcesArduinoSerial.m` | O | other maintained code |
| `HreflexStimArduino/README.md` | O | documentation (markdown rule: O unless D or X) |
| `HreflexStimArduino/deprecated/Dual_Stims.ino` | X | deprecated firmware |
| `HreflexStimArduino/deprecated/Dual_Stims2.ino` | X | deprecated firmware |
| `HreflexStimArduino/deprecated/Dual_Stims_GaitEventDetection.ino` | X | deprecated firmware |
| `HreflexStimArduino/deprecated/Dual_Stims_OmarWorking.ino` | X | deprecated firmware |
| `HreflexStimArduino/deprecated/Working_triggerStimWithGaitStateMachine/Working_triggerStimWithGaitStateMachine.ino` | X | deprecated firmware |
| `HreflexStimArduino/triggerStimWithGaitStateMachine_SpeedIndependent/triggerStimWithGaitStateMachine_SpeedIndependent.ino` | L | active H-reflex firmware (.ino rule) |
| `PyAdaptationGUI/BertecComm.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/BertecComm.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/Controllers/KeyboardLoop.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/Controllers/KeyboardLoop.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/Controllers/OpenLoop.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/Controllers/OpenLoop.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/DataFiles20_Sep_2016_13_15_50_Nimbus_1_150st_OpenLoop_P.mat` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/KeyHook.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/KeyHook.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/NexusClient.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/NexusClient.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/ParseRoot.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/ParseRoot.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/PyAdaptationGUI.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/SaveThread.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/SaveThread.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/StrideCounter.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/StrideCounter.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/PyAdaptVicon2Python.exe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/PyAdaptVicon2Python.pdb` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/ViconDataStreamSDK_CPP.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/ViconDataStreamSDK_CPP.lib` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/boost_chrono-vc110-mt-1_55.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/boost_chrono-vc110-mt-1_55.pdb` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/boost_python-vc110-mt-1_55.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/boost_python-vc110-mt-1_55.pdb` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/boost_system-vc110-mt-1_55.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/boost_system-vc110-mt-1_55.pdb` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/boost_thread-vc110-mt-1_55.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/V2PMainPC/Release/boost_thread-vc110-mt-1_55.pdb` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/BaseHTTPServer.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/BertecComm.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ConfigParser.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/Dialog.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/FileDialog.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/FixTk.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/KeyHook.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/NexusClient.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ParseRoot.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/Queue.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/SaveThread.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/SocketServer.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/StrideCounter.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/StringIO.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/Tkconstants.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/Tkinter.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/UserDict.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_LWPCookieJar.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_MozillaCookieJar.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/__future__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_abcoll.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_ctypes.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_hashlib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_osx_support.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_socket.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_ssl.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_strptime.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_threading_local.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_tkinter.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_weakrefset.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/_win32sysloader.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/abc.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ast.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/atexit.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/base64.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/bdb.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/bisect.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/bz2.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/calendar.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/cmd.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/codecs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/collections.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/commands.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/commctrl.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/ast.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/consts.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/future.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/misc.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/pyassem.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/pycodegen.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/symbols.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/syntax.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/transformer.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/compiler/visitor.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/contextlib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/cookielib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/copy.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/copy_reg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/csv.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ctypes/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ctypes/_endian.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ctypes/macholib/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ctypes/macholib/dyld.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ctypes/macholib/dylib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ctypes/macholib/framework.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ctypes/util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ctypes/wintypes.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/curses/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/curses/has_key.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/curses/wrapper.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dateutil/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dateutil/easter.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dateutil/parser.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dateutil/relativedelta.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dateutil/rrule.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dateutil/tz.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dateutil/tzwin.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dateutil/zoneinfo/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/decimal.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/difflib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dis.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/archive_util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/ccompiler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/cmd.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/bdist.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/bdist_rpm.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/build.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/build_clib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/build_ext.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/build_py.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/build_scripts.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/config.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/install.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/install_data.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/install_headers.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/install_scripts.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/command/sdist.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/config.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/core.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/cygwinccompiler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/debug.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/dep_util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/dir_util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/dist.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/errors.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/extension.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/fancy_getopt.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/file_util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/filelist.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/log.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/msvc9compiler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/msvccompiler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/spawn.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/sysconfig.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/text_file.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/unixccompiler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/version.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/distutils/versionpredicate.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/doctest.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dummy_thread.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/dummy_threading.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/_parseaddr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/base64mime.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/charset.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/encoders.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/errors.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/feedparser.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/generator.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/header.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/iterators.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/message.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/mime/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/parser.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/quoprimime.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/email/utils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/aliases.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/ascii.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/base64_codec.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/big5.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/big5hkscs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/bz2_codec.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/charmap.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp037.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1006.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1026.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1140.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1250.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1251.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1252.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1253.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1254.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1255.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1256.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1257.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp1258.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp424.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp437.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp500.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp720.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp737.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp775.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp850.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp852.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp855.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp856.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp857.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp858.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp860.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp861.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp862.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp863.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp864.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp865.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp866.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp869.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp874.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp875.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp932.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp949.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/cp950.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/euc_jis_2004.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/euc_jisx0213.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/euc_jp.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/euc_kr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/gb18030.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/gb2312.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/gbk.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/hex_codec.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/hp_roman8.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/hz.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/idna.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso2022_jp.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso2022_jp_1.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso2022_jp_2.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso2022_jp_2004.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso2022_jp_3.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso2022_jp_ext.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso2022_kr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_1.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_10.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_11.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_13.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_14.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_15.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_16.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_2.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_3.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_4.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_5.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_6.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_7.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_8.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/iso8859_9.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/johab.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/koi8_r.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/koi8_u.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/latin_1.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_arabic.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_centeuro.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_croatian.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_cyrillic.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_farsi.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_greek.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_iceland.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_latin2.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_roman.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_romanian.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mac_turkish.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/mbcs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/palmos.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/ptcp154.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/punycode.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/quopri_codec.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/raw_unicode_escape.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/rot_13.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/shift_jis.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/shift_jis_2004.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/shift_jisx0213.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/string_escape.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/tis_620.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/undefined.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/unicode_escape.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/unicode_internal.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/utf_16.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/utf_16_be.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/utf_16_le.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/utf_32.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/utf_32_be.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/utf_32_le.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/utf_7.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/utf_8.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/utf_8_sig.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/uu_codec.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/encodings/zlib_codec.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/fileinput.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/fnmatch.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/formatter.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/fractions.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ftplib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/functools.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/genericpath.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/getopt.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/getpass.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/gettext.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/glob.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/gzip.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/hashlib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/heapq.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/httplib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/importlib/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/inspect.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/io.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/json/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/json/decoder.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/json/encoder.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/json/scanner.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/keyword.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/linecache.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/locale.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/logging/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/_cm.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/_cntr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/_image.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/_mathtext_data.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/_path.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/_png.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/_pylab_helpers.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/_qhull.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/_tri.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/_windowing.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/afm.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/artist.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/axes/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/axes/_axes.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/axes/_base.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/axes/_subplots.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/axis.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backend_bases.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/_backend_agg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/_tkagg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/backend_agg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/backend_mixed.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/backend_nbagg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/backend_pdf.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/backend_svg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/backend_tkagg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/backend_webagg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/backend_webagg_core.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/tkagg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/backends/windowing.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/bezier.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/blocking_input.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/cbook.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/cm.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/collections.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/colorbar.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/colors.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/compat/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/compat/subprocess.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/container.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/contour.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/dates.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/docstring.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/dviread.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/figure.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/finance.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/font_manager.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/fontconfig_pattern.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/ft2font.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/gridspec.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/hatch.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/image.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/legend.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/legend_handler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/lines.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/markers.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/mathtext.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/mlab.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/offsetbox.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/patches.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/path.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/patheffects.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/projections/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/projections/geo.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/projections/polar.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/pylab.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/pyplot.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/quiver.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/rcsetup.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/scale.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/spines.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/stackplot.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/streamplot.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/style/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/style/core.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/table.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/testing/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/testing/noseclasses.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/texmanager.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/text.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/textpath.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/ticker.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tight_bbox.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tight_layout.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/transforms.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tri/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tri/triangulation.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tri/tricontour.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tri/trifinder.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tri/triinterpolate.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tri/tripcolor.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tri/triplot.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tri/trirefine.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/tri/tritools.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/ttconv.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/type1font.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/units.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/matplotlib/widgets.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/mimetools.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/mimetypes.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/mtTkinter.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/netbios.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ntpath.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/nturl2path.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numbers.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/__config__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/_import_tools.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/add_newdocs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/compat/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/compat/_inspect.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/compat/py3k.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/_dotblas.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/_dummy.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/_internal.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/_methods.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/arrayprint.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/cversions.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/defchararray.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/fromnumeric.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/function_base.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/generate_numpy_api.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/getlimits.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/info.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/machar.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/memmap.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/multiarray.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/multiarray_tests.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/numeric.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/numerictypes.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/operand_flag_tests.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/records.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/scalarmath.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/setup.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/setup_common.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/shape_base.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/struct_ufunc_test.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/test_rational.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/umath.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/core/umath_tests.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/ctypeslib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/__config__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/__version__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/ccompiler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/autodist.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/bdist_rpm.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/build.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/build_clib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/build_ext.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/build_py.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/build_scripts.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/build_src.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/config.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/config_compiler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/develop.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/egg_info.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/install.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/install_clib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/install_data.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/install_headers.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/command/sdist.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/compat.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/conv_template.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/core.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/cpuinfo.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/environment.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/exec_command.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/extension.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/fcompiler/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/from_template.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/info.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/lib2def.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/log.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/mingw32ccompiler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/misc_util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/npy_pkg_config.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/numpy_distribution.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/system_info.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/distutils/unixccompiler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/dual.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/__version__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/auxfuncs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/capi_maps.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/cb_rules.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/cfuncs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/common_rules.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/crackfortran.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/diagnose.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/f2py2e.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/f2py_testing.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/f90mod_rules.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/func2subr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/info.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/rules.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/f2py/use_rules.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/fft/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/fft/fftpack.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/fft/fftpack_lite.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/fft/helper.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/fft/info.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/_compiled_base.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/_datasource.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/_iotools.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/_version.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/arraypad.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/arraysetops.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/arrayterator.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/financial.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/format.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/function_base.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/index_tricks.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/info.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/nanfunctions.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/npyio.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/polynomial.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/recfunctions.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/scimath.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/setup.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/shape_base.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/stride_tricks.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/twodim_base.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/type_check.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/ufunclike.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/user_array.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/lib/utils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/linalg/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/linalg/_umath_linalg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/linalg/info.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/linalg/lapack_lite.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/linalg/linalg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/ma/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/ma/core.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/ma/extras.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/ma/mrecords.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/matrixlib/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/matrixlib/defmatrix.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/matrixlib/setup.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/polynomial/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/polynomial/_polybase.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/polynomial/chebyshev.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/polynomial/hermite.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/polynomial/hermite_e.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/polynomial/laguerre.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/polynomial/legendre.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/polynomial/polynomial.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/polynomial/polyutils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/random/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/random/info.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/random/mtrand.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/testing/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/testing/decorators.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/testing/noseclasses.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/testing/nosetester.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/testing/utils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/numpy/version.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/opcode.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/optparse.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/os.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/os2emxpath.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pdb.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pickle.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pkg_resources/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pkg_resources/extern/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pkgutil.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/platform.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/plistlib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/posixpath.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pprint.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pyHook/HookManager.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pyHook/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pyHook/_cpyHook.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pyHook/cpyHook.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/py_compile.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pydoc.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pydoc_data/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pydoc_data/topics.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pyexpat.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pyparsing.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pythoncom.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pywin/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pywin/dialogs/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pywin/dialogs/list.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pywin/dialogs/status.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pywin/mfc/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pywin/mfc/dialog.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pywin/mfc/object.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pywin/mfc/thread.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pywin/mfc/window.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/pywintypes.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/quopri.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/random.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/re.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/repr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/rfc822.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/__config__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/_build_utils/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/_build_utils/_fortran.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/integrate/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/integrate/_dop.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/integrate/_ode.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/integrate/_odepack.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/integrate/_quadpack.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/integrate/lsoda.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/integrate/odepack.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/integrate/quadpack.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/integrate/quadrature.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/integrate/vode.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/_fortran.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/harwell_boeing/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/harwell_boeing/_fortran_format_parser.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/harwell_boeing/hb.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/idl.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/matlab/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/matlab/byteordercodes.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/matlab/mio.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/matlab/mio4.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/matlab/mio5.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/matlab/mio5_params.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/matlab/mio5_utils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/matlab/mio_utils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/matlab/miobase.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/matlab/streams.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/mmio.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/io/netcdf.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/lib/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/lib/_numpy_compat.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/lib/_util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/lib/_version.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/lib/decorator.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/lib/six.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_cblas.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_clapack.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_decomp_polar.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_decomp_qz.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_expm_frechet.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_fblas.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_flapack.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_flinalg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_matfuncs_inv_ssq.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_matfuncs_sqrtm.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_procrustes.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/_solvers.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/basic.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/blas.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/decomp.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/decomp_cholesky.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/decomp_lu.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/decomp_qr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/decomp_schur.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/decomp_svd.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/flinalg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/lapack.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/linalg_version.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/matfuncs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/misc.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/linalg/special_matrices.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/misc/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/misc/common.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/misc/doccer.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/misc/pilutil.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/_csparsetools.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/_sparsetools.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/base.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/bsr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/compressed.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/construct.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/coo.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csc.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csgraph/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csgraph/_components.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csgraph/_laplacian.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csgraph/_min_spanning_tree.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csgraph/_reordering.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csgraph/_shortest_path.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csgraph/_tools.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csgraph/_traversal.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csgraph/_validation.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/csr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/data.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/dia.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/dok.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/extract.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/lil.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/_expm_multiply.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/_onenormest.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/dsolve/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/dsolve/_add_newdocs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/dsolve/_superlu.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/dsolve/linsolve.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/dsolve/setup.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/eigen/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/eigen/arpack/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/eigen/arpack/_arpack.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/eigen/arpack/arpack.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/eigen/arpack/setup.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/eigen/lobpcg/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/eigen/lobpcg/lobpcg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/eigen/lobpcg/setup.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/eigen/setup.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/interface.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/isolve/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/isolve/_iterative.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/isolve/iterative.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/isolve/lgmres.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/isolve/lsmr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/isolve/lsqr.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/isolve/minres.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/isolve/setup.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/isolve/utils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/linalg/matfuncs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/spfuncs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/sparse/sputils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/special/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/special/_ellip_harm.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/special/_ellip_harm_2.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/special/_ufuncs.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/special/_ufuncs_cxx.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/special/basic.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/special/lambertw.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/special/orthogonal.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/special/specfun.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/special/spfun_stats.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/scipy/version.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/select.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/serial/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/serial/serialcli.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/serial/serialjava.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/serial/serialposix.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/serial/serialutil.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/serial/serialwin32.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/serial/win32.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/sets.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/archive_util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/command/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/command/bdist_egg.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/command/bdist_rpm.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/command/develop.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/command/easy_install.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/command/egg_info.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/command/install.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/command/install_scripts.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/command/sdist.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/command/setopt.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/depends.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/dist.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/extension.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/extern/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/msvc.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/package_index.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/py26compat.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/py27compat.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/py31compat.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/sandbox.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/ssl_support.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/unicode_utils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/utils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/version.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/setuptools/windows_support.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/shlex.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/shutil.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/site.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/six.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/socket.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/sre.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/sre_compile.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/sre_constants.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/sre_parse.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/ssl.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/stat.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/string.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/stringprep.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/struct.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/subprocess.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/symbol.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/symtable.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/sysconfig.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/tarfile.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/tempfile.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/textwrap.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/threading.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/tkCommonDialog.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/tkFileDialog.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/tkMessageBox.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/token.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/tokenize.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/traceback.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/tty.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/types.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/unicodedata.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/unittest/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/unittest/case.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/unittest/loader.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/unittest/main.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/unittest/result.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/unittest/runner.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/unittest/signals.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/unittest/suite.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/unittest/util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/urllib.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/urllib2.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/urlparse.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/uu.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/uuid.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/warnings.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/weakref.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/webbrowser.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32api.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32com/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32com/client/CLSIDToClass.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32com/client/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32com/client/build.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32com/client/dynamic.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32com/client/gencache.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32com/client/genpy.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32com/client/makepy.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32com/client/selecttlb.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32com/client/util.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32con.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32pdh.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32pipe.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32ui.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/win32wnet.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/winerror.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/xml/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/xml/parsers/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/xml/parsers/expat.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/xml/sax/__init__.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/xml/sax/_exceptions.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/xml/sax/expatreader.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/xml/sax/handler.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/xml/sax/saxutils.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/xml/sax/xmlreader.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/collect-2.7/zipfile.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/_ctypes.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/_hashlib.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/_socket.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/_ssl.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/_tkinter.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/_win32sysloader.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/bz2.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib._cntr.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib._image.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib._path.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib._png.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib._qhull.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib._tri.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib._windowing.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib.backends._backend_agg.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib.backends._tkagg.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib.ft2font.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/matplotlib.ttconv.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.core._dotblas.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.core._dummy.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.core.multiarray.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.core.multiarray_tests.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.core.operand_flag_tests.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.core.scalarmath.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.core.struct_ufunc_test.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.core.test_rational.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.core.umath.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.core.umath_tests.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.fft.fftpack_lite.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.lib._compiled_base.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.linalg._umath_linalg.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.linalg.lapack_lite.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/numpy.random.mtrand.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/pyHook._cpyHook.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/pyexpat.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.integrate._dop.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.integrate._odepack.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.integrate._quadpack.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.integrate.lsoda.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.integrate.vode.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.io.matlab.mio5_utils.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.io.matlab.mio_utils.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.io.matlab.streams.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.linalg._cblas.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.linalg._clapack.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.linalg._fblas.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.linalg._flapack.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.linalg._flinalg.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.sparse._csparsetools.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.sparse._sparsetools.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.sparse.csgraph._min_spanning_tree.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.sparse.csgraph._reordering.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.sparse.csgraph._shortest_path.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.sparse.csgraph._tools.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.sparse.csgraph._traversal.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.sparse.linalg.dsolve._superlu.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.sparse.linalg.eigen.arpack._arpack.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.sparse.linalg.isolve._iterative.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.special._ellip_harm_2.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.special._ufuncs.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.special._ufuncs_cxx.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/scipy.special.specfun.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/select.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/unicodedata.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/win32api.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/win32pdh.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/win32pipe.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/win32ui.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/build/bdist.win32/winexe/temp/win32wnet.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/API-MS-Win-Core-LocalRegistry-L1-1-0.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/MPR.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/PyAdaptationGUI.exe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/_ctypes.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/_hashlib.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/_socket.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/_ssl.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/_tkinter.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/_win32sysloader.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/bz2.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/library.zip` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib._cntr.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib._image.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib._path.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib._png.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib._qhull.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib._tri.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib._windowing.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib.backends._backend_agg.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib.backends._tkagg.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib.ft2font.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/matplotlib.ttconv.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/cmex10.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/cmmi10.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/cmr10.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/cmsy10.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/cmtt10.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pagd8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pagdo8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pagk8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pagko8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pbkd8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pbkdi8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pbkl8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pbkli8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pcrb8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pcrbo8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pcrr8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pcrro8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/phvb8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/phvb8an.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/phvbo8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/phvbo8an.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/phvl8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/phvlo8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/phvr8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/phvr8an.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/phvro8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/phvro8an.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pncb8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pncbi8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pncr8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pncri8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pplb8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pplbi8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pplr8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pplri8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/psyr.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/ptmb8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/ptmbi8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/ptmr8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/ptmri8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/putb8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/putbi8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/putr8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/putri8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pzcmi8a.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/afm/pzdr.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Courier-Bold.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Courier-BoldOblique.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Courier-Oblique.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Courier.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Helvetica-Bold.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Helvetica-BoldOblique.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Helvetica-Oblique.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Helvetica.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Symbol.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Times-Bold.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Times-BoldItalic.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Times-Italic.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/Times-Roman.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/ZapfDingbats.afm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/pdfcorefonts/readme.txt` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/COPYRIGHT.TXT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/LICENSE_STIX` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/README.TXT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/RELEASENOTES.TXT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXGeneral.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXGeneralBol.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXGeneralBolIta.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXGeneralItalic.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXNonUni.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXNonUniBol.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXNonUniBolIta.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXNonUniIta.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXSizFiveSymReg.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXSizFourSymBol.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXSizFourSymReg.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXSizOneSymBol.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXSizOneSymReg.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXSizThreeSymBol.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXSizThreeSymReg.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXSizTwoSymBol.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/STIXSizTwoSymReg.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/Vera.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/VeraBI.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/VeraBd.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/VeraIt.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/VeraMoBI.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/VeraMoBd.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/VeraMoIt.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/VeraMono.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/VeraSe.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/VeraSeBd.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/cmb10.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/cmex10.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/cmmi10.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/cmr10.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/cmss10.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/cmsy10.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/fonts/ttf/cmtt10.ttf` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/back.png` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/back.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/back.svg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/back.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/filesave.png` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/filesave.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/filesave.svg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/filesave.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/forward.png` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/forward.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/forward.svg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/forward.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/hand.png` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/hand.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/hand.svg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/hand.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/home.png` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/home.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/home.svg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/home.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/matplotlib.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/matplotlib.png` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/matplotlib.svg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/move.png` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/move.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/move.svg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/move.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/qt4_editor_options.png` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/qt4_editor_options.svg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_close.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_close.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_down.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_down.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_left.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_left.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_refresh.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_refresh.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_right.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_right.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_save_as.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_save_as.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_up.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_up.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_zoom-in.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_zoom-in.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_zoom-out.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/stock_zoom-out.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/subplots.png` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/subplots.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/subplots.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/zoom_to_rect.png` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/zoom_to_rect.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/zoom_to_rect.svg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/images/zoom_to_rect.xpm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/lineprops.glade` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/matplotlibrc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/stylelib/bmh.mplstyle` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/stylelib/dark_background.mplstyle` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/stylelib/fivethirtyeight.mplstyle` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/stylelib/ggplot.mplstyle` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/mpl-data/stylelib/grayscale.mplstyle` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.core._dotblas.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.core._dummy.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.core.multiarray.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.core.multiarray_tests.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.core.operand_flag_tests.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.core.scalarmath.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.core.struct_ufunc_test.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.core.test_rational.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.core.umath.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.core.umath_tests.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.fft.fftpack_lite.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.lib._compiled_base.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.linalg._umath_linalg.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.linalg.lapack_lite.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/numpy.random.mtrand.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/pyHook._cpyHook.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/pyexpat.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/python27.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/pythoncom27.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/pywintypes27.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.integrate._dop.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.integrate._odepack.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.integrate._quadpack.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.integrate.lsoda.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.integrate.vode.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.io.matlab.mio5_utils.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.io.matlab.mio_utils.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.io.matlab.streams.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.linalg._cblas.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.linalg._clapack.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.linalg._fblas.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.linalg._flapack.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.linalg._flinalg.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.sparse._csparsetools.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.sparse._sparsetools.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.sparse.csgraph._min_spanning_tree.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.sparse.csgraph._reordering.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.sparse.csgraph._shortest_path.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.sparse.csgraph._tools.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.sparse.csgraph._traversal.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.sparse.linalg.dsolve._superlu.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.sparse.linalg.eigen.arpack._arpack.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.sparse.linalg.isolve._iterative.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.special._ellip_harm_2.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.special._ufuncs.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.special._ufuncs_cxx.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/scipy.special.specfun.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/select.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/auto.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/clock.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/ascii.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/big5.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp1250.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp1251.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp1252.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp1253.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp1254.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp1255.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp1256.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp1257.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp1258.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp437.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp737.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp775.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp850.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp852.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp855.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp857.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp860.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp861.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp862.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp863.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp864.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp865.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp866.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp869.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp874.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp932.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp936.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp949.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/cp950.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/dingbats.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/ebcdic.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/euc-cn.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/euc-jp.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/euc-kr.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/gb12345.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/gb1988.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/gb2312-raw.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/gb2312.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso2022-jp.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso2022-kr.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso2022.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-1.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-10.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-13.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-14.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-15.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-16.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-2.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-3.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-4.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-5.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-6.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-7.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-8.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/iso8859-9.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/jis0201.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/jis0208.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/jis0212.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/koi8-r.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/koi8-u.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/ksc5601.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macCentEuro.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macCroatian.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macCyrillic.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macDingbats.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macGreek.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macIceland.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macJapan.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macRoman.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macRomania.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macThai.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macTurkish.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/macUkraine.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/shiftjis.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/symbol.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/encoding/tis-620.enc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/history.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/http1.0/http.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/http1.0/pkgIndex.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/init.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/af.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/af_za.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ar.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ar_in.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ar_jo.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ar_lb.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ar_sy.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/be.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/bg.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/bn.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/bn_in.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ca.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/cs.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/da.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/de.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/de_at.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/de_be.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/el.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_au.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_be.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_bw.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_ca.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_gb.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_hk.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_ie.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_in.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_nz.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_ph.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_sg.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_za.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/en_zw.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/eo.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_ar.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_bo.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_cl.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_co.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_cr.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_do.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_ec.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_gt.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_hn.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_mx.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_ni.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_pa.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_pe.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_pr.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_py.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_sv.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_uy.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/es_ve.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/et.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/eu.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/eu_es.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/fa.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/fa_in.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/fa_ir.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/fi.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/fo.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/fo_fo.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/fr.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/fr_be.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/fr_ca.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/fr_ch.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ga.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ga_ie.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/gl.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/gl_es.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/gv.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/gv_gb.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/he.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/hi.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/hi_in.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/hr.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/hu.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/id.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/id_id.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/is.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/it.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/it_ch.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ja.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/kl.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/kl_gl.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ko.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ko_kr.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/kok.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/kok_in.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/kw.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/kw_gb.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/lt.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/lv.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/mk.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/mr.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/mr_in.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ms.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ms_my.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/mt.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/nb.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/nl.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/nl_be.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/nn.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/pl.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/pt.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/pt_br.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ro.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ru.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ru_ua.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/sh.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/sk.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/sl.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/sq.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/sr.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/sv.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/sw.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ta.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/ta_in.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/te.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/te_in.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/th.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/tr.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/uk.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/vi.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/zh.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/zh_cn.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/zh_hk.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/zh_sg.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/msgs/zh_tw.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/opt0.4/optparse.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/opt0.4/pkgIndex.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/package.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/parray.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/safe.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tclIndex` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tm.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Abidjan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Accra` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Addis_Ababa` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Algiers` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Asmara` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Asmera` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Bamako` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Bangui` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Banjul` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Bissau` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Blantyre` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Brazzaville` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Bujumbura` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Cairo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Casablanca` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Ceuta` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Conakry` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Dakar` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Dar_es_Salaam` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Djibouti` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Douala` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/El_Aaiun` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Freetown` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Gaborone` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Harare` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Johannesburg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Juba` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Kampala` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Khartoum` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Kigali` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Kinshasa` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Lagos` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Libreville` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Lome` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Luanda` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Lubumbashi` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Lusaka` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Malabo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Maputo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Maseru` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Mbabane` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Mogadishu` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Monrovia` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Nairobi` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Ndjamena` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Niamey` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Nouakchott` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Ouagadougou` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Porto-Novo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Sao_Tome` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Timbuktu` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Tripoli` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Tunis` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Africa/Windhoek` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Adak` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Anchorage` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Anguilla` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Antigua` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Araguaina` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/Buenos_Aires` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/Catamarca` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/ComodRivadavia` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/Cordoba` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/Jujuy` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/La_Rioja` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/Mendoza` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/Rio_Gallegos` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/Salta` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/San_Juan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/San_Luis` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/Tucuman` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Argentina/Ushuaia` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Aruba` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Asuncion` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Atikokan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Atka` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Bahia` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Bahia_Banderas` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Barbados` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Belem` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Belize` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Blanc-Sablon` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Boa_Vista` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Bogota` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Boise` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Buenos_Aires` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Cambridge_Bay` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Campo_Grande` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Cancun` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Caracas` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Catamarca` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Cayenne` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Cayman` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Chicago` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Chihuahua` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Coral_Harbour` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Cordoba` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Costa_Rica` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Creston` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Cuiaba` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Curacao` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Danmarkshavn` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Dawson` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Dawson_Creek` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Denver` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Detroit` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Dominica` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Edmonton` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Eirunepe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/El_Salvador` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Ensenada` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Fort_Wayne` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Fortaleza` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Glace_Bay` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Godthab` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Goose_Bay` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Grand_Turk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Grenada` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Guadeloupe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Guatemala` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Guayaquil` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Guyana` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Halifax` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Havana` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Hermosillo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Indiana/Indianapolis` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Indiana/Knox` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Indiana/Marengo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Indiana/Petersburg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Indiana/Tell_City` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Indiana/Vevay` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Indiana/Vincennes` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Indiana/Winamac` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Indianapolis` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Inuvik` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Iqaluit` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Jamaica` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Jujuy` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Juneau` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Kentucky/Louisville` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Kentucky/Monticello` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Knox_IN` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Kralendijk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/La_Paz` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Lima` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Los_Angeles` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Louisville` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Lower_Princes` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Maceio` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Managua` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Manaus` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Marigot` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Martinique` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Matamoros` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Mazatlan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Mendoza` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Menominee` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Merida` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Metlakatla` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Mexico_City` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Miquelon` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Moncton` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Monterrey` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Montevideo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Montreal` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Montserrat` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Nassau` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/New_York` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Nipigon` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Nome` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Noronha` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/North_Dakota/Beulah` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/North_Dakota/Center` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/North_Dakota/New_Salem` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Ojinaga` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Panama` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Pangnirtung` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Paramaribo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Phoenix` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Port-au-Prince` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Port_of_Spain` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Porto_Acre` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Porto_Velho` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Puerto_Rico` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Rainy_River` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Rankin_Inlet` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Recife` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Regina` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Resolute` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Rio_Branco` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Rosario` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Santa_Isabel` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Santarem` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Santiago` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Santo_Domingo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Sao_Paulo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Scoresbysund` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Shiprock` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Sitka` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/St_Barthelemy` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/St_Johns` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/St_Kitts` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/St_Lucia` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/St_Thomas` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/St_Vincent` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Swift_Current` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Tegucigalpa` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Thule` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Thunder_Bay` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Tijuana` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Toronto` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Tortola` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Vancouver` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Virgin` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Whitehorse` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Winnipeg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Yakutat` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/America/Yellowknife` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/Casey` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/Davis` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/DumontDUrville` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/Macquarie` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/Mawson` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/McMurdo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/Palmer` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/Rothera` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/South_Pole` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/Syowa` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Antarctica/Vostok` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Arctic/Longyearbyen` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Aden` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Almaty` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Amman` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Anadyr` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Aqtau` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Aqtobe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Ashgabat` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Ashkhabad` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Baghdad` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Bahrain` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Baku` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Bangkok` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Beirut` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Bishkek` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Brunei` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Calcutta` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Choibalsan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Chongqing` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Chungking` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Colombo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Dacca` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Damascus` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Dhaka` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Dili` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Dubai` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Dushanbe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Gaza` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Harbin` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Hebron` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Ho_Chi_Minh` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Hong_Kong` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Hovd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Irkutsk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Istanbul` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Jakarta` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Jayapura` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Jerusalem` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Kabul` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Kamchatka` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Karachi` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Kashgar` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Kathmandu` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Katmandu` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Khandyga` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Kolkata` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Krasnoyarsk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Kuala_Lumpur` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Kuching` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Kuwait` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Macao` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Macau` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Magadan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Makassar` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Manila` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Muscat` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Nicosia` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Novokuznetsk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Novosibirsk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Omsk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Oral` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Phnom_Penh` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Pontianak` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Pyongyang` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Qatar` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Qyzylorda` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Rangoon` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Riyadh` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Saigon` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Sakhalin` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Samarkand` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Seoul` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Shanghai` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Singapore` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Taipei` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Tashkent` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Tbilisi` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Tehran` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Tel_Aviv` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Thimbu` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Thimphu` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Tokyo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Ujung_Pandang` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Ulaanbaatar` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Ulan_Bator` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Urumqi` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Ust-Nera` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Vientiane` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Vladivostok` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Yakutsk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Yekaterinburg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Asia/Yerevan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/Azores` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/Bermuda` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/Canary` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/Cape_Verde` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/Faeroe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/Faroe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/Jan_Mayen` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/Madeira` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/Reykjavik` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/South_Georgia` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/St_Helena` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Atlantic/Stanley` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/ACT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Adelaide` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Brisbane` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Broken_Hill` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Canberra` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Currie` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Darwin` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Eucla` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Hobart` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/LHI` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Lindeman` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Lord_Howe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Melbourne` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/NSW` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/North` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Perth` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Queensland` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/South` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Sydney` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Tasmania` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Victoria` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/West` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Australia/Yancowinna` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Brazil/Acre` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Brazil/DeNoronha` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Brazil/East` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Brazil/West` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/CET` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/CST6CDT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Canada/Atlantic` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Canada/Central` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Canada/East-Saskatchewan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Canada/Eastern` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Canada/Mountain` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Canada/Newfoundland` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Canada/Pacific` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Canada/Saskatchewan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Canada/Yukon` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Chile/Continental` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Chile/EasterIsland` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Cuba` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/EET` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/EST` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/EST5EDT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Egypt` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Eire` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+0` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+1` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+10` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+11` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+12` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+2` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+3` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+4` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+5` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+6` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+7` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+8` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT+9` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-0` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-1` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-10` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-11` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-12` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-13` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-14` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-2` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-3` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-4` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-5` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-6` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-7` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-8` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT-9` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/GMT0` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/Greenwich` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/UCT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/UTC` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/Universal` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Etc/Zulu` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Amsterdam` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Andorra` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Athens` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Belfast` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Belgrade` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Berlin` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Bratislava` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Brussels` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Bucharest` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Budapest` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Busingen` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Chisinau` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Copenhagen` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Dublin` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Gibraltar` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Guernsey` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Helsinki` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Isle_of_Man` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Istanbul` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Jersey` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Kaliningrad` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Kiev` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Lisbon` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Ljubljana` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/London` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Luxembourg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Madrid` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Malta` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Mariehamn` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Minsk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Monaco` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Moscow` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Nicosia` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Oslo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Paris` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Podgorica` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Prague` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Riga` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Rome` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Samara` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/San_Marino` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Sarajevo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Simferopol` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Skopje` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Sofia` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Stockholm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Tallinn` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Tirane` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Tiraspol` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Uzhgorod` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Vaduz` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Vatican` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Vienna` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Vilnius` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Volgograd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Warsaw` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Zagreb` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Zaporozhye` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Europe/Zurich` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/GB` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/GB-Eire` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/GMT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/GMT+0` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/GMT-0` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/GMT0` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Greenwich` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/HST` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Hongkong` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Iceland` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Antananarivo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Chagos` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Christmas` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Cocos` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Comoro` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Kerguelen` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Mahe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Maldives` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Mauritius` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Mayotte` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Indian/Reunion` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Iran` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Israel` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Jamaica` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Japan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Kwajalein` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Libya` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/MET` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/MST` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/MST7MDT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Mexico/BajaNorte` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Mexico/BajaSur` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Mexico/General` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/NZ` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/NZ-CHAT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Navajo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/PRC` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/PST8PDT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Apia` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Auckland` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Chatham` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Chuuk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Easter` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Efate` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Enderbury` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Fakaofo` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Fiji` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Funafuti` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Galapagos` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Gambier` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Guadalcanal` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Guam` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Honolulu` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Johnston` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Kiritimati` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Kosrae` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Kwajalein` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Majuro` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Marquesas` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Midway` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Nauru` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Niue` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Norfolk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Noumea` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Pago_Pago` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Palau` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Pitcairn` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Pohnpei` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Ponape` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Port_Moresby` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Rarotonga` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Saipan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Samoa` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Tahiti` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Tarawa` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Tongatapu` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Truk` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Wake` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Wallis` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Pacific/Yap` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Poland` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Portugal` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/ROC` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/ROK` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Singapore` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/AST4` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/AST4ADT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/CST6` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/CST6CDT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/EST5` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/EST5EDT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/HST10` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/MST7` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/MST7MDT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/PST8` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/PST8PDT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/YST9` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/SystemV/YST9YDT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Turkey` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/UCT` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Alaska` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Aleutian` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Arizona` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Central` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/East-Indiana` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Eastern` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Hawaii` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Indiana-Starke` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Michigan` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Mountain` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Pacific` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Pacific-New` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/US/Samoa` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/UTC` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Universal` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/W-SU` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/WET` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/tzdata/Zulu` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tcl8.5/word.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/bgerror.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/button.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/choosedir.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/clrpick.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/comdlg.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/console.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/README` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/anilabel.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/aniwave.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/arrow.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/bind.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/bitmap.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/browse` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/button.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/check.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/clrpick.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/colors.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/combo.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/cscroll.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/ctext.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/dialog1.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/dialog2.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/en.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/entry1.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/entry2.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/entry3.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/filebox.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/floor.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/form.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/goldberg.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/hello` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/hscale.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/icon.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/image1.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/image2.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/earth.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/earthris.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/face.xbm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/flagdown.xbm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/flagup.xbm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/gray25.xbm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/letters.xbm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/noletter.xbm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/pattern.xbm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/tcllogo.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/images/teapot.ppm` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/items.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/ixset` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/knightstour.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/label.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/labelframe.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/license.terms` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/mclist.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/menu.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/menubu.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/msgbox.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/nl.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/paned1.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/paned2.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/pendulum.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/plot.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/puzzle.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/radio.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/rmt` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/rolodex` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/ruler.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/sayings.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/search.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/spin.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/square` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/states.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/style.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/tclIndex` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/tcolor` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/text.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/textpeer.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/timer` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/toolbar.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/tree.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/ttkbut.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/ttkmenu.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/ttknote.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/ttkpane.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/ttkprogress.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/ttkscale.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/twind.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/unicodeout.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/vscale.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/demos/widget` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/dialog.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/entry.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/focus.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/README` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/logo.eps` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/logo100.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/logo64.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/logoLarge.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/logoMed.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/pwrdLogo.eps` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/pwrdLogo100.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/pwrdLogo150.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/pwrdLogo175.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/pwrdLogo200.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/pwrdLogo75.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/images/tai-ku.gif` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/license.terms` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/listbox.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/menu.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/mkpsenc.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgbox.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/cs.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/da.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/de.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/el.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/en.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/en_gb.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/eo.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/es.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/fr.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/hu.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/it.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/nl.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/pl.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/pt.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/ru.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/msgs/sv.msg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/obsolete.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/optMenu.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/palette.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/panedwindow.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/pkgIndex.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/safetk.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/scale.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/scrlbar.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/spinbox.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/tclIndex` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/tearoff.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/text.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/tk.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/tkfbox.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/altTheme.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/aquaTheme.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/button.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/clamTheme.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/classicTheme.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/combobox.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/cursors.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/defaults.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/entry.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/fonts.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/menubutton.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/notebook.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/panedwindow.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/progress.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/scale.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/scrollbar.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/sizegrip.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/spinbox.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/treeview.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/ttk.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/utils.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/vistaTheme.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/winTheme.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/ttk/xpTheme.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/unsupported.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl/tk8.5/xmfbox.tcl` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tcl85.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/tk85.dll` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/unicodedata.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/w9xpopen.exe` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/win32api.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/win32pdh.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/win32pipe.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/win32ui.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/dist/win32wnet.pyd` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/mtTkinter.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/mtTkinter.pyc` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/old/MASTER_GUI.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/old/PyAdaptationGUI_backup.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/old/SELFSELECT_GUI.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/old/SO_tkagg` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/old/SO_tkagg.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/setup.py` | X | legacy 2016 Python GUI and py2exe build output |
| `PyAdaptationGUI/test.py` | X | legacy 2016 Python GUI and py2exe build output |
| `README.md` | O | documentation (markdown rule: O unless D or X) |
| `archive/AdaptationGUI_06222022WorkingCopyUsingEMGWorks.m` | X | archive/ |
| `archive/AdaptationGUI_BackUp_PreQuarantine_03_10_2020.m` | X | archive/ |
| `archive/AdaptationGUI_Backup9_13_2019.m` | X | archive/ |
| `archive/AdaptationGUI_EMGWorksChanges.m` | X | archive/ |
| `archive/AdaptationGUI_selfControl.fig` | X | archive/ |
| `archive/AdaptationGUI_selfControl.m` | X | archive/ |
| `archive/PerceptualDynamics_Baseline.mat` | X | archive/ |
| `archive/README.md` | X | archive/ |
| `archive/RER.m` | X | archive/ |
| `archive/SLPipeline.m` | X | archive/ |
| `archive/eulers.m` | X | archive/ |
| `archive/getPayload_wda.m` | X | archive/ |
| `archive/getkeywait.m` | X | archive/ |
| `archive/ghjkgjhh.m` | X | archive/ |
| `archive/kbhit.m` | X | archive/ |
| `archive/mexKbhit.c` | X | archive/ |
| `archive/mexKbhit.h` | X | archive/ |
| `archive/mexKbhitDemo.c` | X | archive/ |
| `archive/test.fig` | X | archive/ |
| `assets/FastBeep.mp3` | X | audio asset |
| `assets/LeftClick.mp3` | X | audio asset |
| `assets/RightClick.mp3` | X | audio asset |
| `assets/click.mat` | X | binary data/asset |
| `controllers/AudioInstructionsMP3/0.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/1.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/2.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/3.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/4.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/5.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/6.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/7.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/8.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/9.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/L.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/R.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/ShortBeep1.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/ShortBeep2.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/TMChangeIn3.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/TMStartIn3.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/TMStartNow.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/TMStopIn3.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/TestInstructionVolume.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/TimeIsUp.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/TimeToWalk.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/fast.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/good.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/now.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/relax.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/rest.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/silentlyCountForward.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/slow.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/stand0.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/stand0RightBtn.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/stand0Thumb.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/stand1.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/stand2.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/stand3.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/standAndA.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/standAndB.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/standAndEvery3A.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/standAndEvery3B.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/stop.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/stopAndRest.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk0.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk0RightBtn.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk0Thumb.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk1.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk1Long.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk2.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk2Long.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk3.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk3Long.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk4.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk4Long.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk5.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk5Long.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk6.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk6Long.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk7.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk7Long.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk8.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walk8Long.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walkAndA.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walkAndB.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walkAndEvery3A.mp3` | X | audio asset |
| `controllers/AudioInstructionsMP3/walkAndEvery3B.mp3` | X | audio asset |
| `controllers/Deprecated/Deprecated_OGNBackClick_controlSpeedWithSteps_selfSelect_OneClick.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/Deprecated_OGNBackTaskBackupCopy.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/NirsHreflexOpenLoopWithAudio.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/SL_BF_findtargets.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/SL_BF_findtargets_OG.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/SL_BF_findtargets_OG_old.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/SelfSelectedSpeed_practiceDulce.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/SelfSelectedSpeed_swing.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/SelfSelectedSpeed_swing_rev2.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/SelfSelectedSpeed_swing_rev3.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/Speed_audioFeedback.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_edit1_NbackTM.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_edit1_old.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_edit2.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_maxAccel.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelectFast.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelectUnsigned_bak.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_BADBackup_9_23_2019.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_Backup.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_Backup9_13_2019.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_Backup9_18_2019.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_OneClick_02-19-2020.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_OneClick_Adap.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_OneClick_BADBackup_9_23_2019.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_OneClick_Backup1-15-2020.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_OneClick_backup3-06-24.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_bak.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_bak_01082016.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_bak_20160801.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlbytime.m` | X | controllers/Deprecated/ |
| `controllers/Deprecated/controlbytime2.m` | X | controllers/Deprecated/ |
| `controllers/Dulce_grad_betarev2.m` | L | shared controller/helper not in F |
| `controllers/HreflexOGWithAudio.m` | F | BrainWalk controller (AdaptationGUI slot 8/10/11/13) |
| `controllers/NirsAutomaticityAssessment.m` | F | BrainWalk controller (AdaptationGUI slot 8/10/11/13) |
| `controllers/NirsHreflexArduinoOpenLoopWithAudio.m` | D | touched by spinaladapt-v3-v4-protocols |
| `controllers/OGNBackTask.m` | F | BrainWalk controller (AdaptationGUI slot 8/10/11/13) |
| `controllers/README.md` | O | documentation (markdown rule: O unless D or X) |
| `controllers/SelfSelectedSpeed.m` | L | shared controller/helper not in F |
| `controllers/SelfSelectedSpeed_NumPad.m` | L | shared controller/helper not in F |
| `controllers/SelfSelectedSpeedsRecord.mat` | X | binary data/asset |
| `controllers/controlSpeedWithSteps_PercAdap.m` | L | shared controller/helper not in F |
| `controllers/controlSpeedWithSteps_WeberPerceptionFaster.m` | L | shared controller/helper not in F |
| `controllers/controlSpeedWithSteps_edit1.m` | L | shared controller/helper not in F |
| `controllers/controlSpeedWithSteps_edit1_AudioCountDown.m` | F | BrainWalk controller (AdaptationGUI slot 8/10/11/13) |
| `controllers/controlSpeedWithSteps_selfSelect.m` | L | shared controller/helper not in F |
| `controllers/controlSpeedWithSteps_selfSelect_OneClick.m` | L | shared controller/helper not in F |
| `controllers/generateNbackRestEventString.m` | F | called by BrainWalk controllers 10/13 |
| `controllers/generateNirsRestEventString.m` | F | called by BrainWalk controllers 10/13 |
| `controllers/nirsEvent.m` | F | called by BrainWalk controllers 10/13 |
| `controllers/parseStimEcho.m` | L | shared controller/helper not in F |
| `controllers/testParseStimEcho.m` | O | unit test |
| `diagnostics/TroubleshootBertecTreadmillForcePlateDrift.m` | O | other maintained code |
| `diagnostics/auditHreflexStimTiming.m` | O | other maintained code |
| `manualLoadProfile.m` | F | called by BrainWalkProtocol |
| `parseEventsFromSpeeds.m` | L | called by slot-14 controller (SpinalAdapt path) |
| `smoothStop.m` | F | called by slot-11 controller |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normal-stand0-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normal-stand1-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normal-stand2-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normal-stand3-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normal-walk0-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normal-walk1-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normal-walk2-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normal-walk3-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normalExpected_fullInterStimIntervals2Buttons_3back.fig` | X | *.fig |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normalExpected_fullInterStimIntervals2Buttons_3back.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normalExpected_fullInterStimIntervals2Clicker_3back.fig` | X | *.fig |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normalExpected_fullInterStimIntervals2Clicker_3back.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normalExpected_fullInterStimIntervals_3back.fig` | X | *.fig |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/normalExpected_fullInterStimIntervals_3back.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-stand0-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-stand0-backSequences_3back_newlogic.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-stand1-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-stand1-backSequences_3back_newlogic.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-stand2-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-stand2-backSequences_3back_newlogic.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-stand3-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-stand3-backSequences_3back_newlogic.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-walk0-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-walk0-backSequences_3back_newlogic.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-walk1-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-walk1-backSequences_3back_newlogic.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-walk2-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-walk2-backSequences_3back_newlogic.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-walk3-backSequences_3back.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniform-walk3-backSequences_3back_newlogic.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniformExpected_fullInterStimIntervals2Buttons_3back_newlogic.fig` | X | *.fig |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniformExpected_fullInterStimIntervals2Buttons_3back_newlogic.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniformExpected_fullInterStimIntervals2Clicker_3back_newlogic.fig` | X | *.fig |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniformExpected_fullInterStimIntervals2Clicker_3back_newlogic.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniformExpected_fullInterStimIntervals_3back_newlogic.fig` | X | *.fig |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/uniformExpected_fullInterStimIntervals_3back_newlogic.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/n-back-condOrder-FullPseudoRandom.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/n-back-condOrder-orderedInTrial.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/n-back-condOrder-sameWithinAllRep2_OrderedAcrossTrial210012.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/n-back-condOrder-sameWithinAllRep2_OrderedAcrossTrial32100123.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/n-back-condOrder-sameWithinAllRep3_OrderedAcrossTrial210012.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/n-back-condOrder-sameWithinAllRep3_RandomPerSubOrder.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/n-back-condOrder-sameWithin_walkRep1_OrderedAcrossTrials012210.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normal-stand0-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normal-stand1-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normal-stand2-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normal-stand3-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normal-walk0-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normal-walk1-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normal-walk2-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normal-walk3-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normalExpected_fullInterStimIntervals.fig` | X | *.fig |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normalExpected_fullInterStimIntervals.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normalExpected_fullInterStimIntervals2Buttons.fig` | X | *.fig |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normalExpected_fullInterStimIntervals2Buttons.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normalExpected_fullInterStimIntervals2Clicker.fig` | X | *.fig |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normalExpected_fullInterStimIntervals2Clicker.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/pseudo-stand0-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/pseudo-stand1-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/pseudo-stand2-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/pseudo-walk0-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/pseudo-walk1-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/pseudo-walk2-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/pseudoExpected_fullInterStimIntervals.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/pseudoExpected_fullInterStimIntervals2Buttons.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/pseudoExpected_fullInterStimIntervals2Clicker.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniform-stand0-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniform-stand1-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniform-stand2-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniform-stand3-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniform-walk0-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniform-walk1-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniform-walk2-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniform-walk3-backSequences.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniformExpected_fullInterStimIntervals.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniformExpected_fullInterStimIntervals2Buttons.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/uniformExpected_fullInterStimIntervals2Clicker.png` | X | binary data/asset |
| `studies/BrainWalk/BrainWalkProtocol.m` | F | BrainWalk study code (call-graph root) |
| `studies/BrainWalk/BrainWalk_AlphabetDT_A_TaskOrders.mat` | X | binary data/asset |
| `studies/BrainWalk/BrainWalk_AlphabetDT_ParticipantOrders.mat` | X | binary data/asset |
| `studies/BrainWalk/DataSheetPageToPrint.m` | F | BrainWalk study code (call-graph root) |
| `studies/BrainWalk/GenerateAlphabetDTOrder_BrainWalk.m` | F | BrainWalk study code (call-graph root) |
| `studies/BrainWalk/GenerateNBackCondOrders.m` | F | BrainWalk study code (call-graph root) |
| `studies/BrainWalk/GenerateNBackSequence.m` | F | BrainWalk study code (call-graph root) |
| `studies/BrainWalk/GenerateNBackSequence_3back.m` | F | BrainWalk study code (call-graph root) |
| `studies/BrainWalk/History/GenerateNBackSpeedProfileFromPreferred.m` | F | BrainWalk study code (call-graph root) |
| `studies/BrainWalk/History/computeThroughput.m` | F | BrainWalk study code (call-graph root) |
| `studies/BrainWalk/ISIRandMethod.m` | F | BrainWalk study code (call-graph root) |
| `studies/BrainWalk/NBackHelper.m` | F | BrainWalk study code (call-graph root) |
| `studies/BrainWalk/README.md` | O | documentation (markdown rule: O unless D or X) |
| `studies/BrainWalk/transferDataAndSaveC3D_BrainWalk.m` | F | BrainWalk study code (call-graph root) |
| `studies/C3/README.md` | O | documentation (markdown rule: O unless D or X) |
| `studies/C3/RunProtocol_C3.m` | C | C3 collection complete (decision 2026-12-02) |
| `studies/C3/RunProtocol_C3_Session2Bouts.m` | C | C3 collection complete (decision 2026-12-02) |
| `studies/C3/generateProfiles_C3.m` | C | C3 collection complete (decision 2026-12-02) |
| `studies/C3/transferDataAndSaveC3D_PC2_C3.m` | C | C3 collection complete (decision 2026-12-02) |
| `studies/C3/transferData_PC1_C3.m` | C | C3 collection complete (decision 2026-12-02) |
| `studies/NirsAutomaticityProtocol/HistoryV1_MAU_TMProtocol_LongBrk.m` | C | completed study |
| `studies/NirsAutomaticityProtocol/MAU_TMProtocol_ShortBrk.m` | C | completed study |
| `studies/NirsAutomaticityProtocol/NirsAutomaticityStudyTMProtocol.m` | C | completed study |
| `studies/NirsAutomaticityProtocol/README.md` | O | documentation (markdown rule: O unless D or X) |
| `studies/NirsAutomaticityProtocol/TestUDP.m` | C | completed study |
| `studies/NirsAutomaticityProtocol/UDPPythonExample.txt` | C | completed study |
| `studies/NirsAutomaticityProtocol/testHeadphoneVolume.m` | C | completed study |
| `studies/NirsAutomaticityProtocol/testNirsAutomaticityAssessmentProtocol.m` | C | completed study |
| `studies/NirsAutomaticityProtocol/transferDataAndSaveC3D_AutoStudy.m` | C | completed study |
| `studies/Perceptual Adaptation/GeneratePartialProfile.m` | C | completed study |
| `studies/Perceptual Adaptation/README.md` | O | documentation (markdown rule: O unless D or X) |
| `studies/README.md` | O | documentation (markdown rule: O unless D or X) |
| `studies/SpinalAdapt/History-PilotStudy1/GenerateProfileSpinalStudy.m` | C | historical SpinalAdapt pilot protocol (treated as C) |
| `studies/SpinalAdapt/History-PilotStudy1/SpinalAdaptProtocol.m` | C | historical SpinalAdapt pilot protocol (treated as C) |
| `studies/SpinalAdapt/History-PilotStudy2/RunProtocol_SpinalAdaptBouts.m` | C | historical SpinalAdapt pilot protocol (treated as C) |
| `studies/SpinalAdapt/History-PilotStudy2/generateProfiles_SpinalAdaptBouts.m` | C | historical SpinalAdapt pilot protocol (treated as C) |
| `studies/SpinalAdapt/README.md` | D | touched by spinaladapt-v3-v4-protocols (markdown: edit allowed, log delta) |
| `studies/SpinalAdapt/RunProtocol_SpinalAdaptBouts.m` | L | SpinalAdapt data-collection path |
| `studies/SpinalAdapt/generateProfile_SixMinuteWalk.m` | L | SpinalAdapt data-collection path |
| `studies/SpinalAdapt/generateProfiles_SpinalAdaptBouts.m` | L | SpinalAdapt data-collection path |
| `studies/SpinalAdapt/runWalkingCalibrations.m` | L | SpinalAdapt data-collection path |
| `studies/SpinalAdapt/transferData_SpinalAdaptBouts.m` | L | SpinalAdapt data-collection path |
| `studies/Weber Perception/GeneratePartialProfile.m` | C | completed study |
| `studies/Weber Perception/README.md` | O | documentation (markdown rule: O unless D or X) |
| `studies/Weber Perception/datlogSummarizeTemp.m` | C | completed study |
| `studies/Weber Perception/participantEligibility.m` | C | completed study |
| `studies/Weber Perception/participantEligibilityFaster.m` | C | completed study |
| `studies/Weber Perception/participantEligibilitySlowest.m` | C | completed study |
| `studies/Weber Perception/participantEligibilityV2_Backup02-23-2022.m` | C | completed study |
| `studies/Weber Perception/participantEligibility_Backup02-23-2022.m` | C | completed study |
| `studies/Weber Perception/probeColorMap.m` | C | completed study |
| `testBuildDatlogFrameTable.m` | O | other maintained code |

## Contradictions

Each claim resolved from code at `7d38294` (V unless marked).

**Fixed in M1 batch 8 (2026-12-03)**, except the two F-file comments
(`manualLoadProfile.m` doc block, the `DataSheetPageToPrint.m` line number),
left for batch 10. The rows below record the state at `7d38294`. Further
mismatches fixed in that batch: controller descriptions for slots 2-4, 5, 6,
7, 9, 12 and 15; slot 8 and 11 users; `Dual_Stim_Matlab` offered as a
general alternative; its path in `controllers/README.md`; the M-wave
monitor's live-run status in the SpinalAdapt README;
`GeneratePartialProfile` described as a protocol runner or generator;
`CONTRIBUTING.md` third-party section (BTK is not in this repo) and its
example H1 line; "Artenis" (Artinis).

| Claim | Code evidence | Docs to fix |
|---|---|---|
| **Profile units.** CLAUDE.md: `velL`/`velR` saved in m/s, converted at the call site. README/EXPERIMENT_SETUP: mm/s. **Code: m/s on disk; controllers get mm/s.** | `AdaptationGUI.m` › `Execute_button_Callback` passes `round(velL*1000)` (slot 6 passes `velL*1000` with no `round`); `studies/SpinalAdapt/generateProfiles_SpinalAdaptBouts.m` doc block says m/s; `RunProtocol_SpinalAdaptBouts.m` `mmPerM = 1000; % m/s to mm/s, as AdaptationGUI converts`; `studies/C3/generateProfiles_C3.m` uses `utils.extractSpeedsNMWT` (m/s); `HreflexOGWithAudio` comment "velL/R is in mm/s" | `README.md` Data Loading ("Nx1 vectors in mm/s"); `EXPERIMENT_SETUP.md` protocol-creation step 2 (mm/s; its `repmat(800,…)` example would command 800 m/s); `manualLoadProfile.m` doc block (says mm/s; its own plot axis says m/s — F tier, comment edit allowed). CLAUDE.md "Nx1 column vectors" is wrong for both `GeneratePartialProfile.m` (row vectors) |
| **Vicon polling.** CLAUDE.md: `NexusGetFrame`. EXPERIMENT_SETUP: `NexusGetFrame` presumed dead. **Code: `MyClient.GetFrame()` (DataStream .NET SDK) in every active controller.** | `GetFrame()` in `HreflexOGWithAudio`, `NirsAutomaticityAssessment`, `OGNBackTask`, `controlSpeedWithSteps_edit1(_AudioCountDown)`, `_selfSelect`, `_selfSelect_OneClick`, `_PercAdap`, `_WeberPerceptionFaster`, `NirsHreflexArduinoOpenLoopWithAudio`. Live `NexusGetFrame`/`openNexusIface` only in `SelfSelectedSpeed` (slot 5), `SelfSelectedSpeed_NumPad` (slot 6), `Dulce_grad_betarev2` (slot 12) and 6 Deprecated files; neither function exists in this repo or labTools, so slots 5/6/12 cannot run | `CLAUDE.md` Processing Pipeline (Initialize, Main loop). `EXPERIMENT_SETUP.md` Vicon note: list omits slot 6 (`SelfSelectedSpeed_NumPad`) |
| **CLAUDE.md Processing Pipeline, other steps.** "heel strike via `FindKinHS`"; teardown "call `utils.transferData`". | No active controller calls `FindKinHS`/`FindKinTO` (only `archive/ghjkgjhh.m`, `controllers/Deprecated/SL_BF_findtargets_OG.m`). No controller calls `utils.transferData`; study transfer scripts call `utils.transferDataSess` after the trial | `CLAUDE.md` Processing Pipeline; `README.md`/`CLAUDE.md` mentions of FindKinHS/TO as active helpers |
| **Where `nirsEvent` and `generate*EventString` live.** **Code: `controllers/`.** | `controllers/nirsEvent.m`, `controllers/generateNirsRestEventString.m`, `controllers/generateNbackRestEventString.m`; `nirsEvent` called by `NirsAutomaticityAssessment`, `OGNBackTask`, `NirsHreflexArduinoOpenLoopWithAudio` | `EXPERIMENT_SETUP.md` Code Style Compliance section calls them, `NBackHelper` and `ISIRandMethod` "top-level helpers" (the last two are in `studies/BrainWalk/`). `EXPERIMENT_SETUP.md` controller reference and `controllers/README.md` helper table omit `parseStimEcho.m` (called by slot 14) and `testParseStimEcho.m`. `CONTRIBUTING.md` says `+utils/` holds "Packet formatting, gait detection, archival"; it holds `buildDatlogFrameTable`, `extractSpeedsNMWT`, `transferData`, `transferDataSess` |
| **Line-number references in docs.** | `EXPERIMENT_SETUP.md`: "`Execute_button_Callback` (AdaptationGUI.m lines 374–544)" — stale; the `switch(selection)` now spans 401–658 (slots 12–16 fall outside the quoted range). `HreflexStimArduino/README.md`: `logForceData()` "currently line 297" of the SpeedIndependent `.ino` — correct at `7d38294`, **stale since M1 batch 5** (the call is still inside `updateGaitEventStateMachine`, now at line 299); fix in batch 8. (`LogForcesArduinoSerial.m`'s `.ino` line numbers became function names in batch 5.) `studies/SpinalAdapt/README.md`: "`.ino:31-33`'s own TODO" — still correct. `studies/SpinalAdapt/README.md`: "`loadTrials.m:196`" — labTools file (U). `studies/BrainWalk/DataSheetPageToPrint.m` comment: "NirsAutomaticityAssessment.m line 10 randomization_order" — correct | Replace every line number with a function or section anchor: `EXPERIMENT_SETUP.md`, `HreflexStimArduino/README.md` (`updateGaitEventStateMachine`), `studies/SpinalAdapt/README.md` (2), `DataSheetPageToPrint.m` comment (F, comment edit allowed) |
| **Links/references to things that don't exist.** | All markdown `[..](path#anchor)` links resolve (V). Prose references that don't: `EXPERIMENT_SETUP.md` "see the H-reflex timing contract in [README.md](README.md)" — the contract is only in `CLAUDE.md`; `CLAUDE.md` "(see `GetInfoGUI.m`)" — the exemplar is `labTools/gui/importc3d/GetInfoGUI.m`, not in this repo; `EXPERIMENT_SETUP.md` "set `handles.popupmenu1` (profile)" — no `popupmenu1` exists (scripts set global `profilename` and call `manualLoadProfile`); `EXPERIMENT_SETUP.md` "no file-based loading at runtime" — `Execute_button_Callback` runs `load(profilename)` | `EXPERIMENT_SETUP.md` (3 items), `CLAUDE.md` (say "labTools' `GetInfoGUI.m`") |
| **Datlog folder location.** README: `datlogs/` "relative to the working directory". **Code: relative to `controllers/..` (repo root).** | Controllers build the path from `which(mfilename)`: `[d '\..\datlogs\']` or `fullfile(d,'..','datlogs',…)` | `README.md` |
| **Controller table claims.** | EXPERIMENT_SETUP slot 8 "with H-reflex triggers": slot 8 passes `hreflex_present = false` (triggers are slot 16). EXPERIMENT_SETUP says slot 14 is used by NirsAutomaticityProtocol: those scripts only set slots 8 and 11; slot 14 is SpinalAdapt (current, calibrations, pilots) | `EXPERIMENT_SETUP.md` controller reference table |
| **Study status rows dated before today (2026-12-02).** | C3: collection complete (user, 2026-12-02). SpinalAdapt: still rebooting; V3/V4 protocol designs being explored on `spinaladapt-v3-v4-protocols` | C3 "~3 remaining / est. July 2026": `CLAUDE.md` Active Studies, `studies/C3/README.md` status, `EXPERIMENT_SETUP.md` study table, `studies/README.md`, `README.md` folder list, `CONTRIBUTING.md`. SpinalAdapt "collection begins 2026-09-29": `CLAUDE.md`, `EXPERIMENT_SETUP.md` (table and study section), `studies/SpinalAdapt/README.md` status, `README.md`; `studies/README.md` "~Fall 2026". `studies/SpinalAdapt/README.md` threshold note "kept deliberately after 2026-09-29… the week of the first outside participant" is written as future. (`HreflexMwaveMonitor/README.md`'s "only study currently using H-reflex" claim was removed in M1.) |
| **Test suite.** CONTRIBUTING: "ExperimentalGUI has no automated test suite". | 9 function-based suites (see [Baseline checks](#baseline-checks)) | `CONTRIBUTING.md` |
| **labTools dependency.** README: labTools needed only for `dataMotion.*`. | `hreflexMonitor.stepHreflexMonitor` calls `Hreflex.extractSnippets`/`Hreflex.computeAmplitudes` at runtime; monitor tests call `Hreflex.extractStimArtifactIndsFromTrigger` | `README.md` |

## Save sites

Every disk write outside `archive/`, `controllers/Deprecated/` and
`PyAdaptationGUI/` (V). Arduino firmware writes nothing to disk.

**Controller datlog family.** Each controller below builds one `savename`
at start-up and saves `datlog` to it four times (initial, pause-loop
"quick save", closing routine before trimming, final). Rerun: unique file
(timestamp to the second); within a run the same file is overwritten.
No existence check and **no `mkdir`**; every save is in a `try/catch` that
only displays the error, so a missing `datlogs/` folder silently loses the
trial's datlog.

| File | Function | Destination / filename | Other writes |
|---|---|---|---|
| `controllers/HreflexOGWithAudio.m` | `HreflexOGWithAudio` | `<controllers>\..\datlogs\` `datestr(buildtime,30)` `_<profile>` | `..\calibrations\lastCalibration.mat` (overwritten only when `paramCalibFunc` is passed, else loaded); `..\datlogs\lastDatlog.mat` (overwritten every run) |
| `controllers/NirsAutomaticityAssessment.m` | `NirsAutomaticityAssessment` | same pattern | same two; `audiowrite([savename '_Recording.wav'])` only if `recordData` (hard-coded false) |
| `controllers/OGNBackTask.m` | `OGNBackTask` | same pattern | same as above |
| `controllers/controlSpeedWithSteps_PercAdap.m` | `controlSpeedWithSteps_PercAdap` | same pattern | lastCalibration, lastDatlog |
| `controllers/controlSpeedWithSteps_WeberPerceptionFaster.m` | same name | same pattern | lastCalibration, lastDatlog |
| `controllers/controlSpeedWithSteps_selfSelect.m` | same name | same pattern | lastCalibration, lastDatlog |
| `controllers/controlSpeedWithSteps_selfSelect_OneClick.m` | same name | same pattern | lastCalibration, lastDatlog |
| `controllers/controlSpeedWithSteps_edit1.m` | `controlSpeedWithSteps_edit1` | `<controllers>\..\datlogs\` `dd_MMM_yyyy_HH_mm_ss_<profile>` | `fullfile(tempdir,'SYNCH.dat')` opened `'wb'` (truncate), deleted in closing routine |
| `controllers/controlSpeedWithSteps_edit1_AudioCountDown.m` | declared `controlSpeedWithSteps_edit1` | `datestr(buildtime)` default format with `-`, `:`, spaces → `_` | SYNCH.dat create/delete |
| `controllers/NirsHreflexArduinoOpenLoopWithAudio.m` | `NirsHreflexArduinoOpenLoopWithAudio` | `fullfile(d,'..','datlogs',[char(buildTime,'yyyy_MM_dd_HH_mm_ss') '_' profilename])` | SYNCH.dat create/delete; no lastDatlog/lastCalibration |

**All other write sites.**

| File | Function / section | Destination and filename | Rerun |
|---|---|---|---|
| `controllers/SelfSelectedSpeed.m` | `SelfSelectedSpeed` (end) | `save('SelfSelectedSpeedsRecord','SSrecord')`, current folder | overwrite |
| `AdaptationGUI.m` | `SaveAs_button_Callback` | `save(<SaveAs_textbox text or 'HEY_YOU_FORGOT_TO_NAME_THIS_FIX_IT'>,'listbox')`, current folder | overwrite; unreachable (no such button in the `.fig`) |
| `+utils/transferData.m` | `transferData` | `mkdir(dest)` if missing; recursive `copyfile` filtered by `threshTime` | skip if destination file exists (`~isfile`), so a changed file is never refreshed (`areFilesIdentical` check commented out) |
| `HreflexMappingTool/HreflexMappingTool.m` | `ensureNLFolder` | `mkdir <uigetdir parent>\<Leg>NerveLocalization` | reuses existing folder |
| same | `saveCenterFigure` | `Center_<yyyyMMdd_HHmmss>_<I>mA.fig` / `.png` (`savefig`, `print -dpng`) | unique (timestamp) |
| same | `logTrial` | `<Leg>NerveLocalization_log_<sessionTag>.csv` (`writetable`) and `.mat` (`save`) | rewritten every trial; unique per session |
| `HreflexMwaveMonitor/+hreflexMonitor/runHreflexMwaveMonitorLive.m` | `finishRun` | `fullfile(meta.outputDir or pwd,'HreflexMonitorLive_<leg>_<yyyyMMdd_HHmmss>.mat')` | unique (timestamp) |
| `HreflexMwaveMonitor/testRunHreflexMwaveMonitorLive.m` | `setUpRun` | `mkdir(tempname)`; removed at teardown | unique temp |
| `HreflexStimArduino/LogForcesArduinoSerial.m` | `%% OUTPUT PATHS`; `%% ACQUIRE, LOG, AND PLOT` | `mkdir <script folder>\forceChecks` (git-ignored); `fopen 'w'` `forces_<subjectID>_<yyyyMMddHHmmss>.csv` (rows appended during the run); `saveas` `.png`, same stem | unique (timestamp) |
| `diagnostics/TroubleshootBertecTreadmillForcePlateDrift.m` | `%% Extract Quality Metrics from CSV Files` | `saveas` png/fig to hard-coded `Z:\Nathan\…\20250517_BertecTreadmillForcePlatesTest\Results\Histograms\20250517_TM_{L,R}Fz_<cond>_Histogram` | overwrite |
| `studies/BrainWalk/GenerateAlphabetDTOrder_BrainWalk.m` | script start; `%% save it` | `[scriptDir filesep 'BrainWalk_AlphabetDT_A_TaskOrders']`, `…ParticipantOrders`; same names under `W:\BrainWalk\Data\` (`scriptDir` from the active editor file) | overwrite (fixed `rng` seeds) |
| `studies/BrainWalk/GenerateNBackCondOrders.m` | `%% Option1/2/3/4.2/4.3` | relative `BrainGait-n-back-stimulus\n-back-condOrder-*.mat` | overwrite; that folder does not exist in the repo (it is `BrainWalk-…`), so these fail unless the current folder has it |
| same | `%% Option4` | relative `BrainWalk-n-back-stimulus\…Rep3_OrderedAcrossTrial210012.mat` | overwrite |
| same | `%% Option 5` | absolute `C:\Users\Public\…\BrainWalk-n-back-stimulus\n-back-condOrder-sameWithinAllRep2_OrderedAcrossTrial32100123.mat` | **overwrites the order file `OGNBackTask` loads** |
| `studies/BrainWalk/GenerateNBackSequence.m` | `%% 2. Generate the sequence…`; `%% 3. Test the generated sequences…` | `<scriptDir>\BrainWalk-n-back-stimulus\<randMtd>-<cond>-backSequences.mat`; `saveas` `<randMtd>Expected_fullInterStimIntervals{,2Clicker,2Buttons}.{png,fig}` | overwrite |
| `studies/BrainWalk/GenerateNBackSequence_3back.m` | same two sections | same patterns in `…\BrainWalk-n-back-stimulus\3-back\` | overwrite; un-suffixed names collide with the root-level files `OGNBackTask` loads by bare name (which loads depends on path order) |
| `studies/C3/generateProfiles_C3.m` | `generateProfiles_C3` | `mkdir` if missing; `fullfile('C:\…\profiles\Stroke_CCC', ID, [Leg '_Slow'])`, 11 fixed names | overwrite; guarded by caller's "Regenerate profiles?" (default No) |
| `studies/C3/RunProtocol_C3.m` | `%% Start C3 Experimental Protocol` (session-1 leg choice) | `rmdir(<unused leg profile dir>,'s')` | **destructive**, after a Right/Left question |
| `studies/C3/transferData_PC1_C3.m` | `transferData_PC1_C3` | `utils.transferDataSess` → `W:\Nathan\C3\{Data,RawBackupData}\…`; `mkdir …\Figures` | skip-if-exists |
| `studies/C3/transferDataAndSaveC3D_PC2_C3.m`, `studies/BrainWalk/transferDataAndSaveC3D_BrainWalk.m`, `studies/NirsAutomaticityProtocol/transferDataAndSaveC3D_AutoStudy.m` | same-named functions | `utils.transferDataSess` → `W:\…`; labTools `dataMotion.*` write C3Ds on the server | copies skip-if-exists; C3D steps behind "batch process?" dialogs |
| `studies/SpinalAdapt/generateProfiles_SpinalAdaptBouts.m` | `generateProfiles_SpinalAdaptBouts` | `mkdir` if missing; `…\profiles\SpinalAdaptNirsStudy\<ID>\` `Calibration{Fast,Slow}`, `TiedFastest`, `PreAdapt{Fast,Slow}`, `PostAdaptSlow`, `AdaptSplitFast{R,L}.mat` | overwrite; guarded ("Regenerate the speed profiles for %s?", Visit 1 only) |
| `studies/SpinalAdapt/generateProfile_SixMinuteWalk.m` | `generateProfile_SixMinuteWalk` | `mkdir`; `SixMinuteWalk.mat` in the same folder | overwrite; guarded ("Run the overground 6-minute walk test now?") |
| `studies/SpinalAdapt/transferData_SpinalAdaptBouts.m` | `%% Transfer Files…`; `%% Create Analysis Directories` | `utils.transferDataSess` → `W:\Chase\SpinalAdapt\{Data,RawBackupData}\<ID>\…`; `mkdir` Results, WatchData | skip-if-exists |
| `studies/SpinalAdapt/History-PilotStudy2/generateProfiles_SpinalAdaptBouts.m` | same name | same `SpinalAdaptNirsStudy\<ID>` folder; `TMBase*`, `OGBase*`, `Calibration*`, sprintf-named trains, `Post1WtNegShort`, `Post2` | overwrite (names overlap the current generator's `Calibration*`); two dialogs |
| `studies/SpinalAdapt/History-PilotStudy1/GenerateProfileSpinalStudy.m` | `GenerateProfileSpinalStudy` | `…\SpinalAdaptNirsStudy\<subjectID>\` 20 fixed names | overwrite; "Regenerate profile?" |
| `studies/NirsAutomaticityProtocol/testHeadphoneVolume.m` | `%% Stop playing sample audio and check…` | `audiowrite('C:\Users\Public\…\datlogs\TestSound1.wav')` | overwrite |
| `studies/{Weber Perception,Perceptual Adaptation}/GeneratePartialProfile.m` | `%% Run if the Wii controller stopped working` | `[newFolder '\' listCond{indx} num2str(j) '.mat']` (`newFolder` from a dialog) | first-time branch `j = 1` can overwrite; else count + 1 |
| `studies/Weber Perception/participantEligibility{,Faster,Slowest,V2_Backup…,_Backup…}.m` | `%% Select the file and summarize the information on the datalog.` | `writetable` → `C:\Users\Public\…\datlogs\<subID>_interimResults.csv` | overwrite |

### Final behavior after M2 (2026-12-03)

The tables above are evidence at `7d38294`. This table gives each site's
behavior after M2 against the five defect classes. "By design" means the
overwrite is intended: deterministic output, or a fixed "last run" file.
Only tier O sites were changed; the rest are recorded, with FUTURE IDs.

| Site | Tier | Rerun overwrite | Name collision | Absolute path | Folder created | Figure format | M2 |
|---|---|---|---|---|---|---|---|
| Controller datlogs (the 10 controllers above) | F, L, D | No (timestamp to the second); same file within a run | Only if two trials start in the same second | No (relative to the repo) | **No**; a missing `datlogs/` loses the trial silently (Open question 3) | n/a | unchanged; proposal K-1 |
| `lastDatlog.mat`, `lastCalibration.mat` | F, L | Yes, by design | n/a | No | No (`calibrations/` is git-ignored; see K-5) | n/a | unchanged |
| `SYNCH.dat` (edit1 family, slot 14) | F, L, D | Truncated and deleted each run | n/a | `tempdir` | n/a | n/a | unchanged; K-17 |
| `SelfSelectedSpeed` record | L | Yes (current folder) | n/a | No | n/a | n/a | unchanged; slot cannot run |
| `AdaptationGUI` › `SaveAs_button_Callback` | L | Yes (current folder) | n/a | No | n/a | n/a | unchanged; unreachable |
| `+utils/transferData` | F | No (skip-if-exists; a changed file is never refreshed) | n/a | Destinations are absolute server paths (from callers) | Yes | n/a | unchanged |
| `HreflexMappingTool` (folder, Center figures, log) | L | No; log rewritten per trial by design | Only within the same second | No (`uigetdir`) | Yes | `.fig` + `.png` (150 dpi) | unchanged; sound |
| `runHreflexMwaveMonitorLive` › `finishRun` | O | No | Same leg, same folder, same second only (K-16) | No | **Yes, from M2** (before the source connects) | n/a (`.mat`) | **fixed** (`f23712d`) |
| `testRunHreflexMwaveMonitorLive` | O | No (temp folder) | No | No | Yes | n/a | new test case |
| `LogForcesArduinoSerial` | O | No | Only within the same second | No | Yes | `.png` (+ `.csv`) | unchanged; sound (empty CSV on a no-data run: K-12) |
| `TroubleshootBertecTreadmillForcePlateDrift` | O | Yes, by design (deterministic one-off analysis) | No | Yes, but built once from `dirBertec` (the data are on `Z:`) | **Yes, from M2** | `.png` + `.fig` histograms; the 6 summary figures are not saved (K-15) | **fixed** (`91fe2c2`) |
| BrainWalk generators | F | Yes (fixed seeds); Option 5 overwrites `OGNBackTask`'s input | `_3back` names shadow root files | Some (`C:\Users\Public\…`, `W:\`) | No | `.png` + `.fig` | unchanged (F) |
| C3 generator, `rmdir`, transfers | C | Generator overwrites behind a dialog; transfers skip-if-exists | n/a | Yes (`C:\…\profiles`, `W:\Nathan\C3`) | Yes | n/a | unchanged (C) |
| SpinalAdapt generators and transfer | L | Generators overwrite behind dialogs, by design; transfer skip-if-exists | n/a | Yes (`C:\Users\Public\…`, `W:\Chase\SpinalAdapt`); the transfer reads a different `datlogs` path than the controllers write (K-6) | Yes | n/a | unchanged |
| SpinalAdapt `History-PilotStudy1/2` | C (frozen) | Yes, behind dialogs | Names overlap the current generator's `Calibration*` | Yes | Some | n/a | unchanged |
| NirsAuto `testHeadphoneVolume`, Weber/PercAdap `GeneratePartialProfile`, `participantEligibility*` | C | Yes | First-time branch can overwrite | Yes (`C:\Users\Public\…`) | No | n/a | unchanged (C) |

## labTools touchpoints

Checked against the labTools working tree at
`C:\Users\nwb18\Documents\Src\labTools` (HEAD `ef114b27`, 2026-10-25,
"Merge integrate/ezc3d"; **235 uncommitted paths**, including deletion of
`fun/ext/BTK/` and edits to `FUTURE.md`, `DEAD_FILES.md`, `README.md`,
`CONTRIBUTING.md`, `DATA_OUTPUTS.md`). Read-only.

### labTools functions that read a datlog

| labTools file › function | What it reads |
|---|---|
| `gui/importc3d/SyncDatalog.m` › `SyncDatalog` | `forces.data` col 3 (Rfz), 4 (Lfz), 5 (Relative Time), TM trials; writes `dataLogTimeOffsetL/R/Best` back |
| `gui/importc3d/getTrialMetaData.m` | `load(<datlog folder>/<basename>NN.mat)`; folder named datalog/datalogs/datlog/datlogs (any case) |
| `gui/importc3d/autoRenameDatlog.m` | file names and modification times only (matches `Trial##.x1d` within 60 s; copies to `datlog-original/` first; does not skip `lastDatlog.mat`) |
| `gui/importc3d/loadSubject.m` | collects per-trial datlogs, calls `SyncDatalog`; dispatches `expDescription == 'SpinalAdapt'` → `splitSpinalAdaptBoutConds`, contains `'SpinalAdaptation'` → `SepCondsInExpByAudioCue` |
| `gui/importc3d/getSpinalAdaptBoutSegments.m` | `audioCues.audio_instruction_message`, `audioCues.startInRelativeTime` |
| `gui/importc3d/splitSpinalAdaptBoutConds.m` (+ local `getTrialDatlog`) | segments from the above, shifted by `dataLogTimeOffsetBest` |
| `gui/importc3d/SepCondsInExpByAudioCue.m` | `audioCues.audio_instruction_message`, `startInRelativeTime`, `dataLogTimeOffsetBest` |
| `classes/dataStructs/@labData/getEvents.m` (perceptual branch) | `audioCues.start`, `audioCues.stop`, `dataLogTimeOffsetBest` |
| `fun/eventExtraction/getPerceptualEventsFromCues.m` | same (its call in `getEvents` is commented out) |
| `fun/parameterCalculation/computePercParameters.m` | `speedprofile.velR - speedprofile.velL` |
| `classes/dataStructs/metaData/trialMetaData.m`, `metaData/@experimentMetaData`, `metaData/derivedMetaData.m`, `@adaptationData/adaptationData.m` › `createGroupAdaptData` | store/copy/clear the struct (unwraps `datlog.datlog`) |
| `testing/ValidateSpinalAdaptBoutSplitOnServer.m` | `audioCues`, `speedprofile.velL/velR`, `stepdata.([slowLeg 'HSdata'])` cols 2 and 4, `dataLogTimeOffsetBest`; skips `lastDatlog.mat`; expects `<ID>\Visit01\DataLogs` |
| `testing/TestSpinalAdaptBoutSegments.m` › `makeDatlog` | builds synthetic `audioCues` |

**Datlog fields never read by labTools:** `buildtime`, `session_name`,
`errormsgs`, `messages`, `framenumbers`, `inclineang`, `firstSent`,
`TreadmillCommands` (doc comment only), `stepdata.RTOdata/LTOdata`,
`stim.*`, `stim.deviceEcho`, `stim.deviceDrop`, `diagnostics`,
`protocolVersion`. Read but not in CLAUDE.md's field list:
`audioCues.audio_instruction_message`, `audioCues.startInRelativeTime`,
`audioCues.stop` (perceptual controllers only).

### Strings this repo emits that labTools parses

`NirsHreflexArduinoOpenLoopWithAudio` (via `nirsEvent` and its
`nirsEventName` local) writes `<profile>_<Event><NN>` rows: `Mid`,
`AccRamp`, `DccRamp2Split`, `Split`, `PostTied`, `ChangeSpeedToSlow`
(event names from `parseEventsFromSpeeds.m`), `Rest`, `Rest##_CountForward`,
`TMStopAudioCountDown_Train##`, `TrialEnd`. `ChangeSpeedToSplit` exists only
on the spinaladapt branch. The "stop" cue has no row.

| labTools function | Accepts | Rejects / errors |
|---|---|---|
| `getSpinalAdaptBoutSegments` | regex `^(?<prefix>[A-Za-z0-9]+)_(?<event>[A-Za-z0-9]+?)(?<bout>\d{2})(?<suffix>_CountForward)?$`; ramp = `AccRamp`/`DccRamp2Split`; steady = `Mid`/`Split`; rest = `Rest`; bout end = `_CountForward`, then `Rest`, then `TrialEnd` (last bout), then end of trial | ignores non-matching rows (un-prefixed `AccRamp1`, `TMStopAudioCountDown_Train01`) and other events (`PostTied`, `ChangeSpeedToSlow`); errors `:cueTimes`, `:malformedBout` (duplicate ramp bout number, missing SS/end, out-of-order rows) |
| `splitSpinalAdaptBoutConds` | segments + `dataLogTimeOffsetBest` | errors `:alreadySplit`; errors if cues exist but no offset; flags segments under 2 strides |
| `SepCondsInExpByAudioCue` (legacy `SpinalAdaptation`, `SpinalAdaptBoutStudy`) | `contains` Mid/DccRamp2Split/Split/Rest | exact-match excludes (`Rest4`, `Mid1`, `AccRamp1`, `Mid5`) no longer match prefixed names; requires 9 conditions |

**Contract consequences:** the profile name (prefix) must be letters and
digits only; bout numbers must be exactly two digits (`%02d`); do not
rename, reorder or duplicate ramp/`Mid`/`Split`/`Rest##_CountForward` rows
(CLAUDE.md). `forces.data` column 5 (Relative Time) must keep its value
(`SyncDatalog`). Saved file: `<repo>/datlogs/<timestamp>_<profile>.mat`
holding one variable `datlog`.

### labTools functions this repo calls

| Caller (file › function) | labTools target |
|---|---|
| `HreflexMwaveMonitor/+hreflexMonitor/stepHreflexMonitor.m` › `stepHreflexMonitor` | `fun/+Hreflex/extractSnippets.m`, `fun/+Hreflex/computeAmplitudes.m` |
| `HreflexMwaveMonitor/testDetectStimArtifactOnline.m` (4 tests) | `fun/+Hreflex/extractStimArtifactIndsFromTrigger.m` |
| `HreflexMwaveMonitor/testHreflexMwaveMonitorReplay.m` | `+Hreflex/extractStimArtifactIndsFromTrigger`, `extractSnippets`, `computeAmplitudes` |
| `HreflexMwaveMonitor/+hreflexMonitor/hreflexSourceReplayC3D.m` | `btkReadAcquisition`, `btkGetAnalogs` — BTK deleted in labTools' working tree (kept at labTools tag `pre-ezc3d`); README points to `Z:\Nathan\btk` |
| `diagnostics/auditHreflexStimTiming.m` › `checkGroundTruth` | `btkReadAcquisition`, `btkGetAnalogs`, `btkGetAnalogFrequency`, `btkDeleteAcquisition` (guarded by `exist`) |
| `studies/BrainWalk/transferDataAndSaveC3D_BrainWalk.m`, `studies/NirsAutomaticityProtocol/transferDataAndSaveC3D_AutoStudy.m` | `fun/+dataMotion/processAndFillMarkerGapsSession.m`, `fun/+dataMotion/exportSessionToC3D.m` |
| `studies/C3/transferDataAndSaveC3D_PC2_C3.m` | `+dataMotion/exportSessionToC3D.m` |
| `studies/C3/RunProtocol_C3.m`, `RunProtocol_C3_Session2Bouts.m`, `studies/SpinalAdapt/RunProtocol_SpinalAdaptBouts.m`, `History-PilotStudy2/RunProtocol_SpinalAdaptBouts.m` | `+dataMotion/processAndFillMarkerGapsSession.m` |
| `studies/SpinalAdapt/History-PilotStudy1/SpinalAdaptProtocol.m` (commented out) | `dataMotion.processAndFillSmallMarkerGapsSession`, `reconstructAndLabelSession` — exist only in `+dataMotion/deprecated/`, not resolvable |
| X files: `controllers/Deprecated/SL_BF_findtargets_OG.m`, `archive/ghjkgjhh.m` | `fun/misc/calcangle.m`, `fun/eventExtraction/deleteShortPhases.m` |

labTools calls **no** function in this repo by name (its `FindKinHS`/
`FindKinTO` are local functions in `fun/eventExtraction/getEventsFromAngles.m`).
labTools' `+utils` (`normalityTestWithFig`) merges with this repo's
`+utils` without name clashes. No non-package `.m` name exists in both.

### labTools planning-doc formats

All three are at the labTools root (working-tree line counts).

- **`FUTURE.md`** (192 lines; uncommitted edits). `# Future Work`,
  intro, legend ("**Effort:** S = under a day, M = a few days, L = a week
  or more. **Value:** what the lab gains. **Risk:** chance that the change
  alters existing results or breaks callers…"), `## Contents`, a
  `## Top 9` table `| # | Item | Section | Effort | Value | Risk |`, then
  `## 1.`–`## 10.`. Section 1 table `| ID | Item | Effort | Value | Risk |`
  (IDs `O-1`…), sections 2–9 `| Item | Effort | Value | Risk |`.
  "Each section is sorted by value, then by effort." Example:
  `| O-1 | `loadSubject` and `reviseExperimentInfo` overwrite `<ID>RAW.mat` silently. … | S | High | Low |`.
- **`COMMENTED_CODE.md`** (343 lines). `# Commented-Out Code`; intro
  ("**Nothing has been deleted.**"; search for the block rather than
  trusting line numbers; sections grouped by clean-up milestone S1–S23,
  i.e. by folder); `## S<n>` sections with bullets
  ``- `<path>`: N line(s) in M block(s): <ranges>``; some sections add a
  `Total lines flagged: N` line or "Specific blocks worth a decision:".
- **`DEAD_FILES.md`** (356 lines; uncommitted edits). `# Dead-File
  Candidates`, intro and labels (fill `action` with keep/archive/delete/
  merge; before deleting grep `.m/.fig/.mlx/.md/.txt` and check feval,
  str2func, GUIDE callbacks), sections A–D: A `| file | lines | verified | action |`;
  B `| file | kind | lines | verified | action |`; C `| file | referenced from |`;
  D `| file | evidence | note |` with `### <milestone> (added <date>)`
  subsections and an "Evidence: `git grep -w` … at <hash>" sentence.

## Commented-code seeds

Blocks of 3+ commented-out code lines (and notable toggles), outside X.
Nothing is deleted; this is a starting list. Size = lines.

| path | anchor | size | evidence | confidence |
|---|---|---|---|---|
| `AdaptationGUI.m` | `%{ … %}` between `SaveAs_textbox_CreateFcn` and `SelectProfile_menu_CreateFcn` | 38 | `function SelectProfile_menu_Callback(...)`; control no longer in `.fig` | high |
| `AdaptationGUI.m` | `AdaptationGUI_OpeningFcn` | 7 | `% function flashbutton(handles)` | high |
| `AdaptationGUI.m` | `AdaptationGUI_OutputFcn` | 8 + 4 | `% global flasher`, `% global TrialNum` | high |
| `AdaptationGUI.m` | `Execute_button_Callback`, EMG/Nexus start | 6, 12, 20 | `XServer.AppActivate(...)`, robot clicks, UDP `dsp.UDPSender`; superseded by serial-port pulse | high |
| `AdaptationGUI.m` | `Execute_button_Callback`, case 8 | 5 | `Speed_audioFeedback(...)`; "Previous controller code below (obsolete)" | high |
| `AdaptationGUI.m` | `Execute_button_Callback`, stop capture | 3, 7 | `XServer.SendKeys('^s')` | high |
| `AdaptationGUI.m` | `Stop_button_Callback` | 7 | `% if STOP` | high |
| `AdaptationGUI.m` | `SaveAs_button_Callback` | 7 | `% global profilename` | med |
| `AdaptationGUI.m` | `Incline_Callback` (whole body) | 4 | `% uiwait(msgbox(['Warning!...` | high |
| `AdaptationGUI.m` | `figure1_WindowKeyPressFcn`, "Update the feedback figure" | 11, 6, 7 | `RFBClicker=1;`; "Uncomment to go back to previous perception study" | high |
| `AdaptationGUI.m` | `figure1_WindowButtonDownFcn` (whole body) | 32 | `% global enableMemory` … `switch keypress` | high |
| `controllers/Dulce_grad_betarev2.m` | body, `%% Main loop` | 3, 3, 4, 4, 5 | `disp(warning)`, `% catch ME`; stray `%}` at end of file | high |
| `controllers/HreflexOGWithAudio.m` (F) | header area | 3 | `canStimR = true;` — "FIXME: If getting stimulated too much, turn this block on." | high |
| `controllers/HreflexOGWithAudio.m` (F) | `%% Open the port to talk to Arduino`; data-structure init | 5, 3, 4, 5 | `% tic;`, `% histL=nan(1,50);` | high |
| `controllers/HreflexOGWithAudio.m` (F) | `%% added by Yashar to count steps OG…` | 124 | `body_y_pos(frameind.Value) = ...` (old marker-based OG feedback) | high |
| `controllers/HreflexOGWithAudio.m` (F) | `%% Implementation of H-Reflex Stimulation During OG Walking` | 4 | `if (mod(RstepCount,stimInterval) == 7)` (FIXME) | high |
| `controllers/NirsAutomaticityAssessment.m` (F) | `%% Set up task sequence…`; `%% added by Yashar…` | 7, 8, 4, 5, 5 | `Client.LoadViconDataStreamSDK();`, TCP `% try` | high/med |
| `controllers/OGNBackTask.m` (F) | randomization-order section | 7, 5, 6, 6 | `% condOption = 1; condOrder = load(...)` (Options 1–4; 5 active) | high |
| `controllers/OGNBackTask.m` (F) | `%% Set up task sequence…` | 14 | `% if contains(trialType,'Standing Familarization')` | high |
| `controllers/OGNBackTask.m` (F) | `%% set up from previous code` | 11 blocks, 4–30 each (~118) | `% paramLHS=0;`; "Consider delete", "-- not used" | high |
| `controllers/OGNBackTask.m` (F) | `%% Main loop` | 9, 41 | `md_LANK=MyClient.GetMarkerGlobalTranslation(...)`; "Maybe delete??" | high |
| `controllers/OGNBackTask.m` (F) | `%% Check if can remove, we don't need this for speed feedback.` | 72 | `set(ghandle.text25,...)` | high |
| `controllers/OGNBackTask.m` (F) | advancing-logic section; `%% Closing routine` | 3, 3, 3, 10 | `currentIndex = 1; %reset`; "Consider delete" | med/high |
| `controllers/SelfSelectedSpeed.m` | `%% Main loop` | 3, 4, 10, 6 | `HANDRAIL_X = MyClient.GetDeviceOutputValue(...)`; stray `%}` | high |
| `controllers/SelfSelectedSpeed_NumPad.m` | `%% Main loop`, `%{ … %}` | 72 + 6 | `new_stanceL=Fz_L.Value<-FzThreshold;` | high |
| `controllers/controlSpeedWithSteps_PercAdap.m` | preamble | 13, 49 | `ff=figure(...)`, patch shading; "OLD-MAYBE DELETE" | high |
| `controllers/controlSpeedWithSteps_PercAdap.m` | Nexus init `try` | 11, 5 | `% [MyClient] = openNexusIface();` (replaced by DataStream SDK) | high |
| `controllers/controlSpeedWithSteps_PercAdap.m` | `%% Main loop` | 131; 13, 10, 4, 26, 7 | `%Read markers: sn=MyClient.GetSubjectName(0)`; "NO LONGER ALLOWING SINGLE L…" | high |
| `controllers/controlSpeedWithSteps_PercAdap.m` | `%% HURRY UP, Slow Poke!`; `%% New Stuff from Carly and Marcela` | 4, 8, 47 | `if (RstepCount<N-1 ...`; "OLD-MIGHT DELETE LATER" | high |
| `controllers/controlSpeedWithSteps_PercAdap.m` | end of file, after the function's closing code | 192 | `% %% Closing routine` (duplicate closing incl. `save`) | high |
| `controllers/controlSpeedWithSteps_WeberPerceptionFaster.m` | Nexus init; `%% Main loop`; `%% HURRY UP…`; time-window check; `%% New Stuff…`; `%% Closing routine` | 15 blocks, 3–27 each (~100) | `openNexusIface`, `display('bob')` | high |
| `controllers/controlSpeedWithSteps_edit1.m`, `controlSpeedWithSteps_edit1_AudioCountDown.m` (F) | Nexus init; preamble; `%% Main loop` | 10, 3, 4, 3, 5 (each file) | `% [MyClient] = openNexusIface();` | high |
| same two files | "This section was on", `%{ … %}` | 29 (each) | periodic `sendTreadmillPacket` keep-alive | high |
| `controllers/controlSpeedWithSteps_selfSelect.m` | Nexus init; `%% Main loop`; `%% Closing routine` | 8 blocks, 3–14 each (~63) | `eval(['aux=datlog.Markers.' mn{l} ';'])` | high |
| `controllers/controlSpeedWithSteps_selfSelect_OneClick.m` | Nexus init; `%% Main loop`; `%% New Stuff…`; `%% Closing routine` | 15 blocks, 3–21 each (~120) | `if velL(Index) < velR(Index) & LFBClicker==1` | high |
| `+utils/transferData.m` (F) | end of file | 9 | `% function areIdentical = areFilesIdentical(file1,file2)` (call also commented out) | high |
| `manualLoadProfile.m` (F) | `manualLoadProfile` | 7 | `% ylim([0 2.0]);` | high |
| `studies/BrainWalk/BrainWalkProtocol.m` (F) | `%% Logic to auto advance for alphabet task` (end) | 28 | `% if currCond == -1` | high |
| `studies/BrainWalk/GenerateNBackSequence.m`, `GenerateNBackSequence_3back.m` (F) | `%% 3. Test…`; `%% OLD - Brute force, try untill I satisfy req` | 3; 168 (each) | `% rng(2000)` | high |
| `studies/BrainWalk/transferDataAndSaveC3D_BrainWalk.m` (F) | `%% Gather user input on session info…` | 4, 12 | `% if PCNum == 1`; "this is obsolete now" | high |
| `studies/C3/generateProfiles_C3.m` | `generateProfiles_C3` | 4 | `% save(...'TM_Baseline_Slow'...)` — "NOT USED DURING C3 EXPERIMENT" | high |
| `studies/NirsAutomaticityProtocol/testHeadphoneVolume.m` | `%% Stop playing sample audio…` | 4 | `% replay = audioplayer(...)` | high |
| `studies/SpinalAdapt/History-PilotStudy1/GenerateProfileSpinalStudy.m` | `GenerateProfileSpinalStudy` | 4 | `%generate profile for the split trains, POST` | med |
| `studies/SpinalAdapt/History-PilotStudy1/SpinalAdaptProtocol.m` | `%% EXPERIMENTER: Before each experiment…` | 3 | `%for healthy controls, fast = dominant` | med |
| `studies/Weber Perception/datlogSummarizeTemp.m` | `%% Parse datlog…`; `%% Find reaction times…` | 4, 5 | `% vDtemp = vD;` | med |
| `studies/Weber Perception/participantEligibility*.m` (5 variants) | `%% Select the file…`; `%% Define quantities of interest`; `%% Logistic fit for slow session` | 6, 4, 3, 45 (each) | `% writetable(trialData,…)`, `% f1=figure(1);` | high |
| `studies/Weber Perception/participantEligibilityFaster.m` | `%% load datlog`; `%% Define quantities…`; `%% Figure 2…` | 7, 11, 8 | `% if fast == 'y'` | high |
| `HreflexStimArduino/triggerStimWithGaitStateMachine_SpeedIndependent/…SpeedIndependent.ino` (L) | `updateGaitEventStateMachine`, cases 1 and 2 | 7, 7 | `// if (LTO) { phase = 2; numStepsL++;` — "TODO: consider reimplementing if beneficial" | high |
| same | file-scope globals | 3 | `// int freqStim = 1; // bool canStimL = false;` | high |
| same | `loop` | 1 | `// logForceCSV();` — **no `logForceCSV` exists; uncommenting breaks the build** | high |
| same | `updateGaitEventStateMachine` | 2 + 1 | `// filtL += alphaLPF*…`, `// logForceData(leftForce,rightForce);` (the `logForceData` header says "in loop()"; it is in `updateGaitEventStateMachine`) | high |
| same | `updateGaitEventStateMachine`, `triggerStimulation` | 1 each | `// canStimL = true;` — "Use following conditions if troubleshooting" | high |

**Toggles (1–2 lines) in controllers:** `% acc=400;` (`controlSpeedWithSteps_edit1`,
`_edit1_AudioCountDown`; "Changed by Dulce to test patients with stroke in
the cerebellum"); `%smoothStop(t)` (`_edit1_AudioCountDown` closing retry
loop); `% closeTreadmillComm(t);` (`NirsAutomaticityAssessment` closing);
`% fopen(ss);fclose(ss);` and `% disp(eventDisplayString)` (`nirsEvent`;
"commenting out to limit print statement and speed up runtime");
`% keyboard` (`HreflexOGWithAudio`, `_edit1_AudioCountDown`); `% drawnow;`
(`HreflexOGWithAudio` main loop).

## Dead-file seeds

Starting list. Dynamic references checked: `feval`, `str2func`, `eval`,
GUIDE callbacks, `popupmenu2` strings (decoded from `AdaptationGUI.fig`),
protocol scripts' slot selections, docs naming manual tools, tests, and
labTools (labTools calls nothing here by name). A controller with a GUI
slot is not dead by reference alone; slot use by protocol scripts:

| Slot | Controller | Set by protocol scripts |
|---|---|---|
| 1 | `controlSpeedWithSteps_edit1` | none |
| 2/3/4 | `controlSpeedWithSteps_selfSelect` | none |
| 5 | `SelfSelectedSpeed` | none (cannot run) |
| 6 | `SelfSelectedSpeed_NumPad` | none (cannot run) |
| 7 | `controlSpeedWithSteps_selfSelect_OneClick` | none |
| 8 | `HreflexOGWithAudio` (no H-reflex) | BrainWalk, both C3, 3 NirsAutomaticity TM protocols, SpinalAdapt current |
| 9 | `controlSpeedWithSteps_PercAdap` | none |
| 10 | `NirsAutomaticityAssessment` | BrainWalk, `testNirsAutomaticityAssessmentProtocol` |
| 11 | `controlSpeedWithSteps_edit1_AudioCountDown` | BrainWalk, both C3, 3 NirsAutomaticity TM protocols, SpinalAdapt current, PilotStudy1 |
| 12 | `Dulce_grad_betarev2` | none (cannot run) |
| 13 | `OGNBackTask` | BrainWalk |
| 14 | `NirsHreflexArduinoOpenLoopWithAudio` | SpinalAdapt current, `runWalkingCalibrations`, PilotStudy1, PilotStudy2 |
| 15 | `controlSpeedWithSteps_WeberPerceptionFaster` | none |
| 16 | `HreflexOGWithAudio` (H-reflex) | SpinalAdapt History pilots only |

| path | anchor | size | evidence | confidence |
|---|---|---|---|---|
| `FindKinHS.m`, `FindKinTO.m` | whole file | 2 files | only callers are X files (`archive/ghjkgjhh.m`, `controllers/Deprecated/SL_BF_findtargets_OG.m`); labTools has its own local copies; docs still call them active | high |
| `controllers/Dulce_grad_betarev2.m` | whole file (slot 12) | 1 | no protocol; calls undefined `openNexusIface`/`NexusGetFrame`; last change 2023 | high |
| `controllers/SelfSelectedSpeed.m` | whole file (slot 5) | 1 | same undefined Nexus calls; last change 2018 | high |
| `controllers/SelfSelectedSpeed_NumPad.m` | whole file (slot 6) | 1 | same; unchanged since 2016 | high |
| `controllers/SelfSelectedSpeedsRecord.mat` | whole file | 1 | output of `SelfSelectedSpeed`'s `save` into the current folder; never loaded; committed 2018 | high |
| `controllers/controlSpeedWithSteps_selfSelect.m`, `_selfSelect_OneClick.m`, `_PercAdap.m`, `_WeberPerceptionFaster.m` | whole file (slots 2–4, 7, 9, 15) | 4 | no protocol script; studies completed | med (dormant) |
| `controllers/controlSpeedWithSteps_edit1.m` | whole file (slot 1) | 1 | no protocol script; documented as general/standalone; edited 2026-07 | low |
| `AdaptationGUI.m` | `SaveAs_textbox_Callback`, `SaveAs_textbox_CreateFcn`, `SaveAs_button_Callback`, `SelectProfile_menu_CreateFcn`, `AudioFeedback_checkbox_Callback` | 5 callbacks | controls absent from `AdaptationGUI.fig` (GUIDE callback names; removal needs a `.fig` change) | high |
| `studies/Weber Perception/participantEligibility_Backup02-23-2022.m`, `participantEligibilityV2_Backup02-23-2022.m` | whole file | 2 | no references | high |
| `studies/Weber Perception/participantEligibilityFaster.m`, `participantEligibilitySlowest.m` | whole file | 2 | no references; README lists only `participantEligibility.m` | med (manual variants) |
| `studies/Weber Perception/participantEligibility.m` | whole file | 1 | in README; refers to a nonexistent `processDatlogs.m` | low (manual) |
| `studies/NirsAutomaticityProtocol/TestUDP.m`, `UDPPythonExample.txt` | whole file | 2 | no references; `TestUDP` uses undefined variables (copy of commented-out AdaptationGUI code) | high |
| `studies/NirsAutomaticityProtocol/HistoryV1_MAU_TMProtocol_LongBrk.m` | whole file | 1 | no references; historical | high |
| `studies/NirsAutomaticityProtocol/MAU_TMProtocol_ShortBrk.m` | whole file | 1 | no references; README lists only `NirsAutomaticityStudyTMProtocol` | med |
| `studies/NirsAutomaticityProtocol/testHeadphoneVolume.m`, `testNirsAutomaticityAssessmentProtocol.m` | whole file | 2 | manual hardware scripts, not unit tests; study completed | med |
| `studies/BrainWalk/History/computeThroughput.m` (F) | whole file | 1 | no references | high |
| `studies/BrainWalk/History/GenerateNBackSpeedProfileFromPreferred.m` (F) | whole file | 1 | no references; unfinished stub (never saves; mismatched concatenation) | high |
| `studies/BrainWalk/GenerateAlphabetDTOrder_BrainWalk.m`, `GenerateNBackSequence_3back.m` (F) | whole file | 2 | one-off generators; outputs hard-coded elsewhere / not loaded | med |
| `studies/BrainWalk/DataSheetPageToPrint.m`, `GenerateNBackCondOrders.m`, `GenerateNBackSequence.m` (F) | whole file | 3 | manual/provenance tools (README lists the generators) | low |
| `studies/SpinalAdapt/History-PilotStudy1/*`, `History-PilotStudy2/*` | whole folder | 4 | listed in the SpinalAdapt README history table; PilotStudy2 runner called by nothing | med (historical) |
| `diagnostics/TroubleshootBertecTreadmillForcePlateDrift.m` | whole file | 1 | no references; hard-coded 2025-05-17 `Z:\` paths | med (one-off) |
| `controllers/AudioInstructionsMP3/ShortBeep1.mp3`, `ShortBeep2.mp3`, `walk1Long.mp3`–`walk8Long.mp3` | whole file | 10 | referenced nowhere (including Deprecated) | high |
| `controllers/AudioInstructionsMP3/walk4.mp3`–`walk8.mp3` | whole file | 5 | only `controllers/Deprecated/Deprecated_OGNBackTaskBackupCopy.m` | high |
| `controllers/AudioInstructionsMP3/TMStartNow.mp3` | whole file | 1 | only `controllers/Deprecated/NirsHreflexOpenLoopWithAudio.m` | high |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/3-back/*` | whole folder | 36 | `_3back`/`_newlogic` names loaded by no code | high (provenance) |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/*Expected_fullInterStimIntervals*.{png,fig}` | whole file | — | generator outputs, never read | high (provenance) |
| `studies/BrainWalk/BrainWalk-n-back-stimulus/normal-*.mat`, `pseudo-*.mat`, other `n-back-condOrder-*.mat` (6) | whole file | — | not loaded by active code (`pseudo` used for BW02V05/BW04V05 per an `ISIRandMethod` comment; others only in commented `OGNBackTask` options) | med (provenance) |
| `studies/BrainWalk/BrainWalk_AlphabetDT_A_TaskOrders.mat` | whole file | 1 | written by the generator, never loaded | med |
| `PyAdaptationGUI/` | whole folder | 2155 | 2016 Python GUI; last commit 2016-09-28; mostly py2exe `dist/`/`build/` output; nothing references it | high |

Not dead (verified callers): `manualLoadProfile`, `parseEventsFromSpeeds`,
`smoothStop`, `+utils/*`, `ISIRandMethod`, `NBackHelper` (generators),
`probeViconDataStreamDevices`/`runHreflexMwaveMonitor` (README manual entry
points), every test file, every other mp3 and `assets/*`.

## Baseline checks

Run 2026-12-02 on `cleanup/2026-12` = `7d38294`, MATLAB R2024a
(`matlab -batch`, one at a time). MATLAB's startup path already includes
labTools (it warns that `labTools\fun\ext\BTK` no longer exists).

### Tooling

| Tool | Status |
|---|---|
| `matlab` | on PATH: `C:\Program Files\MATLAB\R2024a\bin\matlab` |
| `arduino-cli` | **not** on PATH → `.ino` edits limited to comments and leading indentation |

### Tests

All 9 suites are function-based (`functiontests(localfunctions)`). Run from
the repo root. **Do not use `addpath(genpath(pwd))`:** the git-ignored
`scratch/` folder holds stub `questdlg.m`/`inputdlg.m`/`errordlg.m` that
shadow MATLAB's dialogs, plus stale copies of controllers.

| # | Command | Result |
|---|---|---|
| 1 | `matlab -batch "addpath(pwd); results = runtests('testBuildDatlogFrameTable.m'); assertSuccess(results)"` | 10 passed |
| 2 | `matlab -batch "addpath(pwd, fullfile(pwd,'controllers')); results = runtests('controllers/testParseStimEcho.m'); assertSuccess(results)"` | 10 passed |
| 3 | `matlab -batch "addpath(pwd, fullfile(pwd,'HreflexMwaveMonitor')); results = runtests({'HreflexMwaveMonitor/testAssembleLiveChunk.m','HreflexMwaveMonitor/testComputeMwaveAlert.m','HreflexMwaveMonitor/testComputeMwaveTolerance.m','HreflexMwaveMonitor/testMapHreflexAnalogChannels.m'}); assertSuccess(results)"` | 21 passed |
| 4 | `matlab -batch "addpath(pwd, fullfile(pwd,'HreflexMwaveMonitor'), 'C:\Users\nwb18\Documents\Src\labTools\fun'); results = runtests({'HreflexMwaveMonitor/testDetectStimArtifactOnline.m','HreflexMwaveMonitor/testHreflexMwaveMonitorReplay.m','HreflexMwaveMonitor/testRunHreflexMwaveMonitorLive.m'}); assertSuccess(results)"` | 17 passed, 1 incomplete: `testHreflexMwaveMonitorReplay/testReplayAgainstRealCalibrationC3D` (skipped by design unless env var `HREFLEX_REPLAY_TEST_C3D` names a real C3D; also needs BTK) |

**Totals: 59 tests, 58 passed, 0 failed, 1 incomplete.** Suite 4 ran
against labTools `ef114b27` with 235 uncommitted paths. Not automated:
`studies/NirsAutomaticityProtocol/TestUDP.m`, `testHeadphoneVolume.m`,
`testNirsAutomaticityAssessmentProtocol.m` (hardware scripts).

### Line endings

Index: LF for every text file (`* text=auto`). Working tree: CRLF
(`core.autocrlf=true`) except these 18 files, which are LF in the working
tree (`git ls-files --eol` shows `i/lf w/lf`). Re-run
`git ls-files --eol | grep -v PyAdaptationGUI` after each milestone and
diff against this list:

`+utils/transferData.m`, `+utils/transferDataSess.m`, `.claudeignore`,
`FindKinHS.m`, `FindKinTO.m`, `archive/README.md`, `controllers/nirsEvent.m`,
`parseEventsFromSpeeds.m`, `smoothStop.m`, `studies/BrainWalk/README.md`,
`studies/C3/README.md`, `studies/NirsAutomaticityProtocol/README.md`,
`studies/Perceptual Adaptation/README.md`, `studies/README.md`,
`studies/SpinalAdapt/generateProfile_SixMinuteWalk.m`,
`studies/SpinalAdapt/generateProfiles_SpinalAdaptBouts.m`,
`studies/SpinalAdapt/transferData_SpinalAdaptBouts.m`,
`studies/Weber Perception/README.md`.

All other non-PyAdaptationGUI text files: `i/lf w/crlf` (153; 154 with
`+utils/README.md`, added in M1 batch 2); binaries `-text` (152).

### Markdown line counts

| File | At M0 | After M1 batch 8 |
|---|---|---|
| `studies/SpinalAdapt/README.md` | 961 | 959 |
| `CONTRIBUTING.md` | 655 | 682 |
| `EXPERIMENT_SETUP.md` | 489 | 522 |
| `HreflexStimArduino/README.md` | 444 | 450 |
| `CLAUDE.md` | 382 | 387 |
| `HreflexMwaveMonitor/README.md` | 240 | 228 |
| `HreflexMappingTool/README.md` | 194 | 195 |
| `README.md` | 129 | 139 |
| `archive/README.md` | 99 | 99 |
| `controllers/README.md` | 82 | 89 |
| `studies/BrainWalk/README.md` | 47 | 47 |
| `studies/C3/README.md` | 41 | 39 |
| `studies/NirsAutomaticityProtocol/README.md` | 38 | 44 |
| `studies/Weber Perception/README.md` | 36 | 43 |
| `studies/Perceptual Adaptation/README.md` | 34 | 38 |
| `studies/README.md` | 20 | 20 |
| `+utils/README.md` | new in M1 batch 2 | 41 |

### F-tier over-long lines (recorded, not fixed)

Lines longer than 76 characters. Code lines may never be wrapped in F;
full-line comment lines may be.

| path | lines | code > 76 | comment > 76 |
|---|---|---|---|
| `+utils/transferData.m` | 92 | 0 | 1 |
| `+utils/transferDataSess.m` | 56 | 0 | 0 |
| `controllers/HreflexOGWithAudio.m` | 1105 | 110 | 76 |
| `controllers/NirsAutomaticityAssessment.m` | 752 | 103 | 17 |
| `controllers/OGNBackTask.m` | 1090 | 136 | 117 |
| `controllers/controlSpeedWithSteps_edit1_AudioCountDown.m` | 669 | 100 | 20 |
| `controllers/generateNbackRestEventString.m` | 24 | 1 | 1 |
| `controllers/generateNirsRestEventString.m` | 46 | 1 | 2 |
| `controllers/nirsEvent.m` | 64 | 0 | 0 |
| `manualLoadProfile.m` | 65 | 1 | 0 |
| `smoothStop.m` | 50 | 2 | 1 |
| `studies/BrainWalk/BrainWalkProtocol.m` | 605 | 140 | 6 |
| `studies/BrainWalk/DataSheetPageToPrint.m` | 10 | 3 | 0 |
| `studies/BrainWalk/GenerateAlphabetDTOrder_BrainWalk.m` | 74 | 9 | 4 |
| `studies/BrainWalk/GenerateNBackCondOrders.m` | 174 | 18 | 8 |
| `studies/BrainWalk/GenerateNBackSequence.m` | 572 | 97 | 59 |
| `studies/BrainWalk/GenerateNBackSequence_3back.m` | 574 | 99 | 59 |
| `studies/BrainWalk/History/GenerateNBackSpeedProfileFromPreferred.m` | 27 | 1 | 1 |
| `studies/BrainWalk/History/computeThroughput.m` | 53 | 2 | 0 |
| `studies/BrainWalk/ISIRandMethod.m` | 10 | 0 | 2 |
| `studies/BrainWalk/NBackHelper.m` | 245 | 24 | 32 |
| `studies/BrainWalk/transferDataAndSaveC3D_BrainWalk.m` | 205 | 28 | 5 |

### checkcode baseline

`checkcode(file, '-id')` on all 141 tracked `.m` files: **5381 messages**.

| Tier | Files | Messages |
|---|---|---|
| F | 22 | 442 |
| D | 1 | 5 |
| L | 18 | 1023 |
| C | 25 | 260 |
| O | 32 | 4 |
| X | 43 | 3647 |

Top message IDs: `TNOW1` 1030, `NASGU` 803, `GVMIS` 647, `ASGLU` 512,
`INUSD` 398, `CLOCK` 327, `DETIM` 256, `DATST` 180, `AGROW` 173,
`NBRAK1` 125, `NBRAK2` 95, `NANMEAN` 80, `NOPRT` 64, `OR2` 56, `AND2` 48,
`EVLDOT` 48, `LOAD` 45, `BDSCA` 36, `NUSED` 35, `UNRCH` 34,
`NANMEDIAN` 32, `SAGROW` 32, `NOPTS` 31, `EVLEQ` 28, `REDEFGI` 25,
`NCOMMA` 21, `FNDEF` 19, `ST2NM` 18, `DISPLAYPROG` 17, `GPFST` 17,
`NANSTD` 17, `TNOW2` 16, `SERIAL` 12, `SPERR` 12, `TLEV` 11, `CLALL` 10,
`NOSEMI` 10, `REDEFGG` 8, `RPMTF` 8, `ALIGN` 6, `BDFIL` 6, `SPRINTFN` 6,
`KEYBOARDFUN` 5, `MEXCEP` 5, `DATNM` 3, `STRNU` 3, `IFBDUP` 2, `NCHKN` 2,
`NOCOMMA` 2, `EXIST` 1, `JAPIMATHWORKS` 1, `LNGNM` 1, `MINV` 1, `SYNER` 1.
The single `SYNER` (parse error) is in X
(`controllers/Deprecated/SelfSelectedSpeed_practiceDulce.m`). Of the 19
`FNDEF` (function name ≠ file name), 18 are X; the other is F
(`controllers/controlSpeedWithSteps_edit1_AudioCountDown.m` declares
`controlSpeedWithSteps_edit1`; renaming is not allowed).

Per file (`path | tier | messages`):

| path | tier | messages |
|---|---|---|
| `+utils/buildDatlogFrameTable.m` | O | 0 |
| `+utils/extractSpeedsNMWT.m` | L | 0 |
| `+utils/transferData.m` | F | 1 |
| `+utils/transferDataSess.m` | F | 0 |
| `AdaptationGUI.m` | L | 250 |
| `FindKinHS.m` | O | 0 |
| `FindKinTO.m` | O | 0 |
| `HreflexMappingTool/HreflexMappingTool.m` | L | 5 |
| `HreflexMwaveMonitor/+hreflexMonitor/assembleLiveChunk.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/computeMwaveAlert.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/computeMwaveTolerance.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/createMonitorFigure.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/detectStimArtifactOnline.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/generateSyntheticHreflexTrial.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/hreflexSourceDataStream.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/hreflexSourceReplayC3D.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/mapHreflexAnalogChannels.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/probeViconDataStreamDevices.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/promptHreflexBaseline.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/promptHreflexMuscle.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/runHreflexMwaveMonitor.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/runHreflexMwaveMonitorLive.m` | O | 1 |
| `HreflexMwaveMonitor/+hreflexMonitor/stepHreflexMonitor.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/trimMonitorBuffers.m` | O | 0 |
| `HreflexMwaveMonitor/+hreflexMonitor/updateMonitorFigure.m` | O | 0 |
| `HreflexMwaveMonitor/testAssembleLiveChunk.m` | O | 0 |
| `HreflexMwaveMonitor/testComputeMwaveAlert.m` | O | 0 |
| `HreflexMwaveMonitor/testComputeMwaveTolerance.m` | O | 0 |
| `HreflexMwaveMonitor/testDetectStimArtifactOnline.m` | O | 0 |
| `HreflexMwaveMonitor/testHreflexMwaveMonitorReplay.m` | O | 0 |
| `HreflexMwaveMonitor/testMapHreflexAnalogChannels.m` | O | 0 |
| `HreflexMwaveMonitor/testRunHreflexMwaveMonitorLive.m` | O | 2 |
| `HreflexStimArduino/LogForcesArduinoSerial.m` | O | 0 |
| `archive/AdaptationGUI_06222022WorkingCopyUsingEMGWorks.m` | X | 237 |
| `archive/AdaptationGUI_BackUp_PreQuarantine_03_10_2020.m` | X | 226 |
| `archive/AdaptationGUI_Backup9_13_2019.m` | X | 175 |
| `archive/AdaptationGUI_EMGWorksChanges.m` | X | 222 |
| `archive/AdaptationGUI_selfControl.m` | X | 113 |
| `archive/RER.m` | X | 0 |
| `archive/SLPipeline.m` | X | 0 |
| `archive/eulers.m` | X | 6 |
| `archive/getPayload_wda.m` | X | 2 |
| `archive/getkeywait.m` | X | 3 |
| `archive/ghjkgjhh.m` | X | 20 |
| `archive/kbhit.m` | X | 5 |
| `controllers/Deprecated/Deprecated_OGNBackClick_controlSpeedWithSteps_selfSelect_OneClick.m` | X | 153 |
| `controllers/Deprecated/Deprecated_OGNBackTaskBackupCopy.m` | X | 109 |
| `controllers/Deprecated/NirsHreflexOpenLoopWithAudio.m` | X | 118 |
| `controllers/Deprecated/SL_BF_findtargets.m` | X | 45 |
| `controllers/Deprecated/SL_BF_findtargets_OG.m` | X | 55 |
| `controllers/Deprecated/SL_BF_findtargets_OG_old.m` | X | 46 |
| `controllers/Deprecated/SelfSelectedSpeed_practiceDulce.m` | X | 82 |
| `controllers/Deprecated/SelfSelectedSpeed_swing.m` | X | 104 |
| `controllers/Deprecated/SelfSelectedSpeed_swing_rev2.m` | X | 79 |
| `controllers/Deprecated/SelfSelectedSpeed_swing_rev3.m` | X | 28 |
| `controllers/Deprecated/Speed_audioFeedback.m` | X | 107 |
| `controllers/Deprecated/controlSpeedWithSteps_edit1_NbackTM.m` | X | 95 |
| `controllers/Deprecated/controlSpeedWithSteps_edit1_old.m` | X | 41 |
| `controllers/Deprecated/controlSpeedWithSteps_edit2.m` | X | 24 |
| `controllers/Deprecated/controlSpeedWithSteps_maxAccel.m` | X | 46 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelectFast.m` | X | 100 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelectUnsigned_bak.m` | X | 61 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_BADBackup_9_23_2019.m` | X | 100 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_Backup.m` | X | 95 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_Backup9_13_2019.m` | X | 95 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_Backup9_18_2019.m` | X | 100 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_OneClick_02-19-2020.m` | X | 111 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_OneClick_Adap.m` | X | 112 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_OneClick_BADBackup_9_23_2019.m` | X | 99 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_OneClick_Backup1-15-2020.m` | X | 110 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_OneClick_backup3-06-24.m` | X | 152 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_bak.m` | X | 58 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_bak_01082016.m` | X | 99 |
| `controllers/Deprecated/controlSpeedWithSteps_selfSelect_bak_20160801.m` | X | 99 |
| `controllers/Deprecated/controlbytime.m` | X | 52 |
| `controllers/Deprecated/controlbytime2.m` | X | 63 |
| `controllers/Dulce_grad_betarev2.m` | L | 72 |
| `controllers/HreflexOGWithAudio.m` | F | 81 |
| `controllers/NirsAutomaticityAssessment.m` | F | 107 |
| `controllers/NirsHreflexArduinoOpenLoopWithAudio.m` | D | 5 |
| `controllers/OGNBackTask.m` | F | 63 |
| `controllers/SelfSelectedSpeed.m` | L | 73 |
| `controllers/SelfSelectedSpeed_NumPad.m` | L | 13 |
| `controllers/controlSpeedWithSteps_PercAdap.m` | L | 175 |
| `controllers/controlSpeedWithSteps_WeberPerceptionFaster.m` | L | 178 |
| `controllers/controlSpeedWithSteps_edit1.m` | L | 11 |
| `controllers/controlSpeedWithSteps_edit1_AudioCountDown.m` | F | 95 |
| `controllers/controlSpeedWithSteps_selfSelect.m` | L | 93 |
| `controllers/controlSpeedWithSteps_selfSelect_OneClick.m` | L | 149 |
| `controllers/generateNbackRestEventString.m` | F | 0 |
| `controllers/generateNirsRestEventString.m` | F | 0 |
| `controllers/nirsEvent.m` | F | 0 |
| `controllers/parseStimEcho.m` | L | 0 |
| `controllers/testParseStimEcho.m` | O | 0 |
| `diagnostics/TroubleshootBertecTreadmillForcePlateDrift.m` | O | 0 |
| `diagnostics/auditHreflexStimTiming.m` | O | 0 |
| `manualLoadProfile.m` | F | 2 |
| `parseEventsFromSpeeds.m` | L | 0 |
| `smoothStop.m` | F | 1 |
| `studies/BrainWalk/BrainWalkProtocol.m` | F | 22 |
| `studies/BrainWalk/DataSheetPageToPrint.m` | F | 0 |
| `studies/BrainWalk/GenerateAlphabetDTOrder_BrainWalk.m` | F | 1 |
| `studies/BrainWalk/GenerateNBackCondOrders.m` | F | 7 |
| `studies/BrainWalk/GenerateNBackSequence.m` | F | 27 |
| `studies/BrainWalk/GenerateNBackSequence_3back.m` | F | 28 |
| `studies/BrainWalk/History/GenerateNBackSpeedProfileFromPreferred.m` | F | 3 |
| `studies/BrainWalk/History/computeThroughput.m` | F | 1 |
| `studies/BrainWalk/ISIRandMethod.m` | F | 0 |
| `studies/BrainWalk/NBackHelper.m` | F | 2 |
| `studies/BrainWalk/transferDataAndSaveC3D_BrainWalk.m` | F | 1 |
| `studies/C3/RunProtocol_C3.m` | C | 2 |
| `studies/C3/RunProtocol_C3_Session2Bouts.m` | C | 2 |
| `studies/C3/generateProfiles_C3.m` | C | 0 |
| `studies/C3/transferDataAndSaveC3D_PC2_C3.m` | C | 0 |
| `studies/C3/transferData_PC1_C3.m` | C | 0 |
| `studies/NirsAutomaticityProtocol/HistoryV1_MAU_TMProtocol_LongBrk.m` | C | 23 |
| `studies/NirsAutomaticityProtocol/MAU_TMProtocol_ShortBrk.m` | C | 24 |
| `studies/NirsAutomaticityProtocol/NirsAutomaticityStudyTMProtocol.m` | C | 15 |
| `studies/NirsAutomaticityProtocol/TestUDP.m` | C | 0 |
| `studies/NirsAutomaticityProtocol/testHeadphoneVolume.m` | C | 1 |
| `studies/NirsAutomaticityProtocol/testNirsAutomaticityAssessmentProtocol.m` | C | 1 |
| `studies/NirsAutomaticityProtocol/transferDataAndSaveC3D_AutoStudy.m` | C | 0 |
| `studies/Perceptual Adaptation/GeneratePartialProfile.m` | C | 15 |
| `studies/SpinalAdapt/History-PilotStudy1/GenerateProfileSpinalStudy.m` | C | 24 |
| `studies/SpinalAdapt/History-PilotStudy1/SpinalAdaptProtocol.m` | C | 11 |
| `studies/SpinalAdapt/History-PilotStudy2/RunProtocol_SpinalAdaptBouts.m` | C | 3 |
| `studies/SpinalAdapt/History-PilotStudy2/generateProfiles_SpinalAdaptBouts.m` | C | 13 |
| `studies/SpinalAdapt/RunProtocol_SpinalAdaptBouts.m` | L | 3 |
| `studies/SpinalAdapt/generateProfile_SixMinuteWalk.m` | L | 0 |
| `studies/SpinalAdapt/generateProfiles_SpinalAdaptBouts.m` | L | 0 |
| `studies/SpinalAdapt/runWalkingCalibrations.m` | L | 1 |
| `studies/SpinalAdapt/transferData_SpinalAdaptBouts.m` | L | 0 |
| `studies/Weber Perception/GeneratePartialProfile.m` | C | 15 |
| `studies/Weber Perception/datlogSummarizeTemp.m` | C | 18 |
| `studies/Weber Perception/participantEligibility.m` | C | 24 |
| `studies/Weber Perception/participantEligibilityFaster.m` | C | 14 |
| `studies/Weber Perception/participantEligibilitySlowest.m` | C | 24 |
| `studies/Weber Perception/participantEligibilityV2_Backup02-23-2022.m` | C | 15 |
| `studies/Weber Perception/participantEligibility_Backup02-23-2022.m` | C | 15 |
| `studies/Weber Perception/probeColorMap.m` | C | 1 |
| `testBuildDatlogFrameTable.m` | O | 1 |

## Style batches

One folder or about 40 files each; F batch last. Each batch = one
milestone; style and documentation changes in separate commits.

| # | Batch | Tier(s) | Files | Allowed changes |
|---|---|---|---|---|
| 1 | `HreflexMwaveMonitor/` (`.m` + README) | O | 25 | full treatment — **done** (M1, 2026-12-02) |
| 2 | Top level + `+utils` + `diagnostics`, non-F: `FindKinHS.m`, `FindKinTO.m`, `testBuildDatlogFrameTable.m`, `+utils/buildDatlogFrameTable.m`, `+utils/extractSpeedsNMWT.m`, `parseEventsFromSpeeds.m`, `diagnostics/*` | O, L | 8 | O full; L doc blocks, comments, W list — **done** (M1, 2026-12-02) |
| 3 | `controllers/`, non-F and non-D: 9 L controllers/helpers + `testParseStimEcho.m` | L, O | 10 | L doc blocks, comments, W list — **done** (M1, 2026-12-02) |
| 4 | `AdaptationGUI.m` alone | L | 1 | doc blocks, comments, W list; frozen BrainWalk interface; GUIDE exemptions per CLAUDE.md — **done** (M1, 2026-12-02) |
| 5 | `HreflexMappingTool/HreflexMappingTool.m`, `HreflexStimArduino/LogForcesArduinoSerial.m`, SpeedIndependent `.ino` | L, O | 3 | `.ino`: comments and leading indentation only (no `arduino-cli`) — **done** (M1, 2026-12-03) |
| 6 | `studies/SpinalAdapt/` current `.m` (`History-PilotStudy1/2` skipped: frozen archive) | L | 5 | doc blocks, comments, W list — **done** (M1, 2026-12-03) |
| 7 | Completed studies: `studies/C3` only (`NirsAutomaticityProtocol`, `Perceptual Adaptation`, `Weber Perception` and `UDPPythonExample.txt` skipped by user; see [decisions](#decisions-recorded-at-the-m0-plan-gate-2026-12-02)) | C | 5 `.m` | doc blocks, comments, W list; no compaction — **done** (M1, 2026-12-03) |
| 8 | Documentation: all O/D `.md` (fix [Contradictions](#contradictions); log D deltas against [Branch doc deltas](#branch-doc-deltas); link `+utils/README.md` from `README.md` and `CONTRIBUTING.md`); the three completed-study READMEs added at the batch 8 plan gate | O, D | 16 | documentation-only commits — **done** (M1, 2026-12-03) |
| 9 | After the spinaladapt merge: `controllers/NirsHreflexArduinoOpenLoopWithAudio.m` + V3/V4 scripts | D → L | 4 | re-tier at the merge, then L rules; carry batch 6's doc and comment fixes into the V3/V4 runners, which copy `RunProtocol_SpinalAdaptBouts.m` |
| 10 | **F batch (last):** the 22 F files | F | 22 | full-line comments, leading indentation, trailing whitespace, blank lines only |

**M1 batch 1 results.** Two `style(M1-HreflexMwaveMonitor)` /
`doc(M1-HreflexMwaveMonitor)` pairs, followed by doc-only inventory
updates; the second pair added comma spacing and more named constants at
the user's request. (The `style(...)`/`doc(...)` labels replace the
`cleanup(<milestone>)` prefix in [Rules](#rules) for style batches, by
user instruction.) Code-line changes are only in the style commits.
After the second style commit: the 7 monitor suites gave 38 passed, 0
failed, 1 incomplete (the lab-only C3D test), checkcode message IDs
match the per-file baseline (3 `NASGU` in 2 files), no `.m` line exceeds
76 characters, and line endings are unchanged.

**M1 batch 2 results.** `style(M1-utils-diagnostics)` (`6f9a63e`), then
`doc(M1-utils-diagnostics)`. No F, D or X file was edited. The two L files
(`+utils/extractSpeedsNMWT.m`, `parseEventsFromSpeeds.m`) got comment and
doc edits only. New file: `+utils/README.md` (tier O; not a row in the
`7d38294` tier tables). Verified in R2024a: comma-only parse trees
identical to `2c48a9b`; `auditHreflexStimTiming` report and printed text
identical on 5 synthetic datlogs (BTK stubbed for the 4 with a C3D path);
the Bertec script's variables, figure data and saved file names identical
on synthetic CSVs; `FindKinHS`/`FindKinTO` 0 mismatches in 6000 random
calls; doc-commit code tokens identical to the style commit; 10
`testBuildDatlogFrameTable` tests passed; checkcode message IDs match the
baseline (1 `DATNM`); no `.m` line in the batch exceeds 76 characters;
line endings of existing files unchanged.

**M1 batch 3 results.** `style(M1-controllers)` (`ded8658`), then
`doc(M1-controllers)`. No F, D or X file was edited, added, renamed or
deleted. Approved at the batch 3 plan gate, beyond the W list, for the L
files: space after commas, wrapping inside `()` (never inside `[]` or
`{}`), and re-indenting mis-indented nested blocks (leading whitespace
only); aligning `=` was declined. Verified in R2024a: whitespace, wrap and
comment-move edits give parse trees identical to the token-level edits
alone; `nanmean`/`nanstd`/`nanmedian` and the `'omitnan'` forms are
`isequaln` on 3014 inputs each (Statistics Toolbox implementations);
comment words are unchanged by the style commit apart from the renamed loop
index in four commented-out lines and, in `edit1`, the order of `%#ok`
pragmas relative to comments moved off the same lines; doc-commit parse
trees and code tokens are identical to the style commit; 10
`testParseStimEcho` tests passed after each commit; no checkcode message ID
increased (totals: `Dulce_grad_betarev2` 72 to 58, `SelfSelectedSpeed` 73
to 72, `SelfSelectedSpeed_NumPad` 13 to 13, `PercAdap` 175 to 170,
`WeberPerceptionFaster` 178 to 174, `edit1` 11 to 10, `selfSelect` 93 to
89, `selfSelect_OneClick` 149 to 145, `parseStimEcho` and its test 0); line
endings unchanged.

**M1 batch 4 results.** `style(M1-AdaptationGUI)` (`c401d3a`), then
`doc(M1-AdaptationGUI)`. Only `AdaptationGUI.m` and this file changed; no
F, D or X file was edited, added, renamed or deleted. The live code already
met the W list, so the style commit rewraps one comment, moves one
end-of-line comment and, approved at the batch 4 plan gate beyond the W
list, restores `eventdata` in place of `~` on `SaveAs_textbox_Callback`.
The doc commit completes the 17 non-stub doc blocks (the 21 stub callbacks,
including the boilerplate `_CreateFcn` and `guidata`-only ones, get none),
corrects wrong comments, and removes name and date tags (approved at the
same gate; full text at `42abfc7`). Verified in R2024a: the parse tree
differs from `f17631a` only in that argument name, and the doc commit's
parse tree is identical to the style commit's; the GUIDE initialization
block is byte-identical; checkcode went from 250 to 251 (`INUSD` 72 to 73,
the GUIDE advisory CLAUDE.md expects) with no other ID changed; the GUI
opens and closes under `matlab -batch`; line endings are unchanged. 22
lines, all commented-out code, exceed 76 characters outside the
initialization block.

**M1 batch 5 results.** `style(M1-hreflex-tools)` (`3fdc89e`), then
`doc(M1-hreflex-tools)`. Only the three batch files and this file changed;
no F, D or X file was edited, added, renamed or deleted. Approved at the
batch 5 plan gate: space after commas and `=` alignment in
`LogForcesArduinoSerial.m`; function names in place of `.ino` line numbers
in its no-data error message; moving two over-long end-of-line comments in
the `.ino` above their lines; full doc blocks on the mapping tool's 6
nested dialog callbacks. `HreflexMappingTool.m` had no W-list item, so its
edits are all in the doc commit. Verified in R2024a: the `LogForces` code
tokens differ from `c3634fe` only by the 3 new named constants and the
error string, and are identical between the two commits; `.ino` code lines
with comments stripped are identical to `c3634fe` (no `arduino-cli`, so no
compiled-hash check); the mapping tool's non-comment lines are identical to
`42abfc7`; checkcode is unchanged (mapping tool 5 `MEXCEP`, `LogForces`
0); no test suite covers these files and none was run on hardware; the
only over-long `.m` or `.ino` lines are the 5 `.ino` lines in
[Style residue](#style-residue); line endings are unchanged.

**M1 batch 6 results.** `style(M1-SpinalAdapt)` (`a3b3ee2`), then
`doc(M1-SpinalAdapt)`. Only the five current SpinalAdapt `.m` files and
this file changed; no F, D or X file was edited, added, renamed or
deleted, and the four `History-PilotStudy1/2` files were not touched. No
live code line needed a W-list or comma edit, so the style commit only
rewrites one end-of-line comment that split an identifier. The doc commit
completes the doc blocks (3-space first line, 1-space continuation lines,
one-line H1s), trims comments, corrects wrong ones, and adds NOTEs on the
end-of-visit calibration flag (FUTURE S-1). Verified in R2024a: parse
trees identical to `450ea22` apart from comments; checkcode unchanged
(`RunProtocol_SpinalAdaptBouts` 3 `GVMIS`, `runWalkingCalibrations` 1
`GVMIS`, the other three 0); no `.m` line in the batch exceeds 76
characters; line endings unchanged. No test suite covers these files and
nothing was run on hardware. `spinaladapt-v3-v4-protocols` was still at
`5e7a4ea` on origin: it modifies none of the five files, and its V3/V4
scripts call the four helpers, whose signatures are unchanged.

**M1 batch 7 results.** `style(M1-C3)` (`d3fe9fa`), then `doc(M1-C3)`.
Only the five `studies/C3/` `.m` files and this file changed; no F, D or X
file was edited, added, renamed or deleted. The code already met the W
list, so the style commit holds only items approved at the batch 7 plan
gate: space after 404 commas, 5 wraps inside `()`, re-indenting 2
continuation lines, and one end-of-line comment space. The doc commit
completes the doc blocks of the 3 functions and 2 scripts, corrects wrong
comments, and, approved at the same gate, deletes the author and creation
date lines of the two runners (04 Sep. 2024 and 30 Mar. 2025, NWB), deletes
a stale TODO in `transferDataAndSaveC3D_PC2_C3` and renames one `%%` header
in `RunProtocol_C3_Session2Bouts`. Verified in R2024a: parse trees of both
commits identical to `d27e8fa`; `git diff -w` of the style commit shows only
the 5 wraps; the doc commit's non-comment lines are identical to `d3fe9fa`;
checkcode unchanged (2 `GVMIS` in each runner, 0 elsewhere); the only
over-long `.m` lines in the batch are the 2 in
[Style residue](#style-residue); line endings unchanged. No test suite
covers these files and nothing was run on hardware.

**M1 batch 8 results.** `style(M1-docs)` (`82406ab`), then
`doc(M1-docs)`. Documentation only: no `.m`, `.ino`, F or X file was
edited, added, renamed or deleted. The style commit rewraps five Markdown
files (mostly `HreflexStimArduino/README.md`) and turns the Oxysoft
procedure in `EXPERIMENT_SETUP.md` into a nested list; the word sequence of
every file it touches is identical to `b82decc` (list and quote markers
ignored). The doc commit fixes the [Contradictions](#contradictions),
checks the controller tables against the GUI cases and doc blocks, updates
the C3 and SpinalAdapt statuses, adds the test commands to
`CONTRIBUTING.md`, and condenses the history under
[Removed history](#removed-history). `+utils/README.md` needed no edit.
Verified: all 106 relative Markdown links and anchors resolve; line endings
unchanged; trial merge with `spinaladapt-v3-v4-protocols` (`5e7a4ea`)
clean. checkcode and the test suites were not run, since no `.m` file
changed.

**M2 results (compaction and save sites).** Three tier O commits, then
`doc(M2-inventory)`; no F, D, L, C or X file was edited, added, renamed
or deleted.

- `cleanup(M2-monitor-outputdir)` (`f23712d`): `runHreflexMwaveMonitorLive`
  creates a missing `outputDir` before the source connects. Before, the
  log was saved from `onCleanup`, where a failed `save` is only a
  warning (checked in R2024a), so the log was lost. New test
  `testCreatesMissingOutputDir` fails on the old code and passes now.
- `cleanup(M2-bertec)` (`91fe2c2`): the Bertec drift script builds its
  `Z:` paths once and creates the Histograms folder; the two per-plate
  histogram blocks are one loop. Old and new runs on 10 synthetic CSVs
  save the same 40 file names (commas kept), draw the same 25 figures
  (data, titles, order) and leave the same workspace apart from the new
  variables and temp paths. Net line count unchanged (31/31).
- `cleanup(M2-dead-guards)` (`c3fc9f6`): removed guards whose condition
  the same file's main function already guarantees (two in
  `auditHreflexStimTiming`, three in `buildDatlogFrameTable`); 24 lines
  fewer. The audit's report and printed text are identical to `91fe2c2`
  on three synthetic datlogs (no `deviceDrop` field, empty, with drops).

Verified in R2024a: suites 3 and 4 gave 21 and 18 passed, 0 failed, 1
incomplete (the lab-only C3D test), replay parity included;
`testBuildDatlogFrameTable` 10 passed; checkcode on the changed files is
unchanged (the monitor's 1 `NASGU` and its test's 2 `NASGU`, all false
positives: each writes into a `containers.Map`, a handle; the others 0);
no changed `.m` line exceeds 76 characters; `git ls-files --eol` is
unchanged. checkcode found no unused local functions in tier O, and
discovery found no copy-paste block in tier O that could be shared at 3
or more equivalent call sites. Deferred and rejected items are FUTURE
K-1 to K-17.

**Comma spacing (later batches).**

- Comma spacing is not on the W list. The user approved it for the tier O
  files of batches 1 and 2, and at the batch 3 plan gate for that batch's L
  files. Ask again at a later gate before applying it to other L files.
  Batch 4 requested it, but no live code line in `AdaptationGUI.m` needed
  it. Batch 5 applied it to `LogForcesArduinoSerial.m` (O); the L
  mapping tool needed none, and `.ino` code may not be edited. Batch 6
  needed none (its only unspaced commas are size specs). Batch 7 applied
  it to the C3 files (tier C), approved at the batch 7 plan gate. Batch 8
  needed none: the only unspaced commas in the docs are inside inline
  code.
- Convention used in batches 1–3: `arguments`-block size specs stay
  tight (`(1,1)`, `(:,1)`), as in CONTRIBUTING's example; other commas
  take a space, except before `+`, `-` or a quote inside `[]` or `{}`
  ([Rules](#rules), hazards).

## Style residue

Known style items left in place. M1 batches 1–8 edited no F files. In
batches 1, 2, 4, 6 and 7 no W-list item was skipped as unsafe; batch 5
skipped the `.GetState` calls (row below). Batch 3 skipped as
unsafe the wraps that would fall inside `[]`, `{}` or a string, and the
wraps of 10 `%#ok` pragma lines (rows below); the commas it skipped
(approved beyond the W list) fall under the same hazard rule.

| Batch | Where | Item | Size | Why left |
|---|---|---|---|---|
| 1 | `hreflexSourceReplayC3D.m`, `mapHreflexAnalogChannels.m`, `promptHreflexBaseline.m`, `promptHreflexMuscle.m`, `runHreflexMwaveMonitor.m` | No space after commas in `{'SOL','MG','LG'}` and `{'R','L'}` | 8 commas skipped | Hazard rule: no whitespace added next to a quote inside `{}` |
| 1 | `HreflexMwaveMonitor/README.md` | Lines over 76 characters | 22 table rows (the link line was wrapped in batch 8) | Markdown table rows cannot wrap |
| 1 | `createMonitorFigure.m`, `stepHreflexMonitor.m` | Snippet window constants defined in both files | 2 files | Sharing them is a refactor (FUTURE M-7) |
| 1 | `createMonitorFigure.m`, `updateMonitorFigure.m` | Line widths, text position, reference-line styles | 2 files | Plot layout, self-explanatory at the call |
| 1 | Monitor tests, `generateSyntheticHreflexTrial.m` | Test vectors and expected outputs, `rng` seeds, one-off fixture values | — | Test data; names would make the tests harder to read |
| 2 | `TroubleshootBertecTreadmillForcePlateDrift.m` | No space after commas in the two condition-name cell lists and in `erase(conditions{fi},' ')` inside the `saveas` paths | 16 commas skipped | Hazard rule: no whitespace added next to a quote inside `[]` or `{}` |
| 2 | `auditHreflexStimTiming.m` › `checkFirmwareFingerprint` | No space after the comma in `{'L','R'}` | 1 comma skipped | Same hazard rule |
| 2 | `TroubleshootBertecTreadmillForcePlateDrift.m` | Plot styling, axis limits, bin edges, recording times; output path repeated 4 times; terse script variables `c`, `x` | — | One-off analysis script; variables stay in the workspace |
| 2 | `auditHreflexStimTiming.m` | `deviceEcho`/`deviceDrop` column indices (layout given in a comment); `numEchoCols` defined in two functions; thresholds repeated in printed strings | — | Eight index constants per function would not read better |
| 2 | `testBuildDatlogFrameTable.m` | Test vectors; `datenum` (checkcode `DATNM`) | 1 message | Test data; the datlog stores datenum timestamps |
| 2 | `parseEventsFromSpeeds.m`, `+utils/extractSpeedsNMWT.m` (L) | Unnamed speed-state codes (0.5, 1.5, 100) and dialog field size (125); no `arguments` block in `parseEventsFromSpeeds` | — | Not on the W list |
| 2 | `FindKinHS.m`, `FindKinTO.m` | No `arguments` block | 2 files | Adding validation changes behavior |
| 3 | The five `controlSpeedWithSteps_*` L controllers | No space after commas next to `+`, `-` or a quote inside `[]` or `{}` | 144 commas skipped (`edit1` 19, `selfSelect` 19, `OneClick` 32, `PercAdap` 37, `Weber` 37) | Hazard rule |
| 3 | Eight L controllers | Code lines over 76 characters whose break would fall inside `[]`, `{}` or a string, including long signature output lists | 143 lines (`edit1` 14, `selfSelect` 14, `OneClick` 29, `PercAdap` 31, `Weber` 31, `SelfSelectedSpeed` 10, `NumPad` 5, `Dulce` 9) | Wrap rule |
| 3 | `controlSpeedWithSteps_edit1.m` | Lines with `%#ok<TNOW1>` (2) or `%#ok<DETIM>` (8) left unwrapped | 10 lines | checkcode ignores a pragma after `...` unless the flagged token is on that segment |
| 3 | Eight L controllers | Comment lines over 76 characters: commented-out code, `%{ %}` blocks, and the `Weber` header `%% Check for that we did not exceed...` | 254 lines (`edit1` 16, `selfSelect` 18, `OneClick` 41, `PercAdap` 113, `Weber` 45, `SelfSelectedSpeed` 7, `NumPad` 9, `Dulce` 5) | Commented-out code is never rewrapped; headers are inventory anchors |
| 3 | Nine L files | `=` not aligned in assignment groups; extra spaces inside parentheses and doubled spaces | — | Declined at the plan gate; not on the W list |
| 3 | L controllers | `[d '\..\datlogs\']`-style paths not converted to `fullfile`; unsuppressed outputs; unnamed constants; no `arguments` blocks | — | The literal `\` is not `filesep` and `fullfile` would change the string; the rest changes behavior or is off the W list |
| 3 | `parseStimEcho.m` | Loop index `k` (preferred: `kk`) | 1 loop | Only `i`/`j` renames are on the W list |
| 4 | `AdaptationGUI.m` | Commented-out code lines over 76 characters, including two GUIDE hint lines inside a `%{ %}` block | 22 lines | Commented-out code is never rewrapped |
| 4 | `AdaptationGUI.m` | Commas without a space in commented-out code and GUIDE hint comments | — | Comments; left at the plan gate |
| 4 | `AdaptationGUI.m` | Unnamed constants (pauses, font sizes, button gray, keypress preallocation, perception step, COM ports); literal `\` in the profile folder and `regexp` paths; unaligned `=`; redundant brackets (checkcode `NBRAK2`); lowercase `'single'` value string | — | Not on the W list |
| 5 | `HreflexMappingTool.m` | DS8R COM `GetState` read without `()` | 4 calls | Not verifiably a method; the file's NOTE says COM members are called as lab-validated |
| 5 | `HreflexMappingTool.m` | Unnamed plot colors, font and marker sizes and annotation position; no `arguments` blocks; checkcode `MEXCEP` | 5 messages | Not on the W list |
| 5 | SpeedIndependent `.ino` | Code lines over 76 characters: the two debounce `if` lines in `updateGaitEventStateMachine`, the two `durGateMaxAge` lines in `triggerStimulation` | 4 lines | `.ino` rule: no layout changes without `arduino-cli` |
| 5 | SpeedIndependent `.ino` | Commented-out `int freqStim` line over 76 characters | 1 line | Commented-out code is never rewrapped |
| 5 | SpeedIndependent `.ino` | Command bytes as `case` literals; unnamed constants (baud rate, sample count and delay, initial estimates) | — | Code changes (FUTURE H-6) |
| 5 | `LogForcesArduinoSerial.m` | No space after commas in `{'Left Fz','Right Fz'}`, `{'force3','force6'}`, `{'S','D'}`, `{'Left','Right'}` | 4 commas skipped | Hazard rule |
| 5 | `LogForcesArduinoSerial.m` | No `arguments` blocks; upper-case `%%` header text | — | Adding validation changes behavior; headers are inventory anchors |
| 6 | `generateProfiles_SpinalAdaptBouts.m` | `=` not aligned in two assignment groups (calibration vectors, split profiles) | 2 groups | Declined at the plan gate; not on the W list |
| 6 | `generateProfiles_SpinalAdaptBouts.m` | Unnamed stim-schedule literals in `stimSteps` | 1 line | Explained by the comment above; the V4 generator on the branch copies them |
| 6 | `generateProfile_SixMinuteWalk.m` | No `arguments` block | 1 file | Adding validation changes behavior |
| 6 | `RunProtocol_SpinalAdaptBouts.m` | Unnamed dialog size and visit numbers; literal `\` in hard-coded paths | — | Not on the W list |
| 7 | The four C3 files with `{...}` lists | No space after commas next to a quote inside `{}` (participant-ID lists, `{'.','..'}`, dialog defaults, `fullfile` calls in `srcs`/`dests`/`pathsCreate`) | 50 commas skipped (`RunProtocol_C3` 1, `Session2Bouts` 37, PC2 6, PC1 6) | Hazard rule |
| 7 | `generateProfiles_C3.m` (8 `linspace` lines), `transferDataAndSaveC3D_PC2_C3.m` (1 dialog line) | No space after commas where the line would pass 76 characters and cannot wrap | 25 commas skipped (24 and 1) | Wrap rule |
| 7 | `RunProtocol_C3.m` (a `disp` string), `transferDataAndSaveC3D_PC2_C3.m` (the `inputdlg` prompts) | Code lines over 76 characters inside `[]` or `{}` | 2 lines | Wrap rule |
| 7 | C3 files | `=` not aligned in assignment groups; unnamed literals (speed fractions, stride and ramp counts, break durations, slot numbers); literal `\` in hard-coded paths; no `arguments` blocks | — | Declined at the plan gate or not on the W list |
| 7 | Both C3 runners | Near-duplicate `switch` cases; the C3S24–C3S28 list repeated 9 times in `Session2Bouts` | — | Tier C: no compaction |
| 8 | 13 of the 15 changed `.md` files (this file excluded) | Table rows over 76 characters | 128 rows | Markdown table rows cannot wrap |
| 8 | `CONTRIBUTING.md`, `README.md`, `HreflexStimArduino/README.md` | Lines over 76 characters in fenced blocks | 7 lines | Commands and paths are copied verbatim |
| 8 | `EXPERIMENT_SETUP.md` (Table of Contents), `studies/SpinalAdapt/README.md` | Link lines over 76 characters | 2 and 2 lines | A link cannot wrap |
| 8 | Markdown inline code | No space after commas, e.g. `serialport('COM4',115200)` | — | Quotes source or identifiers |

## Removed history

Historical notes longer than 3 lines that were removed or condensed. The
full text is at `42abfc7` unless a row says otherwise.

| File | Anchor | Gist |
|---|---|---|
| `HreflexMwaveMonitor/README.md` | Real-Data Validation | Phase 1 real-data gap was open for lack of a BTK-for-Windows binary; smoke test described a since-replaced out-of-tolerance counter |
| `HreflexMwaveMonitor/README.md` | Artifact Localization Rule | The earlier signed-positive `findpeaks` search with a `minArtifactPeak` gate, and its fallback to the raw window maximum (commit `8bebf7f`) |
| `HreflexMwaveMonitor/+hreflexMonitor/mapHreflexAnalogChannels.m` | header | An earlier version treated muscle labels as analog field names; kept as a NOTE that they never are |
| `HreflexMwaveMonitor/testMapHreflexAnalogChannels.m` | header | Same mapping defect; the test would have caught it without lab or BTK access |
| `HreflexMwaveMonitor/testDetectStimArtifactOnline.m` | header, `testLocalizesNegativeDominantArtifact` | The 2026-08-21 SpinalAdapt calibration trial mislocalized by the signed-positive search; kept as a one-sentence regression case |
| `diagnostics/auditHreflexStimTiming.m` | header | The 2026-09-08 pilot's missed and wrong-stride stims (15% of strides lost by the firmware state machine, against 0 deficit in a clean session) motivated the stride-count deficit check |
| `diagnostics/auditHreflexStimTiming.m` | `%% Load Datlog` | The 2026-09-16 incident (Arduino never responding) produced the 0x0 `deviceEcho` that is now normalized |
| `diagnostics/auditHreflexStimTiming.m` | `legAccounting` | The lost-teardown-echo signature appeared on every bout trial of the 2026-09-18 pilot |
| `diagnostics/auditHreflexStimTiming.m` | `checkFirmwareFingerprint` header | The 2026-09-16 pilot diagnosis: every drop resolved at about 2000 ms, so the 2026-09-14 per-leg debounce fix had never been re-flashed |
| `controllers/controlSpeedWithSteps_edit1.m` | `%% Initialize Trial Log` | `datenum` storage kept; modernizing the stored time format was deferred to a later task coordinated with labTools |
| `controllers/controlSpeedWithSteps_edit1.m` | `%% Convert Datlog Times and Save` | A 200k-sample test found datetime subtraction differs from `etime(datevec())` by up to about 5e-5 s; the bit-identical constraint is kept |
| `controllers/controlSpeedWithSteps_PercAdap.m`, `_WeberPerceptionFaster.m` | familiarization look-back | The look-back was 9 strides when the response window was set in strides; kept as a TODO |
| `AdaptationGUI.m` | `Execute_button_Callback`, case 9 | Dated (06/20/24) note that the perception trial became time-limited with no ramp-down and logs forces; kept as a two-line description |
| SpeedIndependent `.ino` | `timeDebounce` | The cross-leg debounce term removed 2026-09 discarded genuine toe-offs (15% of strides at fast speed with a light participant, 2026-09-08 pilot); kept as a do-not-add constraint |
| `HreflexStimArduino/LogForcesArduinoSerial.m` | `%% ACQUIRE, LOG, AND PLOT`, empty-read checks | An earlier guard threw on the 0x0 `readline` result and masked a genuine timeout; aborting on one late record skipped the summary and plot. Kept as the reasons for the current checks |
| `studies/SpinalAdapt/generateProfiles_SpinalAdaptBouts.m` | header | Revisions of 2026-09-18: familiarization removed; tied fastest-speed trial added (150% of 6MWT, 125% with a 3-stride ramp from 2026-09-29); control bouts split into PreAdaptFast/PreAdaptSlow; split bouts renamed AdaptSplit; PostAdaptSlow added; both fast-leg split profiles generated for the two-visit protocol |
| `studies/SpinalAdapt/generateProfiles_SpinalAdaptBouts.m` | `%% Build Tied Fastest Trial Profile` | The 2026-09-29 ramp addition; kept as the reason for ramping in the profile rather than changing the shared controller |
| `studies/C3/RunProtocol_C3.m`, `RunProtocol_C3_Session2Bouts.m` | header | Author and creation-date tags (NWB; 04 Sep. 2024 and 30 Mar. 2025). The first runner's header said the ID, speeds and slow leg were typed in at the top of the script; dialogs replaced that. Full text at `d27e8fa` |
| `EXPERIMENT_SETUP.md` | SpinalAdapt — Protocol Notes | The gate byte was first sent at mid-stance (missed and mistimed stims), then at single-stance onset, then in the preceding double support, all MATLAB-only; kept as a do-not-send-later constraint. Full text at `b82decc` |
| `studies/SpinalAdapt/README.md` | Protocol Notes, H-reflex stimulation timing | Same gate-send history. Full text at `b82decc` |
| `studies/SpinalAdapt/README.md` | Protocol Notes, Date/time modernization | The 2026-07 replacement of `now`/`datestr`/`clock`/`etime` calls with no behavior change; the two deliberate exceptions are kept. Full text at `b82decc` |
| `studies/SpinalAdapt/README.md` | Status | Announcement that collection would begin 2026-09-29 with the first outside participant, who has stroke (see Open question 15). Full text at `b82decc` |
| `HreflexStimArduino/README.md` | Device Stim Echo | Why the fixed 2000 ms gate-expiry bound was replaced on 2026-09-14; the SpinalAdapt README's 2026-09-14 fix still records it. Full text at `b82decc` |

## Lab verification

Per batch: each L file changed, and what to dry-run.

- **M1 batch 1:** none; every file is tier O. The only code change in
  `hreflexSourceDataStream` › `readFrame` (live Vicon SDK, no automated
  test) is whitespace alignment around `=` outside brackets, so it needs
  no Vicon check. The later comma pass added only whitespace to
  `hreflexSourceReplayC3D` (BTK path) and the two prompts. The monitor's
  own pre-existing lab gaps are FUTURE M-2 and M-11.
- **M1 batch 2:** two L files, both comment and doc edits only, with parse
  trees identical to `2c48a9b`; no dry run needed.
  - `parseEventsFromSpeeds.m` (slot 14 event names).
  - `+utils/extractSpeedsNMWT.m` (SpinalAdapt walk-test speed).
  - Not L, optional: `diagnostics/auditHreflexStimTiming.m` has code-line
    edits and was checked only with synthetic data and stubbed BTK. At its
    next run on a real datlog and C3D, compare the report with one from
    `2c48a9b`.

- **M1 batch 3:** nine L files changed. Code-line edits (spacing, wraps,
  indentation, `0.5`, single-output brackets, `'omitnan'` forms, loop `i`
  to `ii`, `getReport()`) are all in `ded8658`; none was run on lab
  hardware. Dry-run, with the treadmill empty:
  - `controlSpeedWithSteps_edit1.m` (slot 1): a short profile to the end
    and one STOP; open the saved datlog.
  - `controlSpeedWithSteps_selfSelect.m` (slots 2–4): one profile with
    NaN strides, keypresses, tones, saved datlog and `lastDatlog.mat`.
  - `controlSpeedWithSteps_selfSelect_OneClick.m` (slot 7),
    `_PercAdap.m` (slot 9), `_WeberPerceptionFaster.m` (slot 15): audio
    countdowns, one click and one missed response, familiarization
    feedback, STOP, saved datlog.
  - `parseStimEcho.m`: covered by `testParseStimEcho`; confirm
    `datlog.stim.deviceEcho` fills at the next slot-14 SpinalAdapt dry
    run.
  - `SelfSelectedSpeed.m`, `SelfSelectedSpeed_NumPad.m`,
    `Dulce_grad_betarev2.m` (slots 5, 6, 12) cannot run, so no dry run.
- **M1 batch 4:** one L file, `AdaptationGUI.m`. Its parse tree is
  identical to `f17631a` apart from the argument name on
  `SaveAs_textbox_Callback`, which no control invokes; everything else is
  comment and doc edits. A dry run is confirmation only: with the
  treadmill empty, launch the GUI, browse a profile, run slot 11, press
  STOP, and check that the Nexus pulse and the saved datlog are as usual.
- **M1 batch 5:** two L files, neither with a code change; no dry run is
  required.
  - SpeedIndependent `.ino`: comment-only, so no re-flash is needed. It was
    not compiled here; optionally run Verify in the Arduino IDE, or compare
    its reported sketch size with a build of `c3634fe`.
  - `HreflexMappingTool.m`: comment-only. Optional confirmation: one manual
    or low-current Center trial, plus the Tab, Enter and Ctrl+C checks
    still pending in its README.
  - Not L, optional: `LogForcesArduinoSerial.m` has code edits (spacing,
    indentation, named constants, error text) and was not run. At the next
    bench check, confirm the ID prompt, live plot, CSV, PNG and summary.
- **M1 batch 6:** five L files, comment and doc edits only, with parse
  trees identical to `450ea22`; no dry run is required for them:
  `RunProtocol_SpinalAdaptBouts.m`, `generateProfiles_SpinalAdaptBouts.m`,
  `generateProfile_SixMinuteWalk.m`, `runWalkingCalibrations.m`,
  `transferData_SpinalAdaptBouts.m`.
  - Recommended at the next SpinalAdapt dry run, to check FUTURE S-1: run
    the script through the end-of-visit calibration and note whether it
    connects to Oxysoft and whether the L/R calibration cues play (they
    should play in the start-of-visit calibrations).

- **M1 batch 7:** none; the batch has no L files. The C3 code-line edits
  (comma spacing, wraps, indentation) leave the parse trees identical to
  `d27e8fa` and were not run on hardware.

- **M1 batch 8:** none; documentation only. At the next use, confirm in
  the lab the restructured Oxysoft procedure and the new protocol-script
  steps in `EXPERIMENT_SETUP.md`.

- **M2:** none; no L file changed (no L proposal was approved at the
  gate). Optional, tier O:
  - `runHreflexMwaveMonitorLive`: at the next live run (FUTURE M-2), pass
    an `outputDir` that does not exist yet and confirm the log is saved
    there.
  - `TroubleshootBertecTreadmillForcePlateDrift`: verified only on
    synthetic CSVs; at its next real run, confirm the histograms land in
    the same `Z:` folder as before.
  - If K-1 is approved later, add `AdaptationGUI.m` here with the
    `studies/SpinalAdapt/README.md` Dummy-Profile Dry Run, and check
    that a run with `datlogs/` absent saves its datlog.

## FUTURE candidates

Behavior changes and open work found during the cleanup; nothing here is
done. Columns follow labTools' `FUTURE.md`: **Effort** S = under a day,
M = a few days, L = a week or more; **Value** = what the lab gains;
**Risk** = chance the change alters existing results or breaks callers.

### H-reflex M-wave monitor (M1 batch 1)

| ID | Item | Effort | Value | Risk |
|---|---|---|---|---|
| M-1 | Persist a per-leg baseline M-wave upstream (`GenerateHreflexRecruitmentCurves.m` or a new `+Hreflex` function writing `<id>HreflexBaseline.mat`) and load it instead of `promptHreflexBaseline`. Coordinated labTools change | M | High | Low |
| M-2 | Lab validation of the live path: a full seated run saves its summary and log; real trigger pulses reach 2.5 V; live vs offline amplitudes on one trial (onsets are quantized to 10 ms frames); delay, lost frames and growing-set recompute time beside the controller; controller stimulation timing unchanged (`diagnostics/auditHreflexStimTiming.m`) | M | High | Low |
| M-3 | Exercise the `listdlg`/`inputdlg` prompts (`promptHreflexMuscle`, `promptHreflexBaseline`) interactively | S | Low | Low |
| M-4 | The live monitor never calls `promptHreflexMuscle` (`muscle` is an option, default `'SOL'`, display and log only). Prompt there too, or leave it replay-only | S | Low | Low |
| M-5 | `runHreflexMwaveMonitor` `chunkSize` defaults to 10 samples; a live frame carries about 20 at 2 kHz | S | Low | Low |
| M-6 | `stepHreflexMonitor` turns all warnings off around `Hreflex.computeAmplitudes`, hiding real ones for the monitored leg; disable only the expected "no snippets" warning (needs its ID in labTools) | S | Med | Low |
| M-7 | Have `Hreflex.computeAmplitudes` return the peak/trough indices it used, removing the duplicated min/max-and-median logic and snippet index constants in `stepHreflexMonitor` and `createMonitorFigure` | M | Med | Med |
| M-8 | `mapHreflexAnalogChannels` picks `IM_EMG<n>` over the flat `EMG<n>` only through field order; select it explicitly, and warn on a flat channel in replay. Confirm the field naming on more than SABH02 `Trial03.c3d` | S | Med | Med |
| M-9 | `hreflexSourceReplayC3D` needs BTK, removed in labTools' working tree (Open question 8); confirm the lab-PC BTK or port the loader | M | Med | Med |
| M-10 | The Vicon SDK load-and-connect block is repeated in `hreflexSourceDataStream`, `probeViconDataStreamDevices` and `HreflexMappingTool`; share one helper | M | Low | Med |
| M-11 | Confirm the probe's enumeration calls and zero-based indexing against the lab SDK, and measure its CPU load beside the control loop | S | Med | Low |

### Top level, `+utils`, diagnostics (M1 batch 2)

| ID | Item | Effort | Value | Risk |
|---|---|---|---|---|
| U-1 | `parseEventsFromSpeeds` leaves the event name empty for speed states outside its codes (e.g. 2.5: right belt accelerating during a split whose belt difference is not growing) | S | Med | Med |
| U-2 | `parseEventsFromSpeeds` lists a stride twice when it is both a deceleration and a state change | S | Low | Med |
| U-3 | `extractSpeedsNMWT` fails at `answer{1}` with an unhelpful error when the dialog is cancelled | S | Low | Low |
| U-4 | `extractSpeedsNMWT` pre-fills ten 7.00 s 10MWT times; accepting the dialog unchanged returns a fast speed of 1.43 m/s. Default to `NA` | S | Med | Low |
| U-5 | `auditHreflexStimTiming` › `checkLoopTiming` errors on a datlog without `diagnostics` | S | Low | Low |
| U-6 | `auditHreflexStimTiming` › `checkGroundTruth` errors (`pulseL(1)`) when a leg has no stim pulses in the C3D | S | Med | Low |
| U-7 | `TroubleshootBertecTreadmillForcePlateDrift`: `xticklabels();` only queries (checked in R2024a), so the standard-deviation-by-condition figure has no condition labels | S | Low | Low |
| U-8 | Same script reads the `20250510` test folder and saves histograms under `20250517`; confirm that is intended | S | Low | Low |

### Controllers (M1 batch 3)

| ID | Item | Effort | Value | Risk |
|---|---|---|---|---|
| C-1 | `HreflexOGWithAudio` (F; slot 8 BrainWalk, slot 16 H-reflex overground) would benefit from more accurate step counting and, optionally, counting turn steps in addition to walkway steps. Needs a BrainWalk plan gate | M | High | Med |
| C-2 | `controlSpeedWithSteps_edit1` and its F twin `_AudioCountDown`: `for z = 1:temp-1` over a logical vector never runs, so `TreadmillCommands.read` gets no relative time; R2024a warns the colon operand will become an error | S | Med | Med |
| C-3 | `selfSelect`, `OneClick`, `PercAdap`, `Weber`: closing code writes relative time over column 4 (U Time) of `TreadmillCommands.read` and `.sent`, while the header lists a fifth column | S | Med | Med |
| C-4 | `OneClick`, `PercAdap`, `Weber`: `paramRHS(temp:end,:) = []` uses only the first zero row, so the logged parameters are cut off at the first skipped stride (same for left); also a future-release colon error | S | Med | Med |
| C-5 | `edit1`: `FzThreshold < 30` warns but is still used; the `nargin < 3` default is unreachable (`profilename` is used first) | S | Low | Med |
| C-6 | `selfSelect`: the right step counter textbox shows the left step count | S | Low | Low |
| C-7 | `OneClick`: a split commented line leaves `teFunc = func2str(...)` live, so `datlog.stepdata.paramComputeFunc` is not logged (commented out in `PercAdap` and `Weber`) | S | Low | Low |
| C-8 | `OneClick` and `PercAdap` read no markers, so gait parameters come from zero states and mode 4 cannot work; restore or remove | M | Low | Med |
| C-9 | `selfSelect` family: loading `lastCalibration.mat` (when `paramCalibFunc` is omitted) replaces any passed or default `paramComputeFunc` | S | Low | Med |
| C-10 | Controllers build paths with literal `\` and add `..\dotNET` relative to the current folder | S | Low | Low |
| C-11 | Dead slots 5/6/12 (Open question 4): `NumPad` divides a `num2str` result by 1000, ignores `FzThreshold`, and nothing assigns its global `keypress`; `NumPad` and `Dulce` write `datlog.errormsgs` without a `datlog`; `Dulce` `Rstd`/`Lstd` are the std of a scalar (0) | S | Low | Low |

### AdaptationGUI (M1 batch 4)

All are in `AdaptationGUI.m`. Items that touch the frozen BrainWalk
interface need a BrainWalk plan gate.

| ID | Item | Effort | Value | Risk |
|---|---|---|---|---|
| G-1 | Declining a confirmation dialog returns early and leaves the status at "Busy..."; after the Nexus confirmation the capture serial lines have already been pulsed and are not pulsed back | S | Med | Low |
| G-2 | An error in a controller skips the stop-capture pulses and the status restore (no `try` or `onCleanup`) | S | Med | Low |
| G-3 | `profilebrowse_Callback` swallows load and plot errors in an empty `catch`; a cancelled dialog overwrites the global `profilename` and leaves "Plotting" | S | Med | Low |
| G-4 | `totalRstepsBox` shows `length(velL)`, not `length(velR)` | S | Low | Low |
| G-5 | Case 4 discards the `uigetfile` folder, so the calibration file loads only from the current folder or path | S | Low | Low |
| G-6 | `shortName` errors on a profile path with no `\` and assumes a 4-character extension | S | Low | Med |
| G-7 | `pulseSerialPort` uses `serial` (superseded by `serialport`) and does not clean up if opening fails; the pulse needs a lab check against Nexus and EMGWorks | M | Med | Med |
| G-8 | Case 6 (slot cannot run): no `round` on the speeds, literal 30 instead of `forceThreshold`, and a variable `newline` shadows the built-in | S | Low | Low |
| G-9 | `figure1_WindowKeyPressFcn`: the perception step is 3 or 4 (`floor(2*rand)`); the old comment said the random part spanned 0-2. Confirm the intended range | S | Low | Med |
| G-10 | State written but never read by active code: `InclineAngle`, `Functionname`, `tone` (and the `click.mat` load), `lastKeyPress`; `manspeed` is read only by slot 5 | S | Low | Low |
| G-11 | Redundant nested EMGWorks `if` (unreachable `else`); `global` repeated inside `switch` cases; `clear all` in `Exit_button_Callback` | S | Low | Low |
| G-12 | Old plot lines are deleted only when the Nexus checkbox is selected | S | Low | Low |

### H-reflex tools (M1 batch 5)

H-1 to H-4 are in `HreflexMappingTool.m`, H-5 and H-6 in the
SpeedIndependent firmware (any change needs a re-upload and lab
validation).

| ID | Item | Effort | Value | Risk |
|---|---|---|---|---|
| H-1 | A current under 0.05 mA passes the greater-than-0 check, then `clampDemand` rounds it to 0, so the trial waits for the timeout. Rounding after capping can also exceed a cap that is not a multiple of 0.1 mA | S | Low | Low |
| H-2 | With no save folder, `logTrial` is skipped, so `trials` is returned empty | S | Low | Low |
| H-3 | `connectDS8R` always takes `Items(0)`, whatever leg was selected (README Known Risks) | S | Med | Med |
| H-4 | DS8R demand, pulse width and demand limit stay on the device after exit (README Known Risks) | S | Med | Med |
| H-5 | `resetStateMachine` leaves the event flags, event times and single-stance estimates. A stale toe-off flag on a leg unloaded at restart could advance phase 0 at once if the board was not reset between trials (U, from code only) | S | Med | Med |
| H-6 | Tidy the firmware: name the command bytes as `const int`; remove or use `medianFilter`, `timeSinceLTO`/`timeSinceRTO` and `alphaLPF`/`filtL`/`filtR` (the last three only in commented-out code) | S | Low | Med |

### SpinalAdapt scripts (M1 batch 6)

S-1 to S-3 and S-6 are in `RunProtocol_SpinalAdaptBouts.m` or
`runWalkingCalibrations.m`; the V3/V4 runners on
`spinaladapt-v3-v4-protocols` copy S-1. All are verified from code only.

| ID | Item | Effort | Value | Risk |
|---|---|---|---|---|
| S-1 | **For the study lead.** The end-of-visit calibration runs with the global `isCalibration` false: the start-of-visit loop leaves it false, and `isCalibration = runWalkingCalibrations(...)` assigns it only after the trial. Slot 14 therefore does not disable fNIRS and plays no L/R calibration cues. Intent unconfirmed | S | High | Low |
| S-2 | The walk-test prompt's *Cancel* button continues the visit like *No*; only closing the dialog ends the script | S | Low | Low |
| S-3 | *Cancel* on a condition-number dialog errors at `currCon{1}`; a non-numeric entry, or 14 or more, ends the loop and goes straight to the end calibration and transfer | S | Med | Low |
| S-4 | `threshTime` is set at script start, so a script rerun mid-visit does not transfer files written before the rerun (including speed profiles already generated in Visit 1) | S | High | Low |
| S-5 | Transfer failures only warn: `transferDataSess` catches them and `transferData_SpinalAdaptBouts` ignores its status; the one check is that the server Vicon folder exists, which is created before any file is copied | S | High | Low |
| S-6 | Closing the calibration speed dialog prints "quit the script now" but returns true: the start-of-visit loop asks again, and at the end of the visit the script goes on to the transfer | S | Low | Low |

### C3 scripts (M1 batch 7)

All are in `studies/C3/` and verified from code only. C3 collection is
complete, so these matter mainly if the scripts are reused.

| ID | Item | Effort | Value | Risk |
|---|---|---|---|---|
| T-1 | `RunProtocol_C3`: in session 1, answering *No, I generated them already* does not set `dirProfileR`/`dirProfileL`, which the leg choice after the overground baseline reads. In a fresh MATLAB session that errors. Otherwise, because the script shares the base workspace, it uses whatever an earlier run left there (this participant's or another's), and `rmdir` deletes the folder named | S | Low | Low |
| T-2 | `RunProtocol_C3`: closing the leg dialog matches no case, so both profile folders are kept and session 2 then quits on finding two | S | Low | Low |
| T-3 | Both runners: cancelling the trial-number dialog errors at `currTrial{1}`; a non-numeric entry ends the loop and goes on to the transfer | S | Low | Low |
| T-4 | Both runners: `threshTime` is set at script start, so a rerun mid-session does not transfer files written before it | S | Low | Low |
| T-5 | Transfer failures only warn (`transferDataSess` catches them and its status is ignored). For matched controls, `transferData_PC1_C3` looks for a profile folder under the control's own ID, which the runners do not create, so that pair warns | S | Low | Low |
| T-6 | `transferDataAndSaveC3D_PC2_C3`: runs `eval` on dialog text and errors at `answer{1}` on cancel; the prompt says *Trials to copy*, but the list only limits the C3D export | S | Low | Low |

### Documentation (M1 batch 8)

| ID | Item | Effort | Value | Risk |
|---|---|---|---|---|
| W-1 | Fill the `[TODO]` hardware sections of `EXPERIMENT_SETUP.md` and the wiring TODO in `HreflexStimArduino/README.md` | M | Med | Low |
| W-2 | At the spinaladapt merge, reconcile the SpinalAdapt status sentences (`CLAUDE.md`, `EXPERIMENT_SETUP.md`, `README.md`, `studies/README.md`, SpinalAdapt README) with the V3/V4 protocols | S | Med | Low |

### Compaction and save sites (M2)

Rejected or deferred at the M2 plan gate (2026-12-03). The gate IDs
(P1–P5 = L proposals, D1–D7 = tier O deferrals) are in brackets. The
Vicon SDK helper (P3) is M-10 and is not repeated here. Related existing
items: C-2 to C-4 (closing-routine columns), C-10 (literal `\` paths),
U-7 and U-8 (Bertec script), U-6 (audit), Open question 3.

| ID | Item | Effort | Value | Risk |
|---|---|---|---|---|
| K-1 | **Recommended** [P1]. `AdaptationGUI_OpeningFcn` creates `<repo>\datlogs` if missing (path from `mfilename('fullpath')`, the folder the controllers' `[d '\..\datlogs\']` resolves to). Covers every controller, F and D included, with no controller or loop edit; BrainWalk runs would create it too. The folder is git-ignored, so a fresh checkout loses every trial's datlog silently today. Whether the lab PC has it is unverified | S | High | Low |
| K-6 | Controllers write `<repo>\datlogs`; `transferData_SpinalAdaptBouts` reads `C:\Users\Public\Documents\MATLAB\ExperimentalGUI\datlogs`. They agree only when the repo is checked out there; derive one from the other | S | Med | Low |
| K-2 | [P4] `RunProtocol_SpinalAdaptBouts`: the trial block repeated per condition (set slot 14, build `profilename`, load, confirm, Execute, pause, time-up audio; 5 sites, ~40 lines) as a local function. After the spinaladapt merge, since the V3/V4 runners copy this file | S | Med | Med |
| K-5 | Slots 2, 3, 7, 9 and 15 always `load` `..\calibrations\lastCalibration.mat` with no `try`; `calibrations/` is git-ignored, so on a fresh checkout these slots error before the datlog is set up | S | Low | Low |
| K-3 | [P2] Remove the six no-op `regexp` lines after `datestr(...,30)` in `selfSelect`, `OneClick`, `PercAdap`, `Weber` (format 30 has no `-`, `:` or space) | S | Low | Low |
| K-4 | [P5] The closing routine of `controlSpeedWithSteps_WeberPerceptionFaster` (from `%% Closing routine` to the end, 261 lines) is byte-identical to `PercAdap`'s, and `OneClick`'s is near-identical; `PercAdap` also ends with a 192-line commented-out copy. One helper would serve 3 dormant controllers with no test | M | Low | High |
| K-7 | [D1] `FindKinTO` as `FindKinHS(start, stop, -x, n)` (as labTools' local copy does): not equivalent for unsigned integers; decide together with the dead-file seed | S | Low | Low |
| K-8 | [D2] `auditHreflexStimTiming` merges delivered and dropped gates twice (`checkFirmwareFingerprint`, `deliveredGateSteps`); the two order an echo and a drop with equal time differently (stable `sortrows`, opposite stacking) | S | Low | Med |
| K-9 | [D3] Right/left duplicate test pairs: `testDetectStimArtifactOnline` parity tests, `testHreflexMwaveMonitorReplay` amplitude-parity tests, `testParseStimEcho` split-record tests (~75 lines). Blocked by the 3-call-site rule, which the user confirmed covers local functions | S | Low | Low |
| K-10 | [D4] Chunk-replay loop in 5 places (`runHreflexMwaveMonitor`, 2 in `testHreflexMwaveMonitorReplay`, `testRunHreflexMwaveMonitorLive`, `testDetectStimArtifactOnline`), not equivalent (the live test drops the trailing partial chunk); the 0.5 ms sample period written in 4 files; the SDK path literal (see M-10) | S | Low | Low |
| K-11 | [D5] Monitor state written but never read: `state.detect.trig`, `state.muscle`, `state.legSlot` (removing `state.muscle` leaves the `muscle` input of `stepHreflexMonitor` unused, 5 callers); `generateSyntheticHreflexTrial`'s `onsetTimesL` | S | Low | Low |
| K-12 | [D6] `LogForcesArduinoSerial`: the `flatMarginBits` branch cannot run (the thresholds are always in the y data), the `strlength` guard in `parseForceLine` is redundant, a run with no valid record leaves an empty CSV, and the catch path calls `closeArduinoAndFile` a second time after it fails | S | Low | Low |
| K-13 | [D7] `auditHreflexStimTiming` › `printReport` hard-codes "30 ms", "+/-5 ms", "<100ms", "~2000ms" and "~595ms" apart from their constants ("~595" is not the centre of its 400-800 ms band); also `doubleSupportMs.minMs` and the `pctSS` min/max have no empty guard, so `fprintf` shifts its later fields | S | Low | Low |
| K-14 | Unused audit report fields: `dropClassification.estSSms`, `onTarget.errMs`, `groundTruth.legL/R.strideMap` | S | Low | Low |
| K-15 | `TroubleshootBertecTreadmillForcePlateDrift` saves only the histograms; the six summary figures stay open, unsaved. Its condition labels are listed twice with different punctuation, and the mean-over-time plot places the RFz equation from `min(y1_fit)` | S | Low | Low |
| K-16 | The monitor log name is timestamped to the second; two runs of the same leg ending in the same second in one folder would overwrite (the name is a saved-file format) | S | Low | Low |
| K-17 | `controlSpeedWithSteps_edit1`: the final `save` and `delete(syncname)` share one `try`, so a failed save leaves `SYNCH.dat` in `tempdir` | S | Low | Low |

## Open questions

1. _Resolved in M1 batch 8:_ no document outside this file says the repo
   is CRLF, so `CLAUDE.md` and `CONTRIBUTING.md` need no rewording.
2. **`DataSheetPageToPrint.m`** tells the experimenter to edit
   `randomization_order` in F `NirsAutomaticityAssessment.m` per
   participant. How should that per-participant edit coexist with F?
3. **Silent datlog loss.** Every controller's datlog `save` is wrapped in
   a `try/catch` that only displays the error, and nothing creates
   `datlogs/`. Proposal-only for F/L/D. M2 proposed creating the folder
   once in `AdaptationGUI_OpeningFcn` (FUTURE K-1); not yet approved.
4. **Unreachable GUI paths.** Remove slots 5/6/12 (undefined Nexus
   functions) and the 5 dead GUIDE callbacks? Needs a `.fig` change and a
   BrainWalk check (slot numbers 8/10/11/13 must not shift).
5. **Possible pre-existing bug (D file).** In
   `NirsHreflexArduinoOpenLoopWithAudio`'s teardown,
   `RHSdata(temp:end,:) = []` reuses `temp` from the forces block. Verify
   after the merge.
6. **Name shadowing.** `GeneratePartialProfile.m` exists in both `studies/Weber Perception/`
   and `studies/Perceptual Adaptation/`; `GenerateNBackSequence_3back`
   writes names that shadow OGNBackTask's inputs. Record only (C and F).
7. **`OGNBackTask` 3-back row.** `condOrder3back` has 8 rows, but
   AdaptationGUI case 13 offers only Trials 1–6, so the last row and the
   3-back familiarizations are unreachable from the GUI (U whether
   intended).
8. **labTools working tree.** 235 uncommitted paths, including the BTK
   removal; `hreflexSourceReplayC3D` and `auditHreflexStimTiming` call
   `btk*`. Baseline suite 4 depends on this state.
9. _Resolved in M1 batch 8:_ the `loadTrials.m` line was still accurate
   in the labTools working tree; the reference no longer uses a line number.
10. **Lab-PC path (U).** `controllers/AudioInstructionsMP3/` and
    `studies/BrainWalk/BrainWalk-n-back-stimulus/` must be on the lab-PC
    MATLAB path (files are loaded by bare name).
11. _Resolved in M1:_ the monitor README's unverified "only study
    currently using H-reflex measurements" claim was removed.
12. **`transferDataAndSaveC3D_BrainWalk.m` (F).** Its H1 line is copied
    from the C3 version, and `processOnly` is undefined when it is called
    with arguments (BrainWalk calls it with none). H1 is a comment line
    (allowed in F); the logic is record-only.
13. **R2021a and axes-target constant lines.** `HreflexMappingTool.m` ›
    `vline` says R2021a lacks the `xline(ax, …)` form (marked
    `% TODO: confirm`; R2024a help lists it), while
    `LogForcesArduinoSerial.m` calls `yline(hAx, …)`. Settle on an R2021a
    install: either the comment is wrong or `LogForces` breaks the R2021a
    rule.
14. _Resolved 2026-12-03 (user):_ NirsAutomaticity included no H-reflex
    measurements. Its README, the `EXPERIMENT_SETUP.md` study row and
    Arduino section, and the `README.md` tree no longer say it did.
15. _Resolved 2026-12-03 (user):_ the 2026-09-29 SpinalAdapt visit (first
    outside participant, with stroke) was completed; the SpinalAdapt
    README status says so.
16. _Partly resolved 2026-12-03:_ `force_data.csv` was the default output
    name of `LogForcesArduinoSerial.m` when it was added (`51813cb`, July
    2025), so the log is most likely that script's output; the user is not
    certain. The file itself is still not tracked, and its location is
    unknown.
