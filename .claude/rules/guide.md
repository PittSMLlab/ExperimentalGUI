---
paths:
  - "AdaptationGUI.m"
---

# GUI Code (GUIDE-Generated Files)

**Frozen BrainWalk interface.** `studies/BrainWalk/BrainWalkProtocol.m`
drives this GUI: keep the `Execute_button_Callback(hObject, eventdata,
handles)` signature, the `popupmenu2` slot numbers 8/10/11/13 and their
order, the case 8/10/11/13 call lines, the `round(velL*1000)`
conversion and `manualLoadProfile`'s signature (detail:
`CLEANUP_INVENTORY.md` › BrainWalk call graph).

GUIDE-generated GUI files are exempt from:
- The `end` keyword after each function definition (GUIDE omits it).
- H1 comment format for auto-generated stub callbacks (empty
  `_Callback` / `_CreateFcn` bodies with no logic).
- The 76-character line limit inside `% Begin/End initialization
  code - DO NOT EDIT` blocks.

All other style rules apply, including:
- Loop variables: no `i`/`j`; use `ii`, `jj`, or named vars
  (`con`, `tr`, `gg` for groups).
- Property strings: PascalCase (`'Enable'`, `'String'`, `'Value'`,
  `'BackgroundColor'`, `'ForegroundColor'`); value strings also
  PascalCase (`'On'`, `'Off'`, `'White'`, etc.). MATLAB is
  case-insensitive for property values — this is a style convention.
- Spaces around `=` and after `,`.
- Full doc blocks on all meaningful callbacks (`OpeningFcn`,
  `OutputFcn`, and any callback containing substantive logic).
- Full doc blocks on any hand-written local helper subfunction
  (e.g. a factored `setStatus`/`pulseSerialPort`). The stub-callback
  exemption covers ONLY auto-generated empty `_Callback`/`_CreateFcn`
  bodies — not helpers you add.
- Trailing semicolons on output-producing statements (`set`, `disp`,
  `error`, `load`, `plot`, etc.); prefer `disp`/`fprintf` over the
  discouraged `display`. Suppress stray unsuppressed expressions and
  use an explicit `disp(...)` when console output is intended.
- Section banners: `AdaptationGUI.m` uses exemplar-style full-width
  `% ====` banners (see labTools' `GetInfoGUI.m`) to group callbacks
  into logical panels, in place of `%%` headers, because GUIDE callbacks
  are independent top-level functions rather than sequential phases.

GUIDE callbacks keep their fixed `(hObject, eventdata, handles)`
signature even when an argument is unused — do NOT replace unused
callback arguments with `~`, and ignore the matching `checkcode`
"input argument might be unused" advisory for callbacks (it does not
apply to the GUIDE dispatch signature). The "global variables are
inefficient" advisory is likewise expected for the shared
`STOP`/`PAUSE` and UI globals and is not a defect to silence here.
