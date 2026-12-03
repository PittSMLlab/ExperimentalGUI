# Experiment Setup Guide

How to run an existing study and how to build a new protocol with
ExperimentalGUI. Software requirements are in [README.md](README.md),
hardware in [HARDWARE_SETUP.md](HARDWARE_SETUP.md), and coding
conventions in [CONTRIBUTING.md](CONTRIBUTING.md).

## Running an Existing Study

1. Read the study's README, listed in
   [studies/README.md](studies/README.md): status, stability rules,
   protocol, and the script to run.
2. Set up the hardware ([HARDWARE_SETUP.md](HARDWARE_SETUP.md)) and the
   MATLAB path ([README.md](README.md#requirements)).
3. Run the study's protocol script; it drives `AdaptationGUI`. Each
   trial's datlog is saved as described in [DATLOG.md](DATLOG.md#file).

---

## Creating a New Experimental Protocol

### Overview

A new protocol requires three components:

1. A `generateProfiles_<StudyName>.m` script to generate speed profiles
2. A `RunProtocol_<StudyName>.m` script to sequence trials and call the GUI
3. Optionally, a new controller in `controllers/` if none of the existing
   ones fit the experimental design

### Step-by-Step

**Step 1 — Create a study folder**

```
studies/<StudyName>/
    generateProfiles_<StudyName>.m
    RunProtocol_<StudyName>.m
```

**Step 2 — Write the profile generator**

`generateProfiles_<StudyName>.m` must save two per-stride vectors to a
`.mat` file:
- `velL` — left belt speeds in m/s for each stride
- `velR` — right belt speeds in m/s for each stride

A `NaN` at position k signals a self-paced stride: the controller holds
or queries the current treadmill speed instead of commanding a preset
value. On Execute, `Execute_button_Callback` loads the file, converts
the speeds to mm/s (`round(velL*1000)`), and passes them to the
controller as arguments. Slot 14 also accepts optional `stimL`/`stimR`
stim schedules; see [controllers/README.md](controllers/README.md). Keep
profile names to letters and digits if a controller builds event
strings from them ([DATLOG.md](DATLOG.md#event-strings)).

```matlab
% Example: 50-stride baseline at 0.8 m/s, then 100-stride adaptation
% with 2:1 speed ratio, then 50-stride post-adaptation
velL = [repmat(0.8, 50, 1); repmat(0.8, 100, 1); repmat(0.8, 50, 1)];
velR = [repmat(0.8, 50, 1); repmat(1.6, 100, 1); repmat(0.8, 50, 1)];
save('myProfile.mat', 'velL', 'velR');
```

**Step 3 — Choose a controller**

Consult the [controller reference](controllers/README.md). For a
standard split-belt adaptation paradigm, start with
`controlSpeedWithSteps_edit1_AudioCountDown`. If you need features not
present in any existing controller (e.g., a new peripheral, a novel
feedback signal), copy the closest existing controller, rename it
following camelCase convention, and modify it.

**Step 4 — Add a new controller to the GUI (if needed)**

If you created a new controller, register it in `AdaptationGUI`:

1. Open `AdaptationGUI.fig` in GUIDE and add the controller name to the
   `popupmenu2` string list.
2. In `AdaptationGUI.m`, locate `Execute_button_Callback` and add a
   `case` for the new controller name that calls it with the appropriate
   arguments (follow the pattern of existing cases).

**Step 5 — Write the protocol script**

`RunProtocol_<StudyName>.m` should:
1. Open `AdaptationGUI` and obtain its `handles` struct
2. For each trial block, set the controller slot (`handles.popupmenu2`)
   and the global `profilename` (profile file), call
   `manualLoadProfile([], [], handles, profilename)`, then call
   `AdaptationGUI('Execute_button_Callback', handles.Execute_button, [],
   handles)` (or prompt the experimenter to click Execute)
3. Use `questdlg` calls to pace the experimenter through the session and
   confirm readiness before each trial

See `studies/SpinalAdapt/RunProtocol_SpinalAdaptBouts.m` or
`studies/C3/RunProtocol_C3.m` as reference implementations.

**Step 6 — Test before participant data collection**

Run the protocol with a short dummy profile (e.g., 5 strides) in the
lab with the treadmill at low speed to verify that belt commands,
data logging, and data transfer all work as expected before involving
participants. For slot 14 (H-reflex), use the
[dummy-profile dry run](studies/SpinalAdapt/README.md#dummy-profile-dry-run-treadmill-only-no-participant).
If the protocol adds an output or a datlog field, record it in
[DATA_OUTPUTS.md](DATA_OUTPUTS.md) or follow
[DATLOG.md](DATLOG.md#changing-the-contract).
