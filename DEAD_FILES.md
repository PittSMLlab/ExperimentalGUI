# Dead-File Candidates

Files that nothing active in this repository calls, found during the
2026-12 clean-up. **Nothing has been deleted**, and nothing here is
verified for code outside this repository and labTools (analysis scripts
in personal folders, other lab repositories): only the lab can confirm a
file is unused.

How to use this list: for each row, decide keep, archive or delete
(W-3 in [FUTURE.md](FUTURE.md)). Before deleting, grep the basename over
`.m`/`.fig`/`.mlx`/`.md`/`.txt`/`.ino`, check `AdaptationGUI`'s slot
dispatch and GUIDE callback strings, and record the evidence.
Commented-out code: [COMMENTED_CODE.md](COMMENTED_CODE.md).

**Evidence** (checked at commit `446fac4`, labTools at `ef114b27`):
*static* = `git grep -w` over `.m`, `.md`, `.ino` and `.txt`, excluding
the file itself and `CLEANUP_INVENTORY.md`; files under `archive/` and
`controllers/Deprecated/` count separately as "X only". *Dynamic* = the
only dynamic dispatch, `AdaptationGUI`'s menu slot
([controllers/README.md](controllers/README.md)), and file names built at
run time. *labTools* = references in labTools. **Date** = `git log -1`
at HEAD; the clean-up's style commits reset many files to 2026-12-02 or
2026-06-01, so the last earlier date is given in brackets.

Deprecated fallbacks that are documented as such are **keep**.

## A. Documented Deprecated and Archive Folders

