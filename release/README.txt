VPX VR Launcher - Version {VERSION}
by Speedygonzales - https://github.com/andrebiedermann63/VPX-VR-Launcher

1. Copy this folder to a fixed place, e.g. next to Visual Pinball (not under "Program Files").
2. Run Setup.exe (yellow gear icon): choose the VPX program(s), the tables folder and the preview pictures.
3. Tab "Tables": click "Search tables" - it builds tables.csv from your tables folder and fills in
   title, manufacturer and year. Correct the orange cells with a double-click.
   (Or write tables.csv yourself: Title;Manufacturer;Year;Filename;Stars;VPX
   VPX = A-D, empty = A; Filename = Table.vpx or, one folder per table, Folder\Table.vpx)
4. Start the launcher from the setup or with VPX_VR_Launcher.exe and put on the headset.

Updating: copy the new files over the old ones, but do NOT overwrite your own
launcher_settings.ini (skip that file). tables.csv is not part of the download.

Windows SmartScreen: on the first start Windows may say "Windows protected your PC", because the
programs are new and not signed. Click "More info" -> "Run anyway".

Flying Cabinets textures: https://vpuniverse.com/files/file/20108-vpx-launcher-64bit/
Video: https://www.youtube.com/watch?v=_CGV8Xbxxxk

Troubleshooting: launcher.log, relaunch_history.log and the Godot logs in
%APPDATA%\Godot\app_userdata\VPX_VR_Launcher\logs show what happened.
