# How VCM Editor works

From HP Tuners' help pages, in our own words. Sources are at the end. Menu names checked in version 5.2.3.

## Getting around

- **Group buttons** under the toolbar (OS, Engine, Engine Diag, Trans, Trans Diag, Fuel Sys, System, Speedo) open a window with tabs, often with a second row of tabs. Buttons differ by car.
- **Navigator** (Edit > Navigator, Ctrl+N) lists everything as a tree with a search box. Clicking a folder shows its whole group; clicking a setting shows that one.
- Navigator's icons hide things: by type (switches, single numbers, tables, DTC lists, code mods), by group, and B / A for Basic / Advanced. A blue box means shown. **If a setting seems missing, check these first.** The script turns them on by itself.
- Edit > View > Advanced shows everything. Basic hides settings.
- Some emissions-related "Advanced Parameters" appear only after HP Tuners' own training course.
- The beta version can support settings the normal version does not. Both can be installed together.
- **Favorites**: right-click the colored name > Favorites > Add. Favorites the open car lacks are not shown.
- Hovering a setting shows its description at the bottom, and its allowed range at the bottom right.

## Kinds of settings

| Kind | Change it by |
|---|---|
| Switch | Pick from the drop-down |
| Single number (scalar) | Type it. Click the green unit to change units; this only changes the display |
| Table | Click its button, edit cells |
| Code modification (OS group) | A patch to the computer's software. **Can brick the computer.** Needs its own saved file and a write entire. Explain only; the user does it |
| DTC list | Sets how fault codes report. Switching a code off does not stop the fault or the backup mode |

Right-click a colored name for copy, paste, undo changes, units, decimals, favorites.

## Table window toolbar, left to right

open from file, save to file, print | add / remove favorite | main / compare / difference | reload | copy, paste | `=` set, `+` add, `x` multiply (type the number in the box) | one view, split top-bottom, split left-right | table, 3D, 2D | more / fewer decimals | smooth all, smooth across, smooth down | interpolate all, across, down

- Subtract: add a negative number. Divide by 2: multiply by 0.5.
- Keys: `+` `-` step the value, Ctrl+C, Ctrl+V, Ctrl+Z. They work in table view only.
- 2D and 3D: points can be dragged.
- **Smoothing strength follows the decimals shown.** More decimals smooths more.
- Smoothing after small spikes: fix the spikes by hand first, then smooth only the area you changed (forum advice).
- **Paste Special** (right-click): add, subtract, multiply %, multiply % half, average. The copied block must be the same size. Multiply % half is the usual careful way to apply logged fuel error.
- **Copy with Labels** keeps the axis values, so a paste lands in the right cells.
- An underlined axis name can be clicked to change the axis. **The cell values do not move with it**; they must be corrected after.

## Tools worth knowing

| Where | What for |
|---|---|
| Edit > Calibration Details | VIN, computer and OS numbers, comments, tuner lock |
| Edit > View Change/History Logs | Unsaved changes, and every earlier save. Can open an old version, or compare with it |
| Edit > Virtual Volumetric Efficiency | Many GM cars store VE as formulas. This shows it as a normal table. After editing, calculate the coefficients or nothing changes |
| Edit > Virtual Torque | Gen 5 GM torque model |
| Edit > Gear/Tire Wizard | New tires or gears: fixes the speedometer and scales shift tables |
| Edit > ETC Effective Area, Torque Inverse | Ford throttle body and torque model |
| Edit > Template Applicator, Tools > Template Editor | Save a set of changes and apply them to other tunes |
| Edit > User Defined Parameters | Add settings HP Tuners has not defined. Paid option |
| Tools > Unit Conversion | Also works out injector flow at a new fuel pressure |
| Tools > Options | Default units, table colors, charts |

## Compare

Compare > Open Compare File, then main, compare or differences. View Comparison Log lists what differs. Any two files can be compared, but tables only when they are the same size. In the log, right-click > Copy Over Selected Differences moves one item; Copy Over All moves everything, sometimes as a close value rather than exact. Between different OS numbers check each result by hand.

**Colors**: blue is unchanged. The color changes when a setting was edited since the last save, and when it differs from the compare file.

## Save is greyed out

VCM Editor itself decides this. Users report these causes, and HP Tuners staff and users do not fully agree on when a license is needed:

- Help > License Information is empty on this PC. Users fixed it by connecting their own MPVI by USB (no car needed), Help > Resync Interface, then restarting VCM Editor. One had to install the MPVI driver first.
- A checksum problem in the file.

Opening, reading, explaining and comparing all work without saving. Never suggest ways around licensing.

## Sources

- https://support.hptuners.com/support/solutions/articles/153000104818-menu-bar
- https://support.hptuners.com/support/solutions/articles/153000104847-parameter-navigator
- https://support.hptuners.com/support/solutions/articles/153000105837-modifying-parameters
- https://support.hptuners.com/support/solutions/articles/153000105852-table-editor-toolbar
- https://support.hptuners.com/support/solutions/articles/153000105873-comparing-two-tune-files
- https://support.hptuners.com/support/solutions/articles/153000105900-view-tuning-history
- https://support.hptuners.com/support/solutions/articles/153000105872-renumbering-table-axes
- https://www.hptuners.eu/help/vcm_editor_table_editor.htm (older help; it also has a page for each GM and Ford settings page, good for explanations)
- Forum, saving: https://forum.hptuners.com/showthread.php?101602 and https://forum.hptuners.com/showthread.php?79349
- Forum, smoothing: https://forum.hptuners.com/showthread.php?88450
