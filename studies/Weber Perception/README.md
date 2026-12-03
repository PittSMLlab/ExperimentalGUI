# Weber Perception

Measures Weber's law perceptual discrimination thresholds for belt
speed asymmetry during split-belt treadmill walking. This is one of
Marcela Gonzalez-Rubio's doctoral thesis studies.

## Status

**Completed.** Data collection and processing are finished.

## Experimenters

| Role | Name |
|---|---|
| Lead | Marcela Gonzalez-Rubio |

## Paradigm

Participants make forced-choice perceptual judgments (which belt felt
faster?) at varying speed asymmetries to estimate the just-noticeable
difference (JND) in belt speed ratio. Responses are collected via Wii
remote.

**Instrumentation:** Bertec split-belt treadmill, Vicon motion
capture, Wii remote.

## Key Scripts

| Script | Purpose |
|---|---|
| `GeneratePartialProfile.m` | Builds a partial profile to resume a condition after the Wii remote stops working |
| `participantEligibility.m` | Participant screening and eligibility check |
| `participantEligibilityFaster.m`, `participantEligibilitySlowest.m` | Eligibility check variants |
| `participantEligibility*_Backup02-23-2022.m` | Dated backups |
| `datlogSummarizeTemp.m` | Summarizes one datlog for the eligibility check |
| `probeColorMap.m` | Color map for probe sizes |

The GUI controller for this study is slot 15
(`controlSpeedWithSteps_WeberPerceptionFaster`).

## See Also

[EXPERIMENT_SETUP.md](../../EXPERIMENT_SETUP.md).
