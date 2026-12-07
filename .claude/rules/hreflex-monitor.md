---
paths:
  - "HreflexMwaveMonitor/**"
---

# H-Reflex M-Wave Monitor

`HreflexMwaveMonitor/` (the `+hreflexMonitor` namespace) was built for
SpinalAdapt but is kept study-agnostic, since other studies may adopt
H-reflex measurement later. Phase status, file list and validation
results: `HreflexMwaveMonitor/README.md`.

- **Run it in its own MATLAB instance** with its own Vicon DataStream
  client (device data only). It must never open the Arduino serial
  port or write to `datlog`: either would perturb the slot-14 control
  loop.
- **`detectStimArtifactOnline` is a causal re-implementation of** (not
  a call into) the offline labTools
  `Hreflex.extractStimArtifactIndsFromTrigger`, pinned by a replay
  parity test. Keep the two identical; change both together.
- **`stepHreflexMonitor` recomputes amplitudes over the full
  accumulated snippet set** per new stimulus, not per stimulus, because
  `Hreflex.computeAmplitudes`' outlier correction is a population
  statistic.
