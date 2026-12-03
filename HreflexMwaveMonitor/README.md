# H-Reflex M-Wave Monitor

A near-real-time tool that shows the experimenter the most recent
H-reflex M-wave amplitude per leg during a walking H-reflex session,
so DS8R stimulation current can be adjusted to hold the M-wave within
±10% of its calibration baseline. Built for **SpinalAdapt**, but
deliberately kept study-agnostic — living here, outside
`studies/SpinalAdapt/`, rather than inside it — since other studies may
adopt H-reflex measurement.

It is designed to run in a **separate MATLAB instance** from the
control/stimulation instance (its own Vicon DataStream client, device
data only), so it cannot perturb `NirsHreflexArduinoOpenLoopWithAudio`'s
control-loop timing; it never opens the Arduino serial port and never
writes to the controller's `datlog`. See the H-reflex timing contract
in the repository root `CLAUDE.md` for the control-loop side this tool
must not interfere with.

## Namespace

All monitor logic lives in the `+hreflexMonitor` package
(`HreflexMwaveMonitor/+hreflexMonitor/`), called as
`hreflexMonitor.functionName(...)` — e.g.
`hreflexMonitor.runHreflexMwaveMonitor(...)`. This mirrors the
repository root's existing `+utils` package convention
(`utils.transferData`, etc.) and keeps the tool's public surface
grouped and collision-free as it grows. Test files are plain
(non-namespaced) siblings in this folder, calling into the package
with the qualified name.

