<!-- VPX-VR-Launcher 24 -->
**Download:** `VPX-VR-Launcher-24-Windows.zip` below – unpack it and follow `README.txt`.

## English

### New: several VPX versions (variants A–D)
- Up to four VPX programs, each with its own name and start options – e.g. 10.8 GL, 10.8 BGFX, 10.9 and later 11. Nothing depends on a version number, any VPX build can go into a free slot.
- Each table starts with the variant in the new column `VPX` of `tables.csv`. Tables without a variant use A, so everything works as before until you assign one.
- **Setup:** the *Paths* tab has the four variants (name, program, start options). In the table list a right-click sets the variant of the selected tables (several at once with Ctrl/Shift), and the new filter "Only tables without VPX variant" helps with sorting. "Getting started" lists tables whose variant has no working program.
- **Launcher:** shows the variant below the preview ("VPX C · 10.9"). A table whose variant has no program, or whose program is missing, is not started – a message in the headset says why.

### Notes
- On its first start the setup adds the column `VPX` to `tables.csv` and sets all tables to A. Before that it keeps a copy as `tables.before-vpx.csv`. Order, other columns and the encoding of the file are kept.
- Your old settings (`vpx_exe`, `vpx_arguments`) are taken over as variant A. The setup keeps writing them too, so an older launcher still works with the same settings file.
- If you create `tables.csv` with your own tool or spreadsheet: keep the `VPX` column (letter A–D, empty = A), otherwise the variants are lost on the next export.

**Updating from version 23:** copy the new files over the old ones, but keep your own `launcher_settings.ini` (skip that file). Then open the setup once and fill in the variants you need under *Paths*. `tables.csv` is not part of the download.

## Deutsch

### Neu: mehrere VPX-Versionen (Varianten A–D)
- Bis zu vier VPX-Programme, jedes mit eigenem Namen und eigenen Startoptionen – z. B. 10.8 GL, 10.8 BGFX, 10.9 und später 11. Nichts hängt an einer Versionsnummer, jede VPX-Version kann einen freien Platz belegen.
- Jeder Tisch startet mit der Variante aus der neuen Spalte `VPX` in `tables.csv`. Tische ohne Variante laufen mit A – bis zur ersten Zuordnung bleibt also alles wie bisher.
- **Setup:** Im Tab *Pfade* stehen die vier Varianten (Name, Programm, Startoptionen). In der Tischliste setzt ein Rechtsklick die Variante der markierten Tische (mehrere gleichzeitig mit Ctrl/Shift), der neue Filter „Nur Tische ohne VPX-Variante“ hilft beim Zuordnen. „Erste Schritte“ listet Tische auf, deren Variante kein funktionierendes Programm hat.
- **Launcher:** zeigt die Variante unter der Vorschau („VPX C · 10.9“). Ein Tisch, dessen Variante kein Programm hat oder dessen Programm fehlt, wird nicht gestartet – eine Meldung im Headset sagt warum.

### Hinweise
- Beim ersten Start ergänzt das Setup in `tables.csv` die Spalte `VPX` und setzt alle Tische auf A. Vorher legt es die Kopie `tables.before-vpx.csv` an. Reihenfolge, weitere Spalten und Kodierung der Datei bleiben erhalten.
- Die alten Einstellungen (`vpx_exe`, `vpx_arguments`) werden als Variante A übernommen. Das Setup schreibt sie weiterhin mit, damit auch ein älterer Launcher mit derselben Einstellungsdatei läuft.
- Wer `tables.csv` mit einem eigenen Werkzeug oder einer Tabelle erzeugt: die Spalte `VPX` beibehalten (Buchstabe A–D, leer = A), sonst gehen die Varianten beim nächsten Export verloren.

**Update von Version 23:** Die neuen Dateien über die alten kopieren, aber die eigene `launcher_settings.ini` behalten (diese Datei überspringen). Danach das Setup einmal öffnen und unter *Pfade* die gewünschten Varianten eintragen. `tables.csv` ist nicht im Download enthalten.
