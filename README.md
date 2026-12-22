<p align="center">
  <img src="docs/images/icon.png" width="128" alt="VPX VR Launcher icon">
</p>

<h1 align="center">VPX VR Launcher</h1>

<p align="center">
  <b>The table launcher for Visual Pinball X in VR</b><br>
  Browse your whole collection, filter it, rate tables and start them – without taking off the headset.
</p>

<p align="center">
  <b>New: ready for VPX 10.9</b> – supports the new folder layout with one folder per table,
  and runs VPX 10.8 and 10.9 side by side.
</p>

<p align="center">
  <a href="https://www.youtube.com/watch?v=_CGV8Xbxxxk"><img src="https://img.youtube.com/vi/_CGV8Xbxxxk/maxresdefault.jpg" width="720" alt="VPX VR Launcher on YouTube"></a><br>
  <sub>▶ Watch the video on YouTube</sub>
</p>

---

Anyone who plays Visual Pinball X in VR knows the routine: headset off, find the next table, headset on.
The VPX VR Launcher brings table selection into virtual reality. A large table list with filters and
preview pictures floats in front of you, everything is controlled with the cabinet buttons – and when
the game is over, you are back in the launcher.

![The launcher in the headset](docs/images/launcher.png)

## Features

- **Built for VR** – a large 3D panel with up to 21 rows, a filter column and a key legend. Endless scrolling like a wheel; hold Shift to scroll fast, Ctrl jumps letter by letter.
- **Large preview** – a portrait picture (2:3) or a preview video (`.ogv`) for every table, at 100 % or 150 %, with title, manufacturer, year and stars.
- **Filters your way** – any number of filters by stars, years and manufacturers, including several manufacturers or “all except”.
- **Rate your tables** – give tables 0 to 5 stars right in the headset. Ratings are saved to `tables.csv` and work in the filters immediately.
- **Several VPX versions** – up to four VPX programs (e.g. 10.8 GL, 10.8 BGFX, 10.9); each table starts with the one you choose for it.
- **VPX 10.9 folder layout** – tables can sit in their own folder (one folder per table, as in VPX 10.9) or all together in one folder, mixed as you like. Pictures and videos next to the `.vpx` are found in its folder.
- **Three worlds** – chrome pinballs drifting through a Menger sponge, cabinets with golden wings circling around you (a tribute to the *Flying Toasters*), or a plain sky.
- **Clean hand-off to VPX** – starts VPX straight into the table, keeps the focus on the game, closes helpers like B2S and PinUP afterwards and brings the launcher back with keyboard focus.
- **Setup with preview** – `Setup.exe` sets paths, display and filters in one window, lists every table with its preview and finds missing pictures.
- **Table list without a spreadsheet** – on the setup's *Tables* tab, *Search tables* finds every `.vpx` in your tables folder and builds `tables.csv`, *Fill in* takes title, manufacturer and year from the file names, and every cell can be edited with a double-click. It also marks missing details (orange) and entries whose `.vpx` is gone, finds similar tables (possible duplicates) and deletes tables into the recycle bin.
- **Portable, English and German** – everything in one folder, settings in `launcher_settings.ini`. Languages are `.ini` files; another language is just another file.

## Three worlds

| Menger Sponge | Flying Cabinets | Plain Sky |
|---|---|---|
| ![Menger Sponge](docs/images/world-sponge.png) | ![Flying Cabinets](docs/images/world-cabinets.png) | ![Plain Sky](docs/images/world-plain.png) |
| A fractal in blue, violet and gold with mirror-polished steel and gold balls. | Cabinets with real table textures and flapping golden wings. Needs a stronger graphics card. | Simple and light for smaller graphics cards. |

