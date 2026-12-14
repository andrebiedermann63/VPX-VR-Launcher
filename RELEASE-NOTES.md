<!-- VPX-VR-Launcher 26 -->
**Download:** `VPX-VR-Launcher-26-Windows.zip` below – unpack it and follow `README.txt`.

## English

### New: ready for VPX 10.9
- **VPX 10.9 folder layout:** tables can now sit in their own folder – one folder per table, as VPX 10.9 organises them. In `tables.csv` the column `Filename` then holds the folder and the file, e.g. `Checkpoint (Data East 1991)\Checkpoint (Data East 1991)2.1.vpx`. Tables with only a file name keep working, both forms can be mixed.
- VPX gets the full path; `.ini`, `.vbs`, `.directb2s`, preview pictures and videos are found next to the `.vpx` in its folder.
- List, sorting, pictures and the last selected table use the file name without the folder – renaming a table folder changes nothing else.
- **VPX 10.9 windows:** the hand-off back to the launcher and the focus guard recognise the table window of VPX 10.9 ("Visual Pinball Desktop Display") and make sure the table window itself gets the keyboard focus, not e.g. the Virtual DMD.
- Together with the VPX variants of version 24, VPX 10.8 and 10.9 run side by side: each table starts with the VPX version you assign to it.

### Also
- A table whose `.vpx` is missing shows a message in the headset instead of doing nothing.
- `Filename` is written back exactly as it is in `tables.csv` (stars in the launcher, variants in the setup).
- Not allowed in `Filename`: absolute paths, `..` and more than one folder level – such tables are skipped and noted in `launcher.log`.
- Setup: the tooltip of a table in the list shows its `Filename` with the folder.

**Updating from version 24:** copy the new files over the old ones, but keep your own `launcher_settings.ini` (skip that file). `tables.csv` is not part of the download.

## Deutsch

### Neu: bereit für VPX 10.9
- **Ordnerstruktur von VPX 10.9:** Tische dürfen jetzt in einem eigenen Ordner liegen – ein Ordner pro Tisch, so wie VPX 10.9 sie ablegt. In `tables.csv` steht in der Spalte `Filename` dann Ordner und Datei, z. B. `Checkpoint (Data East 1991)\Checkpoint (Data East 1991)2.1.vpx`. Tische mit reinem Dateinamen laufen weiter, beide Formen lassen sich mischen.
- VPX bekommt den vollen Pfad; `.ini`, `.vbs`, `.directb2s`, Vorschaubilder und -videos werden neben der `.vpx` im Tischordner gefunden.
- Liste, Sortierung, Bilder und der zuletzt gewählte Tisch laufen über den Dateinamen ohne Ordner – ein umbenannter Tischordner ändert sonst nichts.
- **Fenster von VPX 10.9:** Die Rückkehr in den Launcher und der Fokus-Schutz erkennen das Tischfenster von VPX 10.9 („Visual Pinball Desktop Display“) und sorgen dafür, dass das Tischfenster selbst den Tastaturfokus bekommt und nicht z. B. das Virtual DMD.
- Zusammen mit den VPX-Varianten aus Version 24 laufen VPX 10.8 und 10.9 parallel: Jeder Tisch startet mit der VPX-Version, die du ihm zuweist.

### Ausserdem
- Fehlt die `.vpx` eines Tisches, erscheint eine Meldung im Headset, statt dass einfach nichts passiert.
- `Filename` wird genau so zurückgeschrieben, wie es in `tables.csv` steht (Sterne im Launcher, Varianten im Setup).
- Nicht erlaubt in `Filename`: absolute Pfade, `..` und mehr als eine Ordnerebene – solche Tische werden übersprungen und in `launcher.log` notiert.
- Setup: Der Tooltip eines Tisches in der Liste zeigt `Filename` mit Ordner.

**Update von Version 24:** Die neuen Dateien über die alten kopieren, aber die eigene `launcher_settings.ini` behalten (diese Datei überspringen). `tables.csv` ist nicht im Download enthalten.
