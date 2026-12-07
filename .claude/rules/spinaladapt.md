---
paths:
  - "studies/SpinalAdapt/**"
  - "controllers/NirsHreflexArduinoOpenLoopWithAudio.m"
  - "parseEventsFromSpeeds.m"
  - "controllers/controlSpeedWithSteps_edit1_AudioCountDown.m"
---

# SpinalAdapt

Protocol detail (conditions, breaks, cues, folders, measured stim
placement) lives in `studies/SpinalAdapt/README.md`; the datlog event
grammar in `DATLOG.md` › Event Strings.

- **Primary protocol:**
  `studies/SpinalAdapt/RunProtocol_SpinalAdaptBouts.m`; variants
  `RunProtocol_SpinalAdaptBoutsV3.m` and `RunProtocol_SpinalAdaptBoutsV4.m`
  (with `generateProfiles_SpinalAdaptBoutsV4.m`).
- **Keep the `V4` suffix on Version 4.0 profile files**
  (`PreAdaptSlowV4`, `AdaptSplitV4FastR/L`, `PostAdaptSlowV4`): Visit
  2's profile check and the fNIRS event prefixes depend on it to tell
  the versions apart.
- **Say "visit", not "session"**, in SpinalAdapt comments, variable
  names and documentation (the study lead's preference).
- **IDs:** young adult `SAYA##`, stroke `SAST##`, matched control
  `SAMC##` (`SABH##` = Pilot Study 2 and earlier). Every participant
  completes two visits; the visit participant ID adds `_V01`/`_V02`
  (e.g. `SAST01_V01`), and the Vicon Nexus, Oxysoft and server visit
  folders are `Visit01`/`Visit02` inside the participant-ID folder.
- **The protocol script asks for the visit participant ID and fast leg
  by dialog** (never edited into the file) and confirms the leg.
- **Transfer:** `transferData_SpinalAdaptBouts(participantID, visitNum,
  threshTime)` copies each visit to `W:\Chase\SpinalAdapt\`.
- **labTools split rows:** labTools' `splitSpinalAdaptBoutConds` splits
  each bout trial using only the datlog's ramp (`AccRamp`/
  `DccRamp2Split`), `Mid`/`Split`, and `Rest##_CountForward` rows; do
  not rename, reorder, or duplicate them without updating it.
- **Trials without fNIRS or H-reflex** (the tied fastest-speed trial)
  run on the plain `controlSpeedWithSteps_edit1_AudioCountDown` (slot
  11, shared with C3/BrainWalk), not slot 14. Its gentler start is the
  profile's 3-stride ramp; that shared controller's `acc` is
  deliberately unchanged.
- **`History-PilotStudy1/` and `History-PilotStudy2/`** are frozen
  archives of earlier protocol versions: never edit them.
