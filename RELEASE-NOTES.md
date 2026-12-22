<!-- VPX-VR-Launcher 34 -->
**Download:** `VPX-VR-Launcher-34-Windows.zip` below – unpack it and follow `README.txt`.

## English

### New: manage your table list in the setup – no spreadsheet needed
The table list now has its own tab **Tables** in the setup, using the full window width.
- **Search tables:** finds every `.vpx` in the tables folder (also one folder per table, VPX 10.9) and adds new tables to `tables.csv` – or creates `tables.csv` if there is none yet. Moved tables get their new path, stars and VPX variant stay. Tables found are shown in green.
- **Fill in:** title, manufacturer and year from the file and folder names, e.g. "Name (Manufacturer 1991) v1.2". Only empty fields are filled; right-click "Fill in again" overwrites them for the selected tables.
- **Edit with a double-click:** title, manufacturer (pick list of the names you already use), year, stars and VPX variant. Every change is saved at once; before the first change of a session a copy of `tables.csv` goes to `tables_backup`.
- **See what needs work:** missing title, manufacturer or year in orange; entries whose `.vpx` is gone are struck through. A tick box shows only these.
- **Find similar tables:** a window lists pairs of tables with a similar title – possible duplicates – with a slider from 50 to 100 %. Pairs you want to keep (e.g. variants of one table) can be marked as intended.
- **Right-click:** open the table folder, remove from the list only, or delete a table – its files go to the recycle bin after a question.
- Sort the list by clicking a column header; filter it with the drop-down at the top.

Selecting many tables at once (Shift) no longer freezes the setup. `tables.csv` can still be written by hand or by your own tools – nothing changes for that.

**Updating from version 27:** copy the new files over the old ones, but keep your own `launcher_settings.ini` (skip that file). `tables.csv` is not part of the download.

## Deutsch

### Neu: Tischliste im Setup verwalten – ohne Tabellenprogramm
Die Tischliste hat im Setup jetzt einen eigenen Tab **Tische** über die ganze Fensterbreite.
- **Tische suchen:** findet jede `.vpx` im Tische-Ordner (auch ein Ordner pro Tisch, VPX 10.9) und ergänzt neue Tische in `tables.csv` – oder legt `tables.csv` an, wenn es noch keine gibt. Verschobene Tische bekommen ihren neuen Pfad, Sterne und VPX-Variante bleiben. Gefundene Tische sind grün markiert.
- **Ausfüllen:** Titel, Hersteller und Jahr aus Datei- und Ordnernamen, z. B. „Name (Hersteller 1991) v1.2“. Nur leere Felder werden gefüllt; per Rechtsklick „Neu ausfüllen“ werden sie für die markierten Tische überschrieben.
- **Bearbeiten per Doppelklick:** Titel, Hersteller (Auswahlliste der schon verwendeten Namen), Jahr, Sterne und VPX-Variante. Jede Änderung wird sofort gespeichert; vor der ersten Änderung einer Sitzung kommt eine Kopie von `tables.csv` nach `tables_backup`.
- **Sehen, was fehlt:** fehlender Titel, Hersteller oder Jahr in Orange; Einträge, deren `.vpx` fehlt, sind durchgestrichen. Ein Häkchen zeigt nur diese.
- **Ähnliche Tische suchen:** ein Fenster listet Paare von Tischen mit ähnlichem Titel auf – mögliche Doppelte –, mit Schieberegler von 50 bis 100 %. Gewollte Paare (z. B. Varianten eines Tisches) lassen sich als gewollt markieren.
- **Rechtsklick:** Tischordner öffnen, nur aus der Liste entfernen oder Tisch löschen – die Dateien kommen nach einer Rückfrage in den Papierkorb.
- Sortieren per Klick auf eine Spaltenüberschrift, Filtern mit der Auswahl oben.

Viele Tische auf einmal markieren (Shift) friert das Setup nicht mehr ein. `tables.csv` lässt sich weiterhin von Hand oder mit eigenen Werkzeugen erstellen – daran ändert sich nichts.

**Update von Version 27:** Die neuen Dateien über die alten kopieren, aber die eigene `launcher_settings.ini` behalten (diese Datei überspringen). `tables.csv` ist nicht im Download enthalten.
