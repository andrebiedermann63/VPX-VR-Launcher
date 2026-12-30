<!-- VPX-VR-Launcher 39 -->
**Download:** `VPX-VR-Launcher-39-Windows.zip` below – unpack it and follow `README.txt`.

## English

### New video
The README links to the new video, showing the table list in the setup, the VPX 10.9 folder layout and VPX 10.8 and 10.9 side by side: https://youtu.be/sTpPprFwecI

### Diagnostics for a frozen launcher
If the picture in the headset freezes, `launcher.log` now records it: "STALL" lines say how long no new frame came and what the launcher was doing last – loading a preview picture, drawing the frame, or waiting for the next frame from the OpenXR runtime. `relaunch.log` notes when Windows reports the launcher as "not responding". This only writes to the logs; nothing is ended or restarted. If the launcher freezes for you, please wait about 20 seconds before you end it, and send both log files.

**Updating from version 34:** copy the new files over the old ones, but keep your own `launcher_settings.ini` (skip that file). `tables.csv` is not part of the download.

## Deutsch

### Neues Video
Das README verweist auf das neue Video, mit der Tischliste im Setup, der Ordnerstruktur von VPX 10.9 und VPX 10.8 und 10.9 parallel: https://youtu.be/sTpPprFwecI

### Diagnose für einen eingefrorenen Launcher
Friert das Bild im Headset ein, hält `launcher.log` das jetzt fest: „STALL“-Zeilen zeigen, wie lange kein neues Bild kam und was der Launcher zuletzt tat – ein Vorschaubild laden, das Bild zeichnen oder auf das nächste Bild der OpenXR-Laufzeit warten. `relaunch.log` vermerkt, wenn Windows den Launcher als „reagiert nicht“ meldet. Es wird nur ins Log geschrieben; nichts wird beendet oder neu gestartet. Wenn der Launcher bei dir einfriert, bitte vor dem Beenden etwa 20 Sekunden warten und beide Log-Dateien schicken.

**Update von Version 34:** Die neuen Dateien über die alten kopieren, aber die eigene `launcher_settings.ini` behalten (diese Datei überspringen). `tables.csv` ist nicht im Download enthalten.
