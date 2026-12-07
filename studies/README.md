# studies/

Protocol scripts, one folder per study: speed-profile generators,
protocol runners and data-transfer scripts. Each study's README holds its
status, experimenters, stability rules and key scripts. To build a new
study, see [EXPERIMENT_SETUP.md](../EXPERIMENT_SETUP.md).

| Study | Paradigm | Protocol script |
|---|---|---|
| [BrainWalk/](BrainWalk/README.md) | Longitudinal cognitive dual-task walking (N-back) with fNIRS | `BrainWalkProtocol.m` |
| [C3/](C3/README.md) | Split-belt adaptation after stroke | `RunProtocol_C3.m`, `RunProtocol_C3_Session2Bouts.m` |
| [NirsAutomaticityProtocol/](NirsAutomaticityProtocol/README.md) | fNIRS gait automaticity on the treadmill | `NirsAutomaticityStudyTMProtocol.m` |
| [Perceptual Adaptation/](<Perceptual Adaptation/README.md>) | Forced-choice perceptual adaptation | none (`GeneratePartialProfile.m` rebuilds a profile) |
| [SpinalAdapt/](SpinalAdapt/README.md) | H-reflex spinal adaptation to split-belt walking, with fNIRS | `RunProtocol_SpinalAdaptBouts.m` |
| [Weber Perception/](<Weber Perception/README.md>) | Perceptual discrimination thresholds | none (`GeneratePartialProfile.m` rebuilds a profile) |
