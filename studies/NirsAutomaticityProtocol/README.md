# NirsAutomaticityProtocol

fNIRS-based study of gait automaticity during treadmill walking with
concurrent H-reflex stimulation. This was the primary thesis study
for Shuqi Liu.

## Status

**Completed.** Data collection and processing are finished.

## Experimenters

| Role | Name |
|---|---|
| Lead | Shuqi Liu |

## Paradigm

Participants complete treadmill walking trials at varying speeds while
prefrontal cortex oxygenation is recorded with an fNIRS headband and
H-reflex responses are elicited via Arduino-triggered Digitimer DS8R
stimulators.

**Instrumentation:** Bertec split-belt treadmill, Vicon motion
capture, Artinis fNIRS headband, Arduino Uno + Digitimer DS8R
stimulators.

## Key Scripts

| Script | Purpose |
|---|---|
| `NirsAutomaticityStudyTMProtocol.m` | Main protocol runner |
| `transferDataAndSaveC3D_AutoStudy.m` | Data archival |
| `MAU_TMProtocol_ShortBrk.m` | Treadmill protocol runner variant |
| `HistoryV1_MAU_TMProtocol_LongBrk.m` | Historical runner |
| `testNirsAutomaticityAssessmentProtocol.m` | Manual dry run of the overground assessment |
| `testHeadphoneVolume.m` | Manual headphone and recording check |
| `TestUDP.m` | Unfinished UDP capture-start test; uses undefined variables |

The three treadmill runners select GUI slot 8 (`HreflexOGWithAudio`,
no stimulation) for overground trials and slot 11
(`controlSpeedWithSteps_edit1_AudioCountDown`) for treadmill trials.
The assessment dry run selects slot 10 (`NirsAutomaticityAssessment`).
These scripts do not show how H-reflex stimulation was delivered; confirm
with the lead.

## See Also

[EXPERIMENT_SETUP.md](../../EXPERIMENT_SETUP.md),
[HreflexStimArduino/README.md](../../HreflexStimArduino/README.md).
