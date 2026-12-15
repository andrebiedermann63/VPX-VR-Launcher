<!-- VPX-VR-Launcher 27 -->
**Download:** `VPX-VR-Launcher-27-Windows.zip` below – unpack it and follow `README.txt`.

## English

### New: start files (.bat) have priority
- If a table has a `.bat` with the same name next to its `.vpx` (e.g. `X.bat` for `X.vpx`, as tools like **Spike2Vpx** write them), the launcher starts the `.bat` instead of VPX.
- The start file chooses the VPX program and options itself – the table's VPX variant does not matter then.
- The launcher waits for the VPX the start file opens (also when it first boots an emulator), keeps the focus on the table window as usual, lets the start file finish its clean-up afterwards and then comes back.
- Below the preview the launcher shows "Start file .bat" instead of the VPX variant. In the setup the VPX column shows `.bat`; such tables no longer count as "variant without a program".

Still included from version 26: the VPX 10.9 folder layout (one folder per table) and VPX 10.8 and 10.9 side by side.

**Updating from version 26:** copy the new files over the old ones, but keep your own `launcher_settings.ini` (skip that file). `tables.csv` is not part of the download.

## Deutsch

### Neu: Start-Dateien (.bat) haben Vorrang
- Liegt neben der `.vpx` eines Tisches eine `.bat` mit gleichem Namen (z. B. `X.bat` zu `X.vpx`, wie sie Werkzeuge wie **Spike2Vpx** anlegen), startet der Launcher die `.bat` statt VPX.
- Die Start-Datei wählt VPX-Programm und Optionen selbst – die VPX-Variante des Tisches spielt dann keine Rolle.
- Der Launcher wartet auf das VPX, das die Start-Datei öffnet (auch wenn sie zuerst einen Emulator hochfährt), hält wie gewohnt den Fokus auf dem Tischfenster, lässt die Start-Datei danach fertig aufräumen und kommt dann zurück.
- Unter der Vorschau steht „Start-Datei .bat“ statt der VPX-Variante. Im Setup zeigt die Spalte VPX `.bat`; solche Tische gelten nicht mehr als „Variante ohne Programm“.

Weiterhin enthalten aus Version 26: die Ordnerstruktur von VPX 10.9 (ein Ordner pro Tisch) und VPX 10.8 und 10.9 parallel.

**Update von Version 26:** Die neuen Dateien über die alten kopieren, aber die eigene `launcher_settings.ini` behalten (diese Datei überspringen). `tables.csv` ist nicht im Download enthalten.
