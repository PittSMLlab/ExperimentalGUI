# Commented-Out Code

Blocks of commented-out code that the 2026-12 clean-up kept for a lab
decision: delete, keep (turn into a `% NOTE:` if it should stay), or
restore. **Nothing has been deleted.** Related:
[DEAD_FILES.md](DEAD_FILES.md), [FUTURE.md](FUTURE.md).

Blocks are named by the function or `%%` section that holds them, never
by line number: search for the anchor in the file. Sizes are line counts
at commit `446fac4`; slot 14 (`NirsHreflexArduinoOpenLoopWithAudio.m`,
tier D until the 2026-12-07 spinaladapt reconciliation) was checked at
`927d3c8`. The list was checked block by block in the
style-edited files and by a repository-wide scan for runs of 10 or more
commented code lines (none were missed); `archive/`,
`controllers/Deprecated/` and `PyAdaptationGUI/` were not scanned.

The recommendation follows the clean-up tiers: BrainWalk files (F) and
the never-edit study folders (NirsAutomaticity, Weber Perception,
SpinalAdapt History) keep everything; C3 (C) keeps; in the shared code
(L) an obsolete or superseded block is a delete, a documented toggle or
TODO is a keep. Deleting a block is a comment edit, but each still
needs the lab's agreement (W-3 in FUTURE.md).

## AdaptationGUI.m (L)

| File | Anchor | Size | What it was | Recommendation | Confidence |
|---|---|---|---|---|---|
| `AdaptationGUI.m` | `%{ … %}` between `SaveAs_textbox_CreateFcn` and `SelectProfile_menu_CreateFcn` | 38 | `SelectProfile_menu_Callback`: plotted the profile picked from a removed menu | delete | high |
| `AdaptationGUI.m` | after `AdaptationGUI_OpeningFcn` | 7 | `flashbutton` helper that flashed the browse button | delete | high |
| `AdaptationGUI.m` | `AdaptationGUI_OutputFcn` | 8 + 5 | `flasher` timer start; `clc` and `global TrialNum` set-up | delete | high |
| `AdaptationGUI.m` | `Execute_button_Callback`, EMG/Nexus start | 4 + 6 + 12 + 19 | WScript/Java Robot set-up, EMGworks `SendKeys`, Nexus mouse-click start, UDP `CaptureStart`; replaced by `pulseSerialPort` | delete | high |
| `AdaptationGUI.m` | `Execute_button_Callback`, case 8 | 6 | `Speed_audioFeedback` call (now in `controllers/Deprecated/`), labelled obsolete | delete; keep the 2-line "replaced" note | high |
| `AdaptationGUI.m` | `Execute_button_Callback`, stop capture | 3 + 7 + 4 | EMG `SendKeys('^s')`, Nexus click stop, UDP `CaptureStop` | delete | high |
| `AdaptationGUI.m` | `Stop_button_Callback` | 7 | red/green status flash, superseded by `setStatus` | delete | high |
| `AdaptationGUI.m` | `SaveAs_button_Callback` | 7 | unused globals | delete (the callback itself is orphaned, see DEAD_FILES.md) | med |
| `AdaptationGUI.m` | `Incline_Callback` | 1 + 4 + 1 | incline-angle warning, `inputdlg`, `keyboard` | delete the comments, keep the GUIDE stub | high |
| `AdaptationGUI.m` | `figure1_WindowKeyPressFcn`, "Update the feedback figure" | 11 | old click setter, superseded by the live `switch` | delete | high |
| `AdaptationGUI.m` | `figure1_WindowKeyPressFcn`, unnamed `%%` before "Play Tone" | 5 + 7 | tone for an earlier perception study; the live "Play Tone" comment says to uncomment it | delete with that sentence (study complete), or keep as a toggle | med |
| `AdaptationGUI.m` | `figure1_WindowButtonDownFcn` (whole body) | 32 | mouse-click memory and tone logging | delete the comments, keep the stub | high |

## Shared Controllers (L)

