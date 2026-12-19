# VPX VR Launcher - Setup
# Settings window for launcher_settings.ini. Start it with Setup.bat.
# Must sit in the same folder as launcher_settings.ini, tables.csv and VPX_VR_Launcher.exe.
# This file is saved as UTF-8 with BOM so Windows PowerShell 5.1 reads the umlauts and stars correctly.

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$Root        = $PSScriptRoot
$IniPath     = Join-Path $Root 'launcher_settings.ini'
$CsvPath     = Join-Path $Root 'tables.csv'
$LauncherExe = Join-Path $Root 'VPX_VR_Launcher.exe'
$Utf8NoBom   = New-Object System.Text.UTF8Encoding($false)
$ImageExts   = @('.png', '.jpg', '.jpeg', '.webp')   # order = priority, same as the launcher
$VideoExts   = @('.ogv')                              # the launcher plays only Ogg Theora
$OtherVideoExts = @('.mp4', '.m4v', '.mov', '.mkv', '.avi', '.webm')   # found -> hint to convert

# ---------------------------------------------------------------------------
# Texts (the window follows the launcher language: deutsch.ini -> German)
# ---------------------------------------------------------------------------
$Texts = @{
  en = @{
    title          = 'VPX VR Launcher - Setup'
    tab_start      = 'Getting started'
    tab_paths      = 'Paths'
    tab_display    = 'Display'
    tab_filters    = 'Filters'
    tab_tables     = 'Tables'
    list_filter_lbl = 'Filter:'
    list_filter_all = '(all tables)'
    intro          = "This tool edits the settings of the VPX VR Launcher (launcher_settings.ini). Changes are saved immediately; the launcher reads them on its next start. Follow the steps below."
    s1_title       = '1. Set the VPX program'
    s1_ok          = 'Found: {0}'
    s1_bad         = 'VPinballX_BGFX64.exe not found. Set it on the Paths tab.'
    s2_title       = '2. Tables'
    s2_ok          = '{0} tables in tables.csv, all found in the tables folder.'
    s2_some        = '{0} tables in tables.csv. {1} of them are not in the tables folder (they will not start).'
    s2_nocsv       = 'tables.csv not found next to the launcher.'
    s2_nofolder    = 'Tables folder not found. Set it on the Paths tab.'
    s3_title       = '3. Preview pictures and videos'
    s3_text        = '{0} of {1} tables have a picture or video ({2} pictures, {3} videos).'
    s3_btn         = 'Show tables without preview'
    s4_title       = '4. Filters'
    s4_text        = '{0} filters. Add, change and sort them on the Filters tab.'
    s4_btn         = 'Edit filters...'
    s5_title       = '5. Start the launcher'
    s5_text        = 'Starts VPX_VR_Launcher.exe with the saved settings.'
    s5_missing     = 'VPX_VR_Launcher.exe is not in this folder (e.g. while working in the Godot project).'
    s5_btn         = 'Start launcher'
    btn_paths      = 'Set paths...'
    p_vpx          = 'VPX program (VPinballX_BGFX64.exe)'
    p_vpx_head     = 'VPX programs (variants A-D)'
    p_vpx_name     = 'Name (for you)'
    p_vpx_prog     = 'Program'
    p_vpx_opts     = 'Start options'
    p_vpx_hint     = 'Each table uses the variant in the VPX column of tables.csv (right-click in the table list). Tables without a variant use A. Empty options = -minimized -play.'
    p_tables       = 'Tables folder (.vpx files)'
    p_same         = 'The pictures and videos are in the tables folder'
    p_pics         = 'Pictures and videos folder'
    p_hint         = "Pictures: portrait 2:3 (.png, .jpg, .jpeg or .webp). Videos: Ogg Theora (.ogv).`r`nSame name as the table, both in the same folder:`r`n    Barracora (Williams 1981) v3.0.1.vpx`r`n    Barracora (Williams 1981) v3.0.1.png`r`n    Barracora (Williams 1981) v3.0.1.ogv`r`n`r`nThe table list comes from tables.csv next to the launcher."
    p_pick_exe     = 'Select VPinballX_BGFX64.exe'
    p_args         = 'VPX start options (the table is added at the end)'
    p_args_hint    = 'Default: -minimized -play. -minimized makes VPX quit when you leave the table.'
    p_close        = 'Close VPX if it stays open in its editor after the table'
    p_helpers      = 'Helper programs to end after the table (comma separated, e.g. PinUP, B2S)'
    d_lang         = 'Language'
    d_rows         = 'Visible rows in the list'
    d_endless      = 'Table list: endless scrolling (wraps around like a wheel)'
    d_endless_f    = 'Filter list: endless scrolling (after the last filter comes the first)'
    d_preview      = 'Preview picture'
    d_right        = 'Right of the list'
    d_left         = 'Left of the list'
    d_off          = 'Off'
    d_angle        = 'Preview angle (degrees)'
    d_angle_hint   = 'How far the preview panel is turned towards you (0 = flat, 25 = default).'
    d_world        = 'World around the launcher'
    d_world_sponge = 'Menger sponge (fractal)'
    d_world_plain  = 'Plain sky'
    d_world_cab    = 'Flying cabinets (needs a strong graphics card)'
    d_cab_folder   = 'Cabinet textures for "Flying cabinets" (1024 x 1024, layout like in Basti''s launcher)'
    d_cab_count    = 'Number of flying cabinets (1-28)'
    d_cab_size     = 'Size of the flying cabinets (1 = small, 3 = default)'
    d_scale        = 'Size of this setup window'
    d_psize        = 'Preview size in the launcher'
    d_rep_shift    = 'Hold Shift: next table every ... seconds'
    d_rep_ctrl     = 'Hold Ctrl: next letter every ... seconds'
    d_rep_delay    = 'Hold this long before repeating starts (s)'
    d_rep_hint     = '0 = no repeat. Example: 0.3 s = about 3 tables per second.'
    d_vfocus       = 'Keep the focus on VPX for the first ... seconds'
    d_vfocus_hint  = 'If another window (B2S, PinUP, desktop) takes the focus, VPX gets it back. 0 = off.'
    d_psize_items  = 'Normal (100%)|Large (150%)'
    d_psize_hint   = 'The edge next to the table list stays in place, the preview grows outwards.'
    d_scale_items  = 'Normal (100%)|Large (150%)|Double (200%)'
    f_hint         = "One row per filter, in the order shown in the launcher. Tick the stars a table must have - no tick means all stars. Click the Manufacturer cell to choose one or more manufacturers (or all except some). Click a row: the Tables tab then shows its tables."
    mfg_title      = 'Manufacturers for this filter'
    mfg_hint       = 'Tick one or more manufacturers. Nothing ticked = all manufacturers.'
    mfg_only       = 'Only the ticked manufacturers'
    mfg_except     = 'All manufacturers EXCEPT the ticked ones (NOT)'
    mfg_clear      = 'Untick all'
    mfg_all_short  = 'all'
    mfg_not        = 'NOT'
    b_ok           = 'OK'
    b_cancel       = 'Cancel'
    c_name         = 'Name'
    c_mfg          = 'Manufacturer'
    c_from         = 'From'
    c_to           = 'To'
    c_count        = 'Tables'
    b_add          = 'Add'
    b_dup          = 'Duplicate'
    b_del          = 'Delete'
    b_up           = 'Up'
    b_down         = 'Down'
    new_filter     = 'New filter'
    list_all       = 'All tables: {0}'
    list_filter    = 'Filter "{0}": {1} tables'
    only_missing   = 'Only tables without picture or video'
    lv_title       = 'Title'
    lv_mfg         = 'Manufacturer'
    lv_year        = 'Year'
    lv_stars       = 'Stars'
    lv_pic         = 'Preview'
    lv_vpx         = 'VPX'
    only_novariant = 'Only tables without VPX variant'
    vpx_menu       = 'VPX variant {0}'
    vpx_menu_none  = 'no program set'
    list_hint      = 'Double-click: edit  ·  Right-click: VPX variant, delete, ... (Ctrl/Shift for several)'
    ts_btn         = 'Search tables'
    ts_tip         = 'Searches the tables folder (and one level of sub folders) for .vpx files: new tables are added and filled in, moved tables get their new path. Saved to tables.csv at once.'
    ts_busy        = 'Searching the tables folder ...'
    ts_nofolder    = 'Set the tables folder on the Paths tab first.'
    ts_dups        = '{0} table name(s) exist more than once. Every table name may exist only once (in the folders and in tables.csv). Nothing was changed:'
    ts_done        = "Tables folder searched: {0} tables found.`r`n`r`nNew in the list: {1}`r`nMoved (path updated): {2}`r`nIn the list but not found: {3}"
    ts_moved       = 'Moved:'
    ts_new         = 'New (file  ->  title | manufacturer | year):'
    ts_shown       = 'The tables found are shown in green; the list shows only them until you untick "Only found by the search".'
    only_found     = 'Only found by the search ({0})'
    only_lacks     = 'Only tables with missing details (orange)'
    only_orphans   = 'Only tables without .vpx file'
    orphan_tip     = 'The .vpx file is not in the tables folder (any more). Right-click > "Remove from list only" removes the entry.'
    dup_is_ok      = 'Marked as intended.'
    dup_btn        = 'Find similar tables ...'
    dup_tip        = 'Lists pairs of tables with a similar title - possible duplicates. Mark wanted pairs (variants) as intended.'
    dup_title      = 'Similar tables'
    dup_min        = 'Similarity from {0} %'
    dup_same_mfg   = 'Same manufacturer only'
    dup_show_ok    = 'Also show pairs marked as intended'
    dup_count      = '{0} pair(s)'
    dup_c_pct      = 'Similar'
    dup_c_a        = 'Table 1'
    dup_c_b        = 'Table 2'
    dup_c_years    = 'Year'
    dup_hint       = 'Double-click a pair: both tables are selected in the table list of the setup (edit or delete them there). Right-click: mark as intended (e.g. variants of one table) - the pair is not shown any more. 100 % = same title; 50 % = half of the letters differ.'
    dup_show       = 'Show in the table list'
    dup_mark_ok    = 'Intended - do not show again'
    dup_unmark     = 'Show again (not intended)'
    dup_not_in_list = 'The tables are not in the list (filter on the Filters tab?).'
    ts_missing     = 'Tables in the list without a file stay in the list. Remove them with right-click > "Remove from list only".'
    fill_btn       = 'Fill in'
    fill_tip       = 'Fills EMPTY titles, manufacturers, years and stars of all tables from the file and folder names, e.g. "Name (Manufacturer 1991) v1.2". Filled fields stay as they are.'
    fill_done      = '{0} table(s) filled in.'
    fill_over_ask  = 'Fill in title, manufacturer and year of the {0} selected table(s) again from the file names? What is there now is overwritten.'
    menu_fill      = 'Fill in again from the file name (overwrite)'
    menu_open      = 'Open table folder'
    menu_remove    = 'Remove from list only (files stay)'
    menu_delete    = 'Delete table (files to the recycle bin) ...'
    rm_ask         = 'Remove {0} table(s) from tables.csv? The files stay where they are.'
    del_one        = 'Select exactly one table to delete.'
    del_shared     = 'The folder "{0}" is also used by {1}. Nothing was deleted.'
    del_folder     = '(whole folder)'
    del_nofiles    = '(no files found - only the entry is removed)'
    del_ask        = 'Delete "{0}"? The entry is removed from tables.csv and these go to the recycle bin:'
    del_err        = 'Not everything could be moved to the recycle bin. The entry stays in the list:'
    edit_year_bad  = 'Year must be a number from 1900 to 2100 (or empty). Not saved.'
    csv_saved      = 'tables.csv saved {0}.'
    csv_migrated   = 'tables.csv: VPX column added, all {0} tables set to variant A (copy of the old file: tables.before-vpx.csv).'
    csv_error      = 'tables.csv could not be saved: {0}'
    s1_variants    = 'Found: {0}. But {1} table(s) use variants without a program: {2}'
    start_file_tip = 'Start file .bat with the same name: it is started instead of VPX and chooses the VPX program itself.'
    vid_only       = "Video: {0}`r`n`r`nIt plays in the launcher.`r`nThis window only shows pictures."
    vid_also       = 'Video: {0}'
    vid_convert    = '{0} found - the launcher plays only .ogv, please convert it.'
    d_media        = 'Preview shows'
    d_media_image  = 'Pictures (video if there is no picture)'
    d_media_video  = 'Videos (picture if there is no video)'
    no_pic         = "No picture for this table.`r`n`r`nExpected name:`r`n{0}.png"
    webp_pic       = "WebP picture found.`r`nThe launcher shows it, this window cannot."
    pic_info       = '{0} x {1} px'
    pic_not23      = '{0} x {1} px - not 2:3, the launcher adds bars'
    pick_table     = 'Select a table to see its picture.'
    saved          = 'Saved {0}.'
    ready          = 'Ready.'
    footer         = 'Changes are written to launcher_settings.ini immediately. The launcher reads them on its next start.'
    err            = 'Error'
    keep_one       = 'At least one filter is needed.'
  }
  de = @{
    title          = 'VPX VR Launcher - Einstellungen'
    tab_start      = 'Erste Schritte'
    tab_paths      = 'Pfade'
    tab_display    = 'Anzeige'
    tab_filters    = 'Filter'
    tab_tables     = 'Tische'
    list_filter_lbl = 'Filter:'
    list_filter_all = '(alle Tische)'
    intro          = "Dieses Tool bearbeitet die Einstellungen des VPX VR Launchers (launcher_settings.ini). Änderungen werden sofort gespeichert; der Launcher liest sie beim nächsten Start. Folge den Schritten unten."
    s1_title       = '1. VPX-Programm festlegen'
    s1_ok          = 'Gefunden: {0}'
    s1_bad         = 'VPinballX_BGFX64.exe nicht gefunden. Im Tab Pfade festlegen.'
    s2_title       = '2. Tische'
    s2_ok          = '{0} Tische in tables.csv, alle im Tischordner gefunden.'
    s2_some        = '{0} Tische in tables.csv. {1} davon fehlen im Tischordner (sie starten nicht).'
    s2_nocsv       = 'tables.csv neben dem Launcher nicht gefunden.'
    s2_nofolder    = 'Tischordner nicht gefunden. Im Tab Pfade festlegen.'
    s3_title       = '3. Vorschaubilder und -videos'
    s3_text        = '{0} von {1} Tischen haben ein Bild oder Video ({2} Bilder, {3} Videos).'
    s3_btn         = 'Tische ohne Vorschau zeigen'
    s4_title       = '4. Filter'
    s4_text        = '{0} Filter. Im Tab Filter hinzufügen, ändern und sortieren.'
    s4_btn         = 'Filter bearbeiten...'
    s5_title       = '5. Launcher starten'
    s5_text        = 'Startet VPX_VR_Launcher.exe mit den gespeicherten Einstellungen.'
    s5_missing     = 'VPX_VR_Launcher.exe liegt nicht in diesem Ordner (z.B. beim Arbeiten im Godot-Projekt).'
    s5_btn         = 'Launcher starten'
    btn_paths      = 'Pfade festlegen...'
    p_vpx          = 'VPX-Programm (VPinballX_BGFX64.exe)'
    p_vpx_head     = 'VPX-Programme (Varianten A-D)'
    p_vpx_name     = 'Name (für dich)'
    p_vpx_prog     = 'Programm'
    p_vpx_opts     = 'Startoptionen'
    p_vpx_hint     = 'Jeder Tisch nutzt die Variante aus der Spalte VPX in tables.csv (Rechtsklick in der Tischliste). Tische ohne Variante nutzen A. Leere Optionen = -minimized -play.'
    p_tables       = 'Tischordner (.vpx-Dateien)'
    p_same         = 'Die Bilder und Videos liegen im Tischordner'
    p_pics         = 'Ordner für Bilder und Videos'
    p_hint         = "Bilder: Hochformat 2:3 (.png, .jpg, .jpeg oder .webp). Videos: Ogg Theora (.ogv).`r`nGleicher Name wie der Tisch, beide im selben Ordner:`r`n    Barracora (Williams 1981) v3.0.1.vpx`r`n    Barracora (Williams 1981) v3.0.1.png`r`n    Barracora (Williams 1981) v3.0.1.ogv`r`n`r`nDie Tischliste kommt aus tables.csv neben dem Launcher."
    p_pick_exe     = 'VPinballX_BGFX64.exe auswählen'
    p_args         = 'VPX-Startoptionen (der Tisch wird hinten angehängt)'
    p_args_hint    = 'Standard: -minimized -play. -minimized beendet VPX, wenn du den Tisch verlässt.'
    p_close        = 'VPX schliessen, wenn es nach dem Tisch im Editor offen bleibt'
    p_helpers      = 'Hilfsprogramme nach dem Tisch beenden (durch Komma getrennt, z.B. PinUP, B2S)'
    d_lang         = 'Sprache'
    d_rows         = 'Sichtbare Zeilen in der Liste'
    d_endless      = 'Tischliste: endlos rollen (läuft wie ein Rad im Kreis)'
    d_endless_f    = 'Filterliste: endlos rollen (nach dem letzten Filter kommt der erste)'
    d_preview      = 'Vorschaubild'
    d_right        = 'Rechts neben der Liste'
    d_left         = 'Links neben der Liste'
    d_off          = 'Aus'
    d_angle        = 'Winkel der Vorschau (Grad)'
    d_angle_hint   = 'Wie stark die Vorschau-Tafel zu dir gedreht ist (0 = flach, 25 = Standard).'
    d_world        = 'Welt um den Launcher'
    d_world_sponge = 'Menger-Schwamm (Fraktal)'
    d_world_plain  = 'Einfacher Himmel'
    d_world_cab    = 'Fliegende Flipper (braucht starke Grafikkarte)'
    d_cab_folder   = 'Cabinet-Texturen für "Fliegende Flipper" (1024 x 1024, Aufbau wie im Launcher von Basti)'
    d_cab_count    = 'Anzahl fliegende Flipper (1-28)'
    d_cab_size     = 'Grösse der fliegenden Flipper (1 = klein, 3 = Standard)'
    d_scale        = 'Grösse dieses Einstellungsfensters'
    d_psize        = 'Grösse der Vorschau im Launcher'
    d_rep_shift    = 'Shift halten: nächster Tisch alle ... Sekunden'
    d_rep_ctrl     = 'Ctrl halten: nächster Buchstabe alle ... Sekunden'
    d_rep_delay    = 'So lange halten, bis das Wiederholen beginnt (s)'
    d_rep_hint     = '0 = keine Wiederholung. Beispiel: 0,3 s = etwa 3 Tische pro Sekunde.'
    d_vfocus       = 'Fokus bei VPX halten in den ersten ... Sekunden'
    d_vfocus_hint  = 'Nimmt ein anderes Fenster (B2S, PinUP, Desktop) den Fokus, holt VPX ihn zurück. 0 = aus.'
    d_psize_items  = 'Normal (100%)|Gross (150%)'
    d_psize_hint   = 'Der Rand neben der Tischliste bleibt, die Vorschau wird nach aussen grösser.'
    d_scale_items  = 'Normal (100%)|Gross (150%)|Doppelt (200%)'
    f_hint         = "Eine Zeile pro Filter, in der Reihenfolge wie im Launcher. Sterne ankreuzen, die ein Tisch haben muss - kein Kreuz heisst alle Sterne. Herstellerzelle anklicken, um einen oder mehrere Hersteller zu wählen (oder alle ausser einigen). Zeile anklicken: Der Tab Tische zeigt dann die passenden Tische."
    mfg_title      = 'Hersteller für diesen Filter'
    mfg_hint       = 'Einen oder mehrere Hersteller ankreuzen. Nichts angekreuzt = alle Hersteller.'
    mfg_only       = 'Nur die angekreuzten Hersteller'
    mfg_except     = 'Alle Hersteller AUSSER den angekreuzten (NICHT)'
    mfg_clear      = 'Alle abwählen'
    mfg_all_short  = 'alle'
    mfg_not        = 'NICHT'
    b_ok           = 'OK'
    b_cancel       = 'Abbrechen'
    c_name         = 'Name'
    c_mfg          = 'Hersteller'
    c_from         = 'Von'
    c_to           = 'Bis'
    c_count        = 'Tische'
    b_add          = 'Neu'
    b_dup          = 'Kopieren'
    b_del          = 'Löschen'
    b_up           = 'Hoch'
    b_down         = 'Runter'
    new_filter     = 'Neuer Filter'
    list_all       = 'Alle Tische: {0}'
    list_filter    = 'Filter "{0}": {1} Tische'
    only_missing   = 'Nur Tische ohne Bild und Video'
    lv_title       = 'Titel'
    lv_mfg         = 'Hersteller'
    lv_year        = 'Jahr'
    lv_stars       = 'Sterne'
    lv_pic         = 'Vorschau'
    lv_vpx         = 'VPX'
    only_novariant = 'Nur Tische ohne VPX-Variante'
    vpx_menu       = 'VPX-Variante {0}'
    vpx_menu_none  = 'kein Programm eingestellt'
    list_hint      = 'Doppelklick: bearbeiten  ·  Rechtsklick: VPX-Variante, löschen, ... (Ctrl/Shift für mehrere)'
    ts_btn         = 'Tische suchen'
    ts_tip         = 'Durchsucht den Tische-Ordner (und eine Ebene Unterordner) nach .vpx-Dateien: neue Tische kommen dazu und werden ausgefüllt, verschobene bekommen ihren neuen Pfad. Wird sofort in tables.csv gespeichert.'
    ts_busy        = 'Tische-Ordner wird durchsucht ...'
    ts_nofolder    = 'Bitte zuerst im Tab Pfade den Tische-Ordner einstellen.'
    ts_dups        = '{0} Tischname(n) gibt es mehrfach. Jeder Tischname darf nur einmal vorkommen (in den Ordnern und in tables.csv). Es wurde nichts geändert:'
    ts_done        = "Tische-Ordner durchsucht: {0} Tische gefunden.`r`n`r`nNeu in der Liste: {1}`r`nVerschoben (Pfad angepasst): {2}`r`nIn der Liste, aber nicht gefunden: {3}"
    ts_moved       = 'Verschoben:'
    ts_new         = 'Neu (Datei  ->  Titel | Hersteller | Jahr):'
    ts_shown       = 'Die gefundenen Tische sind grün markiert; die Liste zeigt nur sie, bis du «Nur von der Suche gefunden» abwählst.'
    only_found     = 'Nur von der Suche gefunden ({0})'
    only_lacks     = 'Nur Tische mit fehlenden Angaben (orange)'
    only_orphans   = 'Nur Tische ohne .vpx-Datei'
    orphan_tip     = 'Die .vpx-Datei ist nicht (mehr) im Tische-Ordner. Rechtsklick > «Nur aus Liste entfernen» entfernt den Eintrag.'
    dup_is_ok      = 'Als gewollt markiert.'
    dup_btn        = 'Ähnliche Tische suchen ...'
    dup_tip        = 'Listet Paare von Tischen mit ähnlichem Titel auf - mögliche Doppelte. Gewollte Paare (Varianten) als gewollt markieren.'
    dup_title      = 'Ähnliche Tische'
    dup_min        = 'Ähnlichkeit ab {0} %'
    dup_same_mfg   = 'Nur gleicher Hersteller'
    dup_show_ok    = 'Auch als gewollt markierte Paare zeigen'
    dup_count      = '{0} Paar(e)'
    dup_c_pct      = 'Ähnlich'
    dup_c_a        = 'Tisch 1'
    dup_c_b        = 'Tisch 2'
    dup_c_years    = 'Jahr'
    dup_hint       = 'Doppelklick auf ein Paar: Beide Tische werden in der Tischliste des Setups markiert (dort bearbeiten oder löschen). Rechtsklick: als gewollt markieren (z. B. Varianten eines Tisches) - das Paar erscheint nicht mehr. 100 % = gleicher Titel; 50 % = die Hälfte der Buchstaben ist anders.'
    dup_show       = 'In der Tischliste zeigen'
    dup_mark_ok    = 'Ist gewollt - nicht mehr anzeigen'
    dup_unmark     = 'Wieder anzeigen (nicht gewollt)'
    dup_not_in_list = 'Die Tische sind nicht in der Liste (Filter im Tab Filter?).'
    ts_missing     = 'Tische ohne Datei bleiben in der Liste. Entfernen mit Rechtsklick > «Nur aus Liste entfernen».'
    fill_btn       = 'Ausfüllen'
    fill_tip       = 'Füllt LEERE Titel, Hersteller, Jahre und Sterne aller Tische aus den Datei- und Ordnernamen, z. B. «Name (Hersteller 1991) v1.2». Ausgefüllte Felder bleiben, wie sie sind.'
    fill_done      = '{0} Tisch(e) ausgefüllt.'
    fill_over_ask  = 'Titel, Hersteller und Jahr der {0} markierten Tisch(e) neu aus den Dateinamen ausfüllen? Was jetzt dort steht, wird überschrieben.'
    menu_fill      = 'Neu aus Dateinamen ausfüllen (überschreiben)'
    menu_open      = 'Tischordner öffnen'
    menu_remove    = 'Nur aus Liste entfernen (Dateien bleiben)'
    menu_delete    = 'Tisch löschen (Dateien in den Papierkorb) ...'
    rm_ask         = '{0} Tisch(e) aus tables.csv entfernen? Die Dateien bleiben, wo sie sind.'
    del_one        = 'Bitte genau einen Tisch zum Löschen markieren.'
    del_shared     = 'Den Ordner «{0}» nutzt auch {1}. Es wurde nichts gelöscht.'
    del_folder     = '(ganzer Ordner)'
    del_nofiles    = '(keine Dateien gefunden - nur der Eintrag wird entfernt)'
    del_ask        = '«{0}» löschen? Der Eintrag wird aus tables.csv entfernt, und das hier kommt in den Papierkorb:'
    del_err        = 'Nicht alles konnte in den Papierkorb verschoben werden. Der Eintrag bleibt in der Liste:'
    edit_year_bad  = 'Das Jahr muss eine Zahl von 1900 bis 2100 sein (oder leer). Nicht gespeichert.'
    csv_saved      = 'tables.csv gespeichert {0}.'
    csv_migrated   = 'tables.csv: Spalte VPX ergänzt, alle {0} Tische auf Variante A gesetzt (Kopie der alten Datei: tables.before-vpx.csv).'
    csv_error      = 'tables.csv konnte nicht gespeichert werden: {0}'
    s1_variants    = 'Gefunden: {0}. Aber {1} Tisch(e) nutzen Varianten ohne Programm: {2}'
    start_file_tip = 'Start-Datei .bat mit gleichem Namen: Sie wird statt VPX gestartet und wählt das VPX-Programm selbst.'
    vid_only       = "Video: {0}`r`n`r`nEs läuft im Launcher.`r`nDieses Fenster zeigt nur Bilder."
    vid_also       = 'Video: {0}'
    vid_convert    = '{0} gefunden - der Launcher spielt nur .ogv, bitte umwandeln.'
    d_media        = 'Vorschau zeigt'
    d_media_image  = 'Bilder (Video, wenn kein Bild da ist)'
    d_media_video  = 'Videos (Bild, wenn kein Video da ist)'
    no_pic         = "Kein Bild für diesen Tisch.`r`n`r`nErwarteter Name:`r`n{0}.png"
    webp_pic       = "WebP-Bild gefunden.`r`nDer Launcher zeigt es an, dieses Fenster nicht."
    pic_info       = '{0} x {1} px'
    pic_not23      = '{0} x {1} px - nicht 2:3, der Launcher ergänzt Balken'
    pick_table     = 'Tisch auswählen, um sein Bild zu sehen.'
    saved          = 'Gespeichert {0}.'
    ready          = 'Bereit.'
    footer         = 'Änderungen werden sofort in launcher_settings.ini geschrieben. Der Launcher liest sie beim nächsten Start.'
    err            = 'Fehler'
    keep_one       = 'Mindestens ein Filter wird benötigt.'
  }
}
function T([string]$key) { return $script:Lang[$key] }