**Put `HreflexMwaveMonitor/` (not `+hreflexMonitor/` itself) on the
MATLAB path** — same rule as every other folder in this repository.
This repository does not ship a `startup.m` or persisted `pathdef.m`,
so path setup is manual (e.g. MATLAB's "Set Path > Add with
Subfolders" from the repo root, run once and saved); confirm
`HreflexMwaveMonitor` is included wherever this tool will run. The
pipeline also needs labTools' `+Hreflex` namespace on the path.

## File Table

| File | Phase | Purpose |
|---|---|---|
| `+hreflexMonitor/probeViconDataStreamDevices.m` | 0 | Read-only DataStream device and channel listing with signal statistics. Run first in the lab (Nexus Live, `HreflexEMGDataCollection` profile, firing stimuli) to confirm EMG and stimulator trigger channels stream live. |
| `+hreflexMonitor/detectStimArtifactOnline.m` | 1 | Causal, streaming re-implementation of `Hreflex.extractStimArtifactIndsFromTrigger` (see Artifact Localization Rule). |
| `+hreflexMonitor/stepHreflexMonitor.m` | 1-2 | Per-chunk pipeline step. Recomputes amplitudes over the *entire accumulated snippet set* with `Hreflex.computeAmplitudes` (needed for parity with the offline statistic) and records the peak/trough samples used (`state.mWaveInds`). |
| `+hreflexMonitor/hreflexSourceReplayC3D.m` | 1 | Loads a prior H-reflex trial C3D (via BTK) for replay. |
| `+hreflexMonitor/mapHreflexAnalogChannels.m` | 1 | BTK-independent channel mapping for the loader (see EMG Field Selection). |
| `+hreflexMonitor/promptHreflexMuscle.m` | 1 | H-reflex muscle prompt (SOL default, MG/LG allowed), used by the replay source when no muscle is given. The live monitor takes `muscle` as an option. |
| `+hreflexMonitor/promptHreflexBaseline.m` | 2 | Prompts for a leg's baseline M-wave amplitude (mV) (see Flagged Upstream Item). |
| `+hreflexMonitor/computeMwaveTolerance.m` | 2 | ±10% (default) tolerance bounds around a baseline M-wave. |
| `+hreflexMonitor/generateSyntheticHreflexTrial.m` | 1 (test) | Synthetic trial fixture needing no hardware or BTK. |
| `+hreflexMonitor/runHreflexMwaveMonitor.m` | 1-3 | Replay entry point: one recorded trial, one leg per call. |
| `+hreflexMonitor/runHreflexMwaveMonitorLive.m` | 3 | Live entry point, one leg per MATLAB instance. Shows lost frames and delay, and saves its own log when stopped. |
| `+hreflexMonitor/hreflexSourceDataStream.m` | 3 | Live Vicon source: device-data-only `ServerPush` client for one leg's TA, H-muscle, and trigger channels. |
| `+hreflexMonitor/assembleLiveChunk.m` | 3 | Turns a live frame into a contiguous chunk: NaN-pads lost frames and repeats the trigger to the EMG length. |
| `+hreflexMonitor/trimMonitorBuffers.m` | 3 | Drops raw samples no pending stimulus needs on long live runs. |
| `+hreflexMonitor/computeMwaveAlert.m` | 3 | Consecutive out-of-window rule (3 by default), with HIGH/LOW/MIXED direction. |
| `+hreflexMonitor/createMonitorFigure.m`, `updateMonitorFigure.m` | 3 | Figure shared by replay and live: latest snippet with M-wave markers (top); M- and H-wave trends, bounds, alert, and status line (bottom). |
| `testDetectStimArtifactOnline.m` | 1 (test) | Detector unit and online-vs-offline parity tests, including a negative-dominant artifact. |
| `testHreflexMwaveMonitorReplay.m` | 1-2 (test) | Online-vs-offline pipeline parity, marker indices, lost samples, and a lab-only real-C3D replay. |
| `testMapHreflexAnalogChannels.m` | 1 (test) | Channel mapping, without BTK. |
| `testComputeMwaveTolerance.m` | 2 (test) | Tolerance-bound arithmetic. |
| `testAssembleLiveChunk.m` | 3 (test) | Lost-frame padding, trigger repetition, repeats, and restarts. |
| `testComputeMwaveAlert.m` | 3 (test) | Consecutive out-of-window rule. |
| `testRunHreflexMwaveMonitorLive.m` | 3 (test) | Live loop against a fake source: exit path, log file (including a missing log folder, which the monitor creates), lost frames, and amplitudes. Vicon SDK calls are not covered. |

## Real-Data Validation (2026-08-14)

Checked on pilot participant SABH02's `Trial03.c3d` (SpinalAdapt walking
H-reflex calibration, from `Z:\SpinalAdaptStudy\Data\SABH02\Vicon\`),
using BTK for Windows at `Z:\Nathan\btk` (**a local testing copy — not
confirmed to be what the lab PC has installed**; re-verify BTK's
location and version there).

- **Stim-count parity, right leg:** the online detector and
  `Hreflex.extractStimArtifactIndsFromTrigger` both find **60** stimuli.
- **M-wave magnitudes:** about 0.02–3.5 mV (mean 1.66, std 1.45) across
  the ascending currents, closely tracking the recruitment-curve
  plateau (about 3.4–3.5 mV) in
  `HreflexCalFigs\SABH02_HreflexRecruitmentCurve_Trial03_RightLeg.png`
  under the same folder (and the left-leg figure).
- **Growing-set recompute cost:** at N = 60 stimuli (chunk size 10),
  per-stimulus recompute time was median 5.3 ms, p95 29.8 ms, max 754 ms
  (one-off, consistent with first-call JIT warm-up). The cost grows with
  the number of stimuli (see `stepHreflexMonitor.m`). SpinalAdapt's
  profiles stimulate 72 times per leg in a calibration trial and 100 in
  a bout trial, close to the tested N. Still worth a live timing check
  (see Running Live below).
- **Real-C3D test:** `testReplayAgainstRealCalibrationC3D` (stim count
  and amplitude parity, `AbsTol` 1e-6) passed on this trial.
- **Replay driver:** `runHreflexMwaveMonitor` on the right leg showed an
  M-wave trend matching the recruitment curve's sigmoid shape, with
  correct peak/trough markers. This run predates the current figure and
  consecutive-stimulus alert.

### EMG Field Selection

Each sensor has two C3D analog fields, `Sensor_<n>_EMG<n>` and
`Sensor_<n>_IM_EMG<n>`. In SABH02 `Trial03.c3d`, every sensor checked had
a flat plain field (`std(Sensor_7_EMG7) = 0`), apparently an unpopulated
placeholder in that export, while `IM_EMG<n>` carried the signal
(`std(Sensor_7_IM_EMG7)` about 6e-5 V). `mapHreflexAnalogChannels` and
`GenerateHreflexRecruitmentCurves.m` both resolve a sensor by finding
`EMG` in the field name and parsing the trailing digits, so both end up
with `IM_EMG<n>` only because it comes after `EMG<n>` in the field order
(inferred for the offline script by reading it). This is confirmed for
that one file, not for all exports. **Verify `std(...) > 0` on the
resolved H-muscle channel for a new participant or export.** The muscle
assigned to each sensor is session-specific placement metadata that the
file does not hold, so it comes from `emgSensorMap`, with the same
default as the offline script.

## Artifact Localization Rule (2026-08-26)

`Hreflex.extractStimArtifactIndsFromTrigger` and its causal mirror,
`detectStimArtifactOnline`, both take the artifact as the sample of
largest **absolute** deflection from the search window median. The
stimulation artifact is commonly negative-dominant (a downward
deflection, then a smaller positive rebound about 1.5 ms later), so a
signed-positive peak search with a height gate locks onto the rebound or
misses a small artifact. Absolute deflection is polarity agnostic and
needs no threshold, because the window is anchored to a known trigger
pulse.

On SABH02 `Trial03.c3d`, adopting this rule moved all 120 stimuli 1.5 ms
earlier (max 2.0 ms) and shifted mean M-wave amplitude by less than 0.6%.
`minArtifactPeak` remains only in the offline helper, as a quality
control floor reported in its `isWeakArtifact` output.
`testDetectStimArtifactOnline` pins the shared rule with a
negative-dominant artifact below 1 mV.

## Running Live

Run one instance per leg, each in its **own MATLAB**, with Nexus in Live
mode and the `HreflexEMGDataCollection` profile selected. Arguments are
leg, proximal TA sensor, and H-muscle sensor:

```matlab
hreflexMonitor.runHreflexMwaveMonitorLive('R', 1, 7);
hreflexMonitor.runHreflexMwaveMonitorLive('L', 8, 13);
```

Sensor numbers are session-specific. It prompts for the baseline M-wave
unless `'baselineMwaveMv'` is passed. Close the figure or press Ctrl+C to
stop; either way it disconnects, prints a summary, and saves
`HreflexMonitorLive_<leg>_<timestamp>.mat` (variable `monitorLog`).

- **Alert:** the figure turns pale red and the title reports the
  direction when the M-wave is out of window for 3 stimuli in a row.
- **Invalid stimuli:** a stimulus touching a lost frame is counted, never
  plotted, and neither adds to nor resets the alert count. A pulse lost
  entirely inside a gap cannot be seen, so also compare lost frames in the
  summary with the controller's stimulus count.
- **Status line:** invalid stimuli, lost frames, and seconds behind the
  stream. A growing "Behind" value means reads are not keeping up.

### Read-Speed Tests (2026-11-05, Lab PC, Seated, No Controller)

Each subsample takes one SDK call of about 134 µs, and this SDK has no bulk
read. All runs below read each listed leg's TA, H-muscle, and trigger.

| Setup | Median read | Frames lost |
|---|---|---|
| Both legs, one client, `ClientPull`, buffer 1 | 13.8 ms | 37% |
| One leg, `ClientPull`, buffers 1 / 10 / 100 | ~6 ms | 4.6% / 2.9% / 8.7% |
| One leg, `ClientPullPreFetch`, buffer 100 | 6.1 ms | 4.8% |
| One leg, `ServerPush`, buffer 100 (30 s) | 6.0 ms | 0 |
| Two MATLABs at once, `ServerPush`, buffer 100 (60 s) | 7.4 and 6.0 ms | 0 and 0 |

The busier two-instance run averaged 8.7 ms per 10 ms frame, so the margin
is thin. These tests did not include the controller, the figure, amplitude
calculation, or real stimuli.

The live trigger device is `Stimulator Trigger Signal` / `Electric
Potential` / `Right Stimulator` or `Left  Stimulator` (two spaces), while
`testing01.c3d` labels the same channels `Stimulator Trigger Sync.<...>`.
Offline code keeps the C3D names. The trigger streams at 1 kHz and is
stored at 2 kHz in the C3D by repeating samples.

## Known Gaps Before This Is Lab-Ready

- **The live path has not completed a full run with real data.** Its first
  seated run (2026-11-05) failed at exit without saving a log. Confirm
  the summary and log file appear on the next seated run.
- **Not yet checked with real stimuli:** live trigger pulses reaching the
  2.5 V threshold, live vs. offline amplitude agreement, and the delay and
  lost-frame figures alongside the controller. Confirm the controller's
  stimulation timing is unchanged with
  `diagnostics/auditHreflexStimTiming.m`.
- **Trigger timing differs slightly from offline:** live onsets are
  quantized to 10 ms frames. This only anchors the ±100 ms artifact search,
  but live amplitudes must be compared against the offline pipeline on the
  same trial.
- The interactive prompts (`promptHreflexMuscle`,
  `promptHreflexBaseline`) are untested; every automated test passes the
  values explicitly.

## Validate With

```matlab
runtests('testDetectStimArtifactOnline')
runtests('testMapHreflexAnalogChannels')
runtests('testComputeMwaveTolerance')
runtests('testComputeMwaveAlert')
runtests('testAssembleLiveChunk')
runtests('testHreflexMwaveMonitorReplay')
runtests('testRunHreflexMwaveMonitorLive')
```

`testReplayAgainstRealCalibrationC3D`, in
`testHreflexMwaveMonitorReplay`, is lab-only: it is skipped (not failed)
unless the `HREFLEX_REPLAY_TEST_C3D` environment variable names a real
calibration trial C3D (see Real-Data Validation above).

## Flagged Upstream Item (Not Built Here)

labTools' `GenerateHreflexRecruitmentCurves.m` does not save a per-leg
baseline M-wave, so the experimenter types it in. Saving it upstream is
tracked with the other planned work under "FUTURE candidates" in
[`CLEANUP_INVENTORY.md`](../CLEANUP_INVENTORY.md).

## See Also

[Repository root `CLAUDE.md`](../CLAUDE.md) (H-reflex timing contract,
active studies),
[`studies/SpinalAdapt/README.md`](../studies/SpinalAdapt/README.md) (the
study this tool was built for), `labTools/fun/+Hreflex/` (the offline batch
pipeline this tool mirrors).
