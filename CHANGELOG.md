# Changelog

## Version 39

- The desktop window change of version 37 is taken back (it did not help: Godot copies the headset picture into the
  window at its start size), including the `window_size` setting.

## Version 38

- README and `release/README.txt`: link to the new YouTube video.

## Version 37

- Desktop window: the mirrored headset picture now fills the whole window, also when it is resized or maximized
  (before it stayed at 1152x648 in the top left corner). New setting `window_size` in `launcher_settings.ini`:
  `max` = start maximized, e.g. `2560x1440` = start with that size, empty = as before. Useful for video recordings.

## Version 36

- Diagnostics for a frozen launcher, finer: the STALL entries in `launcher.log` now also say whether the launcher
  was loading a preview image, drawing the frame (GPU / driver) or waiting for the next frame (OpenXR runtime / headset).
  Still only logged, nothing is ended or restarted.

## Version 35

- **Diagnostics for a frozen launcher** (only logged, nothing is ended or restarted):
  - The launcher notices when no new frame starts for more than 2 s (frozen picture in the headset) and writes to
    `launcher.log` how long it lasts and what it did last ("STALL: ..." / "STALL ended").
  - `relaunch.ps1` notes during the first minute when Windows reports the launcher as "not responding" and when it responds again.

## Version 34 (experiment, branch experiment-tischliste)

- Similar tables: pairs marked as intended are green with a check mark.
- Table list: entries whose `.vpx` is missing (orphans) are gray and struck through; new box "Only tables without .vpx file".

## Version 33 (experiment, branch experiment-tischliste)

- Similar tables: the columns fill the window (the two titles share the width) and follow its size; pair count in normal size.

## Version 32 (experiment, branch experiment-tischliste)

- The table list has its own tab **Tables** and uses the full window width (title column much wider).
  The filter of the list is chosen there in a drop-down; clicking a row on the Filters tab preselects it.

## Version 31 (experiment, branch experiment-tischliste)

- **Find similar tables ...:** a window lists pairs of tables with a similar title (possible duplicates), with a slider
  from 50 to 100 % similarity and "Same manufacturer only". Double-click selects both tables in the table list.
  Right-click "Intended - do not show again" (e.g. variants of one table) is remembered in `duplicates_ok.txt`.

## Version 30 (experiment, branch experiment-tischliste)

- Missing title, manufacturer or year: the cell is light orange; new box "Only tables with missing details".
- No horizontal scroll bar in the table list any more (room for the vertical one is always kept).

## Version 29 (experiment, branch experiment-tischliste)

- After "Search tables" the tables found (new or moved) are shown in green, listed in the message
  (file -> title | manufacturer | year), and the list shows only them until "Only found by the search" is unticked.
- Click a column header to sort the table list (again = other direction).
- Manufacturer: pick list of the names already used (typing a new one still works).
- Selecting many tables at once (Shift) no longer freezes the setup for minutes (picture follows with a short delay).

## Version 28 (experiment, branch experiment-tischliste)

- **Table list editor in the setup** – for users without the maintenance workbook:
  - **Search tables:** finds every `.vpx` in the tables folder and one level of sub folders. New tables are added
    and filled in, moved tables get their new path (stars and variant stay). Duplicate table names: nothing is changed, they are listed.
  - **Fill in:** empty title, manufacturer, year and stars from the file and folder names ("Name (Manufacturer Year) ...").
    Right-click "Fill in again" overwrites it for the selected tables.
  - **Edit in place:** double-click a title, manufacturer, year, stars or VPX cell (F2 for the title). Enter saves, Esc cancels.
  - **Right-click:** open table folder, remove from list only, delete table (files to the recycle bin, after a question).
  - Every change is saved to `tables.csv` at once; before the first change of a session a copy goes to `tables_backup`.
  - If there is no `tables.csv` yet, "Search tables" creates it.

## Version 27

- **Start file (.bat) has priority:** if a table has a `.bat` with the same name next to its `.vpx`
  (e.g. `X.bat` for `X.vpx`, as written by Spike2Vpx), the launcher starts the `.bat` instead of VPX.
  The start file chooses the VPX program and options itself; the table's VPX variant does not matter then.
  `relaunch.ps1` waits for the VPX the start file opens, watches it as usual (focus guard, dialogs, editor),
  waits for the start file to finish its clean-up (up to 2 minutes, never ended) and then brings the launcher back.
- The launcher shows "Start file .bat" below the preview instead of the VPX variant; the setup shows `.bat`
  in the VPX column (tooltip explains it) and does not count such tables as "variant without a program".

## Version 26