| Path | Evidence | Date | Recommendation | Confidence |
|---|---|---|---|---|
| `controllers/Deprecated/NirsHreflexOpenLoopWithAudio.m` | Documented MATLAB-timed fallback ([controllers/README.md](controllers/README.md#deprecated)); pairs with `Dual_Stim_Matlab` | 2026-09-03 (2025-03-06) | keep (fallback; do not extend) | high |
| `controllers/Deprecated/` (30 other files: `selfSelect` and `OneClick` backups, `SL_BF_findtargets*`, `SelfSelectedSpeed_*`, `Speed_audioFeedback`, `controlbytime*`, `controlSpeedWithSteps_{edit1_NbackTM,edit1_old,edit2,maxAccel,…}`, two `Deprecated_OGNBack*`) | Documented as inactive backups; no active caller; labTools 0 | 2026-09-03 (2025-02-17); most files older | keep in place (already out of the active set) | high |
| `HreflexStimArduino/Dual_Stim_Matlab/` | Documented frozen fallback for the deprecated controller | 2026-09-03 (2025-03-05) | keep | high |
| `HreflexStimArduino/deprecated/Working_triggerStimWithGaitStateMachine/`, `deprecated/Dual_Stims*.ino` (4) | Documented as superseded in [HreflexStimArduino/README.md](HreflexStimArduino/README.md#sketch-directory) | 2026-06-03; 2025-03-05 | keep | high |
| `archive/AdaptationGUI_*` (5 variants, one with `.fig`) | Documented in `archive/README.md` | 2026-06-01 (moved) | keep in archive | high |
| `archive/` other files: `PerceptualDynamics_Baseline.mat`, `RER.m`, `SLPipeline.m`, `eulers.m`, `getPayload_wda.m`, `getkeywait.m`, `ghjkgjhh.m`, `kbhit.m`, `mexKbhit.c/.h`, `mexKbhitDemo.c`, `test.fig` | Not mentioned in `archive/README.md`; only outside reference is a commented-out `getkeywait` line in `SelfSelectedSpeed_NumPad`; labTools 0 | 2026-06-01 (moved) | keep; document them in `archive/README.md` or delete (`ghjkgjhh.m`, `test.fig` look like scratch files) | med |

## B. Candidates

### Top Level and Controllers

| Path | Evidence | Date | Recommendation | Confidence |
|---|---|---|---|---|
| `PyAdaptationGUI/` (2,155 files) | static 0; dynamic none; labTools 0 | 2016-09-28 | archive or delete | high |
| `FindKinHS.m`, `FindKinTO.m` | static X only (`archive/ghjkgjhh`, `Deprecated/SL_BF_findtargets_OG`); README calls them legacy; labTools has same-named local subfunctions in `getEventsFromAngles.m`, which take precedence, so no dependency | 2026-12-02 (2026-06-01) | archive (with K-7) | high |
| `controllers/SelfSelectedSpeed.m` | GUI, docs, X; slot 5, no protocol; cannot run (undefined Nexus calls); labTools 0 | 2026-12-02 (2018-02-06) | archive (needs a `.fig` slot decision, Q-4) | high |
| `controllers/SelfSelectedSpeed_NumPad.m` | same pattern; slot 6 | 2026-12-02 (2016-08-29) | archive (Q-4) | high |
| `controllers/Dulce_grad_betarev2.m` | same pattern; slot 12 | 2026-12-02 (2023-03-23) | archive (Q-4) | high |
| `controllers/SelfSelectedSpeedsRecord.mat` | written by `SelfSelectedSpeed`, never loaded | 2018-02-06 | delete | high |
| `controlSpeedWithSteps_selfSelect.m`, `_OneClick.m`, `_PercAdap.m`, `_WeberPerceptionFaster.m` | GUI slots 2–4, 7, 9, 15; study READMEs; no protocol script; labTools 0 | 2026-12-02 (2021-10-05; 2024-11-05) | keep (dormant; completed studies used them) | med |
| `controllers/controlSpeedWithSteps_edit1.m` | GUI slot 1; named in `NirsHreflexArduinoOpenLoopWithAudio` and `_AudioCountDown` | 2026-12-02 (2026-07-22) | keep | high |
| `AdaptationGUI.m`: `SaveAs_textbox_Callback`, `SaveAs_textbox_CreateFcn`, `SaveAs_button_Callback`, `SelectProfile_menu_CreateFcn`, `AudioFeedback_checkbox_Callback` | self only; their controls are absent from `AdaptationGUI.fig` (unchanged since 2024-05-07) | 2026-12-02 | keep until a `.fig` edit (Q-4) | high |
| `diagnostics/TroubleshootBertecTreadmillForcePlateDrift.m` | static 0; a one-off diagnostic maintained in this clean-up | 2026-12-03 | keep | med |

### Audio (`AudioInstructionsMP3/`)

| Path | Evidence | Date | Recommendation | Confidence |
|---|---|---|---|---|
| `ShortBeep1.mp3`, `ShortBeep2.mp3`, `walk1Long.mp3` … `walk8Long.mp3` | static 0; labTools 0 | 2024-07-08; 2023-03-23 | archive or delete | high |
| `walk4.mp3`, `walk5.mp3`, `walk6.mp3` | X only (`Deprecated_OGNBackTaskBackupCopy`) | 2023-03-23 | archive | high |
| `walk7.mp3`, `walk8.mp3` | static 0, not even in `Deprecated/` | 2023-03-23 | archive or delete | high |
| `TMStartNow.mp3` | X only, but the documented fallback `NirsHreflexOpenLoopWithAudio` plays it | 2024-02-14 | keep | med |

### Studies

| Path | Evidence | Date | Recommendation | Confidence |
|---|---|---|---|---|
| `studies/BrainWalk/History/computeThroughput.m`, `GenerateNBackSpeedProfileFromPreferred.m` (stub) | static 0; BrainWalk (F) | 2025-08-01 | keep (F files may not move) | high |
| `studies/BrainWalk/GenerateAlphabetDTOrder_BrainWalk.m`, `DataSheetPageToPrint.m`, `GenerateNBackCondOrders.m`, `GenerateNBackSequence.m`, `GenerateNBackSequence_3back.m` | run by hand; BrainWalk README; F | 2025-08-01 to 2025-11-25 | keep (F, provenance) | high |
| `studies/BrainWalk/BrainWalk_AlphabetDT_{A_TaskOrders,ParticipantOrders}.mat` | written by the generator; `ParticipantOrders` read by `DataSheetPageToPrint` | 2025-08-08 | keep (provenance) | med |
| `BrainWalk-n-back-stimulus/3-back/` (36 files) | static 0 beyond the `_3back` generator's save paths | 2025-11-25 | keep (BrainWalk provenance) | high |
| `BrainWalk-n-back-stimulus/*Expected_fullInterStimIntervals*` | written by the generators, never read | 2025-08-08 | keep (provenance) | med |
| `BrainWalk-n-back-stimulus/normal-*.mat`, `pseudo-*.mat` and 6 other condition-order files | not loaded at default settings; **dynamic:** `OGNBackTask` loads `<randMtd>-<id>-backSequences.mat`, so changing `randMtd` selects them | 2025-08-01/08 | keep (a one-line toggle in an F file) | high |
| `studies/NirsAutomaticityProtocol/UDPPythonExample.txt` | static 0 | 2025-07-17 | archive | high |
| `studies/NirsAutomaticityProtocol/TestUDP.m` | README: unfinished, undefined variables | 2025-07-17 | keep (never-edit folder) or archive | med |
| `studies/NirsAutomaticityProtocol/HistoryV1_MAU_TMProtocol_LongBrk.m`, `MAU_TMProtocol_ShortBrk.m`, `testHeadphoneVolume.m`, `testNirsAutomaticityAssessmentProtocol.m` | listed in the study README | 2025-07-17 | keep | high |
| `studies/Weber Perception/participantEligibility*.m` (backups, `Faster`, `Slowest`, base) | listed in the study README; the base calls `processDatlogs`, which exists in neither repository | 2025-07-17 | keep (never-edit folder) | med |
| `studies/SpinalAdapt/History-PilotStudy1/`, `History-PilotStudy2/` | SpinalAdapt README history table; set slots 11/14/16 | 2025-07-17; 2026-06-27 | keep (never-edit folders) | high |
