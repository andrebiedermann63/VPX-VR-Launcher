<p align="center">
  <img src="docs/images/icon.png" width="128" alt="VPX VR Launcher icon">
</p>

<h1 align="center">VPX VR Launcher</h1>

<p align="center">
  <b>The table launcher for Visual Pinball X in VR</b><br>
  Browse your whole collection, filter it, rate tables and start them – without taking off the headset.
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
- **Three worlds** – chrome pinballs drifting through a Menger sponge, cabinets with golden wings circling around you (a tribute to the *Flying Toasters*), or a plain sky.
- **Clean hand-off to VPX** – starts VPX straight into the table, keeps the focus on the game, closes helpers like B2S and PinUP afterwards and brings the launcher back with keyboard focus.
- **Setup with preview** – `Setup.bat` sets paths, display and filters in one window, lists every table with its preview and finds missing pictures.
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

## Preview pictures

Each table can have a preview picture and an optional video. Put them next to the `.vpx` file, with the same name:

| File | Format |
|---|---|
| `Barracora (Williams 1981) v3.0.1.png` | Portrait 2:3, e.g. 1080 × 1620 (`.png`, `.jpg`, `.jpeg` or `.webp`) |
| `Barracora (Williams 1981) v3.0.1.ogv` | Optional video, Ogg Theora |

The easiest way to create them is **[VPX VR Screenshot](https://github.com/andrebiedermann63/VPX-VR-Screenshot)**: it loads every table in VPX with a virtual VR headset and saves the picture (or a short `.ogv` video) automatically, always from the same camera, without putting on your headset. Turn on *The pictures are in the tables folder* (Batch tab) and choose *Video (OGV, Ogg Theora)* on the Video tab for the videos.
[Download the latest version](https://github.com/andrebiedermann63/VPX-VR-Screenshot/releases/latest)

## Requirements

- Windows, 64-bit
- [Visual Pinball X](https://github.com/vpinball/vpinball) 10.8 with VR
- An OpenXR headset and runtime
- Tested with: Pimax headset, VPX 10.8, RTX 4090

## Installation

1. **Download** the latest zip from [Releases](https://github.com/andrebiedermann63/VPX-VR-Launcher/releases) and unpack it to a fixed place, e.g. next to Visual Pinball – not under “Program Files”.
2. **Create your table list:** copy `tables.example.csv` to `tables.csv` and fill in your tables (see below).
3. **Run `Setup.bat`:** choose the VPX program, the tables folder and the preview pictures, and add filters as you like.
   On its first start the setup also creates the shortcut **VPX VR Launcher Setup** with its own icon.
4. **Start** – click “Start launcher” in the setup or run `VPX_VR_Launcher.exe`, put on the headset, done.

When you update to a new version, keep your own `launcher_settings.ini` and `tables.csv`.

> **Windows SmartScreen:** on the first start Windows may show *“Windows protected your PC”*, because the exe is new and not signed.
> This is normal for small open-source tools. Click **More info → Run anyway**. The complete source code is in this repository.
### tables.csv

One line per table, separated by semicolons. `Filename` is the `.vpx` file in your tables folder, `Stars` is 0–5
(the launcher updates it when you rate a table). Excel can save it as “CSV (semicolon)” or “CSV UTF-8” – both work.

```
Title;Manufacturer;Year;Filename;Stars
Barracora;Williams;1981;Barracora (Williams 1981) v3.0.1.vpx;0
Baseball;Gottlieb;1970;Baseball (Gottlieb 1970).vpx;0
```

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
2. For testing in the editor, put a `tables.csv` and your `launcher_settings.ini` next to `project.godot`.
3. *Project → Export → Windows Desktop* writes `build/VPX_VR_Launcher.exe`.
4. Next to the exe go: `relaunch.ps1`, `launcher_setup.ps1`, `Setup.bat`, `launcher_settings.ini`, `english.ini`, `deutsch.ini`,
   `version.txt`, `VPX_VR_Launcher.ico`, `VPX_VR_Launcher_Setup.ico`, `tables.example.csv` and `world/menger_sponge.bin`.

How everything works in detail – settings keys, the preview loader, the worlds and the hand-off script –
is described in [docs/TECHNICAL.md](docs/TECHNICAL.md).

## License

[MIT](LICENSE) © 2026 Andre Biedermann (Speedygonzales)

Visual Pinball X, the tables and the cabinet textures belong to their respective authors and are not part of this project.
