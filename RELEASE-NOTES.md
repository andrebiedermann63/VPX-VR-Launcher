<!-- VPX-VR-Launcher 23 -->
**Download:** `VPX-VR-Launcher-23-Windows.zip` below – unpack it and follow `README.txt`.

## English

### Fixed
- In rare cases the launcher did not come back after a table: its window appeared for a few seconds and disappeared. The cause was a sky shader that did not compile since version 17. As a side effect, the golden wings of the Flying Cabinets now shine more.

### Improved
- Safer "hold ESC for 3 s to quit": no accidental quit right after returning from a table.
- Diagnostics: `launcher.log` and `relaunch_history.log` record what happens over many runs. Please attach them – and the Godot logs from `%APPDATA%\Godot\app_userdata\VPX_VR_Launcher\logs` – when you report a problem.
- Releases are now built automatically on GitHub, always as a release build (no "(DEBUG)" in the window title).

**Updating from version 21:** copy the new files over the old ones, but keep your own `launcher_settings.ini` (skip that file). `tables.csv` is not part of the download.

## Deutsch

### Behoben
- In seltenen Fällen kam der Launcher nach einem Tisch nicht zurück: Sein Fenster erschien für ein paar Sekunden und verschwand wieder. Ursache war ein Himmel-Shader, der seit Version 17 nicht übersetzt wurde. Nebeneffekt der Korrektur: Die goldenen Flügel der „Fliegenden Flipper“ glänzen jetzt stärker.

### Verbessert
- Sichereres „ESC 3 Sekunden halten zum Beenden“: kein versehentliches Beenden direkt nach der Rückkehr von einem Tisch.
- Diagnose: `launcher.log` und `relaunch_history.log` zeichnen über viele Starts auf, was passiert. Bitte diese Dateien – und die Godot-Logs aus `%APPDATA%\Godot\app_userdata\VPX_VR_Launcher\logs` – mitschicken, wenn du ein Problem meldest.
- Releases werden jetzt automatisch auf GitHub gebaut, immer als Release-Version (kein „(DEBUG)“ mehr im Fenstertitel).

**Update von Version 21:** Die neuen Dateien über die alten kopieren, aber die eigene `launcher_settings.ini` behalten (diese Datei überspringen). `tables.csv` ist nicht im Download enthalten.
