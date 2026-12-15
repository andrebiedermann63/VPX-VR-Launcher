# VPX VR Launcher – technical notes

Details for users who want to know exactly how things work, and for developers. The short version is in the main [README](../README.md).

## Preview images

- Portrait **2:3** images (e.g. 1080 × 1620). Formats: `.png`, `.jpg`, `.jpeg`, `.webp`.
- The image name must match the `.vpx` file name, without the extension (upper/lower case doesn't matter):

  ```
  Barracora (Williams 1981) v3.0.1.vpx
  Barracora (Williams 1981) v3.0.1.png
  ```
- Search order: `image_folder` from `launcher_settings.ini` → `table_folder` → `previews\` next to the launcher.
- On startup the launcher writes **`missing_previews.txt`** listing every table without an image. If every table has one, the file is deleted.
- Images load in the background, and the 3 tables above and below the selection are pre-loaded, so scrolling stays smooth in VR. Images taller than 2048 px are scaled down.

## Preview videos

Next to the pictures, a table can have a looping video with the same name, in the same folder. Videos must be **Ogg Theora (`.ogv`)**, the format Godot plays by itself:

```
Airborne (Capcom 1996) VR.vpx
Airborne (Capcom 1996) VR.png
Airborne (Capcom 1996) VR.ogv
```

`preview_media` (Setup → Paths → "Preview shows") decides what comes first:
- `image`: the picture; if a table has no picture, its video plays.
- `video`: the video; if a table has no video, its picture is shown.

Videos play muted and looped. A video starts when the selection has rested for 0.35 s, so fast scrolling stays smooth; until the first video frame the panel stays dark, so the picture does not flash up first.

Other video files (`.mp4`, `.mov`, …) are ignored. The launcher logs how many it skipped, and the setup window shows a hint for tables that only have an MP4. Converting with ffmpeg (no sound needed):

```
ffmpeg -i "Airborne (Capcom 1996) VR.mp4" -an -q:v 6 -g:v 64 "Airborne (Capcom 1996) VR.ogv"
```

Theora is decoded on the CPU; 1080 × 1620 is fine on a gaming PC, smaller is lighter.

## Settings window (`Setup.exe`)

Double-click `Setup.exe` (yellow gear icon) to open the settings window. It edits `launcher_settings.ini` for you and saves every change immediately. `Setup.exe` only starts `launcher_setup.ps1` with PowerShell, exactly like `Setup.bat`, which still works as a fallback. Its source is in `tools_setup_exe/` (Go; `build.sh` rebuilds it and links the icon in as a Windows resource).

- **Getting started:** checks the VPX program, `tables.csv`, the tables folder and the pictures, and can start the launcher.
- **Paths:** VPX program, tables folder and pictures folder, with a tick box for "the pictures are in the tables folder".
- **Display:** language, visible rows, endless scrolling, and the preview panel position and angle.
- **Filters:** one row per filter. Tick the stars (no tick = all), pick a manufacturer, set the years. "Tables" shows how many tables match. Add, Duplicate, Delete, Up and Down change the list; the order is the order in the launcher.
- **Right side:** the tables of the selected filter (or all tables) with their picture. "Only tables without picture" lists what is still missing, and the picture size is checked for 2:3.

The window follows the launcher language (`deutsch.ini` → German, otherwise English).

`Setup.bat` and `launcher_setup.ps1` must sit next to `launcher_settings.ini` and `tables.csv`. For an exported launcher, copy both next to `VPX_VR_Launcher.exe`.

Note: the setup window rewrites `launcher_settings.ini` with its standard comments. Your own comments in that file are not kept.

## Versions

`version.txt` holds the version as a whole number (`version=19`). The launcher shows it bottom left, the setup window in its title.

## tables.csv columns

`Title;Manufacturer;Year;Filename;Stars;VPX`. `VPX` (variant A–D) is optional; tables without it start with A.
`Filename` is relative to the tables folder: either just the file or one sub folder and the file
(`Folder\Table.vpx`, VPX 10.9 layout; `/` works too). Absolute paths, `..`, empty parts and more than one folder level
are refused (table skipped, `launcher.log`). The launcher starts VPX with the full path; pictures, videos, sorting,
the *Filename* view and `last_state.txt` use the file name without the folder. Pictures and videos next to the `.vpx`
are found in the table's folder. Launcher and setup write the field back exactly as it was read (no `.vpx` added,
nothing normalised), so a row is always found by its complete `Filename`.

**Start file:** `<table>.bat` next to `<table>.vpx` has priority (main.gd `table_start_file()`). The launcher then
passes `-StartBat` (and `-VpxExe` only if the variant has a program) to `relaunch.ps1`, which runs the .bat hidden
via `cmd /d /c`, waits without a time limit for a new VPX process (`VPinball*` or a configured VPX program name),
watches it like its own and afterwards waits up to 120 s for the .bat to finish. The .bat is never ended.
Columns the launcher and the setup do not know are kept when they write the file back (stars, variants).
When the setup opens a `tables.csv` without the column `VPX`, it adds it once and sets every table to `A`.
A table with a variant whose program is not set up (or not found) is not started; the launcher shows a message
in the headset, and step 1 of the setup's *Getting started* tab lists such variants.

## tables.csv encoding

`tables.csv` may be saved by Excel as "CSV (Trennzeichen-getrennt)" (Windows-1252/ANSI) or as "CSV UTF-8". Both the launcher and the setup window detect which one it is, and the launcher writes star changes back in the same encoding, so Excel keeps showing special characters (– ü é) correctly.

## Settings (`launcher_settings.ini`)

| Key | Section | Values |
|---|---|---|
| `vpx_exe_a` … `vpx_exe_d` | `[Paths]` | VPX programs of the variants A–D. A is used by tables without a variant. Older files: `vpx_exe` = A |
| `vpx_args_a` … `vpx_args_d` | `[Paths]` | Start options per variant (read by `relaunch.ps1`), empty = `-minimized -play`. Older files: `vpx_arguments` = A |
| `vpx_label_a` … `vpx_label_d` | `[Paths]` | Name of the variant, only for you (setup and caption in the launcher) |
| `table_folder` | `[Paths]` | Folder with the `.vpx` files |
| `image_folder` | `[Paths]` | Folder with the pictures. Empty = table folder. Relative paths are resolved from the launcher folder. |
| `language` | `[Settings]` | `english.ini` (default) or `deutsch.ini` |
| `visible_rows` | `[Settings]` | Odd number 3–21 |
| `endless_scroll` | `[Settings]` | `true` or `false` |
| `preview` | `[Settings]` | `right`, `left` or `off` |
| `preview_angle` | `[Settings]` | 0–60, how many degrees the preview panel is turned towards you (default 25) |
| `preview_scale` | `[Settings]` | 1 = normal, 1.5 = 150 %; the edge next to the table list stays in place |
| `shift_repeat` | `[Settings]` | Holding Shift: seconds between table steps (default 0.3, 0 = no repeat) |
| `ctrl_repeat` | `[Settings]` | Holding Ctrl: seconds between letter jumps (default 0.5, 0 = no repeat) |
| `repeat_delay` | `[Settings]` | Hold this long before repeating starts (default 0.5 s) |
| `vpx_focus_seconds` | `[Paths]` | Focus guard: for this many seconds after the table window appears, VPX gets the keyboard focus back if another window takes it (default 20, 0 = off) |
| `world` | `[Settings]` | `sponge` (Menger sponge, default), `cabinets` (flying pinball cabinets with golden wings) or `plain` (simple sky) |
| `cabinet_textures` | `[Settings]` | `world=cabinets`: folder with 1024×1024 cabinet textures (layout as in [Basti's VPX Launcher](https://vpuniverse.com/files/file/20108-vpx-launcher-64bit/)); empty = plain colors |
| `cabinet_count` | `[Settings]` | `world=cabinets`: number of flying cabinets, 1–28 (default 20) |
| `cabinet_size` | `[Settings]` | `world=cabinets`: size, 1 = 0.56 m long, 3 = default, 0.5–5 |
| `preview_media` | `[Settings]` | `image` (default) or `video`; the other kind is the fallback |
| `filter_1`, `filter_2`, … | `[Filters]` | `Name \| Stars \| Manufacturer \| YearFrom \| YearTo`. Manufacturer: `all`, `Bally`, `Bally, Midway` or `!Bally, Midway` (all except these) |

Older files with German names (`[Pfade]`, `[Einstellungen]`, `sprache`, `bilder_ordner`, `vorschau`, …) are still read. `Setup.bat` saves them with the English names.

## World: Menger sponge

You stand on a small platform in the central chamber of a giant Menger sponge (36 m, fractal level 4). Blue and violet walls, gold floors, a starry void at the end of every tunnel, and spheres that drift slowly and at random through the chamber and the tunnels. They stay outside a 3 m column around you and the panels, so in front they only pass behind the table list and never cover it. Nothing moves fast, so it stays comfortable in VR.

- `world/menger_sponge.bin`: the geometry. It only holds the ~24,000 faces you can actually see from the platform, with the shading baked in. It loads instantly and costs the GPU very little.
- `world/make_sponge.py`: the Python script that generated it (numpy). Only needed if you want to change the size or level.
- `world/sponge.gdshader`: wall colors, fog and tile lines. The colors are uniforms at the top of the file.
- `world/void_sky.gdshader`: the starry background.
- `world/world_sponge.gd`: builds everything and sets up the light and glow.

### Flying cabinets (`world=cabinets`)

A homage to the *Flying Toasters* screensaver: up to 28 small pinball cabinets with flapping golden wings circle around you in a starry void, each with a random texture from `cabinet_textures`. Texture layout (1024×1024): top left the two cabinet sides, top middle the two backbox sides, top right the front with the coin door, bottom left the backglass, bottom right the playfield. They fly in lanes (distance and height, spaced from the cabinet size; up to two cabinets per lane on opposite sides), so they never collide, and the nearest lane is outside a 3 m column around you and the panels, so they only pass behind the table list. Code: `world/world_cabinets.gd`.

The export includes `*.bin` so the geometry ends up in the exe. Set `world=plain` (or use the Display tab in `Setup.bat`) to get the simple sky back.

## Layout

The main list panel is unchanged (2.4 × 1.35 m). The preview is a separate 0.9 × 1.35 m panel hinged on its outer edge and turned towards you, like a monitor wing. The title, manufacturer, year and stars are shown below it. Both panels together are centered in front of you.


## Returning to the launcher after a table (`relaunch.ps1`)

When you start a table, the launcher checks that VPX, the table and `relaunch.ps1` exist. If one is missing, it stays open instead of closing into nothing. Otherwise it starts `relaunch.ps1` hidden and closes. The script then:

1. starts VPX with the table: program of the table's variant (passed by the launcher with `-VpxExe` and `-Variant`), options `vpx_args_<variant>` (default `-minimized -play`) and waits until VPX closes. If VPX stays open in its editor after the table (regular VPX 10.8), it closes VPX (`close_vpx_editor=true`),
2. ends helper programs the table left running (`helper_processes`, default PinUpPlayer, PinUpDisplay, B2SBackglassServerEXE) after giving them 3 seconds; programs that were already running before the table are never touched. Then it waits 1 second so the VR runtime releases the headset,
3. starts the launcher again,
4. brings the launcher window to the front and **checks** that it really is in front, retrying for a few seconds (click into the window center only as a last resort).

`relaunch.ps1` must sit next to `VPX_VR_Launcher.exe`. If it's missing, the launcher copies it there from the exported package (the export includes `*.ps1`).

Every run writes `relaunch.log` next to the script (last run only) and appends to `relaunch_history.log` (all runs, renamed to `relaunch_history.old.log` at 1 MB). After the launcher has started, the script watches it for 60 s – only watching, it never restarts or closes anything – and logs if it ends early, with its exit code (0 = it quit normally; large values like 0xC0000005 = crash). If the launcher doesn't come back or has no keyboard focus, these logs show which step failed.

The launcher itself appends to `launcher.log` (renamed to `launcher.old.log` at 1 MB): start, OpenXR attempts and session events, focus changes, ESC, and every quit with its reason (ESC held 3 s, Q, table started, window closed). Godot's own logs (30 kept) are in `%APPDATA%\Godot\app_userdata\VPX_VR_Launcher\logs`. For a bug report, these three are the files to send.

You can test the script by hand, without the launcher:

```
powershell -ExecutionPolicy Bypass -File relaunch.ps1 -VpxExe "D:\...\VPinballX64.exe" -Table "D:\...\tables\X.vpx" -Launcher "D:\...\VPX_VR_Launcher.exe"
```

