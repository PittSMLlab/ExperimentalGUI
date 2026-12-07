# Perceptual Adaptation

Two-alternative forced choice study of locomotor perceptual adaptation
during split-belt treadmill walking. This is one of Marcela
Gonzalez-Rubio's doctoral thesis studies.

## Status

**Completed.** Data collection and processing are finished.

## Experimenters

| Role | Name |
|---|---|
| Lead | Marcela Gonzalez-Rubio |

## Paradigm

Participants make forced-choice perceptual judgments (which belt felt
faster?) during split-belt treadmill walking at varying speed
asymmetries. Responses are collected via Wii remote.

**Instrumentation:** Bertec split-belt treadmill, Vicon motion
capture, Wii remote.

## Key Scripts

| Script | Purpose |
|---|---|
| `GeneratePartialProfile.m` | Builds a partial profile to resume a condition after the Wii remote stops working |

Per the [controller reference](../../controllers/README.md), this study used
GUI slot 7 (`controlSpeedWithSteps_selfSelect_OneClick`) and slot 9
(`controlSpeedWithSteps_PercAdap`).

## See Also

[EXPERIMENT_SETUP.md](../../EXPERIMENT_SETUP.md).