| File | Anchor | Size | What it was | Recommendation | Confidence |
|---|---|---|---|---|---|
| `controlSpeedWithSteps_edit1.m` | Connect to Nexus; `%% Main loop` | 10, 3, 4, 3, 4 | `openNexusIface`, `getCurrentData` (undefined) | delete | high |
| `controlSpeedWithSteps_edit1.m` | `%{ … %}` near the loop end | 29 | periodic `sendTreadmillPacket` keep-alive | delete | med |
| `controlSpeedWithSteps_selfSelect.m` | Connect; `%% Main loop`; `%% Convert…` | ~70 in 10 blocks | marker `eval` save, force-plate checks | delete | high |
| `controlSpeedWithSteps_selfSelect_OneClick.m` | Connect; `%% Main loop`; `%% New Stuff…`; `%% Convert…` | ~115 in ~14 blocks | older click logic, duplicate `if STOP` | delete | high |
| `controlSpeedWithSteps_PercAdap.m` | preamble (Initialize Globals; Initialize Plots) | 13, 49 | feedback figure and patch shading, marked "OLD-MAYBE DELETE" | delete | high |
| `controlSpeedWithSteps_PercAdap.m` | Connect to Nexus `try` | 11, 5 | `openNexusIface` (undefined) | delete | high |
| `controlSpeedWithSteps_PercAdap.m` | `%% Main loop` | 131, 13, 26, 4, 3 | marker reads, Kalman filter, force-plate failure checks | delete | high |
| `controlSpeedWithSteps_PercAdap.m` | `%% Main loop`, "NO LONGER ALLOWING SINGLE L…" | 11 | `elseif LTO` start phase (same block in the other three perception controllers) | keep (documents intent) | med |
| `controlSpeedWithSteps_PercAdap.m` | `%% HURRY UP…`; `%% New Stuff from Carly and Marcela` | 4, 8, 47 | old response-window logic | delete | high |
| `controlSpeedWithSteps_PercAdap.m` | end of file, after `%% Convert Datlog Times and Save` | 192 | duplicate closing routine, including `save` | delete | high |
| `controlSpeedWithSteps_WeberPerceptionFaster.m` | Connect; `%% Main loop`; `%% HURRY UP…`; time-window check; `%% New Stuff…`; `%% Convert…` | ~100 in ~17 blocks | `openNexusIface`, marker `eval`, debug `display` | delete | high |
| `Dulce_grad_betarev2.m` | Initialize Globals; Connect; `%% Main loop`; stray `%}` at end of file | 3, 3, 4, 4, 5 | listbox and warning logging, `catch ME` | delete (moot if archived) | high |
| `SelfSelectedSpeed.m` | `%% Main loop`; stray `%}` at end of file | 3, 4, 10, 6 | handrail force reads, rolling `SSspeed` window | delete (moot if archived) | high |
| `SelfSelectedSpeed_NumPad.m` | `%% Main loop` `%{…%}`; `catch` | 70 + 6 | force-plate stance detection | delete (moot if archived) | high |
| `NirsHreflexArduinoOpenLoopWithAudio.m` | main loop, `else` of the speed-command `if` ("Pablo commented out on 26/2/2018") | 1 | per-frame `TreadmillCommands.sent` record when no packet is sent; dropped as unnecessary and slow to save | delete with its note | med |
| `NirsHreflexArduinoOpenLoopWithAudio.m` | after the main loop, "Alt Option" | 1 | `nirsEvent('relax','O','Trial_End_TMStop',…)` at the treadmill stop, the alternative to the "Relax" cue after the last stride | keep (documents the choice) | high |

### Toggles

| File | Anchor | Size | What it was | Recommendation | Confidence |
|---|---|---|---|---|---|
| `edit1`, `_OneClick`, `_PercAdap`, `_WeberPerceptionFaster` (and F `_AudioCountDown`) | stop-retry loop | 1 | `%smoothStop(t)`. Commented out in 2018 (`ef8bc06`) in the same edit that lengthened the pause; the comment beside it still says the pause gives `smoothStop` time | restore candidate in L files, or fix the comment; ask the lab (X-5). Keep in F | low |
| `edit1` (and F `_AudioCountDown`) | controller set-up | 1 | `% acc=400;` | keep | high |
| `_PercAdap` (and F `NirsAutomaticityAssessment`, `OGNBackTask`) | closing routine | 1 | `% closeTreadmillComm(t);` | keep | high |
| many L files | various | 1 | `% keyboard`, `% drawnow` | delete (low priority); keep in F | med |

## Arduino Firmware (L)

`triggerStimWithGaitStateMachine_SpeedIndependent.ino`:

