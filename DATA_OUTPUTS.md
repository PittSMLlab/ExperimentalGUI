# Data and Figure Outputs

What ExperimentalGUI writes to disk, where, and what a rerun does to an
existing file. The datlog itself is part of the labTools contract and is
described only in [DATLOG.md](DATLOG.md#file). Planned fixes are in
[FUTURE.md](FUTURE.md) (IDs in brackets). Arduino firmware writes
nothing to disk.

Conventions (as in labTools' `DATA_OUTPUTS.md`):

- **Overwrite** is one of: *silent* (replaces an existing file with no
  warning), *prompt* (asks first), *unique* (the name holds a time
  stamp, to the second), *skip* (an existing file is never replaced),
  *append*, or *destructive* (deletes).
- `<repo>` is the repository root, found from the writing function's own
  location, not the current folder. "pwd" means the MATLAB current
  folder. `C:\Users\Public\…` and `W:\…` paths are lab-PC and server
  paths hard-coded in the scripts.
- A folder is created if missing only where the Notes say so.

## 1. Controllers and GUI

| File pattern | Written by | Location | Overwrite | Notes |
|---|---|---|---|---|
| `<timestamp>_<profile>.mat` (`datlog`) | every controller | `<repo>\datlogs` | unique per run; silent within a run | See [DATLOG.md](DATLOG.md#file). Folder not created (K-1) |
| `lastDatlog.mat` | slots 2–4, 7–10, 13, 15, 16 | `<repo>\datlogs` | silent | Copy of the last datlog |
| `lastCalibration.mat` (`paramCalibFunc`, `paramComputeFunc`) | same controllers | `<repo>\calibrations` | silent | Written only when `paramCalibFunc` is passed, otherwise loaded; the folder is git-ignored and not created (K-5) |
| `<datlog name>_Recording.wav` | `NirsAutomaticityAssessment`, `OGNBackTask` | `<repo>\datlogs` | unique | Only if `recordData` (hard-coded false) |
| `SYNCH.dat` | `controlSpeedWithSteps_edit1` (slots 1, 11), `NirsHreflexArduinoOpenLoopWithAudio` | `tempdir` | truncated at start, deleted at close | A failed final save in slot 1 leaves it behind (K-17) |
| `SelfSelectedSpeedsRecord.mat` (`SSrecord`) | `SelfSelectedSpeed` (slot 5) | pwd | silent | Slot cannot run |
| `<SaveAs text>.mat` (`listbox`) | `AdaptationGUI` › `SaveAs_button_Callback` | pwd | silent | Unreachable: no such button in the `.fig` |

## 2. Study Scripts

| File pattern | Written by | Location | Overwrite | Notes |
|---|---|---|---|---|
| `SixMinuteWalk.mat` | `generateProfile_SixMinuteWalk` | `C:\Users\Public\…\profiles\SpinalAdaptNirsStudy\<ID>` | silent, behind "Run the overground 6-minute walk test now?" | Folder created |
| `Calibration{Fast,Slow}`, `TiedFastest`, `PreAdapt{Fast,Slow}`, `PostAdaptSlow`, `AdaptSplitFast{R,L}.mat` | `generateProfiles_SpinalAdaptBouts` (also run by the Version 3.0 runner) | same folder | silent, behind "Regenerate the speed profiles for <ID>?" (Visit 1 only) | Folder created |
| `PreAdaptSlowV4`, `PostAdaptSlowV4`, `AdaptSplitV4Fast{R,L}.mat`; also `Calibration{Fast,Slow}`, `TiedFastest`, `PreAdaptFast.mat` | `generateProfiles_SpinalAdaptBoutsV4` (Version 4.0 runner) | same folder | silent, behind the same prompt (Visit 1 only) | Folder created; its shared-name files have the same content as the current generator's |
| Server copy of a visit | `transferData_SpinalAdaptBouts` → `utils.transferDataSess` | `W:\Chase\SpinalAdapt\{Data,RawBackupData}\<ID>\…` | skip | Only files newer than `threshTime`; creates `Results`, `WatchData`; failures only warn (S-5); see [+utils/README.md](+utils/README.md) |
| 11 fixed profile names | `generateProfiles_C3` | `C:\…\profiles\Stroke_CCC\<ID>\<Leg>_Slow` | silent, behind "Regenerate profiles?" (default No) | Folder created |
| Unused leg's profile folder | `RunProtocol_C3` (session 1) | same | destructive (`rmdir(...,'s')`) after the Right/Left question | See T-1 |
| Server copy of a session | `transferData_PC1_C3`, `transferDataAndSaveC3D_PC2_C3` | `W:\Nathan\C3\{Data,RawBackupData}\…` | skip | Creates `Figures` |
| Server copy and C3Ds | `transferDataAndSaveC3D_BrainWalk`, `transferDataAndSaveC3D_AutoStudy` | `W:\…` | skip; C3Ds by labTools `dataMotion.*` (see labTools' `DATA_OUTPUTS.md`) | C3D steps behind "batch process?" dialogs |
| `BrainWalk_AlphabetDT_{A_TaskOrders,ParticipantOrders}.mat` | `GenerateAlphabetDTOrder_BrainWalk` | the script's folder and `W:\BrainWalk\Data\` | silent | Fixed `rng` seeds, so a rerun reproduces them |
| `n-back-condOrder-*.mat` | `GenerateNBackCondOrders` | relative `BrainGait-n-back-stimulus\` (Options 1–4.3; the folder does not exist), relative `BrainWalk-n-back-stimulus\` (Option 4), absolute `C:\Users\Public\…\BrainWalk-n-back-stimulus\` (Option 5) | silent | **Option 5 overwrites the order file `OGNBackTask` loads** |
| `<randMtd>-<cond>-backSequences.mat`; `*Expected_fullInterStimIntervals*.{png,fig}` | `GenerateNBackSequence` | `studies\BrainWalk\BrainWalk-n-back-stimulus\` | silent | |
| same names | `GenerateNBackSequence_3back` | `…\BrainWalk-n-back-stimulus\3-back\` | silent | Un-suffixed names shadow the files `OGNBackTask` loads if both are on the path (Q-6) |
| `TestSound1.wav` | `testHeadphoneVolume` | `C:\Users\Public\…\datlogs\` | silent | |
| `<condition><n>.mat` | `GeneratePartialProfile` (Weber, Perceptual Adaptation) | folder chosen in a dialog | silent on the first-time branch, else count + 1 | |
| `<subID>_interimResults.csv` | `participantEligibility*` (Weber) | `C:\Users\Public\…\datlogs\` | silent | |
| Pilot profiles | `History-PilotStudy1/GenerateProfileSpinalStudy`, `History-PilotStudy2/generateProfiles_SpinalAdaptBouts` | `…\SpinalAdaptNirsStudy\<ID>` | silent, behind dialogs | Frozen pilot scripts; their `Calibration*` names collide with the current generator's |

## 3. H-Reflex Tools and Diagnostics

| File pattern | Written by | Location | Overwrite | Notes |
|---|---|---|---|---|
| `<Leg>NerveLocalization\` | `HreflexMappingTool` › `ensureNLFolder` | inside the parent folder chosen at start | reused | Created; cancelling the dialog saves nothing |
| `<Leg>NerveLocalization_log_<yyyyMMdd_HHmmss>.csv` and `.mat` | `HreflexMappingTool` › `logTrial` | that folder | rewritten after every trial; unique per session | Columns and fields are a saved format: [HreflexMappingTool/README.md](HreflexMappingTool/README.md#files-written) |
| `Center_<yyyyMMdd_HHmmss>_<current>.fig` and `.png` | `HreflexMappingTool` › `saveCenterFigure` | that folder | unique | 150 dpi PNG |
| `HreflexMonitorLive_<leg>_<yyyyMMdd_HHmmss>.mat` (`monitorLog`) | `hreflexMonitor.runHreflexMwaveMonitorLive` › `finishRun` | `outputDir` option, else pwd | unique | Folder created; same leg and second would collide (K-16); git-ignored anywhere in the repository |
| `forces_<subjectID>_<yyyyMMddHHmmss>.csv` and `.png` | `LogForcesArduinoSerial` | `HreflexStimArduino\forceChecks\` (git-ignored) | unique; CSV rows appended during the run | Folder created; a run with no valid record leaves an empty CSV (K-12) |
| `20250517_TM_{L,R}Fz_<cond>_Histogram.{png,fig}` | `TroubleshootBertecTreadmillForcePlateDrift` | hard-coded `Z:\Nathan\…\Results\Histograms` | silent | Folder created; summary figures are not saved (K-15) |
| temporary folder | `testRunHreflexMwaveMonitorLive` | `tempname` | unique | Removed at teardown |

## Same Output, Different Behavior

- Controller datlogs use four timestamp formats
  ([DATLOG.md](DATLOG.md#file)); the H-reflex tools use
  `yyyyMMdd_HHmmss` and `LogForcesArduinoSerial` `yyyyMMddHHmmss`.
- Controllers build paths with a literal `\` (`[d '\..\datlogs\']`);
  `NirsHreflexArduinoOpenLoopWithAudio` and the newer tools use
  `fullfile` (C-10).
- Generators overwrite behind a dialog; transfers never overwrite, so a
  file changed after its first transfer is not refreshed on the server.
- The controllers write `<repo>\datlogs`, but the SpinalAdapt transfer
  reads a fixed lab-PC path (K-6).