- **VPX 10.9:** the return to the launcher and the focus guard also recognise the table window of VPX 10.9
  ("Visual Pinball Desktop Display"). The focus guard now checks that the table window itself has the focus,
  not just any window of VPX (10.9 also opens e.g. a Virtual DMD window).

## Version 25

- **Tables in their own folder (VPX 10.9 layout):** the column `Filename` of `tables.csv` may now hold one sub folder,
  e.g. `Checkpoint (Data East 1991)\Checkpoint (Data East 1991)2.1.vpx` (`/` works too). VPX gets the full path;
  `.ini`, `.vbs`, `.directb2s`, preview pictures and videos are found next to the `.vpx` in that folder.
  The launcher and the setup show, sort and match pictures by the file name without the folder, so renaming a folder
  changes nothing else. Tables with only a file name work as before.
- Absolute paths, `..` and more than one folder level are refused: the table is skipped and noted in `launcher.log`.
- `Filename` is written back exactly as it is in the file (stars in the launcher, variants in the setup).
  Before, the launcher added a missing `.vpx` when it saved stars.
- A table whose `.vpx` is missing now shows a message in the headset instead of doing nothing.
- Setup: the tooltip of a table in the list shows its `Filename` with the folder.

## Version 24

- **Several VPX versions:** up to four VPX programs (variants A–D), each with its own name and start options,
  e.g. 10.8 GL, 10.8 BGFX and 10.9. Each table starts with the variant in the new column `VPX` of `tables.csv`;
  tables without one use A. Nothing depends on a version number, so a later VPX 11 just takes a free slot.
- **Setup:** the *Paths* tab has the four variants; in the table list a right-click sets the variant of the
  selected tables (several at once with Ctrl/Shift); new filter “Only tables without VPX variant”.
  On the first start the setup adds the column `VPX` to `tables.csv` and sets all tables to A.
- **Launcher:** shows the variant below the preview (“VPX C · 10.9”). A table whose variant has no program
  is not started; a message in the headset says why.
- Older settings (`vpx_exe`, `vpx_arguments`) keep working as variant A.

## Version 23

- **Fixed:** in rare cases the launcher did not come back after a table – its window appeared for a few seconds
  and disappeared. Cause: the sky shader did not compile since version 17 (`return` is not allowed in `sky()`),
  and drawing a sky without a valid shader sometimes hung or crashed the launcher at its first VR frame.
  Side effect of the fix: the golden wings now really mirror the “photo studio” and shine more.
- **Safer ESC:** “hold ESC for 3 s to quit” is cancelled when the launcher loses the focus, and ESC presses in the
  first 2.5 s after the start are ignored (the ESC that ended the table).
- **Diagnostics:** `launcher.log` (start, OpenXR, focus and every quit with its reason) and
  `relaunch_history.log` (all hand-offs, and when the launcher ends early, with its exit code) are kept over many runs.
  Godot keeps 30 log files instead of 5.

## Version 21

- New **Setup.exe** with its own yellow gear icon: opens the settings window like `Setup.bat`, without a console window.
  Source in `tools_setup_exe/` (small Go program, the icon is linked in as a Windows resource).
- The shortcut “VPX VR Launcher Setup” of version 19 is no longer needed and is removed automatically.
- `Setup.bat` still works as a fallback.

## Version 19 – first public release

The first version on GitHub. What it can do:

- VR table list with filter column, endless scrolling, fast scrolling with Shift and letter jumps with Ctrl
- Large preview panel (2:3 pictures or `.ogv` videos), 100 % or 150 %, with title, manufacturer, year and stars
- Filters by stars, years and manufacturers (several manufacturers, or “all except”)
- Star ratings in the headset, saved back to `tables.csv` (ANSI or UTF-8, the encoding is kept)
- Three worlds: Menger Sponge with polished steel and gold balls, Flying Cabinets with golden wings, Plain Sky
- Hand-off to VPX 10.8 (`-minimized -play`), focus guard for VPX, cleanup of helper programs (B2S, PinUP),
  return to the launcher with keyboard focus
- Settings window `Setup.bat` with paths, display, filter editor and table list with previews;
  creates a shortcut with its own icon
- English and German

### Development history (versions 01–18)

- 01–04: Godot 4 VR launcher with preview pictures, reliable return after a table, settings window, English names
- 05–08: preview size 150 %, multi and “all except” manufacturer filters, version display, Shift/Ctrl key repeat,
  focus guard for VPX
- 09–11: experiments with the backglass in front and a launcher watchdog – rolled back to the behaviour of 08
- 12–13: spheres drift through the sponge, outside a column around the player and the panels
- 14–17: third world “Flying Cabinets” with textures, sizes, natural colors and golden wings
- 18: the sponge spheres became polished steel and gold pinballs with reflections