| File | Anchor | Size | What it was | Recommendation | Confidence |
|---|---|---|---|---|---|
| SpeedIndependent `.ino` | `updateGaitEventStateMachine`, cases 1 and 2 | 6 + 6 (+1 TODO line each) | missed-phase catch-up after a short double stance | keep (documented TODO) | med |
| SpeedIndependent `.ino` | file-scope globals | 3 | `freqStim`, `canStimL/R` | keep (pairs with the troubleshooting conditions) | med |
| SpeedIndependent `.ino` | `loop` | 1 | `// logForceCSV();`, a function that does not exist | delete, with the warning about it in [HreflexStimArduino/README.md](HreflexStimArduino/README.md#troubleshooting-with-logforcesarduinoserialm); not restorable | high |
| SpeedIndependent `.ino` | `updateGaitEventStateMachine` | 2 | `filtL`/`filtR` low-pass filter (leaves `alphaLPF`, `filtL`, `filtR` dead; H-6) | delete | med |
| SpeedIndependent `.ino` | `updateGaitEventStateMachine` | 1 | `// logForceData(…)`, the bench-logging toggle | keep (documented debug toggle) | high |
| SpeedIndependent `.ino` | `updateGaitEventStateMachine`, `triggerStimulation` | 1 each (+2-line notes) | `canStimL/R` toggles for troubleshooting | keep | med |

## BrainWalk Files (F): Keep

No functional or comment-deleting edits; listed so a later clean-up does
not re-survey them.

| File | Anchor | Size | What it was | Recommendation | Confidence |
|---|---|---|---|---|---|
| `controllers/HreflexOGWithAudio.m` | header `canStimR = true;` FIXME; `%% FIXME: If getting stimulated too much…` | 3; 4 | stim-rate limiter and gating | keep | high |
| `controllers/HreflexOGWithAudio.m` | `%% Open the port…`; data-structure set-up | 5; 3, 4, 5, 3 | `tic`, `histL`, `fo=4000` | keep | high |
| `controllers/HreflexOGWithAudio.m` | `%% added by Yashar to count steps OG…` | 124 | marker-based overground position and feedback | keep (C-1 may revive it) | high |
| `controllers/NirsAutomaticityAssessment.m` | `%% Set up task sequence…`; `%% added by Yashar…` | 7, 8; 4, 5, 5 | SDK load, TCP `try`, `t2 = clock` | keep | high |
| `controllers/OGNBackTask.m` | randomization-order section | 7, 5, 6, 6 | condition-order options 1–4 | keep (documents the options) | high |
| `controllers/OGNBackTask.m` | `%% Set up task sequence…`; `%% set up from previous code` | 14; ~120 in 11 blocks | old familiarization branches; old GUI and Vicon set-up | keep | high |
| `controllers/OGNBackTask.m` | `%% Main loop`; `%% Check if can remove…` | 9, 41; 72 | marker reads, Kalman filter, GUI text and gait detection | keep | high |
| `controllers/OGNBackTask.m` | advancing logic; `%% Closing routine` | 3, 3, 3; 10 | index reset; `paramRHS` trim | keep | high |
| `controllers/controlSpeedWithSteps_edit1_AudioCountDown.m` | as in `edit1` | 10, 3, 4, 3, 4; 29 | as in `edit1` | keep | high |
| `controllers/nirsEvent.m` | body | 1–2 each | `disp`/`fopen` lines, off for speed | keep | high |
| `+utils/transferData.m` | end of file | 9 | `areFilesIdentical` helper | keep | high |
| `manualLoadProfile.m` | `manualLoadProfile` | 7 | old plot limits and labels | keep | high |
| `studies/BrainWalk/BrainWalkProtocol.m` | `%% Logic to auto advance for alphabet task` | 29 | alphabet auto-advance | keep | high |
| `GenerateNBackSequence.m`, `GenerateNBackSequence_3back.m` | `%% 3. Test…`; `%% OLD - Brute force…` | 3; ~169 each | old brute-force generator | keep | high |
| `studies/BrainWalk/transferDataAndSaveC3D_BrainWalk.m` | `%% Gather user input…` | 4, 12 | visit-number prompt; treadmill-only path | keep | high |

## Completed and Frozen Study Folders: Keep

| File | Anchor | Size | What it was | Recommendation | Confidence |
|---|---|---|---|---|---|
| `studies/C3/generateProfiles_C3.m` | `generateProfiles_C3` | 4 | TM Baseline Slow save, "NOT USED" | keep (C3 tier; documents intent) | med |
| `studies/NirsAutomaticityProtocol/testHeadphoneVolume.m` | `%% Stop playing sample audio…` | 4 | replay of the recording | keep | high |
| `studies/SpinalAdapt/History-PilotStudy1/GenerateProfileSpinalStudy.m` | `GenerateProfileSpinalStudy` | 4 | POST profile with `rng(10)` | keep | high |
| `studies/SpinalAdapt/History-PilotStudy1/SpinalAdaptProtocol.m` | `%% EXPERIMENTER…` | 3 | fast-leg note | keep | high |
| `studies/Weber Perception/datlogSummarizeTemp.m` | `%% Parse datlog…`; `%% Find reaction times…` | 4; 5 | temporary variable; debug `if` | keep | high |
| `studies/Weber Perception/participantEligibility*.m` (5 variants) | `%% Select the file…`; `%% Define quantities…`; `%% Logistic fit…` | 4–6, 4, 3, 45 each | `writetable`, old figures | keep | high |
| `studies/Weber Perception/participantEligibilityFaster.m` | `%% load datlog`; `%% Define…`; `%% Figure 2…` | 7, 11, 8 | `if fast` branches | keep | high |
