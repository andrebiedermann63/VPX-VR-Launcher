VPX VR Launcher - Version {VERSION}
by Speedygonzales - https://github.com/andrebiedermann63/VPX-VR-Launcher

1. Copy this folder to a fixed place, e.g. next to Visual Pinball (not under "Program Files").
2. Copy tables.example.csv to tables.csv and enter your tables:
   Title;Manufacturer;Year;Filename;Stars;VPX
   (VPX = which VPX program the table starts with: A-D, empty = A)
   Filename = the .vpx in the tables folder, or with the VPX 10.9 folder layout
   (one folder per table) the folder and the file: Folder\Table.vpx
3. Run Setup.exe (yellow gear icon): choose the VPX program(s), the tables folder and the preview pictures.
4. Start the launcher from the setup or with VPX_VR_Launcher.exe and put on the headset.

Updating: copy the new files over the old ones, but do NOT overwrite your own
launcher_settings.ini (skip that file). tables.csv is not part of the download.

Windows SmartScreen: on the first start Windows may say "Windows protected your PC", because the
programs are new and not signed. Click "More info" -> "Run anyway".

Flying Cabinets textures: https://vpuniverse.com/files/file/20108-vpx-launcher-64bit/
Video: https://www.youtube.com/watch?v=_CGV8Xbxxxk

Troubleshooting: launcher.log, relaunch_history.log and the Godot logs in
%APPDATA%\Godot\app_userdata\VPX_VR_Launcher\logs show what happened.