# Package version from version.txt (shown in the window title)
# Version 19 created a shortcut "VPX VR Launcher Setup.lnk" with the setup icon. Since version 20
# Setup.exe carries the icon itself, so that shortcut is removed again.
function Update-SetupShortcut {
  try {
    $lnkPath = Join-Path $Root 'VPX VR Launcher Setup.lnk'
    if (Test-Path -LiteralPath $lnkPath) { Remove-Item -LiteralPath $lnkPath -Force }
  } catch { }
}

function Get-PackageVersion {
  $vf = Join-Path $Root 'version.txt'
  if (-not (Test-Path -LiteralPath $vf)) { return '' }
  foreach ($l in [System.IO.File]::ReadAllLines($vf)) {
    if ($l.Trim() -match '^version\s*=\s*(.+)$') { return $Matches[1].Trim() }
  }
  return ''
}

# ---------------------------------------------------------------------------
# Settings file
# ---------------------------------------------------------------------------
function ConvertTo-IntOr([string]$s, [int]$default) {
  $n = 0
  if ([int]::TryParse($s.Trim(), [ref]$n)) { return $n }
  return $default
}

function Read-Settings {
  $c = [ordered]@{
    vpx_exe_a = ''; vpx_exe_b = ''; vpx_exe_c = ''; vpx_exe_d = ''
    vpx_args_a = '-minimized -play'; vpx_args_b = '-minimized -play'; vpx_args_c = '-minimized -play'; vpx_args_d = '-minimized -play'
    vpx_label_a = ''; vpx_label_b = ''; vpx_label_c = ''; vpx_label_d = ''
    close_vpx_editor = $true
    helper_processes = 'B2SBackglassServerEXE, PinUpDisplay, PinUpPlayer'
    table_folder = ''; csv_file = 'tables.csv'; image_folder = ''
    language = 'english.ini'; visible_rows = 21; endless_scroll = $true; endless_filters = $false
    preview = 'right'; preview_angle = 25; world = 'sponge'; cabinet_textures = ''; cabinet_count = 20; cabinet_size = 3.0; preview_media = 'image'
    setup_scale = 1.0; preview_scale = 1.0
    shift_repeat = 0.3; ctrl_repeat = 0.5; repeat_delay = 0.5; vpx_focus_seconds = 20
    filters = New-Object System.Collections.ArrayList
  }
  if (Test-Path -LiteralPath $IniPath) {
    $section = ''
    foreach ($raw in [System.IO.File]::ReadAllLines($IniPath, [System.Text.Encoding]::UTF8)) {
      $line = $raw.Replace([string][char]0xFEFF, '').Trim()
      if ($line -eq '' -or $line.StartsWith(';') -or $line.StartsWith('#')) { continue }
      if ($line.StartsWith('[') -and $line.EndsWith(']')) { $section = $line.Substring(1, $line.Length - 2).Trim().ToLower(); continue }
      $eq = $line.IndexOf('=')
      if ($eq -lt 0) { continue }
      $key = $line.Substring(0, $eq).Trim().ToLower()
      $val = $line.Substring($eq + 1).Trim()
      if ($val.Length -ge 2 -and (($val[0] -eq '"' -and $val[-1] -eq '"') -or ($val[0] -eq "'" -and $val[-1] -eq "'"))) {
        $val = $val.Substring(1, $val.Length - 2).Trim()
      }
      if ($section -eq 'filters' -or $section -eq 'filter') {
        $p = $val.Split('|')
        if ($p.Count -ge 5) {
          [void]$c.filters.Add([pscustomobject]@{
            Name = $p[0].Trim(); Stars = $p[1].Trim(); Mfg = $p[2].Trim()
            From = (ConvertTo-IntOr $p[3] 0); To = (ConvertTo-IntOr $p[4] 9999)
          })
        }
        continue
      }
      # The German names of older files are still understood.
      switch ($key) {
        # older files: vpx_exe / vpx_arguments = variant A
        'vpx_exe'          { if ($c.vpx_exe_a -eq '') { $c.vpx_exe_a = $val } }
        'vpx_arguments'    { if ($val -ne '' -and -not $script:SeenArgsA) { $c.vpx_args_a = $val } }
        { $_ -match '^vpx_exe_[a-d]$' }   { $c[$key] = $val }
        { $_ -match '^vpx_args_[a-d]$' }  { if ($val -ne '') { $c[$key] = $val }; if ($key -eq 'vpx_args_a') { $script:SeenArgsA = $true } }
        { $_ -match '^vpx_label_[a-d]$' } { $c[$key] = $val }
        'close_vpx_editor' { $c.close_vpx_editor = @('true', '1', 'yes', 'ja') -contains $val.ToLower() }
        'helper_processes' { $c.helper_processes = $val }
        'table_folder'     { $c.table_folder = $val }
        'csv_file'         { $c.csv_file = $val }
        { $_ -in 'image_folder', 'preview_folder', 'bilder_ordner' } { $c.image_folder = $val }
        { $_ -in 'language', 'sprache' }                  { $c.language = $val }
        { $_ -in 'visible_rows', 'sichtbare_tische' }     { $c.visible_rows = ConvertTo-IntOr $val 21 }
        { $_ -in 'endless_scroll', 'endlos_rollen' }      { $c.endless_scroll = @('true', '1', 'yes', 'ja') -contains $val.ToLower() }
        'endless_filters'  { $c.endless_filters = @('true', '1', 'yes', 'ja') -contains $val.ToLower() }
        { $_ -in 'preview', 'vorschau' }                  { $c.preview = $val.ToLower() }
        { $_ -in 'preview_angle', 'vorschau_winkel' }     { $c.preview_angle = ConvertTo-IntOr $val 25 }
        'world'            { $c.world = $val.ToLower() }
        'cabinet_textures' { $c.cabinet_textures = $val }
        'cabinet_count'    { $c.cabinet_count = [Math]::Max(1, [Math]::Min(28, (ConvertTo-IntOr $val 20))) }
        'cabinet_size' {
          $d = 3.0
          if ([double]::TryParse($val.Replace(',', '.'), [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$d)) {
            $c.cabinet_size = [Math]::Max(0.5, [Math]::Min(5.0, $d))
          }
        }
        { $_ -in 'shift_repeat', 'ctrl_repeat', 'repeat_delay' } {
          $d = 0.0
          if ([double]::TryParse($val.Replace(',', '.'), [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$d)) {
            $c[$key] = [Math]::Max(0.0, [Math]::Min(5.0, $d))
          }
        }
        'preview_scale'    {
          $d = 1.0
          if ([double]::TryParse($val.Replace(',', '.'), [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$d)) {
            if ($d -gt 5) { $d = $d / 100 }
            $c.preview_scale = [Math]::Max(0.5, [Math]::Min(2.0, $d))
          }
        }
        'setup_scale'      {
          $d = 1.0
          if ([double]::TryParse($val.Replace(',', '.'), [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$d)) {
            $c.setup_scale = [Math]::Max(1.0, [Math]::Min(3.0, $d))
          }
        }
        'preview_media'    { $c.preview_media = $(if (@('video', 'videos', 'movie') -contains $val.ToLower()) { 'video' } else { 'image' }) }
      }
    }
  }
  if ($c.filters.Count -eq 0) {
    [void]$c.filters.Add([pscustomobject]@{ Name = 'all'; Stars = 'all'; Mfg = 'all'; From = 0; To = 9999 })
  }
  # normalise preview side
  if (@('left', 'links') -contains $c.preview) { $c.preview = 'left' }
  elseif (@('off', 'none', 'false', '0', 'no', 'aus', 'nein') -contains $c.preview) { $c.preview = 'off' }
  else { $c.preview = 'right' }
  return $c
}

function Write-Settings {
  $c = $script:Cfg
  $sb = New-Object System.Text.StringBuilder
  $nl = "`r`n"
  [void]$sb.Append('[Paths]' + $nl)
  [void]$sb.Append('; VPX programs, variants A-D. Each table uses the variant in the column "VPX" of tables.csv;' + $nl)
  [void]$sb.Append('; tables without a variant use A. vpx_label_x is only a name for you (shown in setup and launcher).' + $nl)
  [void]$sb.Append('; vpx_args_x: command line options, the table path is added at the end.' + $nl)
  [void]$sb.Append('; -minimized makes VPX quit completely when you leave the table (needed for VPX 10.8)' + $nl)
  [void]$sb.Append('; Copy of variant A for launcher versions before 24 (they only know these two keys)' + $nl)
  [void]$sb.Append('vpx_exe="' + $c.vpx_exe_a + '"' + $nl)
  [void]$sb.Append('vpx_arguments=' + $c.vpx_args_a + $nl + $nl)
  foreach ($v in 'a', 'b', 'c', 'd') {
    [void]$sb.Append('vpx_label_' + $v + '=' + $c['vpx_label_' + $v] + $nl)
    [void]$sb.Append('vpx_exe_' + $v + '="' + $c['vpx_exe_' + $v] + '"' + $nl)
    [void]$sb.Append('vpx_args_' + $v + '=' + $c['vpx_args_' + $v] + $nl + $nl)
  }
  [void]$sb.Append('; true = if VPX stays open in its editor after the table, close it automatically' + $nl)
  [void]$sb.Append('close_vpx_editor=' + $(if ($c.close_vpx_editor) { 'true' } else { 'false' }) + $nl + $nl)
  [void]$sb.Append('; Keep the keyboard focus on VPX during the first seconds of a table: if another window' + $nl)
  [void]$sb.Append('; (B2S, PinUP, desktop) takes it, VPX gets it back. 0 = off' + $nl)
  [void]$sb.Append('vpx_focus_seconds=' + $c.vpx_focus_seconds + $nl + $nl)
  [void]$sb.Append('; Helper programs started by tables (PinUP, B2S). If they keep running after the table,' + $nl)
  [void]$sb.Append('; they are ended (after waiting up to 3 s). Comma separated, .exe optional.' + $nl)
  [void]$sb.Append('; Programs that were already running before the table are never touched.' + $nl)
  [void]$sb.Append('helper_processes=' + $c.helper_processes + $nl + $nl)
  [void]$sb.Append('; Folder with the .vpx table files' + $nl)
  [void]$sb.Append('table_folder=' + $c.table_folder + $nl + $nl)
  [void]$sb.Append('csv_file="' + $c.csv_file + '"' + $nl + $nl)
  [void]$sb.Append('; Folder with the preview images (portrait 2:3, .png / .jpg / .jpeg / .webp)' + $nl)
  [void]$sb.Append('; Each image has the same name as its table, only the extension differs:' + $nl)
  [void]$sb.Append(';   Barracora (Williams 1981) v3.0.1.vpx' + $nl)
  [void]$sb.Append(';   Barracora (Williams 1981) v3.0.1.png' + $nl)
  [void]$sb.Append(';' + $nl)
  [void]$sb.Append('; The image folder and the table folder can be the same folder.' + $nl)
  [void]$sb.Append(';   Images next to the .vpx files  ->  leave empty:  image_folder=' + $nl)
  [void]$sb.Append(';   Images in their own folder     ->  set the path: image_folder=I:\Games\VPinballX_BGFX\previews' + $nl)
  [void]$sb.Append('image_folder=' + $c.image_folder + $nl + $nl)
  [void]$sb.Append('[Settings]' + $nl)
  [void]$sb.Append('; Language file to load (english.ini or deutsch.ini)' + $nl)
  [void]$sb.Append('language=' + $c.language + $nl + $nl)
  [void]$sb.Append('; Number of visible rows: odd number from 3 to 21 (e.g. 11, 15, 21)' + $nl)
  [void]$sb.Append('visible_rows=' + $c.visible_rows + $nl + $nl)
  [void]$sb.Append('; true = endless scrolling like a wheel; false = stops at start/end of the list' + $nl)
  [void]$sb.Append('endless_scroll=' + $(if ($c.endless_scroll) { 'true' } else { 'false' }) + $nl + $nl)
  [void]$sb.Append('; Filter list: true = after the last filter comes the first; false = stops at the first/last filter' + $nl)
  [void]$sb.Append('endless_filters=' + $(if ($c.endless_filters) { 'true' } else { 'false' }) + $nl + $nl)
  $inv = [System.Globalization.CultureInfo]::InvariantCulture
  [void]$sb.Append('; Holding a key repeats it: seconds between steps (0 = no repeat)' + $nl)
  [void]$sb.Append(';   shift_repeat: Shift L/R (previous / next table)   ctrl_repeat: Ctrl L/R (letter A-Z)' + $nl)
  [void]$sb.Append('shift_repeat=' + ([double]$c.shift_repeat).ToString($inv) + $nl)
  [void]$sb.Append('ctrl_repeat=' + ([double]$c.ctrl_repeat).ToString($inv) + $nl)
  [void]$sb.Append('; Hold this long (seconds) before the repeating starts' + $nl)
  [void]$sb.Append('repeat_delay=' + ([double]$c.repeat_delay).ToString($inv) + $nl + $nl)
  [void]$sb.Append('; Preview image panel: right, left or off' + $nl)
  [void]$sb.Append('preview=' + $c.preview + $nl + $nl)
  [void]$sb.Append('; Angle (degrees, 0-60) the preview panel is turned towards you' + $nl)
  [void]$sb.Append('preview_angle=' + $c.preview_angle + $nl + $nl)
  [void]$sb.Append('; Preview size: 1 = normal, 1.5 = 150 %. The edge next to the table list stays in place.' + $nl)
  [void]$sb.Append('preview_scale=' + ([double]$c.preview_scale).ToString([System.Globalization.CultureInfo]::InvariantCulture) + $nl + $nl)
  [void]$sb.Append('; Preview shows: image or video. If the chosen kind is missing for a table, the other one is used.' + $nl)
  [void]$sb.Append('; Videos must be Ogg Theora (.ogv), same name as the table.' + $nl)
  [void]$sb.Append('preview_media=' + $c.preview_media + $nl + $nl)
  [void]$sb.Append('; World around the launcher: sponge (Menger sponge), cabinets (flying cabinets) or plain (simple sky)' + $nl)
  [void]$sb.Append('world=' + $c.world + $nl + $nl)
  [void]$sb.Append('; world=cabinets: folder with the cabinet textures (1024 x 1024, layout like in Basti''s launcher),' + $nl)
  [void]$sb.Append('; each cabinet gets a random one. Empty = plain colors. How many cabinets fly (1-28) and their size' + $nl)
  [void]$sb.Append('; (1 = small, about 0.6 m long; 3 = default; 0.5 - 5)' + $nl)
  [void]$sb.Append('cabinet_textures=' + $c.cabinet_textures + $nl)
  [void]$sb.Append('cabinet_count=' + $c.cabinet_count + $nl)
  [void]$sb.Append('cabinet_size=' + ([double]$c.cabinet_size).ToString([System.Globalization.CultureInfo]::InvariantCulture) + $nl + $nl)
  [void]$sb.Append('; Size of the setup window (Setup.bat): 1 = normal, 1.5 = large, 2 = double. Not used by the launcher.' + $nl)
  [void]$sb.Append('setup_scale=' + ([double]$c.setup_scale).ToString([System.Globalization.CultureInfo]::InvariantCulture) + $nl + $nl)
  [void]$sb.Append('[Filters]' + $nl)
  [void]$sb.Append('; Structure: DisplayName | Stars (0-5, list like 4,5, or all) | Manufacturer | YearFrom | YearTo' + $nl)
  [void]$sb.Append(';   Manufacturer: all, one (Bally), several (Bally, Midway) or all except (!Bally, Midway)' + $nl)
  [void]$sb.Append('; Easiest to edit with Setup.bat (tab Filters).' + $nl)
  $i = 1
  foreach ($f in (Get-GridFilters)) {
    [void]$sb.Append(('filter_{0}={1} | {2} | {3} | {4} | {5}' -f $i, $f.Name, $f.Stars, $f.Mfg, $f.From, $f.To) + $nl)
    $i++
  }
  [System.IO.File]::WriteAllText($IniPath, $sb.ToString(), $Utf8NoBom)
}

# ---------------------------------------------------------------------------
# Tables and pictures
# ---------------------------------------------------------------------------
function Expand-LauncherPath([string]$p) {
  $p = $p.Trim()
  if ($p -eq '') { return '' }
  if ([System.IO.Path]::IsPathRooted($p)) { return $p }
  return (Join-Path $Root $p)
}

# Excel saves CSV either as Windows-1252 (ANSI) or as UTF-8 (with BOM). Detect it like the
# launcher does: BOM -> UTF-8, valid UTF-8 -> UTF-8, otherwise Windows-1252.
function Read-TablesCsv {
  $bytes = [System.IO.File]::ReadAllBytes($CsvPath)
  if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
    $text = (New-Object System.Text.UTF8Encoding($false)).GetString($bytes, 3, $bytes.Length - 3)
    $script:CsvEncoding = 'UTF-8 (BOM)'
  } else {
    try {
      $text = (New-Object System.Text.UTF8Encoding($false, $true)).GetString($bytes)   # throws on invalid UTF-8
      $script:CsvEncoding = 'UTF-8'
    } catch {
      $text = [System.Text.Encoding]::GetEncoding(1252).GetString($bytes)
      $script:CsvEncoding = 'ANSI (Windows-1252)'
    }
  }
  $lines = @($text -split "`r?`n" | Where-Object { $_.Trim() -ne '' })
  $script:CsvHeader = @()
  if ($lines.Count -gt 0) { $script:CsvHeader = @(($lines[0] | ConvertFrom-Csv -Delimiter ';' -Header (1..200)).PSObject.Properties | Where-Object { $null -ne $_.Value -and [string]$_.Value -ne '' } | ForEach-Object { ([string]$_.Value).Trim() }) }
  return ($lines | ConvertFrom-Csv -Delimiter ';')
}

# Writes tables.csv back: same encoding, same rows in the same order, all columns kept
# (also ones the setup does not know), Windows line endings. Adds the column VPX if missing.
function Save-TablesCsv {
  try {
    $header = New-Object System.Collections.ArrayList
    foreach ($h in $script:CsvHeader) { [void]$header.Add($h) }
    if (-not ($header | Where-Object { $_ -ieq 'VPX' })) { [void]$header.Add('VPX') }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append((($header | ForEach-Object { Format-CsvField $_ }) -join ';') + "`r`n")
    foreach ($r in $script:CsvRows) {
      $vals = foreach ($h in $header) {
        $val = $r.$h   # property names are not case-sensitive in PowerShell
        Format-CsvField $(if ($null -ne $val) { [string]$val } else { '' })
      }
      [void]$sb.Append(($vals -join ';') + "`r`n")
    }
    switch ($script:CsvEncoding) {
      'UTF-8 (BOM)' { $enc = New-Object System.Text.UTF8Encoding($true) }
      'UTF-8'       { $enc = New-Object System.Text.UTF8Encoding($false) }
      default       { $enc = [System.Text.Encoding]::GetEncoding(1252) }
    }
    [System.IO.File]::WriteAllText($CsvPath, $sb.ToString(), $enc)
    $script:CsvHeader = @($header)
    return $true
  } catch {
    if ($script:Status) {
      $script:Status.ForeColor = [System.Drawing.Color]::FromArgb(190, 50, 50)
      $script:Status.Text = (T 'csv_error') -f $_.Exception.Message
    }
    return $false
  }
}

function Format-CsvField([string]$v) {
  if ($v.Contains(';') -or $v.Contains('"')) { return '"' + $v.Replace('"', '""') + '"' }
  return $v
}

# Filename in tables.csv, relative to the tables folder (same rules as the launcher):
#   24 (Stern 2009) v.2.4.1.vpx                                      file only
#   Checkpoint (Data East 1991)\Checkpoint (Data East 1991)2.1.vpx   one sub folder (VPX 10.9 layout)
# "\" and "/" both work. Absolute paths, "..", empty parts and more than one folder level are refused.
# The field itself is never changed: Save-TablesCsv writes it back exactly as it was read.
function Get-TablePath([string]$raw) {
  $s = $raw.Trim().Replace('/', '\')
  if (-not $s.ToLower().EndsWith('.vpx')) { $s += '.vpx' }
  $parts = @($s.Split('\'))
  $res = [pscustomobject]@{ Ok = $false; Rel = $s; File = $parts[-1]; Folder = '' }
  if ($s.StartsWith('\') -or $s.Contains(':') -or $parts.Count -gt 2) { return $res }
  foreach ($p in $parts) { if ($p.Trim() -eq '' -or $p -eq '..' -or $p -eq '.') { return $res } }
  $res.Ok = $true
  if ($parts.Count -eq 2) { $res.Folder = $parts[0] }
  return $res
}

function Import-Tables {
  $list = New-Object System.Collections.ArrayList
  $script:CsvRows = @()
  $script:CsvMigrated = 0
  $script:CsvHeader = @()
  $script:InvalidTables = @()
  if (Test-Path -LiteralPath $CsvPath) {
    $script:CsvRows = @(Read-TablesCsv)
    # first start with variants: column VPX missing -> add it, every table gets A (once)
    if ($script:CsvRows.Count -gt 0 -and -not ($script:CsvHeader | Where-Object { $_ -ieq 'VPX' })) {
      # keep a copy of the file as it was, before the setup writes it for the first time
      $bak = Join-Path $Root 'tables.before-vpx.csv'
      if (-not (Test-Path -LiteralPath $bak)) { try { Copy-Item -LiteralPath $CsvPath -Destination $bak } catch { } }
      foreach ($r in $script:CsvRows) { $r | Add-Member -NotePropertyName VPX -NotePropertyValue 'A' -Force }
      if (Save-TablesCsv) { $script:CsvMigrated = $script:CsvRows.Count }
    }
    foreach ($r in $script:CsvRows) {
      if (([string]$r.Filename).Trim() -eq '') { continue }
      $tp = Get-TablePath ([string]$r.Filename)
      if (-not $tp.Ok) { $script:InvalidTables += $tp.File; continue }   # row stays in tables.csv unchanged
      [void]$list.Add([pscustomobject]@{
        Title        = ([string]$r.Title).Trim()
        Manufacturer = ([string]$r.Manufacturer).Trim()
        Year         = ConvertTo-IntOr ([string]$r.Year) 0
        Filename     = $tp.Rel       # relative to the tables folder, "\" as separator
        Folder       = $tp.Folder    # sub folder or ''
        Base         = [System.IO.Path]::GetFileNameWithoutExtension($tp.File)   # name without folder
        Stars        = ConvertTo-IntOr ([string]$r.Stars) 0
        Vpx          = ([string]$r.VPX).Trim().ToUpper()
        Row          = $r
      })
    }
  }
  $script:Tables = @($list | Sort-Object Title)
}

# Same search order as the launcher: pictures folder -> tables folder -> "previews" next to the launcher
function Update-ImageIndex {
  $script:ImageIndex = @{}   # case-insensitive keys
  $script:VideoIndex = @{}
  $script:OtherVideoIndex = @{}   # .mp4 & co. that still need converting
  $folders = @()
  if ($script:Cfg.image_folder) { $folders += Expand-LauncherPath $script:Cfg.image_folder }
  if ($script:Cfg.table_folder)  {
    $tf = Expand-LauncherPath $script:Cfg.table_folder
    $folders += $tf
    # tables in their own sub folder (VPX 10.9 layout): pictures next to the .vpx are found there
    $seen = @{}
    foreach ($t in $script:Tables) {
      if ($t.Folder -ne '' -and -not $seen.ContainsKey($t.Folder)) { $seen[$t.Folder] = $true; $folders += [System.IO.Path]::Combine($tf, $t.Folder) }
    }
  }
  $folders += (Join-Path $Root 'previews')
  foreach ($f in $folders) {
    if (-not [System.IO.Directory]::Exists($f)) { continue }
    $files = Get-ChildItem -LiteralPath $f -File -ErrorAction SilentlyContinue |
             Where-Object { $ImageExts -contains $_.Extension.ToLower() } |
             Sort-Object { $ImageExts.IndexOf($_.Extension.ToLower()) }
    foreach ($file in $files) {
      if (-not $script:ImageIndex.ContainsKey($file.BaseName)) { $script:ImageIndex[$file.BaseName] = $file.FullName }
    }
    $vids = Get-ChildItem -LiteralPath $f -File -ErrorAction SilentlyContinue |
            Where-Object { $VideoExts -contains $_.Extension.ToLower() } |
            Sort-Object { $VideoExts.IndexOf($_.Extension.ToLower()) }
    foreach ($file in $vids) {
      if (-not $script:VideoIndex.ContainsKey($file.BaseName)) { $script:VideoIndex[$file.BaseName] = $file.FullName }
    }
    $others = Get-ChildItem -LiteralPath $f -File -ErrorAction SilentlyContinue |
              Where-Object { $OtherVideoExts -contains $_.Extension.ToLower() }
    foreach ($file in $others) {
      if (-not $script:OtherVideoIndex.ContainsKey($file.BaseName)) { $script:OtherVideoIndex[$file.BaseName] = $file.Name }
    }
  }
}

# Manufacturer part of a filter, same rules as the launcher:
#   all | Bally | Bally, Midway | !Bally, Midway (= all except these; "not Bally, Midway" works too)
function Get-MfgSpec([string]$spec) {
  $s = ([string]$spec).Trim()
  $neg = $false
  if ($s.StartsWith('!')) { $neg = $true; $s = $s.Substring(1).Trim() }
  elseif ($s.ToLower().StartsWith('not ')) { $neg = $true; $s = $s.Substring(4).Trim() }
  if ($s -eq '' -or $s -eq 'all') { return [pscustomobject]@{ All = $true; Negate = $false; Names = @() } }
  $names = @($s.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
  return [pscustomobject]@{ All = ($names.Count -eq 0); Negate = $neg; Names = $names }
}

function Format-MfgSpec($names, [bool]$negate) {
  $n = @($names | Where-Object { $_ })
  if ($n.Count -eq 0) { return 'all' }
  return ($(if ($negate) { '!' } else { '' })) + ($n -join ', ')
}

function Format-MfgDisplay([string]$spec) {
  $p = Get-MfgSpec $spec
  if ($p.All) { return (T 'mfg_all_short') }
  $txt = $p.Names -join ', '
  if ($p.Negate) { return (T 'mfg_not') + ' ' + $txt }
  return $txt
}

function Test-FilterMatch($t, $f) {
  if ($f.Stars -ne 'all' -and ($f.StarList -notcontains $t.Stars)) { return $false }
  $p = $f.MfgParsed
  if (-not $p.All) {
    $hit = $p.Names -contains $t.Manufacturer   # -contains ignores case, like the launcher
    if ($hit -eq $p.Negate) { return $false }
  }
  if ($t.Year -lt $f.From -or $t.Year -gt $f.To) { return $false }
  return $true
}

function Get-MatchCount($f) {
  $n = 0
  foreach ($t in $script:Tables) { if (Test-FilterMatch $t $f) { $n++ } }
  return $n
}

# ---------------------------------------------------------------------------
# Filter grid helpers
# ---------------------------------------------------------------------------
function Get-RowFilter($row) {
  $stars = @()
  for ($s = 0; $s -le 5; $s++) { if ($row.Cells["S$s"].Value -eq $true) { $stars += $s } }
  $starStr = if ($stars.Count -eq 0 -or $stars.Count -eq 6) { 'all' } else { $stars -join ',' }
  $name = ([string]$row.Cells['FName'].Value).Trim().Replace('|', '/')
  if ($name -eq '') { $name = '?' }
  # the cell shows a readable text, the INI form ("Bally, Midway" / "!Bally") is kept in its Tag
  $mfg = ([string]$row.Cells['Mfg'].Tag).Trim().Replace('|', '/')
  if ($mfg -eq '') { $mfg = 'all' }
  return [pscustomobject]@{
    Name = $name; Stars = $starStr; StarList = $stars; Mfg = $mfg; MfgParsed = (Get-MfgSpec $mfg)
    From = ConvertTo-IntOr ([string]$row.Cells['From'].Value) 0
    To   = ConvertTo-IntOr ([string]$row.Cells['To'].Value) 9999
  }
}

function Get-GridFilters {
  $out = @()
  foreach ($row in $script:Grid.Rows) { $out += (Get-RowFilter $row) }
  return $out
}

function Add-GridRow($f, [int]$at = -1) {
  $vals = New-Object System.Collections.ArrayList
  [void]$vals.Add($f.Name)
  $allowed = @()
  if ($f.Stars -ne 'all') { $allowed = @($f.Stars.Split(',') | ForEach-Object { ConvertTo-IntOr $_ -1 }) }
  for ($s = 0; $s -le 5; $s++) { [void]$vals.Add([bool]($allowed -contains $s)) }
  $mfg = if ($f.Mfg) { $f.Mfg } else { 'all' }
  [void]$vals.Add((Format-MfgDisplay $mfg))
  [void]$vals.Add([string]$f.From)
  [void]$vals.Add([string]$f.To)
  [void]$vals.Add('')
  if ($at -ge 0) {
    $script:Grid.Rows.Insert($at, $vals.ToArray())
    $idx = $at
  } else {
    $idx = $script:Grid.Rows.Add($vals.ToArray())
  }
  $script:Grid.Rows[$idx].Cells['Mfg'].Tag = $mfg
  Update-RowCount $script:Grid.Rows[$idx]
  return $idx
}

# Scales a small dialog like the main window (setup_scale)
function Set-DialogScale($dlg, [double]$f) {
  if ($f -le 1.01) { return }
  $all = @($dlg) + (Get-AllControls $dlg)
  $fonts = @{}
  foreach ($c in $all) { $fonts[$c] = $c.Font }
  $dlg.Scale((New-Object System.Drawing.SizeF([single]$f, [single]$f)))
  foreach ($c in $all) {
    $o = $fonts[$c]
    $c.Font = New-Object System.Drawing.Font($o.FontFamily, [single]($o.Size * $f), $o.Style)
  }
}

# Dialog: tick one or more manufacturers, "only these" or "all except these"
function Edit-RowManufacturers($row) {
  $cur = Get-MfgSpec ([string]$row.Cells['Mfg'].Tag)
  $dlg = New-Object System.Windows.Forms.Form
  $dlg.Text = T 'mfg_title'
  $dlg.Font = $FontUi
  $dlg.AutoScaleMode = 'None'
  $dlg.FormBorderStyle = 'FixedDialog'
  $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false
  $dlg.StartPosition = 'CenterParent'
  $dlg.ClientSize = New-Object System.Drawing.Size(380, 560)

  [void](New-Label $dlg (T 'mfg_hint') 12 10 356 36 $null $GrayText)
  $clb = New-Object System.Windows.Forms.CheckedListBox
  $clb.Location = New-Object System.Drawing.Point(12, 50)
  $clb.Size = New-Object System.Drawing.Size(356, 380)
  $clb.CheckOnClick = $true
  $clb.IntegralHeight = $false
  $names = @($script:Tables | ForEach-Object { $_.Manufacturer } | Where-Object { $_ -ne '' }) + @($cur.Names)
  foreach ($m in ($names | Sort-Object -Unique)) {
    $i = $clb.Items.Add($m)
    if ($cur.Names -contains $m) { $clb.SetItemChecked($i, $true) }
  }
  $dlg.Controls.Add($clb)

  $rbOnly = New-Object System.Windows.Forms.RadioButton
  $rbOnly.Text = T 'mfg_only'; $rbOnly.AutoSize = $true
  $rbOnly.Location = New-Object System.Drawing.Point(12, 440)
  $rbOnly.Checked = -not $cur.Negate
  $dlg.Controls.Add($rbOnly)
  $rbNot = New-Object System.Windows.Forms.RadioButton
  $rbNot.Text = T 'mfg_except'; $rbNot.AutoSize = $true
  $rbNot.Location = New-Object System.Drawing.Point(12, 466)
  $rbNot.Checked = $cur.Negate
  $dlg.Controls.Add($rbNot)

  $bClear = New-Button $dlg (T 'mfg_clear') 12 510 120
  $bClear.Add_Click({ for ($k = 0; $k -lt $clb.Items.Count; $k++) { $clb.SetItemChecked($k, $false) } }.GetNewClosure())
  $bOk = New-Button $dlg (T 'b_ok') 168 510 96
  $bOk.DialogResult = 'OK'
  $bCancel = New-Button $dlg (T 'b_cancel') 272 510 96
  $bCancel.DialogResult = 'Cancel'
  $dlg.AcceptButton = $bOk
  $dlg.CancelButton = $bCancel

  Set-DialogScale $dlg $script:Cfg.setup_scale
  if ($dlg.ShowDialog($form) -eq 'OK') {
    $picked = @($clb.CheckedItems | ForEach-Object { [string]$_ })
    $spec = Format-MfgSpec $picked $rbNot.Checked
    $row.Cells['Mfg'].Tag = $spec
    $display = Format-MfgDisplay $spec
    if ([string]$row.Cells['Mfg'].Value -ne $display) {
      $row.Cells['Mfg'].Value = $display      # raises CellValueChanged -> count, save, list
    } else {
      Update-RowCount $row; Request-Save; Update-TableList
    }
  }
  $dlg.Dispose()
}

function Update-RowCount($row) {
  $row.Cells['Count'].Value = [string](Get-MatchCount (Get-RowFilter $row))
}

function Select-GridRow([int]$i) {
  if ($i -lt 0 -or $i -ge $script:Grid.Rows.Count) { return }
  $script:Grid.CurrentCell = $script:Grid.Rows[$i].Cells['FName']
}

function Move-GridRow([int]$dir) {
  $cell = $script:Grid.CurrentCell
  if ($null -eq $cell) { return }
  $i = $cell.RowIndex
  $j = $i + $dir
  if ($j -lt 0 -or $j -ge $script:Grid.Rows.Count) { return }
  [void]$script:Grid.EndEdit()
  $f = Get-RowFilter $script:Grid.Rows[$i]
  $script:Grid.Rows.RemoveAt($i)
  [void](Add-GridRow $f $j)
  Select-GridRow $j
  Request-Save
}

# ---------------------------------------------------------------------------
# Right panel: table list and picture
# ---------------------------------------------------------------------------
# Filter of the table list: chosen in the drop-down on the Tables tab (first entry = all tables).
# Clicking a row on the Filters tab preselects that filter for the Tables tab.
function Get-ActiveFilter {
  $c = $script:CmbListFilter
  if ($null -eq $c -or $c.SelectedIndex -le 0) { return $null }
  $i = $c.SelectedIndex - 1
  if ($i -ge $script:Grid.Rows.Count) { return $null }
  return (Get-RowFilter $script:Grid.Rows[$i])
}

function Update-ListFilterCombo {
  $c = $script:CmbListFilter
  if ($null -eq $c) { return }
  $script:FillingFilterCombo = $true
  $keep = $c.SelectedIndex
  if ($null -ne $script:ListFilterRow -and $script:ListFilterRow -ge 0) { $keep = $script:ListFilterRow + 1; $script:ListFilterRow = $null }
  $c.Items.Clear()
  [void]$c.Items.Add((T 'list_filter_all'))
  foreach ($row in $script:Grid.Rows) { [void]$c.Items.Add(([string]$row.Cells['FName'].Value).Trim()) }
  if ($keep -lt 0 -or $keep -ge $c.Items.Count) { $keep = 0 }
  $c.SelectedIndex = $keep
  $script:FillingFilterCombo = $false
}

# Sorting by a column of the table list (click on the header; again = other direction)
$script:SortCol = 0; $script:SortDesc = $false
function Get-SortedTables {
  $key = switch ($script:SortCol) {
    0 { { $_.Title } }
    1 { { $_.Manufacturer } }
    2 { { $_.Year } }
    3 { { $_.Stars } }
    4 { { [int]($script:ImageIndex.ContainsKey($_.Base) -or $script:VideoIndex.ContainsKey($_.Base)) } }
    5 { { if ($_.Vpx -ne '') { $_.Vpx } else { 'A' } } }
  }
  return @($script:Tables | Sort-Object -Property @{ Expression = $key; Descending = $script:SortDesc }, @{ Expression = { $_.Title } })
}
function Update-SortMarks {
  $lv = $script:ListTables
  for ($i = 0; $i -lt $lv.Columns.Count; $i++) {
    $txt = $lv.Columns[$i].Text -replace ' [\u25B2\u25BC]$', ''
    if ($i -eq $script:SortCol) { $txt += ' ' + $(if ($script:SortDesc) { [char]0x25BC } else { [char]0x25B2 }) }
    $lv.Columns[$i].Text = $txt
  }
}

function Update-TableList {
  $f = Get-ActiveFilter
  $onlyMissing = $script:ChkMissing.Checked
  $lv = $script:ListTables
  $lv.BeginUpdate()
  $lv.Items.Clear()
  $count = 0
  $tf = Expand-LauncherPath $script:Cfg.table_folder
  foreach ($t in (Get-SortedTables)) {
    if ($null -ne $f -and -not (Test-FilterMatch $t $f)) { continue }
    $found = ($null -ne $script:LastFound -and $script:LastFound.ContainsKey($t.Filename.ToLower()))
    if ($script:ChkFound.Checked -and -not $found) { continue }
    $hasPic = $script:ImageIndex.ContainsKey($t.Base)
    $hasVid = $script:VideoIndex.ContainsKey($t.Base)
    $has = $hasPic -or $hasVid
    if ($onlyMissing -and $has) { continue }
    if ($script:ChkNoVariant.Checked -and $t.Vpx -ne '') { continue }
    $lacks = ($t.Manufacturer -eq '' -or $t.Year -le 0 -or $t.Title -eq '')
    if ($script:ChkLacks.Checked -and -not $lacks) { continue }
    # orphan: in tables.csv, but the .vpx is not in the tables folder (any more)
    $orphan = ($tf -ne '' -and -not [System.IO.File]::Exists([System.IO.Path]::Combine($tf, $t.Filename)))
    if ($script:ChkOrphans.Checked -and -not $orphan) { continue }
    $item = New-Object System.Windows.Forms.ListViewItem($t.Title)
    $item.UseItemStyleForSubItems = $false
    [void]$item.SubItems.Add($t.Manufacturer)
    [void]$item.SubItems.Add($(if ($t.Year -gt 0) { [string]$t.Year } else { '-' }))
    [void]$item.SubItems.Add(([string][char]0x2605) * $t.Stars)
    $mark = @()
    if ($hasPic) { $mark += [string][char]0x2714 }
    if ($hasVid) { $mark += [string][char]0x25B6 }
    [void]$item.SubItems.Add($(if ($has) { $mark -join ' ' } else { '-' }))
    # start file (.bat with the table's name): has priority, chooses VPX itself
    $bat = ($tf -ne '' -and [System.IO.File]::Exists([System.IO.Path]::Combine($tf, [System.IO.Path]::ChangeExtension($t.Filename, '.bat'))))
    [void]$item.SubItems.Add($(if ($bat) { '.bat' } elseif ($t.Vpx -ne '') { $t.Vpx } else { '(A)' }))
    if (-not $has) { foreach ($si in $item.SubItems) { $si.ForeColor = [System.Drawing.Color]::FromArgb(170, 60, 60) } }
    if ($found) { foreach ($si in $item.SubItems) { $si.BackColor = [System.Drawing.Color]::FromArgb(220, 245, 220) } }   # found by the last search
    # missing title / manufacturer / year: that cell in light orange
    $lackColor = [System.Drawing.Color]::FromArgb(255, 224, 178)
    if ($t.Title -eq '') { $item.SubItems[0].BackColor = $lackColor }
    if ($t.Manufacturer -eq '') { $item.SubItems[1].BackColor = $lackColor }
    if ($t.Year -le 0) { $item.SubItems[2].BackColor = $lackColor }
    $item.ToolTipText = $t.Filename   # with the sub folder, if there is one
    if ($bat) { $item.ToolTipText += "`n" + (T 'start_file_tip') }
    if ($orphan) {   # struck through and gray, the whole row
      if ($null -eq $script:OrphanFont) { $script:OrphanFont = New-Object System.Drawing.Font($lv.Font, [System.Drawing.FontStyle]::Strikeout) }
      foreach ($si in $item.SubItems) { $si.Font = $script:OrphanFont; $si.ForeColor = [System.Drawing.Color]::FromArgb(130, 130, 130); $si.BackColor = [System.Drawing.Color]::FromArgb(235, 235, 235) }
      $item.ToolTipText += "`n" + (T 'orphan_tip')
    }
    $item.Tag = $t
    [void]$lv.Items.Add($item)
    $count++
  }
  $lv.EndUpdate()
  Fit-TableColumns
  Update-SortMarks
  if ($null -ne $f) { $script:LblList.Text = (T 'list_filter') -f $f.Name, $count }
  else { $script:LblList.Text = (T 'list_all') -f $count }
  if ($lv.Items.Count -gt 0) { $lv.Items[0].Selected = $true } else { Show-Picture $null }
}

# Right-click in the table list: set the VPX variant of all selected tables, save tables.csv
function Set-SelectedVariant([string]$v) {
  $items = @($script:ListTables.SelectedItems)
  if ($items.Count -eq 0) { return }
  foreach ($it in $items) {
    $t = $it.Tag
    $t.Vpx = $v
    $t.Row | Add-Member -NotePropertyName VPX -NotePropertyValue $v -Force
    $it.SubItems[5].Text = $v
  }
  Backup-TablesCsv
  if (Save-TablesCsv) {
    $script:Status.ForeColor = [System.Drawing.Color]::FromArgb(40, 130, 60)
    $script:Status.Text = (T 'csv_saved') -f (Get-Date -Format 'HH:mm:ss')
  }
  if ($script:ChkNoVariant.Checked) { Update-TableList }
  Update-Steps
}

# ---------------------------------------------------------------------------
# Table list editor (experiment, version 28): search tables, fill in, edit, delete
# Everything is written to tables.csv immediately (Save-TablesCsv keeps encoding, order and
# all columns). Before the first change of a session a copy goes to tables_backup\.
# ---------------------------------------------------------------------------

# Manufacturers known for "Fill in": built in + manufacturers already in tables.csv +
# an optional brands.txt next to the setup (one name per line)
$BuiltInBrands = @('Alvin G', 'American Pinball', 'Apple Time', 'Atari', 'Automaticos', 'Bally', 'Bell Games',
  'Bill Port', 'Brunswick', 'Capcom', 'Chicago Coin', 'Cirsa', 'Culik Pinball', 'Data East', 'Eletromatic',
  'Game Plan', 'Geiger', 'Gottlieb', 'Grand Products', 'Hankin', 'IDSA', 'Inder', 'International Concepts',
  'J. Esteban', 'Jersey Jack', 'Jolotronics', 'Jocmatic S.A.', 'Juegos Populares', 'LTD do Brasil', 'MAC',
  'Maresa', 'Midway', 'Original', 'Petaco', 'Playbar', 'Peyper', 'Playmatic', 'Premier', 'Recel',
  'Recreativos Franco', 'Rowamet', 'Sega', 'Segasa', 'Sonic', 'Spinball', 'Spooky', 'Spooky Pinball',
  'Sportmatic', 'Staal', 'Stern', 'Taito do Brasil', 'Tecnoplay', 'Video Dens', 'Williams', 'Zaccaria')

function Get-BrandRegex {
  $set = @{}
  foreach ($b in $BuiltInBrands) { $set[$b.ToLower()] = $b }
  foreach ($r in $script:CsvRows) { $m = ([string]$r.Manufacturer).Trim(); if ($m -ne '' -and $m.Length -ge 3) { if (-not $set.ContainsKey($m.ToLower())) { $set[$m.ToLower()] = $m } } }
  $extra = Join-Path $Root 'brands.txt'
  if (Test-Path -LiteralPath $extra) {
    foreach ($l in [System.IO.File]::ReadAllLines($extra)) { $m = $l.Trim(); if ($m -ne '' -and -not $m.StartsWith(';')) { $set[$m.ToLower()] = $m } }
  }
  $script:BrandNames = $set
  # longest names first ("Spooky Pinball" before "Spooky"), whole words only ("MAC" not in "Machine")
  $alt = ($set.Values | Sort-Object { -$_.Length } | ForEach-Object { [regex]::Escape($_) }) -join '|'
  return New-Object System.Text.RegularExpressions.Regex("(?<![A-Za-z])($alt)(?![A-Za-z])", 'IgnoreCase')
}

# Title / manufacturer / year from "Name (Manufacturer Year) ..." - file name first, then folder.
# Same idea as ExtractBrandAndYear in the maintenance workbook: years 19xx/20xx, the current year
# is ignored when an older one is there too (it is usually the date of the mod).
function Get-GuessedInfo([string]$filename, $brandRx) {
  $tp = Get-TablePath $filename
  $base = [System.IO.Path]::GetFileNameWithoutExtension($tp.File)
  # folder first: with the VPX 10.9 layout it is usually the clean "Name (Manufacturer Year)"
  $sources = @(); if ($tp.Folder -ne '') { $sources += $tp.Folder }; $sources += $base
  $title = ''
  foreach ($s in $sources) {
    $i = $s.IndexOf('(')
    if ($i -gt 0) { $title = $s.Substring(0, $i); break }
  }
  if ($title -eq '') { $title = $base -replace '_', ' ' }
  $title = $title.Trim() -replace '^\d+_', ''                         # "659010112_VRRoom..."
  $title = $title -replace '(?i)^vr\s*_?room\s*', ''                  # "VR ROOM Name", "VRRoomName"
  $title = ($title.Trim(' ', '-', '_') -replace '(?i)\s+vr$', '').Trim(' ', '-', '_', ',')
  if ($title -notmatch '\s' -and $title.Length -gt 6) { $title = $title -creplace '([a-z])([A-Z])', '$1 $2' }   # "AbraCaDabra"
  $mfg = ''
  foreach ($s in $sources) {
    # inside the brackets first: "(Spooky Pinball 2014)" - then the whole name
    foreach ($part in @([regex]::Matches($s, '\(([^()]*)\)') | ForEach-Object { $_.Groups[1].Value }) + @($s)) {
      $m = $brandRx.Match($part)
      if ($m.Success) { $mfg = $script:BrandNames[$m.Groups[1].Value.ToLower()]; break }
    }
    if ($mfg -ne '') { break }
  }
  $year = ''
  $now = (Get-Date).Year
  $getYears = {
    param($text)
    $ys = @([regex]::Matches($text, '(?<!\d)(19\d\d|20\d\d)(?!\d)') | ForEach-Object { [int]$_.Value } | Where-Object { $_ -le $now } | Select-Object -Unique)
    if ($ys.Count -gt 1) { $ys = @($ys | Where-Object { $_ -ne $now }) }
    return ,$ys
  }
  foreach ($s in $sources) {   # a year inside the brackets wins ("2001 (Gottlieb 1971)" -> 1971)
    foreach ($m in [regex]::Matches($s, '\(([^()]*)\)')) { $ys = & $getYears $m.Groups[1].Value; if ($ys.Count) { $year = [string]$ys[0]; break } }
    if ($year -ne '') { break }
  }
  if ($year -eq '') { foreach ($s in $sources) { $ys = & $getYears $s; if ($ys.Count) { $year = [string]$ys[0]; break } } }
  return [pscustomobject]@{ Title = $title; Manufacturer = $mfg; Year = $year }
}

# Fill the row's empty fields (or all three with -Overwrite). Returns $true if something changed.
function Set-RowGuess($row, $brandRx, [switch]$Overwrite) {
  $g = Get-GuessedInfo ([string]$row.Filename) $brandRx
  $changed = $false
  foreach ($p in 'Title', 'Manufacturer', 'Year') {
    $cur = ([string]$row.$p).Trim()
    if (($Overwrite -or $cur -eq '') -and $g.$p -ne '' -and $g.$p -ne $cur) {
      $row | Add-Member -NotePropertyName $p -NotePropertyValue $g.$p -Force; $changed = $true
    }
  }
  if (([string]$row.Stars).Trim() -eq '') { $row | Add-Member -NotePropertyName Stars -NotePropertyValue '0' -Force; $changed = $true }
  return $changed
}

# Copy of tables.csv before the first change of this setup session
function Backup-TablesCsv {
  if ($script:CsvBackupDone -or -not (Test-Path -LiteralPath $CsvPath)) { return }
  try {
    $dir = Join-Path $Root 'tables_backup'
    if (-not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir) }
    Copy-Item -LiteralPath $CsvPath -Destination (Join-Path $dir ('tables_setup_' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.csv'))
    $script:CsvBackupDone = $true
  } catch { }
}

function Show-CsvSaved([string]$extra = '') {
  $script:Status.ForeColor = [System.Drawing.Color]::FromArgb(40, 130, 60)
  $script:Status.Text = ((T 'csv_saved') -f (Get-Date -Format 'HH:mm:ss')) + $(if ($extra) { '  ' + $extra } else { '' })
}

# After rows were added or removed: read everything again and redraw (selection kept by file name)
function Update-AfterCsvChange([string]$selectFile = '') {
  Import-Tables
  Update-ImageIndex
  foreach ($row in $script:Grid.Rows) { Update-RowCount $row }
  Update-TableList
  Update-Steps
  if ($selectFile -ne '') {
    foreach ($it in $script:ListTables.Items) {
      if ($it.Tag.Filename -ieq $selectFile) {
        $script:ListTables.SelectedItems.Clear(); $it.Selected = $true; $it.EnsureVisible(); break
      }
    }
  }
}

function New-CsvRow([string]$filename) {
  $o = [ordered]@{}
  foreach ($h in $script:CsvHeader) { $o[$h] = '' }
  foreach ($h in 'Title', 'Manufacturer', 'Year', 'Filename', 'Stars', 'VPX') { if (-not $o.Contains($h)) { $o[$h] = '' } }
  $o['Filename'] = $filename
  return [pscustomobject]$o
}

# "Search tables" (like UpdateVPXTableList in the maintenance workbook):
#   *.vpx in the tables folder and one sub folder level (VPX 10.9 layout, hidden folders skipped)
#   new table          -> new row, filled in from the file / folder name
#   table moved        -> Filename of its row is updated (stars, variant, title stay)
#   same name twice    -> nothing is changed, the duplicates are listed
#   row without file   -> only reported (use "Remove from list" to drop it)
function Invoke-TableSearch {
  $tf = Expand-LauncherPath $script:Cfg.table_folder
  if ($tf -eq '' -or -not [System.IO.Directory]::Exists($tf)) {
    [void][System.Windows.Forms.MessageBox]::Show((T 'ts_nofolder'), (T 'title'), 'OK', 'Warning'); return
  }
  $script:Status.ForeColor = $GrayText; $script:Status.Text = T 'ts_busy'; [System.Windows.Forms.Application]::DoEvents()
  $disk = @{}; $dups = New-Object System.Collections.ArrayList
  $add = {
    param($base, $rel)
    $k = $base.ToLower()
    if ($disk.ContainsKey($k)) { [void]$dups.Add($disk[$k] + '  /  ' + $rel) } else { $disk[$k] = $rel }
  }
  foreach ($f in [System.IO.Directory]::GetFiles($tf, '*.vpx')) {
    $n = [System.IO.Path]::GetFileName($f); & $add ([System.IO.Path]::GetFileNameWithoutExtension($n)) $n
  }
  foreach ($d in [System.IO.Directory]::GetDirectories($tf)) {
    $di = New-Object System.IO.DirectoryInfo($d)
    if (($di.Attributes -band [System.IO.FileAttributes]::Hidden) -ne 0) { continue }
    foreach ($f in [System.IO.Directory]::GetFiles($d, '*.vpx')) {
      $n = [System.IO.Path]::GetFileName($f); & $add ([System.IO.Path]::GetFileNameWithoutExtension($n)) ($di.Name + '\' + $n)
    }
  }
  $inCsv = @{}
  foreach ($r in $script:CsvRows) {
    $raw = ([string]$r.Filename).Trim(); if ($raw -eq '') { continue }
    $k = [System.IO.Path]::GetFileNameWithoutExtension((Get-TablePath $raw).File).ToLower()
    if ($inCsv.ContainsKey($k)) { [void]$dups.Add('tables.csv: ' + ([string]$inCsv[$k].Filename) + '  /  ' + $raw) } else { $inCsv[$k] = $r }
  }
  if ($dups.Count -gt 0) {
    $script:Status.Text = ''
    $txt = ((T 'ts_dups') -f $dups.Count) + "`r`n`r`n" + (($dups | Select-Object -First 20) -join "`r`n")
    [void][System.Windows.Forms.MessageBox]::Show($txt, (T 'title'), 'OK', 'Warning'); return
  }
  if ($script:CsvHeader.Count -eq 0) {   # no tables.csv yet: start one (UTF-8 with BOM, like Excel)
    $script:CsvHeader = @('Title', 'Manufacturer', 'Year', 'Filename', 'Stars', 'VPX')
    $script:CsvEncoding = 'UTF-8 (BOM)'
  }
  $rx = Get-BrandRegex
  $rows = New-Object System.Collections.ArrayList; foreach ($r in $script:CsvRows) { [void]$rows.Add($r) }
  $nNew = 0; $nMoved = 0; $moved = @(); $firstNew = ''; $newNames = @()
  $script:LastFound = @{}
  foreach ($k in ($disk.Keys | Sort-Object)) {
    $rel = $disk[$k]
    if ($inCsv.ContainsKey($k)) {
      $r = $inCsv[$k]
      if ((Get-TablePath ([string]$r.Filename)).Rel -ine $rel) {
        if ($moved.Count -lt 15) { $moved += ([string]$r.Filename) + '  ->  ' + $rel }
        $r | Add-Member -NotePropertyName Filename -NotePropertyValue $rel -Force
        $script:LastFound[$rel.ToLower()] = $true
        $nMoved++
      }
    } else {
      $r = New-CsvRow $rel
      [void](Set-RowGuess $r $rx)
      [void]$rows.Add($r); $nNew++
      if ($firstNew -eq '') { $firstNew = $rel }
      $script:LastFound[$rel.ToLower()] = $true
      if ($newNames.Count -lt 20) { $newNames += [System.IO.Path]::GetFileNameWithoutExtension($rel) + '   ->   ' + $r.Title + ' | ' + $r.Manufacturer + ' | ' + $r.Year }
    }
  }
  $missing = 0
  foreach ($k in $inCsv.Keys) { if (-not $disk.ContainsKey($k)) { $missing++ } }
  if ($nNew -gt 0 -or $nMoved -gt 0) {
    Backup-TablesCsv
    $script:CsvRows = @($rows)
    if (-not (Save-TablesCsv)) { return }
  }
  # found tables: green in the list, and the list shows only them until the box is unticked
  $script:ChkFound.Visible = ($script:LastFound.Count -gt 0)
  $script:ChkFound.Text = (T 'only_found') -f $script:LastFound.Count
  $script:ChkFound.Checked = ($script:LastFound.Count -gt 0)
  Update-AfterCsvChange $firstNew
  Show-CsvSaved
  $txt = (T 'ts_done') -f $disk.Count, $nNew, $nMoved, $missing
  if ($newNames.Count) { $txt += "`r`n`r`n" + (T 'ts_new') + "`r`n" + ($newNames -join "`r`n") + $(if ($nNew -gt 20) { "`r`n..." } else { '' }) }
  if ($script:LastFound.Count) { $txt += "`r`n`r`n" + (T 'ts_shown') }
  if ($moved.Count) { $txt += "`r`n`r`n" + (T 'ts_moved') + "`r`n" + ($moved -join "`r`n") }
  if ($missing) { $txt += "`r`n`r`n" + (T 'ts_missing') }
  [void][System.Windows.Forms.MessageBox]::Show($txt, (T 'title'), 'OK', 'Information')
}

# "Fill in": empty Title / Manufacturer / Year / Stars of all tables (or overwrite for the selected ones)
function Invoke-FillIn([switch]$SelectedOverwrite) {
  $rx = Get-BrandRegex
  $n = 0
  if ($SelectedOverwrite) {
    $targets = @($script:ListTables.SelectedItems | ForEach-Object { $_.Tag.Row })
    if ($targets.Count -eq 0) { return }
    $ask = [System.Windows.Forms.MessageBox]::Show(((T 'fill_over_ask') -f $targets.Count), (T 'title'), 'YesNo', 'Question', 'Button2')
    if ($ask -ne 'Yes') { return }
  } else { $targets = $script:CsvRows }
  Backup-TablesCsv
  foreach ($r in $targets) {
    if (([string]$r.Filename).Trim() -eq '' -or -not (Get-TablePath ([string]$r.Filename)).Ok) { continue }
    if (Set-RowGuess $r $rx -Overwrite:$SelectedOverwrite) { $n++ }
  }
  $sel = if ($script:ListTables.SelectedItems.Count) { $script:ListTables.SelectedItems[0].Tag.Filename } else { '' }
  if ($n -gt 0) { if (-not (Save-TablesCsv)) { return } }
  Update-AfterCsvChange $sel
  Show-CsvSaved ((T 'fill_done') -f $n)
}

# Remove the selected rows from tables.csv (files stay)
function Remove-SelectedRows {
  $items = @($script:ListTables.SelectedItems); if ($items.Count -eq 0) { return }
  $ask = [System.Windows.Forms.MessageBox]::Show(((T 'rm_ask') -f $items.Count), (T 'title'), 'YesNo', 'Question', 'Button2')
  if ($ask -ne 'Yes') { return }
  $drop = @($items | ForEach-Object { $_.Tag.Row })
  Backup-TablesCsv
  $script:CsvRows = @($script:CsvRows | Where-Object { $r = $_; -not ($drop | Where-Object { [object]::ReferenceEquals($_, $r) }) })
  if (Save-TablesCsv) { Update-AfterCsvChange; Show-CsvSaved }
}

# Delete table (like DeleteTableEntryAndFiles): row + files into the recycle bin, after a question
#   own folder (VPX 10.9 layout) -> the whole folder (refused if another row uses it)
#   all tables in one folder      -> every file "<name>.*" next to the .vpx (.ini, .vbs, .directb2s,
#                                    .bat, picture, ... - not the files of a longer table name like "<name>.v2.vpx")
#   + the preview picture / video of the table found elsewhere (pictures folder, previews)
function Remove-SelectedTable {
  $items = @($script:ListTables.SelectedItems)
  if ($items.Count -ne 1) { [void][System.Windows.Forms.MessageBox]::Show((T 'del_one'), (T 'title')); return }
  $t = $items[0].Tag
  $tf = Expand-LauncherPath $script:Cfg.table_folder
  if ($tf -eq '' -or -not [System.IO.Directory]::Exists($tf)) { [void][System.Windows.Forms.MessageBox]::Show((T 'ts_nofolder'), (T 'title')); return }
  $dirs = @(); $files = @()
  if ($t.Folder -ne '') {
    foreach ($o in $script:Tables) {
      if (-not [object]::ReferenceEquals($o, $t) -and $o.Folder -ieq $t.Folder) {
        [void][System.Windows.Forms.MessageBox]::Show(((T 'del_shared') -f $t.Folder, $o.Filename), (T 'title'), 'OK', 'Warning'); return
      }
    }
    $d = [System.IO.Path]::Combine($tf, $t.Folder)
    if ([System.IO.Directory]::Exists($d)) { $dirs += $d }
  } else {
    $pre = $t.Base + '.'
    $longer = @($script:Tables | Where-Object { $_.Folder -eq '' -and $_.Base.Length -gt $t.Base.Length -and $_.Base.StartsWith($pre, 'OrdinalIgnoreCase') } | ForEach-Object { $_.Base + '.' })
    foreach ($f in [System.IO.Directory]::GetFiles($tf)) {
      $n = [System.IO.Path]::GetFileName($f)
      if (-not $n.StartsWith($pre, 'OrdinalIgnoreCase')) { continue }
      $other = $false; foreach ($l in $longer) { if ($n.StartsWith($l, 'OrdinalIgnoreCase')) { $other = $true } }
      if (-not $other) { $files += $f }
    }
  }
  foreach ($ix in $script:ImageIndex, $script:VideoIndex) {
    if ($ix.ContainsKey($t.Base)) {
      $p = $ix[$t.Base]
      $inside = $false; foreach ($d in $dirs) { if ($p.StartsWith($d + '\', 'OrdinalIgnoreCase')) { $inside = $true } }
      if (-not $inside -and -not ($files -contains $p)) { $files += $p }
    }
  }
  $list = @($dirs | ForEach-Object { $_ + '\  ' + (T 'del_folder') }) + @($files)
  if ($list.Count -eq 0) { $list = @(T 'del_nofiles') }
  $ask = [System.Windows.Forms.MessageBox]::Show(((T 'del_ask') -f $t.Base) + "`r`n`r`n" + (($list | Select-Object -First 25) -join "`r`n"), (T 'title'), 'YesNo', 'Warning', 'Button2')
  if ($ask -ne 'Yes') { return }
  Add-Type -AssemblyName Microsoft.VisualBasic
  $err = @()
  foreach ($d in $dirs) {
    try { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($d, 'OnlyErrorDialogs', 'SendToRecycleBin') } catch { $err += $d + ': ' + $_.Exception.Message }
  }
  foreach ($f in $files) {
    try { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($f, 'OnlyErrorDialogs', 'SendToRecycleBin') } catch { $err += $f + ': ' + $_.Exception.Message }
  }
  if ($err.Count) { [void][System.Windows.Forms.MessageBox]::Show(((T 'del_err') + "`r`n`r`n" + ($err -join "`r`n")), (T 'title'), 'OK', 'Error'); return }   # row stays
  Backup-TablesCsv
  $script:CsvRows = @($script:CsvRows | Where-Object { -not [object]::ReferenceEquals($_, $t.Row) })
  if (Save-TablesCsv) { Update-AfterCsvChange; Show-CsvSaved }
}

function Open-SelectedTableFolder {
  $items = @($script:ListTables.SelectedItems); if ($items.Count -eq 0) { return }
  $tf = Expand-LauncherPath $script:Cfg.table_folder
  $p = [System.IO.Path]::Combine($tf, $items[0].Tag.Filename)
  if ([System.IO.File]::Exists($p)) { Start-Process explorer.exe ('/select,"' + $p + '"') }
  elseif ([System.IO.Directory]::Exists([System.IO.Path]::GetDirectoryName($p))) { Start-Process explorer.exe ('"' + [System.IO.Path]::GetDirectoryName($p) + '"') }
}

# Edit a cell of the table list in place: double-click (or F2 for the title).
# Title, manufacturer, year: text box; stars 0-5 and VPX variant: drop-down. Enter or leaving the
# field saves, Esc cancels. Columns: 0 title, 1 manufacturer, 2 year, 3 stars, 4 preview, 5 VPX
function Start-CellEdit($item, [int]$col) {
  if ($null -eq $item -or $col -eq 4) { return }
  End-CellEdit $true
  $lv = $script:ListTables
  $t = $item.Tag
  $b = $item.SubItems[$col].Bounds
  if ($col -eq 0) { $b = New-Object System.Drawing.Rectangle($b.X, $b.Y, $lv.Columns[0].Width, $b.Height) }
  if ($col -eq 1) {
    # manufacturer: pick from the names already used (or type a new one)
    $c = New-Object System.Windows.Forms.ComboBox
    $c.DropDownStyle = 'DropDown'
    $names = @($script:Tables | ForEach-Object { $_.Manufacturer } | Where-Object { $_ -ne '' } | Sort-Object -Unique)
    foreach ($n in $names) { [void]$c.Items.Add($n) }
    $c.AutoCompleteMode = 'SuggestAppend'; $c.AutoCompleteSource = 'ListItems'
    $c.Text = $t.Manufacturer
    $c.Add_SelectionChangeCommitted({ $this.Text = [string]$this.SelectedItem; End-CellEdit $true })
  } elseif ($col -eq 3 -or $col -eq 5) {
    $c = New-Object System.Windows.Forms.ComboBox
    $c.DropDownStyle = 'DropDownList'
    if ($col -eq 3) { foreach ($s in 0..5) { [void]$c.Items.Add([string]$s) }; $c.SelectedItem = [string]$t.Stars }
    else { foreach ($v in '', 'A', 'B', 'C', 'D') { [void]$c.Items.Add($v) }; $c.SelectedItem = $t.Vpx }
    $c.Add_SelectionChangeCommitted({ End-CellEdit $true })
  } else {
    $c = New-Object System.Windows.Forms.TextBox
    $c.Text = switch ($col) { 0 { $t.Title } 1 { $t.Manufacturer } 2 { if ($t.Year -gt 0) { [string]$t.Year } else { '' } } }
  }
  $c.Font = $lv.Font
  $c.Bounds = $b
  $c.Tag = @{ Item = $item; Col = $col }
  $c.Add_KeyDown({
    if ($_.KeyCode -eq 'Enter') { $_.SuppressKeyPress = $true; End-CellEdit $true }
    elseif ($_.KeyCode -eq 'Escape') { $_.SuppressKeyPress = $true; End-CellEdit $false }
  })
  $c.Add_Leave({ End-CellEdit $true })
  $script:CellEditor = $c
  $lv.Controls.Add($c)
  $c.Focus()
  if ($c -is [System.Windows.Forms.TextBox]) { $c.SelectAll() }
  elseif ($c.DropDownStyle -eq 'DropDownList') { $c.DroppedDown = $true }
  else { $c.SelectAll() }
}

function End-CellEdit([bool]$save) {
  $c = $script:CellEditor
  if ($null -eq $c) { return }
  $script:CellEditor = $null
  $item = $c.Tag.Item; $col = $c.Tag.Col; $t = $item.Tag
  $val = if ($c -is [System.Windows.Forms.ComboBox] -and $c.DropDownStyle -eq 'DropDownList') { [string]$c.SelectedItem } else { $c.Text.Trim() }
  $script:ListTables.Controls.Remove($c)
  $c.Dispose()
  $script:ListTables.Focus()
  if (-not $save) { return }
  $prop = @('Title', 'Manufacturer', 'Year', 'Stars', '', 'VPX')[$col]
  if ($col -eq 2 -and $val -ne '') {
    $y = 0
    if (-not [int]::TryParse($val, [ref]$y) -or $y -lt 1900 -or $y -gt 2100) {
      $script:Status.ForeColor = [System.Drawing.Color]::FromArgb(190, 50, 50); $script:Status.Text = T 'edit_year_bad'; return
    }
  }
  if (([string]$t.Row.$prop).Trim() -eq $val) { return }
  Backup-TablesCsv
  $t.Row | Add-Member -NotePropertyName $prop -NotePropertyValue $val -Force
  switch ($col) {
    0 { $t.Title = $val; $item.Text = $val }
    1 { $t.Manufacturer = $val; $item.SubItems[1].Text = $val }
    2 { $t.Year = ConvertTo-IntOr $val 0; $item.SubItems[2].Text = $(if ($t.Year -gt 0) { [string]$t.Year } else { '-' }) }
    3 { $t.Stars = ConvertTo-IntOr $val 0; $item.SubItems[3].Text = ([string][char]0x2605) * $t.Stars }
    5 { $t.Vpx = $val; if ($item.SubItems[5].Text -ne '.bat') { $item.SubItems[5].Text = $(if ($val -ne '') { $val } else { '(A)' }) } }
  }
  if ($col -le 2) {   # orange cell for a missing title / manufacturer / year, as in Update-TableList
    $empty = @(($t.Title -eq ''), ($t.Manufacturer -eq ''), ($t.Year -le 0))[$col]
    $found = ($null -ne $script:LastFound -and $script:LastFound.ContainsKey($t.Filename.ToLower()))
    $item.SubItems[$col].BackColor = if ($empty) { [System.Drawing.Color]::FromArgb(255, 224, 178) } elseif ($found) { [System.Drawing.Color]::FromArgb(220, 245, 220) } else { $script:ListTables.BackColor }
  }
  if (Save-TablesCsv) { Show-CsvSaved }
  foreach ($row in $script:Grid.Rows) { Update-RowCount $row }
  Update-Steps
}

# ---------------------------------------------------------------------------
# Find similar tables (experiment, version 31): pairs of tables with a similar title.
# Similarity = 100 % minus the share of letters that would have to change (Levenshtein) after
# lower case, without punctuation and a leading "The". Pairs marked "intended" are kept in
# duplicates_ok.txt next to the setup (by file name without folder, so renaming folders is fine).
# The comparison runs in a small C# helper - plain PowerShell would take minutes.
# ---------------------------------------------------------------------------
function Initialize-DupFinder {   # compiled on first use only (takes a moment)
  if ('VpxDupFinder' -as [type]) { return }
  Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Text;
public static class VpxDupFinder {
  public static string Norm(string s) {
    if (s == null) return "";
    s = s.Trim().ToLowerInvariant();
    if (s.StartsWith("the ")) s = s.Substring(4);
    StringBuilder sb = new StringBuilder();
    foreach (char c in s) { if (char.IsLetterOrDigit(c)) sb.Append(c); }
    return sb.ToString();
  }
  public static int Similarity(string a, string b) {
    if (a.Length == 0 || b.Length == 0) return 0;
    int[] prev = new int[b.Length + 1], cur = new int[b.Length + 1];
    for (int j = 0; j <= b.Length; j++) prev[j] = j;
    for (int i = 1; i <= a.Length; i++) {
      cur[0] = i;
      for (int j = 1; j <= b.Length; j++) {
        int cost = a[i - 1] == b[j - 1] ? 0 : 1;
        cur[j] = Math.Min(Math.Min(prev[j] + 1, cur[j - 1] + 1), prev[j - 1] + cost);
      }
      int[] t = prev; prev = cur; cur = t;
    }
    return (int)Math.Round(100.0 * (1.0 - (double)prev[b.Length] / Math.Max(a.Length, b.Length)));
  }
  // returns i, j, percent for every pair with at least minPct (titles already normalised)
  public static int[] Pairs(string[] titles, int minPct) {
    List<int> res = new List<int>();
    for (int i = 0; i < titles.Length; i++) {
      for (int j = i + 1; j < titles.Length; j++) {
        string a = titles[i], b = titles[j];
        if (a.Length == 0 || b.Length == 0) continue;
        int la = a.Length, lb = b.Length;
        // quick skip: the length difference alone already keeps it below minPct
        if (100.0 * (1.0 - (double)Math.Abs(la - lb) / Math.Max(la, lb)) < minPct) continue;
        int p = Similarity(a, b);
        if (p >= minPct) { res.Add(i); res.Add(j); res.Add(p); }
      }
    }
    return res.ToArray();
  }
}
'@
}

$DupOkPath = Join-Path $Root 'duplicates_ok.txt'
function Get-DupKey($a, $b) {
  $x = @($a.Base.ToLower(), $b.Base.ToLower()) | Sort-Object
  return $x[0] + ' | ' + $x[1]
}
function Read-DupOk {
  $h = @{}
  if (Test-Path -LiteralPath $DupOkPath) {
    foreach ($l in [System.IO.File]::ReadAllLines($DupOkPath)) { $l = $l.Trim(); if ($l -ne '' -and -not $l.StartsWith(';')) { $h[$l.ToLower()] = $true } }
  }
  return $h
}
function Write-DupOk($h) {
  $lines = @('; Pairs of tables marked "intended" in the setup (Find similar tables). One pair per line:',
             '; file name 1 | file name 2  (without folder and .vpx). Delete a line to see the pair again.')
  $lines += @($h.Keys | Sort-Object)
  [System.IO.File]::WriteAllLines($DupOkPath, $lines, (New-Object System.Text.UTF8Encoding($true)))
}

function Show-DuplicateFinder($owner) {
  if ($null -ne $script:DupForm -and -not $script:DupForm.IsDisposed) { $script:DupForm.Activate(); return }
  End-CellEdit $true
  $owner.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
  Initialize-DupFinder
  $tabs = @($script:Tables)
  $script:DupTables = $tabs
  $norm = [string[]]@($tabs | ForEach-Object { [VpxDupFinder]::Norm($_.Title) })
  $raw = [VpxDupFinder]::Pairs($norm, 50)
  $pairs = New-Object System.Collections.ArrayList
  for ($k = 0; $k -lt $raw.Length; $k += 3) {
    $a = $tabs[$raw[$k]]; $b = $tabs[$raw[$k + 1]]
    [void]$pairs.Add([pscustomobject]@{ A = $a; B = $b; Pct = $raw[$k + 2]; SameMfg = ($a.Manufacturer -ieq $b.Manufacturer); Key = (Get-DupKey $a $b) })
  }
  $script:DupPairs = @($pairs | Sort-Object -Property @{ Expression = 'Pct'; Descending = $true }, @{ Expression = { $_.A.Title } })
  $script:DupOk = Read-DupOk
  $owner.Cursor = [System.Windows.Forms.Cursors]::Default

  $f = New-Object System.Windows.Forms.Form
  $script:DupForm = $f
  $f.Text = T 'dup_title'
  $f.Font = $owner.Font
  $f.StartPosition = 'CenterParent'
  $f.Size = New-Object System.Drawing.Size([int]($owner.Width * 0.7), [int]($owner.Height * 0.75))
  $f.MinimumSize = New-Object System.Drawing.Size(600, 350)
  $f.Owner = $owner
  $f.ShowInTaskbar = $false

  $top = New-Object System.Windows.Forms.FlowLayoutPanel
  $top.Dock = 'Top'; $top.AutoSize = $true; $top.Padding = New-Object System.Windows.Forms.Padding(8, 8, 8, 4); $top.WrapContents = $true
  $lblPct = New-Object System.Windows.Forms.Label; $lblPct.AutoSize = $true; $lblPct.Margin = New-Object System.Windows.Forms.Padding(0, 10, 6, 0)
  $trk = New-Object System.Windows.Forms.TrackBar
  $trk.Minimum = 50; $trk.Maximum = 100; $trk.TickFrequency = 5; $trk.SmallChange = 1; $trk.LargeChange = 5; $trk.Value = 85; $trk.Width = 260
  $chkMfg = New-Object System.Windows.Forms.CheckBox; $chkMfg.Text = T 'dup_same_mfg'; $chkMfg.Checked = $true; $chkMfg.AutoSize = $true; $chkMfg.Margin = New-Object System.Windows.Forms.Padding(16, 10, 6, 0)
  $chkOk = New-Object System.Windows.Forms.CheckBox; $chkOk.Text = T 'dup_show_ok'; $chkOk.AutoSize = $true; $chkOk.Margin = New-Object System.Windows.Forms.Padding(16, 10, 6, 0)
  $lblCount = New-Object System.Windows.Forms.Label; $lblCount.AutoSize = $true; $lblCount.Margin = New-Object System.Windows.Forms.Padding(16, 10, 6, 0); $lblCount.Font = New-Object System.Drawing.Font($f.Font, [System.Drawing.FontStyle]::Bold)
  $top.Controls.AddRange(@($lblPct, $trk, $chkMfg, $chkOk, $lblCount))

  $hint = New-Object System.Windows.Forms.Label
  $hint.Dock = 'Bottom'; $hint.Height = [int]($f.Font.Height * 2.6); $hint.Padding = New-Object System.Windows.Forms.Padding(8, 4, 8, 4)
  $hint.ForeColor = $GrayText; $hint.Text = T 'dup_hint'

  $lv = New-Object System.Windows.Forms.ListView
  $lv.Dock = 'Fill'; $lv.View = 'Details'; $lv.FullRowSelect = $true; $lv.MultiSelect = $true; $lv.HideSelection = $false; $lv.ShowItemToolTips = $true
  foreach ($c in @(@((T 'dup_c_pct'), 50), @((T 'dup_c_a'), 230), @((T 'dup_c_b'), 230), @((T 'lv_mfg'), 130), @((T 'dup_c_years'), 90))) { [void]$lv.Columns.Add($c[0], $c[1]) }
  $f.Controls.Add($lv); $f.Controls.Add($hint); $f.Controls.Add($top)

  # columns always fill the window: similarity, manufacturer and year fixed, the two titles share the rest
  $lv.Add_Resize({ Fit-DupColumns })
  $script:DupTrk = $trk; $script:DupLv = $lv; $script:DupChkMfg = $chkMfg; $script:DupChkOk = $chkOk
  $script:DupLblPct = $lblPct; $script:DupLblCount = $lblCount
  $trk.Add_ValueChanged({ Update-DupList })
  $chkMfg.Add_CheckedChanged({ Update-DupList })
  $chkOk.Add_CheckedChanged({ Update-DupList })

  # double-click: show both tables in the table list of the setup
  $lv.Add_MouseDoubleClick({
    $sel = @($script:DupLv.SelectedItems); if ($sel.Count -eq 0) { return }
    Select-TablesInList @($sel[0].Tag.A, $sel[0].Tag.B)
  })
  $menu = New-Object System.Windows.Forms.ContextMenuStrip
  $miShow = New-Object System.Windows.Forms.ToolStripMenuItem((T 'dup_show'))
  $miShow.Add_Click({ $sel = @($script:DupLv.SelectedItems); if ($sel.Count) { Select-TablesInList @($sel[0].Tag.A, $sel[0].Tag.B) } })
  $miOk = New-Object System.Windows.Forms.ToolStripMenuItem((T 'dup_mark_ok'))
  $miOk.Add_Click({
    foreach ($it in @($script:DupLv.SelectedItems)) { $script:DupOk[$it.Tag.Key] = $true }
    try { Write-DupOk $script:DupOk } catch { }
    Update-DupList
  })
  $miUndo = New-Object System.Windows.Forms.ToolStripMenuItem((T 'dup_unmark'))
  $miUndo.Add_Click({
    foreach ($it in @($script:DupLv.SelectedItems)) { $script:DupOk.Remove($it.Tag.Key) }
    try { Write-DupOk $script:DupOk } catch { }
    Update-DupList
  })
  [void]$menu.Items.AddRange(@($miShow, $miOk, $miUndo))
  $menu.Add_Opening({ if ($script:DupLv.SelectedItems.Count -eq 0) { $_.Cancel = $true } })
  $lv.ContextMenuStrip = $menu

  Update-DupList
  $f.Show($owner)
  Fit-DupColumns
}

function Fit-DupColumns {
  $lv = $script:DupLv
  if ($null -eq $lv -or $lv.Columns.Count -ne 5) { return }
  $em = $lv.Font.Height   # scales with the setup size
  $avail = $lv.Width - [System.Windows.Forms.SystemInformation]::VerticalScrollBarWidth - 2 * [System.Windows.Forms.SystemInformation]::Border3DSize.Width - 2
  $wPct = [int]($em * 4.5); $wMfg = [int]($em * 9); $wYear = [int]($em * 7.5)
  $rest = [Math]::Max(2 * $em * 6, $avail - $wPct - $wMfg - $wYear)
  $lv.Columns[0].Width = $wPct
  $lv.Columns[1].Width = [int][Math]::Floor($rest / 2)
  $lv.Columns[2].Width = $rest - [int][Math]::Floor($rest / 2)
  $lv.Columns[3].Width = $wMfg
  $lv.Columns[4].Width = $wYear
}

function Update-DupList {
    $trk = $script:DupTrk; $lv = $script:DupLv; $chkMfg = $script:DupChkMfg; $chkOk = $script:DupChkOk
    $lblPct = $script:DupLblPct; $lblCount = $script:DupLblCount
    $min = $trk.Value
    $lblPct.Text = (T 'dup_min') -f $min
    $lv.BeginUpdate(); $lv.Items.Clear()
    $n = 0
    foreach ($p in $script:DupPairs) {
      if ($p.Pct -lt $min) { continue }
      if ($chkMfg.Checked -and -not $p.SameMfg) { continue }
      $isOk = $script:DupOk.ContainsKey($p.Key)
      if ($isOk -and -not $chkOk.Checked) { continue }
      $it = New-Object System.Windows.Forms.ListViewItem(([string]$p.Pct + ' %' + $(if ($isOk) { '  ' + [char]0x2714 } else { '' })))
      [void]$it.SubItems.Add($p.A.Title); [void]$it.SubItems.Add($p.B.Title)
      [void]$it.SubItems.Add($(if ($p.SameMfg) { $p.A.Manufacturer } else { $p.A.Manufacturer + ' / ' + $p.B.Manufacturer }))
      $ya = if ($p.A.Year -gt 0) { [string]$p.A.Year } else { '-' }; $yb = if ($p.B.Year -gt 0) { [string]$p.B.Year } else { '-' }
      [void]$it.SubItems.Add($(if ($ya -eq $yb) { $ya } else { $ya + ' / ' + $yb }))
      $it.ToolTipText = $p.A.Filename + "`n" + $p.B.Filename
      if ($isOk) { $it.BackColor = [System.Drawing.Color]::FromArgb(205, 240, 205); $it.ToolTipText += "`n" + (T 'dup_is_ok') }   # marked as intended: green
      $it.Tag = $p
      [void]$lv.Items.Add($it); $n++
      if ($n -ge 2000) { break }
    }
    $lv.EndUpdate()
    $lblCount.Text = (T 'dup_count') -f $n
}

# Select the given tables in the table list (switch off the list's own "only ..." boxes if needed)
function Select-TablesInList($tables) {
  $want = @{}; foreach ($t in $tables) { $want[$t.Filename.ToLower()] = $true }
  $lv = $script:ListTables
  $visible = @($lv.Items | Where-Object { $want.ContainsKey($_.Tag.Filename.ToLower()) })
  if ($visible.Count -lt $want.Count) {
    foreach ($c in $script:ChkFound, $script:ChkLacks, $script:ChkMissing, $script:ChkNoVariant, $script:ChkOrphans) { if ($null -ne $c) { $c.Checked = $false } }
    $visible = @($lv.Items | Where-Object { $want.ContainsKey($_.Tag.Filename.ToLower()) })
  }
  $lv.SelectedItems.Clear()
  foreach ($it in $visible) { $it.Selected = $true }
  if ($visible.Count) { $visible[0].EnsureVisible(); $visible[0].Focused = $true }
  else { $script:Status.ForeColor = $GrayText; $script:Status.Text = T 'dup_not_in_list' }
}

# Table list columns always fill the visible width exactly, so there is never a horizontal
# scroll bar (whatever the setup size, Windows scaling or vertical scroll bar).
$script:ListColWeights = @(330, 120, 46, 76, 56, 40)   # title, manufacturer, year, stars, preview, VPX
function Fit-TableColumns {
  $lv = $script:ListTables
  if ($null -eq $lv -or $lv.Columns.Count -ne $script:ListColWeights.Count) { return }
  # Always leave room for the vertical scroll bar: it can appear only after the columns were
  # fitted (e.g. when a filter shows few tables first), which brought the horizontal bar back
  $avail = $lv.Width - [System.Windows.Forms.SystemInformation]::VerticalScrollBarWidth - 2 * [System.Windows.Forms.SystemInformation]::Border3DSize.Width - 2
  if ($avail -lt 100) { return }
  $total = 0; foreach ($w in $script:ListColWeights) { $total += $w }
  $used = 0
  for ($i = 1; $i -lt $lv.Columns.Count; $i++) {
    $w = [int][Math]::Floor($script:ListColWeights[$i] * $avail / $total)
    $lv.Columns[$i].Width = $w
    $used += $w
  }
  $lv.Columns[0].Width = $avail - $used   # the title takes the rest
}

function Show-Picture($t) {
  if ($null -ne $script:Picture.Image) {
    $old = $script:Picture.Image
    $script:Picture.Image = $null
    $old.Dispose()
  }
  $script:LblPicMsg.Visible = $true
  $script:LblPicInfo.Text = ''
  $script:LblPicName.Text = ''
  if ($null -eq $t) { $script:LblPicMsg.Text = T 'pick_table'; return }

  $script:LblPicName.Text = $t.Base
  $vidInfo = ''
  if ($script:VideoIndex.ContainsKey($t.Base)) {
    $vname = [System.IO.Path]::GetFileName($script:VideoIndex[$t.Base])
    $vidInfo = (T 'vid_also') -f $vname
  } elseif ($script:OtherVideoIndex.ContainsKey($t.Base)) {
    $vidInfo = (T 'vid_convert') -f $script:OtherVideoIndex[$t.Base]
  }
  if (-not $script:ImageIndex.ContainsKey($t.Base)) {
    if ($script:VideoIndex.ContainsKey($t.Base)) {
      $vname = [System.IO.Path]::GetFileName($script:VideoIndex[$t.Base])
      $script:LblPicMsg.Text = (T 'vid_only') -f $vname
      $script:LblPicInfo.Text = $vidInfo
    } else {
      $script:LblPicMsg.Text = (T 'no_pic') -f $t.Base
      $script:LblPicInfo.Text = $vidInfo
    }
    return
  }
  $path = $script:ImageIndex[$t.Base]
  if ($path.ToLower().EndsWith('.webp')) { $script:LblPicMsg.Text = T 'webp_pic'; return }

  try {
    # Load via memory (no file lock) and keep only a small copy for the window
    $bytes = [System.IO.File]::ReadAllBytes($path)
    $ms = New-Object System.IO.MemoryStream(, $bytes)
    $img = [System.Drawing.Image]::FromStream($ms)
    $w = $img.Width; $h = $img.Height
    $th = [Math]::Min(900, $h)
    $tw = [Math]::Max(1, [int]($w * $th / $h))
    $script:Picture.Image = New-Object System.Drawing.Bitmap($img, $tw, $th)
    $img.Dispose(); $ms.Dispose()
    $script:LblPicMsg.Visible = $false
    $ratio = ($w / $h) / (2.0 / 3.0)
    if ([Math]::Abs($ratio - 1.0) -gt 0.02) { $script:LblPicInfo.Text = (T 'pic_not23') -f $w, $h }
    else { $script:LblPicInfo.Text = (T 'pic_info') -f $w, $h }
    if ($vidInfo) { $script:LblPicInfo.Text += "`r`n" + $vidInfo }
  } catch {
    $script:LblPicMsg.Text = $_.Exception.Message
  }
}

# ---------------------------------------------------------------------------
# Getting started: step states
# ---------------------------------------------------------------------------
function Set-Step($step, [bool]$ok, [string]$text) {
  $step.Icon.Text = if ($ok) { [string][char]0x2714 } else { [string][char]0x25CB }
  $step.Icon.ForeColor = if ($ok) { [System.Drawing.Color]::FromArgb(40, 150, 60) } else { [System.Drawing.Color]::Gray }
  $step.Text.Text = $text
}

function Update-Steps {
  $c = $script:Cfg
  $exe = Expand-LauncherPath $c.vpx_exe_a
  if ($exe -ne '' -and [System.IO.File]::Exists($exe)) {
    # tables whose variant has no (existing) program would not start
    $okVariant = @{}
    foreach ($v in 'A', 'B', 'C', 'D') {
      $p = Expand-LauncherPath $c['vpx_exe_' + $v.ToLower()]
      $okVariant[$v] = ($p -ne '' -and [System.IO.File]::Exists($p))
    }
    $bad = @{}
    $tf = Expand-LauncherPath $c.table_folder
    foreach ($t in $script:Tables) {
      # a start file (.bat with the table's name) has priority and chooses VPX itself
      if ($tf -ne '' -and [System.IO.File]::Exists([System.IO.Path]::Combine($tf, [System.IO.Path]::ChangeExtension($t.Filename, '.bat')))) { continue }
      $v = if ($t.Vpx -ne '') { $t.Vpx } else { 'A' }
      if (-not $okVariant[$v]) { if ($bad.ContainsKey($v)) { $bad[$v]++ } else { $bad[$v] = 1 } }
    }
    if ($bad.Count -eq 0) { Set-Step $script:Steps[0] $true ((T 's1_ok') -f $exe) }
    else {
      $n = 0; foreach ($k in $bad.Keys) { $n += $bad[$k] }
      Set-Step $script:Steps[0] $false ((T 's1_variants') -f $exe, $n, (($bad.Keys | Sort-Object) -join ', '))
    }
  }
  else { Set-Step $script:Steps[0] $false (T 's1_bad') }

  $folder = Expand-LauncherPath $c.table_folder
  if (-not (Test-Path -LiteralPath $CsvPath)) { Set-Step $script:Steps[1] $false (T 's2_nocsv') }
  elseif ($folder -eq '' -or -not [System.IO.Directory]::Exists($folder)) { Set-Step $script:Steps[1] $false (T 's2_nofolder') }
  else {
    $missing = 0
    foreach ($t in $script:Tables) { if (-not [System.IO.File]::Exists([System.IO.Path]::Combine($folder, $t.Filename))) { $missing++ } }
    $missing += @($script:InvalidTables).Count   # Filename not allowed (absolute path, "..", 2+ folders)
    if ($missing -eq 0) { Set-Step $script:Steps[1] ($script:Tables.Count -gt 0) ((T 's2_ok') -f $script:Tables.Count) }
    else { Set-Step $script:Steps[1] $false ((T 's2_some') -f $script:Tables.Count, $missing) }
  }

  $withAny = 0; $withPic = 0; $withVid = 0
  foreach ($t in $script:Tables) {
    $p = $script:ImageIndex.ContainsKey($t.Base); $v = $script:VideoIndex.ContainsKey($t.Base)
    if ($p) { $withPic++ }
    if ($v) { $withVid++ }
    if ($p -or $v) { $withAny++ }
  }
  Set-Step $script:Steps[2] ($script:Tables.Count -gt 0 -and $withAny -eq $script:Tables.Count) ((T 's3_text') -f $withAny, $script:Tables.Count, $withPic, $withVid)

  Set-Step $script:Steps[3] ($script:Grid.Rows.Count -gt 0) ((T 's4_text') -f $script:Grid.Rows.Count)

  $hasExe = [System.IO.File]::Exists($LauncherExe)
  Set-Step $script:Steps[4] $hasExe $(if ($hasExe) { T 's5_text' } else { T 's5_missing' })
  $script:Steps[4].Button.Enabled = $hasExe
}

# ---------------------------------------------------------------------------
# Saving (debounced: every change is saved half a second later)
# ---------------------------------------------------------------------------
function Request-Save {
  if ($script:Loading) { return }
  $script:SaveTimer.Stop()
  $script:SaveTimer.Start()
}

function Save-Now {
  $script:SaveTimer.Stop()
  try {
    Write-Settings
    $script:Status.ForeColor = [System.Drawing.Color]::FromArgb(40, 130, 60)
    $script:Status.Text = (T 'saved') -f (Get-Date -Format 'HH:mm:ss')
  } catch {
    $script:Status.ForeColor = [System.Drawing.Color]::FromArgb(190, 40, 40)
    $script:Status.Text = (T 'err') + ': ' + $_.Exception.Message
  }
  if ($script:PathsDirty) {
    $script:PathsDirty = $false
    Update-ImageIndex
    foreach ($row in $script:Grid.Rows) { Update-RowCount $row }
    Update-TableList
  }
  Update-Steps
}

# ---------------------------------------------------------------------------
# Small UI helpers
# ---------------------------------------------------------------------------
$FontUi    = New-Object System.Drawing.Font('Segoe UI', 9)
$FontBold  = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
$FontIcon  = New-Object System.Drawing.Font('Segoe UI Symbol', 12, [System.Drawing.FontStyle]::Bold)
$GrayText  = [System.Drawing.Color]::FromArgb(100, 100, 100)

function New-Label($parent, [string]$text, [int]$x, [int]$y, [int]$w, [int]$h, $font = $null, $color = $null) {
  $l = New-Object System.Windows.Forms.Label
  $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, $y); $l.Size = New-Object System.Drawing.Size($w, $h)
  if ($font) { $l.Font = $font }
  if ($color) { $l.ForeColor = $color }
  $parent.Controls.Add($l)
  return $l
}

function New-Button($parent, [string]$text, [int]$x, [int]$y, [int]$w, [int]$h = 30) {
  $b = New-Object System.Windows.Forms.Button
  $b.Text = $text; $b.Location = New-Object System.Drawing.Point($x, $y); $b.Size = New-Object System.Drawing.Size($w, $h)
  $parent.Controls.Add($b)
  return $b
}

function New-TextBox($parent, [string]$text, [int]$x, [int]$y, [int]$w) {
  $t = New-Object System.Windows.Forms.TextBox
  $t.Text = $text; $t.Location = New-Object System.Drawing.Point($x, $y); $t.Width = $w
  $parent.Controls.Add($t)
  return $t
}

function New-TabPage($tabs, [string]$text) {
  $p = New-Object System.Windows.Forms.TabPage
  $p.Text = $text
  $p.UseVisualStyleBackColor = $true
  $tabs.TabPages.Add($p)
  return $p
}

# ---------------------------------------------------------------------------
# Window size: everything is laid out for 100 % and scaled afterwards
# ---------------------------------------------------------------------------
function Get-AllControls($ctl) {
  $list = @()
  foreach ($c in $ctl.Controls) { $list += $c; $list += Get-AllControls $c }
  return $list
}

function Set-UiScale($form, [double]$f) {
  if ($f -le 1.01) { return }
  # never larger than the screen
  $wa = [System.Windows.Forms.Screen]::FromControl($form).WorkingArea
  $maxF = [Math]::Min(($wa.Width - 20) / $form.Width, ($wa.Height - 20) / $form.Height)
  if ($f -gt $maxF) { $f = $maxF }
  if ($f -le 1.01) { return }

  # remember the original fonts and column widths first, then set every value once
  # (fonts are inherited, scaling them one by one would scale some twice)
  $all = @($form) + (Get-AllControls $form)
  $fonts = @{}
  foreach ($c in $all) { $fonts[$c] = $c.Font }
  $gridCols = @(); foreach ($col in $script:Grid.Columns) { $gridCols += ,@($col, $col.Width, $col.MinimumWidth) }
  $lvCols = @(); foreach ($col in $script:ListTables.Columns) { $lvCols += ,@($col, $col.Width) }

  $form.SuspendLayout()
  $form.Scale((New-Object System.Drawing.SizeF([single]$f, [single]$f)))
  foreach ($c in $all) {
    $o = $fonts[$c]
    $c.Font = New-Object System.Drawing.Font($o.FontFamily, [single]($o.Size * $f), $o.Style)
  }
  foreach ($g in $gridCols) {
    $g[0].MinimumWidth = [int]($g[2] * $f)
    if ($g[0].AutoSizeMode -ne 'Fill') { $g[0].Width = [int]($g[1] * $f) }
  }
  $script:Grid.ColumnHeadersHeight = [int](28 * $f)
  $script:Grid.RowTemplate.Height = [int](26 * $f)
  foreach ($row in $script:Grid.Rows) { $row.Height = [int](26 * $f) }
  foreach ($l in $lvCols) { $l[0].Width = [int]($l[1] * $f) }
  $form.ResumeLayout()
}

# ---------------------------------------------------------------------------
# Window (rebuilt when the language changes)
# ---------------------------------------------------------------------------
$script:Restart  = $true
$script:StartTab = 0

try {
  while ($script:Restart) {
    $script:Restart    = $false
    $script:Loading    = $true
    $script:PathsDirty = $false
    $script:Cfg  = Read-Settings
    $script:Lang = if ($script:Cfg.language.ToLower().Contains('deutsch')) { $Texts.de } else { $Texts.en }
    Import-Tables
    Update-ImageIndex

    $form = New-Object System.Windows.Forms.Form
    $form.AutoScaleMode = 'None'
    $form.Text = T 'title'
    $pv = Get-PackageVersion
    if ($pv) { $form.Text += '  -  Version ' + $pv }
    $form.Font = $FontUi
    $form.ClientSize = New-Object System.Drawing.Size(1390, 820)
    $form.FormBorderStyle = 'FixedSingle'
    $form.MaximizeBox = $false
    $form.StartPosition = 'CenterScreen'
    $icoPath = Join-Path $Root 'VPX_VR_Launcher_Setup.ico'
    if (-not (Test-Path -LiteralPath $icoPath)) { $icoPath = Join-Path $Root 'VPX_VR_Launcher.ico' }
    if (Test-Path -LiteralPath $icoPath) { try { $form.Icon = New-Object System.Drawing.Icon($icoPath) } catch { } }
    Update-SetupShortcut

    $script:SaveTimer = New-Object System.Windows.Forms.Timer
    $script:SaveTimer.Interval = 500
    $script:SaveTimer.Add_Tick({ Save-Now })

    # ---------------- Tabs (left) ----------------
    $script:Tabs = New-Object System.Windows.Forms.TabControl
    $script:Tabs.Location = New-Object System.Drawing.Point(10, 10)
    $script:Tabs.Size = New-Object System.Drawing.Size(1370, 740)   # full width: the table list has its own tab
    $form.Controls.Add($script:Tabs)

    $tabStart   = New-TabPage $script:Tabs (T 'tab_start')
    $tabPaths   = New-TabPage $script:Tabs (T 'tab_paths')
    $tabDisplay = New-TabPage $script:Tabs (T 'tab_display')
    $script:TabFilters = New-TabPage $script:Tabs (T 'tab_filters')
    $script:TabTables  = New-TabPage $script:Tabs (T 'tab_tables')

    # ---- Getting started ----
    [void](New-Label $tabStart (T 'intro') 12 12 610 52)
    $script:Steps = @()
    $stepDefs = @(
      @{ t = 's1_title'; b = 'btn_paths' }, @{ t = 's2_title'; b = 'btn_paths' }, @{ t = 's3_title'; b = 's3_btn' },
      @{ t = 's4_title'; b = 's4_btn' },    @{ t = 's5_title'; b = 's5_btn' }
    )
    $y = 76
    foreach ($d in $stepDefs) {
      $icon  = New-Label $tabStart '' 12 ($y - 3) 26 26 $FontIcon
      [void](New-Label $tabStart (T $d.t) 40 $y 560 20 $FontBold)
      $txt   = New-Label $tabStart '' 40 ($y + 22) 580 36 $null $GrayText
      $btn   = New-Button $tabStart (T $d.b) 40 ($y + 60) 230
      $script:Steps += [pscustomobject]@{ Icon = $icon; Text = $txt; Button = $btn }
      $y += 112
    }
    $script:Steps[0].Button.Add_Click({ $script:Tabs.SelectedIndex = 1 })
    $script:Steps[1].Button.Add_Click({ $script:Tabs.SelectedIndex = 1 })
    $script:Steps[2].Button.Add_Click({ $script:ChkMissing.Checked = $true; $script:Tabs.SelectedTab = $script:TabTables })
    $script:Steps[3].Button.Add_Click({ $script:Tabs.SelectedTab = $script:TabFilters })
    $script:Steps[4].Button.Add_Click({
      [void]$script:Grid.EndEdit()
      if ($script:SaveTimer.Enabled) { Save-Now }
      Start-Process -FilePath $LauncherExe -WorkingDirectory $Root
    })

    # ---- Paths ----
    # four VPX programs, one row each: letter | name | program ... | options
    [void](New-Label $tabPaths (T 'p_vpx_head') 12 10 600 20 $FontBold)
    [void](New-Label $tabPaths (T 'p_vpx_name') 36 32 96 18 $null $GrayText)
    [void](New-Label $tabPaths (T 'p_vpx_prog') 136 32 300 18 $null $GrayText)
    [void](New-Label $tabPaths (T 'p_vpx_opts') 516 32 106 18 $null $GrayText)
    $script:VpxRows = @{}
    $vy = 52
    foreach ($v in 'a', 'b', 'c', 'd') {
      [void](New-Label $tabPaths $v.ToUpper() 12 ($vy + 3) 20 20 $FontBold)
      $tLabel = New-TextBox $tabPaths $script:Cfg['vpx_label_' + $v] 36 $vy 94
      $tExe   = New-TextBox $tabPaths $script:Cfg['vpx_exe_' + $v] 136 $vy 334
      $bExe   = New-Button $tabPaths '...' 474 ($vy - 2) 36 26
      $tArgs  = New-TextBox $tabPaths $script:Cfg['vpx_args_' + $v] 516 $vy 106
      foreach ($ctl in $tLabel, $tExe, $bExe, $tArgs) { $ctl.Tag = $v }
      $tLabel.Add_TextChanged({ $script:Cfg['vpx_label_' + $this.Tag] = $this.Text.Trim(); Request-Save })
      $tExe.Add_TextChanged({ $script:Cfg['vpx_exe_' + $this.Tag] = $this.Text.Trim(); $script:PathsDirty = $true; Request-Save })
      $tArgs.Add_TextChanged({ $script:Cfg['vpx_args_' + $this.Tag] = $this.Text.Trim(); Request-Save })
      $bExe.Add_Click({
        $box = $script:VpxRows[$this.Tag]
        $dlg = New-Object System.Windows.Forms.OpenFileDialog
        $dlg.Title = T 'p_pick_exe'
        $dlg.Filter = 'VPinballX (*.exe)|*.exe'
        $cur = Expand-LauncherPath $box.Text
        if ($cur -ne '' -and [System.IO.File]::Exists($cur)) { $dlg.InitialDirectory = [System.IO.Path]::GetDirectoryName($cur); $dlg.FileName = [System.IO.Path]::GetFileName($cur) }
        if ($dlg.ShowDialog($this.FindForm()) -eq 'OK') { $box.Text = $dlg.FileName }
      })
      $script:VpxRows[$v] = $tExe
      $vy += 32
    }
    [void](New-Label $tabPaths (T 'p_vpx_hint') 36 ($vy + 2) 586 36 $null $GrayText)

    $chkClose = New-Object System.Windows.Forms.CheckBox
    $chkClose.Text = T 'p_close'; $chkClose.AutoSize = $true
    $chkClose.Location = New-Object System.Drawing.Point(12, 226)
    $chkClose.Checked = $script:Cfg.close_vpx_editor
    $tabPaths.Controls.Add($chkClose)

    [void](New-Label $tabPaths (T 'p_helpers') 12 256 610 20)
    $txtHelpers = New-TextBox $tabPaths $script:Cfg.helper_processes 12 276 610

    [void](New-Label $tabPaths (T 'p_tables') 12 312 600 20 $FontBold)
    $txtTables = New-TextBox $tabPaths $script:Cfg.table_folder 12 334 560
    $btnTables = New-Button $tabPaths '...' 578 332 44 26

    $chkSame = New-Object System.Windows.Forms.CheckBox
    $chkSame.Text = T 'p_same'; $chkSame.Location = New-Object System.Drawing.Point(12, 366); $chkSame.AutoSize = $true
    $chkSame.Checked = ($script:Cfg.image_folder -eq '')
    $tabPaths.Controls.Add($chkSame)

    [void](New-Label $tabPaths (T 'p_pics') 12 396 600 20 $FontBold)
    $txtPics = New-TextBox $tabPaths $script:Cfg.image_folder 12 418 560
    $btnPics = New-Button $tabPaths '...' 578 416 44 26
    $txtPics.Enabled = -not $chkSame.Checked
    $btnPics.Enabled = -not $chkSame.Checked

    [void](New-Label $tabPaths (T 'p_hint') 12 488 610 130 $null $GrayText)

    $chkClose.Add_CheckedChanged({ $script:Cfg.close_vpx_editor = $chkClose.Checked; Request-Save })
    $txtHelpers.Add_TextChanged({ $script:Cfg.helper_processes = $txtHelpers.Text.Trim(); Request-Save })

    $txtTables.Add_TextChanged({ $script:Cfg.table_folder = $txtTables.Text.Trim(); $script:PathsDirty = $true; Request-Save })
    $txtPics.Add_TextChanged({
      if (-not $chkSame.Checked) { $script:Cfg.image_folder = $txtPics.Text.Trim(); $script:PathsDirty = $true; Request-Save }
    })
    $chkSame.Add_CheckedChanged({
      $txtPics.Enabled = -not $chkSame.Checked
      $btnPics.Enabled = -not $chkSame.Checked
      $script:Cfg.image_folder = if ($chkSame.Checked) { '' } else { $txtPics.Text.Trim() }
      $script:PathsDirty = $true
      Request-Save
    })
    $pickFolder = {
      param($box)
      $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
      $cur = Expand-LauncherPath $box.Text
      if ($cur -ne '' -and [System.IO.Directory]::Exists($cur)) { $dlg.SelectedPath = $cur }
      if ($dlg.ShowDialog($form) -eq 'OK') { $box.Text = $dlg.SelectedPath }
    }
    $btnTables.Add_Click({ & $pickFolder $txtTables })
    $btnPics.Add_Click({ & $pickFolder $txtPics })

    # ---- Display ----
    [void](New-Label $tabDisplay (T 'd_lang') 12 14 260 22)
    $cmbLang = New-Object System.Windows.Forms.ComboBox
    $cmbLang.DropDownStyle = 'DropDownList'
    $cmbLang.Location = New-Object System.Drawing.Point(290, 11); $cmbLang.Width = 200
    $langFiles = @(Get-ChildItem -LiteralPath $Root -Filter '*.ini' -File | Where-Object {
      $_.Name -ne 'launcher_settings.ini' -and (Select-String -LiteralPath $_.FullName -Pattern 'header_tables' -Quiet)
    } | ForEach-Object { $_.Name })
    if ($langFiles -notcontains $script:Cfg.language) { $langFiles += $script:Cfg.language }
    foreach ($lf in $langFiles) { [void]$cmbLang.Items.Add($lf) }
    $cmbLang.SelectedItem = $script:Cfg.language
    $tabDisplay.Controls.Add($cmbLang)

    [void](New-Label $tabDisplay (T 'd_rows') 12 46 260 22)
    $cmbRows = New-Object System.Windows.Forms.ComboBox
    $cmbRows.DropDownStyle = 'DropDownList'
    $cmbRows.Location = New-Object System.Drawing.Point(290, 43); $cmbRows.Width = 80
    for ($r = 3; $r -le 21; $r += 2) { [void]$cmbRows.Items.Add([string]$r) }
    $rows = [Math]::Max(3, [Math]::Min(21, [int]$script:Cfg.visible_rows))
    if ($rows % 2 -eq 0) { $rows-- }
    $cmbRows.SelectedItem = [string]$rows
    $tabDisplay.Controls.Add($cmbRows)

    $chkEndless = New-Object System.Windows.Forms.CheckBox
    $chkEndless.Text = T 'd_endless'; $chkEndless.AutoSize = $true
    $chkEndless.Location = New-Object System.Drawing.Point(12, 76)
    $chkEndless.Checked = $script:Cfg.endless_scroll
    $tabDisplay.Controls.Add($chkEndless)

    $chkEndlessF = New-Object System.Windows.Forms.CheckBox
    $chkEndlessF.Text = T 'd_endless_f'; $chkEndlessF.AutoSize = $true
    $chkEndlessF.Location = New-Object System.Drawing.Point(12, 98)
    $chkEndlessF.Checked = $script:Cfg.endless_filters
    $tabDisplay.Controls.Add($chkEndlessF)

    [void](New-Label $tabDisplay (T 'd_preview') 12 128 260 22)
    $cmbPrev = New-Object System.Windows.Forms.ComboBox
    $cmbPrev.DropDownStyle = 'DropDownList'
    $cmbPrev.Location = New-Object System.Drawing.Point(290, 125); $cmbPrev.Width = 200
    $prevKeys = @('right', 'left', 'off')
    [void]$cmbPrev.Items.Add((T 'd_right')); [void]$cmbPrev.Items.Add((T 'd_left')); [void]$cmbPrev.Items.Add((T 'd_off'))
    $cmbPrev.SelectedIndex = [Math]::Max(0, $prevKeys.IndexOf($script:Cfg.preview))
    $tabDisplay.Controls.Add($cmbPrev)

    [void](New-Label $tabDisplay (T 'd_angle') 12 160 260 22)
    $numAngle = New-Object System.Windows.Forms.NumericUpDown
    $numAngle.Location = New-Object System.Drawing.Point(290, 157); $numAngle.Width = 80
    $numAngle.Minimum = 0; $numAngle.Maximum = 60
    $numAngle.Value = [Math]::Max(0, [Math]::Min(60, [int]$script:Cfg.preview_angle))
    $tabDisplay.Controls.Add($numAngle)
    [void](New-Label $tabDisplay (T 'd_angle_hint') 12 184 610 20 $null $GrayText)
    $numAngle.Enabled = ($cmbPrev.SelectedIndex -ne 2)

    [void](New-Label $tabDisplay (T 'd_world') 12 214 260 22)
    $cmbWorld = New-Object System.Windows.Forms.ComboBox
    $cmbWorld.DropDownStyle = 'DropDownList'
    $cmbWorld.Location = New-Object System.Drawing.Point(290, 211); $cmbWorld.Width = 200
    $cmbWorld.Width = 330
    $worldKeys = @('sponge', 'cabinets', 'plain')
    [void]$cmbWorld.Items.Add((T 'd_world_sponge')); [void]$cmbWorld.Items.Add((T 'd_world_cab')); [void]$cmbWorld.Items.Add((T 'd_world_plain'))
    $cmbWorld.SelectedIndex = [Math]::Max(0, $worldKeys.IndexOf($script:Cfg.world))
    $tabDisplay.Controls.Add($cmbWorld)
    $cmbWorld.Add_SelectedIndexChanged({ $script:Cfg.world = $worldKeys[$cmbWorld.SelectedIndex]; Request-Save })

    [void](New-Label $tabPaths (T 'd_media') 12 454 134 22)
    $cmbMedia = New-Object System.Windows.Forms.ComboBox
    $cmbMedia.DropDownStyle = 'DropDownList'
    $cmbMedia.Location = New-Object System.Drawing.Point(150, 451); $cmbMedia.Width = 320
    $mediaKeys = @('image', 'video')
    [void]$cmbMedia.Items.Add((T 'd_media_image')); [void]$cmbMedia.Items.Add((T 'd_media_video'))
    $cmbMedia.SelectedIndex = [Math]::Max(0, $mediaKeys.IndexOf($script:Cfg.preview_media))
    $tabPaths.Controls.Add($cmbMedia)
    $cmbMedia.Add_SelectedIndexChanged({ $script:Cfg.preview_media = $mediaKeys[$cmbMedia.SelectedIndex]; Request-Save })

    [void](New-Label $tabDisplay (T 'd_scale') 12 246 270 22)
    $cmbScale = New-Object System.Windows.Forms.ComboBox
    $cmbScale.DropDownStyle = 'DropDownList'
    $cmbScale.Location = New-Object System.Drawing.Point(290, 243); $cmbScale.Width = 200
    $scaleKeys = @(1.0, 1.5, 2.0)
    foreach ($it in (T 'd_scale_items').Split('|')) { [void]$cmbScale.Items.Add($it) }
    $si = 0
    for ($k = 0; $k -lt $scaleKeys.Count; $k++) { if ([Math]::Abs($scaleKeys[$k] - $script:Cfg.setup_scale) -lt 0.01) { $si = $k } }
    $cmbScale.SelectedIndex = $si
    $tabDisplay.Controls.Add($cmbScale)
    $cmbScale.Add_SelectedIndexChanged({
      if ($script:Loading) { return }
      $script:Cfg.setup_scale = $scaleKeys[$cmbScale.SelectedIndex]
      Save-Now
      # rebuild the window in the new size
      $script:StartTab = $script:Tabs.SelectedIndex
      $script:Restart = $true
      $form.Close()
    })

    [void](New-Label $tabDisplay (T 'd_psize') 12 278 270 22)
    $cmbPSize = New-Object System.Windows.Forms.ComboBox
    $cmbPSize.DropDownStyle = 'DropDownList'
    $cmbPSize.Location = New-Object System.Drawing.Point(290, 275); $cmbPSize.Width = 200
    $psizeKeys = @(1.0, 1.5)
    foreach ($it in (T 'd_psize_items').Split('|')) { [void]$cmbPSize.Items.Add($it) }
    $cmbPSize.SelectedIndex = $(if ($script:Cfg.preview_scale -gt 1.25) { 1 } else { 0 })
    $tabDisplay.Controls.Add($cmbPSize)
    [void](New-Label $tabDisplay (T 'd_psize_hint') 12 302 610 20 $null $GrayText)
    $cmbPSize.Add_SelectedIndexChanged({ $script:Cfg.preview_scale = $psizeKeys[$cmbPSize.SelectedIndex]; Request-Save })

    # Key repeat (seconds): three number fields
    $repY = 330
    foreach ($rk in @(@('shift_repeat', 'd_rep_shift'), @('ctrl_repeat', 'd_rep_ctrl'), @('repeat_delay', 'd_rep_delay'))) {
      [void](New-Label $tabDisplay (T $rk[1]) 12 ($repY + 3) 340 22)
      $num = New-Object System.Windows.Forms.NumericUpDown
      $num.Location = New-Object System.Drawing.Point(360, $repY); $num.Width = 80
      $num.DecimalPlaces = 2; $num.Increment = [decimal]0.05
      $num.Minimum = 0; $num.Maximum = 5
      $num.Value = [decimal][Math]::Max(0.0, [Math]::Min(5.0, [double]$script:Cfg[$rk[0]]))
      $num.Tag = $rk[0]
      $num.Add_ValueChanged({ param($sender, $ev) $script:Cfg[$sender.Tag] = [double]$sender.Value; Request-Save })
      $tabDisplay.Controls.Add($num)
      $repY += 30
    }
    [void](New-Label $tabDisplay (T 'd_rep_hint') 12 ($repY + 2) 610 20 $null $GrayText)

    [void](New-Label $tabDisplay (T 'd_vfocus') 12 ($repY + 33) 340 22)
    $numVFocus = New-Object System.Windows.Forms.NumericUpDown
    $numVFocus.Location = New-Object System.Drawing.Point(360, ($repY + 30)); $numVFocus.Width = 80
    $numVFocus.Minimum = 0; $numVFocus.Maximum = 120
    $numVFocus.Value = [Math]::Max(0, [Math]::Min(120, [int]$script:Cfg.vpx_focus_seconds))
    $numVFocus.Add_ValueChanged({ $script:Cfg.vpx_focus_seconds = [int]$numVFocus.Value; Request-Save })
    $tabDisplay.Controls.Add($numVFocus)
    [void](New-Label $tabDisplay (T 'd_vfocus_hint') 12 ($repY + 56) 610 20 $null $GrayText)

    [void](New-Label $tabDisplay (T 'd_cab_folder') 12 ($repY + 88) 610 20)
    $txtCab = New-TextBox $tabDisplay $script:Cfg.cabinet_textures 12 ($repY + 110) 560
    $btnCab = New-Button $tabDisplay '...' 578 ($repY + 108) 44 26
    $btnCab.Add_Click({ & $pickFolder $txtCab })
    $txtCab.Add_TextChanged({ $script:Cfg.cabinet_textures = $txtCab.Text.Trim(); Request-Save })
    [void](New-Label $tabDisplay (T 'd_cab_count') 12 ($repY + 145) 340 22)
    $numCab = New-Object System.Windows.Forms.NumericUpDown
    $numCab.Location = New-Object System.Drawing.Point(360, ($repY + 142)); $numCab.Width = 80
    $numCab.Minimum = 1; $numCab.Maximum = 28
    $numCab.Value = [Math]::Max(1, [Math]::Min(28, [int]$script:Cfg.cabinet_count))
    $numCab.Add_ValueChanged({ $script:Cfg.cabinet_count = [int]$numCab.Value; Request-Save })
    $tabDisplay.Controls.Add($numCab)
    [void](New-Label $tabDisplay (T 'd_cab_size') 12 ($repY + 177) 340 22)
    $numCabSize = New-Object System.Windows.Forms.NumericUpDown
    $numCabSize.Location = New-Object System.Drawing.Point(360, ($repY + 174)); $numCabSize.Width = 80
    $numCabSize.DecimalPlaces = 1; $numCabSize.Increment = [decimal]0.5
    $numCabSize.Minimum = [decimal]0.5; $numCabSize.Maximum = 5
    $numCabSize.Value = [decimal][Math]::Max(0.5, [Math]::Min(5.0, [double]$script:Cfg.cabinet_size))
    $numCabSize.Add_ValueChanged({ $script:Cfg.cabinet_size = [double]$numCabSize.Value; Request-Save })
    $tabDisplay.Controls.Add($numCabSize)

    $cmbLang.Add_SelectedIndexChanged({
      if ($script:Loading) { return }
      $script:Cfg.language = [string]$cmbLang.SelectedItem
      Save-Now
      # rebuild the window in the new language
      $script:StartTab = $script:Tabs.SelectedIndex
      $script:Restart = $true
      $form.Close()
    })
    $cmbRows.Add_SelectedIndexChanged({ $script:Cfg.visible_rows = [int]$cmbRows.SelectedItem; Request-Save })
    $chkEndless.Add_CheckedChanged({ $script:Cfg.endless_scroll = $chkEndless.Checked; Request-Save })
    $chkEndlessF.Add_CheckedChanged({ $script:Cfg.endless_filters = $chkEndlessF.Checked; Request-Save })
    $cmbPrev.Add_SelectedIndexChanged({
      $script:Cfg.preview = $prevKeys[$cmbPrev.SelectedIndex]
      $numAngle.Enabled = ($cmbPrev.SelectedIndex -ne 2)
      Request-Save
    })
    $numAngle.Add_ValueChanged({ $script:Cfg.preview_angle = [int]$numAngle.Value; Request-Save })

    # ---- Filters ----
    [void](New-Label $script:TabFilters (T 'f_hint') 10 10 620 48 $null $GrayText)
    $script:Grid = New-Object System.Windows.Forms.DataGridView
    $grid = $script:Grid
    $grid.Location = New-Object System.Drawing.Point(10, 62)
    $grid.Size = New-Object System.Drawing.Size(620, 590)
    $grid.AllowUserToAddRows = $false
    $grid.AllowUserToDeleteRows = $false
    $grid.AllowUserToResizeRows = $false
    $grid.AllowUserToOrderColumns = $false
    $grid.RowHeadersVisible = $false
    $grid.ScrollBars = 'Vertical'
    $grid.SelectionMode = 'CellSelect'
    $grid.MultiSelect = $false
    $grid.EditMode = 'EditOnEnter'
    $grid.BackgroundColor = [System.Drawing.SystemColors]::Window
    $grid.ColumnHeadersHeightSizeMode = 'DisableResizing'
    $grid.ColumnHeadersHeight = 28
    $grid.RowTemplate.Height = 26

    $colName = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
    $colName.Name = 'FName'; $colName.HeaderText = T 'c_name'
    $colName.AutoSizeMode = 'Fill'; $colName.MinimumWidth = 90
    [void]$grid.Columns.Add($colName)
    for ($s = 0; $s -le 5; $s++) {
      $cs = New-Object System.Windows.Forms.DataGridViewCheckBoxColumn
      $cs.Name = "S$s"; $cs.HeaderText = "$s" + [char]0x2605; $cs.Width = 30
      $cs.SortMode = 'NotSortable'
      [void]$grid.Columns.Add($cs)
    }
    # Manufacturer: read-only text, a click opens the manufacturer dialog (several / all except)
    $script:MfgColumn = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
    $script:MfgColumn.Name = 'Mfg'; $script:MfgColumn.HeaderText = (T 'c_mfg') + ' ...'; $script:MfgColumn.Width = 110
    $script:MfgColumn.ReadOnly = $true
    $script:MfgColumn.DefaultCellStyle.ForeColor = [System.Drawing.Color]::FromArgb(40, 70, 160)
    $script:MfgColumn.ToolTipText = T 'mfg_title'
    [void]$grid.Columns.Add($script:MfgColumn)
    foreach ($def in @(@('From', 'c_from'), @('To', 'c_to'))) {
      $cy = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
      $cy.Name = $def[0]; $cy.HeaderText = T $def[1]; $cy.Width = 46; $cy.MaxInputLength = 4
      [void]$grid.Columns.Add($cy)
    }
    $colCount = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
    $colCount.Name = 'Count'; $colCount.HeaderText = T 'c_count'; $colCount.Width = 50; $colCount.ReadOnly = $true
    $colCount.DefaultCellStyle.ForeColor = $GrayText
    $colCount.DefaultCellStyle.Alignment = 'MiddleRight'
    [void]$grid.Columns.Add($colCount)
    foreach ($col in $grid.Columns) { $col.SortMode = 'NotSortable' }
    $script:TabFilters.Controls.Add($grid)

    foreach ($f in $script:Cfg.filters) { [void](Add-GridRow $f) }

    # tick boxes and manufacturer choices count immediately, not only when leaving the cell
    $script:ComboCommit = [System.EventHandler]{ [void]$script:Grid.CommitEdit([System.Windows.Forms.DataGridViewDataErrorContexts]::Commit) }
    $grid.Add_CurrentCellDirtyStateChanged({
      if ($script:Grid.IsCurrentCellDirty -and $script:Grid.CurrentCell -is [System.Windows.Forms.DataGridViewCheckBoxCell]) {
        [void]$script:Grid.CommitEdit([System.Windows.Forms.DataGridViewDataErrorContexts]::Commit)
      }
    })
    $grid.Add_EditingControlShowing({
      param($s, $e)
      if ($e.Control -is [System.Windows.Forms.ComboBox]) {
        $e.Control.Remove_SelectionChangeCommitted($script:ComboCommit)
        $e.Control.Add_SelectionChangeCommitted($script:ComboCommit)
      }
    })
    $grid.Add_CellValueChanged({
      param($s, $e)
      if ($script:Loading -or $e.RowIndex -lt 0) { return }
      $row = $script:Grid.Rows[$e.RowIndex]
      if ($script:Grid.Columns[$e.ColumnIndex].Name -ne 'Count') {
        Update-RowCount $row
        Request-Save
        if ($null -ne $script:Grid.CurrentCell -and $script:Grid.CurrentCell.RowIndex -eq $e.RowIndex) { Update-TableList }
      }
    })
    $grid.Add_DataError({ param($s, $e) $e.ThrowException = $false })
    $grid.Add_CellClick({
      param($s, $e)
      if ($e.RowIndex -lt 0 -or $e.ColumnIndex -lt 0) { return }
      if ($script:Grid.Columns[$e.ColumnIndex].Name -ne 'Mfg') { return }
      Edit-RowManufacturers $script:Grid.Rows[$e.RowIndex]
    })
    $script:LastRow = -1
    $grid.Add_CurrentCellChanged({
      if ($script:Loading) { return }
      $cell = $script:Grid.CurrentCell
      $r = if ($null -eq $cell) { -1 } else { $cell.RowIndex }
      if ($r -ne $script:LastRow) { $script:LastRow = $r; $script:ListFilterRow = $r }
    })

    $bx = 10; $by = 662
    $bAdd  = New-Button $script:TabFilters (T 'b_add')  $bx $by 110; $bx += 118
    $bDup  = New-Button $script:TabFilters (T 'b_dup')  $bx $by 110; $bx += 118
    $bDel  = New-Button $script:TabFilters (T 'b_del')  $bx $by 110; $bx += 150
    $bUp   = New-Button $script:TabFilters ((T 'b_up') + ' ' + [char]0x25B2) $bx $by 110; $bx += 118
    $bDown = New-Button $script:TabFilters ((T 'b_down') + ' ' + [char]0x25BC) $bx $by 110

    $bAdd.Add_Click({
      [void]$script:Grid.EndEdit()
      $i = Add-GridRow ([pscustomobject]@{ Name = (T 'new_filter'); Stars = 'all'; Mfg = 'all'; From = 0; To = 9999 })
      Select-GridRow $i
      $script:Grid.BeginEdit($true)
      Request-Save
    })
    $bDup.Add_Click({
      $cell = $script:Grid.CurrentCell
      if ($null -eq $cell) { return }
      [void]$script:Grid.EndEdit()
      $f = Get-RowFilter $script:Grid.Rows[$cell.RowIndex]
      $f.Name = $f.Name + ' (2)'
      $i = Add-GridRow $f ($cell.RowIndex + 1)
      Select-GridRow $i
      Request-Save
    })
    $bDel.Add_Click({
      $cell = $script:Grid.CurrentCell
      if ($null -eq $cell) { return }
      if ($script:Grid.Rows.Count -le 1) { [void][System.Windows.Forms.MessageBox]::Show($form, (T 'keep_one'), (T 'title')); return }
      [void]$script:Grid.EndEdit()
      $i = $cell.RowIndex
      $script:Grid.Rows.RemoveAt($i)
      Select-GridRow ([Math]::Min($i, $script:Grid.Rows.Count - 1))
      Request-Save
      Update-TableList
    })
    $bUp.Add_Click({ Move-GridRow -1 })
    $bDown.Add_Click({ Move-GridRow 1 })

    # ---------------- Tab "Tables": table list with preview (full width) ----------------
    $tt = $script:TabTables
    $script:LblList = New-Label $tt '' 8 12 300 22 $FontBold
    [void](New-Label $tt (T 'list_filter_lbl') 316 12 56 22)
    $script:CmbListFilter = New-Object System.Windows.Forms.ComboBox
    $script:CmbListFilter.DropDownStyle = 'DropDownList'
    $script:CmbListFilter.Location = New-Object System.Drawing.Point(374, 8)
    $script:CmbListFilter.Width = 230
    $tt.Controls.Add($script:CmbListFilter)
    $script:CmbListFilter.Add_SelectedIndexChanged({ if (-not $script:FillingFilterCombo) { Update-TableList } })
    # table list editor (experiment): search the tables folder, fill in from the file names
    $bSearch = New-Button $tt (T 'ts_btn') 636 6 124 26
    $bSearch.Add_Click({ End-CellEdit $true; Invoke-TableSearch })
    $bFill = New-Button $tt (T 'fill_btn') 766 6 124 26
    $bFill.Add_Click({ End-CellEdit $true; Invoke-FillIn })
    $tip = New-Object System.Windows.Forms.ToolTip
    $tip.SetToolTip($bSearch, (T 'ts_tip')); $tip.SetToolTip($bFill, (T 'fill_tip'))
    $bSimilar = New-Button $tt (T 'dup_btn') 896 6 172 26
    $bSimilar.Add_Click({ Show-DuplicateFinder $this.FindForm() })
    $tip.SetToolTip($bSimilar, (T 'dup_tip'))
    $script:ChkMissing = New-Object System.Windows.Forms.CheckBox
    $script:ChkMissing.Text = T 'only_missing'; $script:ChkMissing.AutoSize = $true
    $script:ChkMissing.Location = New-Object System.Drawing.Point(8, 38)
    $tt.Controls.Add($script:ChkMissing)
    $script:ChkMissing.Add_CheckedChanged({ Update-TableList })
    $script:ChkNoVariant = New-Object System.Windows.Forms.CheckBox
    $script:ChkNoVariant.Text = T 'only_novariant'; $script:ChkNoVariant.AutoSize = $true
    $script:ChkNoVariant.Location = New-Object System.Drawing.Point(330, 38)
    $tt.Controls.Add($script:ChkNoVariant)
    $script:ChkNoVariant.Add_CheckedChanged({ Update-TableList })
    $script:ChkLacks = New-Object System.Windows.Forms.CheckBox
    $script:ChkLacks.Text = T 'only_lacks'; $script:ChkLacks.AutoSize = $true
    $script:ChkLacks.Location = New-Object System.Drawing.Point(560, 38)
    $tt.Controls.Add($script:ChkLacks)
    $script:ChkLacks.Add_CheckedChanged({ Update-TableList })
    $script:ChkOrphans = New-Object System.Windows.Forms.CheckBox
    $script:ChkOrphans.Text = T 'only_orphans'; $script:ChkOrphans.AutoSize = $true
    $script:ChkOrphans.Location = New-Object System.Drawing.Point(860, 38)
    $tt.Controls.Add($script:ChkOrphans)
    $script:ChkOrphans.Add_CheckedChanged({ Update-TableList })
    $script:ChkFound = New-Object System.Windows.Forms.CheckBox
    $script:ChkFound.Text = T 'only_found'; $script:ChkFound.AutoSize = $true
    $script:ChkFound.Location = New-Object System.Drawing.Point(1078, 540)   # below the picture
    $script:ChkFound.Visible = $false
    $tt.Controls.Add($script:ChkFound)
    $script:ChkFound.Add_CheckedChanged({ Update-TableList })

    $script:ListTables = New-Object System.Windows.Forms.ListView
    $lv = $script:ListTables
    $lv.Location = New-Object System.Drawing.Point(8, 64)
    $lv.Size = New-Object System.Drawing.Size(1060, 618)
    $lv.View = 'Details'; $lv.FullRowSelect = $true; $lv.ShowItemToolTips = $true; $lv.MultiSelect = $true; $lv.HideSelection = $false
    [void]$lv.Columns.Add((T 'lv_title'), 138)
    [void]$lv.Columns.Add((T 'lv_mfg'), 80)
    [void]$lv.Columns.Add((T 'lv_year'), 40)
    [void]$lv.Columns.Add((T 'lv_stars'), 76)
    [void]$lv.Columns.Add((T 'lv_pic'), 64)
    [void]$lv.Columns.Add((T 'lv_vpx'), 34)
    $tt.Controls.Add($lv)
    $lv.Add_Resize({ End-CellEdit $true; Fit-TableColumns })
    $lv.Add_MouseDoubleClick({
      $h = $script:ListTables.HitTest($_.Location)
      if ($null -ne $h.Item -and $null -ne $h.SubItem) { Start-CellEdit $h.Item ($h.Item.SubItems.IndexOf($h.SubItem)) }
    })
    $lv.Add_KeyDown({
      if ($_.KeyCode -eq 'F2' -and $script:ListTables.SelectedItems.Count -gt 0) { Start-CellEdit $script:ListTables.SelectedItems[0] 0 }
    })
    [void](New-Label $tt (T 'list_hint') 8 686 1060 18 $null $GrayText)

    # right-click menu: VPX variant A-D (with the names from the Paths tab)
    $script:VariantMenu = New-Object System.Windows.Forms.ContextMenuStrip
    foreach ($v in 'A', 'B', 'C', 'D') {
      $mi = New-Object System.Windows.Forms.ToolStripMenuItem
      $mi.Tag = $v
      $mi.Add_Click({ Set-SelectedVariant $this.Tag })
      [void]$script:VariantMenu.Items.Add($mi)
    }
    [void]$script:VariantMenu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
    $miFill = New-Object System.Windows.Forms.ToolStripMenuItem((T 'menu_fill'))
    $miFill.Add_Click({ Invoke-FillIn -SelectedOverwrite })
    [void]$script:VariantMenu.Items.Add($miFill)
    $miOpen = New-Object System.Windows.Forms.ToolStripMenuItem((T 'menu_open'))
    $miOpen.Add_Click({ Open-SelectedTableFolder })
    [void]$script:VariantMenu.Items.Add($miOpen)
    [void]$script:VariantMenu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
    $miRemove = New-Object System.Windows.Forms.ToolStripMenuItem((T 'menu_remove'))
    $miRemove.Add_Click({ Remove-SelectedRows })
    [void]$script:VariantMenu.Items.Add($miRemove)
    $miDelete = New-Object System.Windows.Forms.ToolStripMenuItem((T 'menu_delete'))
    $miDelete.Add_Click({ Remove-SelectedTable })
    [void]$script:VariantMenu.Items.Add($miDelete)
    $script:VariantMenu.Add_Opening({
      foreach ($mi in $script:VariantMenu.Items) {
        if (@('A', 'B', 'C', 'D') -notcontains [string]$mi.Tag) { continue }
        $v = [string]$mi.Tag
        $name = $script:Cfg['vpx_label_' + $v.ToLower()]
        $exe = $script:Cfg['vpx_exe_' + $v.ToLower()]
        $txt = (T 'vpx_menu') -f $v
        if ($name -ne '') { $txt += '  -  ' + $name }
        if ($exe -eq '') { $txt += '  (' + (T 'vpx_menu_none') + ')' }
        $mi.Text = $txt
      }
      if ($script:ListTables.SelectedItems.Count -eq 0) { $_.Cancel = $true }
    })
    $lv.ContextMenuStrip = $script:VariantMenu
    # the picture follows the selection with a short delay: selecting many tables at once
    # (Shift) would otherwise load a picture for every single one
    $script:PicTimer = New-Object System.Windows.Forms.Timer
    $script:PicTimer.Interval = 120
    $script:PicTimer.Add_Tick({
      $script:PicTimer.Stop()
      if ($script:ListTables.SelectedItems.Count -gt 0) { Show-Picture $script:ListTables.SelectedItems[0].Tag }
    })
    $lv.Add_SelectedIndexChanged({ $script:PicTimer.Stop(); $script:PicTimer.Start() })
    $lv.Add_ColumnClick({
      End-CellEdit $true
      if ($_.Column -eq $script:SortCol) { $script:SortDesc = -not $script:SortDesc } else { $script:SortCol = $_.Column; $script:SortDesc = ($_.Column -in 2, 3) }
      Update-TableList
    })

    # dark picture area like the launcher (2:3)
    $picPanel = New-Object System.Windows.Forms.Panel
    $picPanel.Location = New-Object System.Drawing.Point(1078, 8)
    $picPanel.Size = New-Object System.Drawing.Size(276, 414)
    $picPanel.BackColor = [System.Drawing.Color]::FromArgb(30, 30, 30)
    $tt.Controls.Add($picPanel)
    $script:Picture = New-Object System.Windows.Forms.PictureBox
    $script:Picture.Dock = 'Fill'
    $script:Picture.SizeMode = 'Zoom'
    $picPanel.Controls.Add($script:Picture)
    $script:LblPicMsg = New-Object System.Windows.Forms.Label
    $script:LblPicMsg.Dock = 'Fill'
    $script:LblPicMsg.TextAlign = 'MiddleCenter'
    $script:LblPicMsg.ForeColor = [System.Drawing.Color]::FromArgb(200, 200, 200)
    $script:LblPicMsg.BackColor = [System.Drawing.Color]::Transparent
    $script:Picture.Controls.Add($script:LblPicMsg)
    $script:LblPicName = New-Label $tt '' 1078 428 276 40 $FontBold
    $script:LblPicInfo = New-Label $tt '' 1078 470 276 60 $null $GrayText

    # ---------------- Bottom ----------------
    $script:Status = New-Label $form (T 'ready') 12 758 1360 20 $null ([System.Drawing.Color]::FromArgb(40, 130, 60))
    [void](New-Label $form (T 'footer') 12 784 1360 20 $null $GrayText)

    $script:Tabs.Add_SelectedIndexChanged({
      if ($script:Tabs.SelectedTab -eq $script:TabTables) { Update-ListFilterCombo }
      Update-TableList
    })
    $form.Add_FormClosing({
      [void]$script:Grid.EndEdit()
      if ($script:SaveTimer.Enabled) { Save-Now }
    })

    Set-UiScale $form $script:Cfg.setup_scale
    Fit-TableColumns

    # initial state
    if ($grid.Rows.Count -gt 0) { Select-GridRow 0 }
    $script:Tabs.SelectedIndex = $script:StartTab
    $script:Loading = $false
    $script:LastRow = -1
    Update-Steps
    Update-TableList
    if ($script:CsvMigrated -gt 0) {
      $script:Status.ForeColor = [System.Drawing.Color]::FromArgb(40, 130, 60)
      $script:Status.Text = (T 'csv_migrated') -f $script:CsvMigrated
    }

    [void]$form.ShowDialog()
    $script:SaveTimer.Dispose()
    $form.Dispose()
  }
} catch {
  [void][System.Windows.Forms.MessageBox]::Show(
    "Setup error:`r`n`r`n" + $_.Exception.Message + "`r`n`r`n" + $_.InvocationInfo.PositionMessage,
    'VPX VR Launcher - Setup', 'OK', 'Error')
}
