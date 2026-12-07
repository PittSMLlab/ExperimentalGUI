---
paths:
  - "HreflexMappingTool/**"
---

# H-Reflex Mapping Tool

`HreflexMappingTool/HreflexMappingTool.m` (a single script with local
functions, no namespace) finds the bar-electrode site over the tibial
nerve: per site (Center / Left / Up / Right / Down) it fires one DS8R
pulse through the Digitimer COM API, detects the artifact on raw TA EMG
(there is no sync channel), and plots TA and Soleus with automatic
M-wave/H-reflex peaks and latencies. Used in SpinalAdapt once per leg
each visit, before the walking calibrations, but kept study-agnostic.
See `HreflexMappingTool/README.md`.

- **Run it in its own MATLAB instance** (it starts with
  `clearvars; close all`); it never touches the Arduino serial port or
  `datlog`.
- **Keep its safety rules:** a confirm dialog with no default button, a
  software current cap, and DS8R output disabled between trials and on
  any exit (its session runs in a local function so `onCleanup` fires
  on error/Ctrl+C).
- **Its CSV columns and MAT `trials`/`session` fields are a saved
  format** — keep them stable.
- **Claude cannot run its Vicon/DS8R path**, so every change needs lab
  verification.