The *Flying Cabinets* use cabinet textures (1024 × 1024) in the format of
[Basti's VPX Launcher](https://vpuniverse.com/files/file/20108-vpx-launcher-64bit/). They are not included here –
download them there and choose their folder in the setup (Display tab). Without textures the cabinets fly in plain colors.

## Controls

| Action | Key |
|---|---|
| Change filter | Numpad 8 / 2 |
| Next / previous table | Shift left / right – hold to scroll fast |
| Next letter | Ctrl left / right – A to Z |
| Rate | Numpad 4 / 6 |
| Switch view | 5 |
| Start table | Arrow up |
| Quit launcher | Hold ESC for 3 seconds, or Q |

## Requirements

- Windows, 64-bit
- [Visual Pinball X](https://github.com/vpinball/vpinball) 10.8 or 10.9 with VR (both can be used side by side)
- An OpenXR headset and runtime
- Tested with: Pimax headset, VPX 10.8 and 10.9, RTX 4090

## Installation

1. **Download** the latest zip from [Releases](https://github.com/andrebiedermann63/VPX-VR-Launcher/releases) and unpack it to a fixed place, e.g. next to Visual Pinball – not under “Program Files”.
2. **Run `Setup.exe`** (yellow gear icon): choose the VPX program, the tables folder and the preview pictures, and add filters as you like.
   `Setup.bat` does the same, if you prefer it.
3. **Create your table list:** on the *Tables* tab click *Search tables* – it finds your tables and fills in title, manufacturer and year.
   Check the orange cells and correct them with a double-click. (You can also write `tables.csv` yourself, see below.)
4. **Start** – click “Start launcher” in the setup or run `VPX_VR_Launcher.exe`, put on the headset, done.

When you update to a new version, copy the new files over the old ones but keep your own `launcher_settings.ini` (skip that file). `tables.csv` is not part of the download.

> **Windows SmartScreen:** on the first start Windows may show *“Windows protected your PC”*, because the exe is new and not signed.
> This is normal for small open-source tools. Click **More info → Run anyway**. The complete source code is in this repository.

### tables.csv

One line per table, separated by semicolons. `Filename` is the `.vpx` file in your tables folder – or, if the table has
its own folder (the layout of VPX 10.9), that folder and the file: `Folder\Table.vpx`. `Stars` is 0–5
(the launcher updates it when you rate a table), `VPX` is the VPX variant the table starts with (A–D, see below).
Excel can save it as “CSV (semicolon)” or “CSV UTF-8” – both work.

```
Title;Manufacturer;Year;Filename;Stars;VPX
Barracora;Williams;1981;Barracora (Williams 1981) v3.0.1.vpx;0;A
Baseball;Gottlieb;1970;Baseball (Gottlieb 1970).vpx;0;C
Checkpoint;Data East;1991;Checkpoint (Data East 1991)\Checkpoint (Data East 1991)2.1.vpx;0;B
```

`Filename` is always relative to the tables folder, with at most one folder level (`\` or `/`). Absolute paths and `..`
are not allowed – such tables are skipped and noted in `launcher.log`. Everything that belongs to the table
(`.ini`, `.vbs`, `.directb2s`, preview picture or video) sits next to the `.vpx`, so in its folder if it has one.

**Start file:** if there is a `.bat` with the same name next to the `.vpx` (e.g. `X.bat` for `X.vpx`, as tools like
Spike2Vpx write them), the launcher starts the `.bat` instead of VPX – it has priority and chooses the VPX program
itself. The launcher waits for that VPX and comes back as usual when the table is closed.

### Several VPX versions (variants A–D)

Some tables run only with a certain VPX version (e.g. 10.8 or 10.9) or renderer (GL or BGFX). In the setup
(tab *Paths*) you can set up to four VPX programs **A–D**, each with a name for you and its own start options.
Each table uses the variant in its `VPX` column; tables without one use **A**. In the setup's table list,
right-click to set the variant of one or several tables. The launcher shows the variant below the preview.
Later versions just go into a free slot (or replace an old one) – nothing in `tables.csv` depends on a version number.

### Preview pictures and videos

Portrait pictures (2:3, e.g. 1080 × 1620) as `.png`, `.jpg`, `.jpeg` or `.webp`, or videos as Ogg Theora `.ogv`,
with the same name as the table:

```
Barracora (Williams 1981) v3.0.1.vpx
Barracora (Williams 1981) v3.0.1.png
Barracora (Williams 1981) v3.0.1.ogv
```

![Setup: filter editor](docs/images/setup-filters.png)

## Building from source

The launcher is a [Godot 4.7](https://godotengine.org/) project with OpenXR; the setup and the hand-off to VPX are PowerShell scripts.

1. Open `project.godot` in Godot 4.7 (with the Windows export templates installed).
2. For testing in the editor, put a `tables.csv` and your own `launcher_settings.ini` next to `project.godot` (both are in `.gitignore`; the repository holds `launcher_settings.example.ini`).
3. *Project → Export → Windows Desktop* writes `build/VPX_VR_Launcher.exe`.
4. `tools_setup_exe/build.sh` builds `Setup.exe` (a tiny Go program that starts the setup with its icon; needs Go 1.24+ and Python 3).
5. Next to the exe go: `Setup.exe`, `relaunch.ps1`, `launcher_setup.ps1`, `Setup.bat`, `launcher_settings.example.ini` (as `launcher_settings.ini`), `english.ini`, `deutsch.ini`,
   `version.txt`, `VPX_VR_Launcher.ico`, `VPX_VR_Launcher_Setup.ico`, `tables.example.csv` and `world/menger_sponge.bin`.

**Releases are built automatically** by GitHub Actions (`.github/workflows/release.yml`): when `version.txt` and
`RELEASE-NOTES.md` agree on a new version, GitHub downloads Godot 4.7.2 with its export templates, exports the launcher,
builds `Setup.exe`, packs `VPX-VR-Launcher-NN-Windows.zip` and publishes the release. The workflow can also be started by
hand under *Actions* with “build only” to get the zip as a test download without publishing anything.

How everything works in detail – settings keys, the preview loader, the worlds and the hand-off script –
is described in [docs/TECHNICAL.md](docs/TECHNICAL.md).

## License

[MIT](LICENSE) © 2026 Andre Biedermann (Speedygonzales)

Visual Pinball X, the tables and the cabinet textures belong to their respective authors and are not part of this project.
