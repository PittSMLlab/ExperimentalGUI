# `+utils`

Shared helper functions in the `utils` package. With the repository root
on the MATLAB path, call them as `utils.functionName(...)`. Each
function's help text (`help utils.functionName`) lists its arguments.

## Functions

### `transferData(src, dest, threshTime)`

Recursively copies a folder. A file that already exists at the
destination is skipped, even if the source has changed. The optional
`datetime` `threshTime` limits the copy to files modified after it.

### `transferDataSess(srcs, dests, threshTime)`

Runs `transferData` over matching cell arrays of folders and returns a
logical status for each pair. The study transfer scripts call it.

### `extractSpeedsNMWT(...)`

Computes the overground walking speed (m/s) from a timed walk test, and
optionally a fast speed from 10 m walk times. With no arguments it asks
for the measurements in a dialog. Called by
`studies/C3/RunProtocol_C3.m` and
`studies/SpinalAdapt/RunProtocol_SpinalAdaptBouts.m`.

### `buildDatlogFrameTable(datlog)`

Joins a datlog's per-frame arrays (forces, belt speeds, gait events,
H-reflex stim gates) into one timetable for analysis. It saves nothing.
Tests are in `testBuildDatlogFrameTable.m` at the repository root.

## Before Editing

- `transferData` and `transferDataSess` are on BrainWalk's call graph
  (`studies/BrainWalk/transferDataAndSaveC3D_BrainWalk.m` calls
  `transferDataSess`, which calls `transferData`). BrainWalk is
  longitudinal, so do not make functional changes to them.
- `extractSpeedsNMWT` supplies the walking speed that sets SpinalAdapt
  belt speeds. Check a change against the protocol scripts that call it.
