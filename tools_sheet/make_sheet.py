# Product sheets DE/EN for the VPX VR Launcher.
# Usage: python make_sheet.py de 26   -> build/VPX-VR-Launcher-Produktblatt-DE.html
#        then print the HTML to PDF with Chrome:
#        chrome --headless --no-pdf-header-footer --print-to-pdf=build/<name>.pdf build/<name>.html
import json, sys, os
BASE = os.path.dirname(os.path.abspath(__file__)).replace(os.sep, '/')
T = {
'de': dict(lang='de', file='VPX-VR-Launcher-Produktblatt-DE',
 tagline='Der Tisch-Launcher für Visual Pinball X in VR',
 sub='Durch die ganze Sammlung blättern, filtern und Tische starten – ohne das Headset abzusetzen.',
 news_label='NEU', news='<b>Bereit für VPX 10.9:</b> Ordnerstruktur mit einem Ordner pro Tisch – und VPX 10.8 und 10.9 parallel.',
 intro='Wer Visual Pinball X in VR spielt, kennt das: Für jeden Tisch Headset ab, Tisch suchen, Headset auf. Der VPX VR Launcher holt die Tischauswahl in die virtuelle Welt. Eine grosse Tischliste mit Filtern und Vorschaubildern schwebt vor dir, bedient wird alles mit den Tasten des Cabinets – und nach dem Spiel landest du wieder im Launcher.',
 cap1='Der Launcher im Headset: Filter links, Tischliste in der Mitte, grosse Vorschau rechts.',
 h_feat='Was der VPX VR Launcher kann',
 cards=[
  ('Gebaut für VR','Grosse 3D-Tafel mit bis zu 21 Zeilen, Filterspalte und Tastenlegende. Endloses Blättern, Shift im Schnellgang, Ctrl springt von Buchstabe zu Buchstabe.',False),
  ('Grosse Vorschau','Hochformat-Bilder (2:3) oder Vorschauvideos (.ogv) pro Tisch, wahlweise 100 % oder 150 %. Darunter Titel, Hersteller, Jahr und Sterne.',False),
  ('Bereit für VPX 10.9','Unterstützt die Ordnerstruktur von VPX 10.9 mit einem Ordner pro Tisch – oder alle Tische in einem Ordner, beliebig gemischt.',True),
  ('Mehrere VPX-Versionen','Bis zu vier VPX-Programme, z. B. 10.8 GL, 10.8 BGFX und 10.9. Jeder Tisch startet mit der Version, die du ihm zuweist – 10.8 und 10.9 laufen parallel.',True),
  ('Filter nach Wahl','Beliebig viele Filter nach Sternen, Jahren und Herstellern – auch mehrere Hersteller oder „alle ausser“. Im Launcher mit zwei Tasten durchblättern.',False),
  ('Sterne vergeben','Tische direkt im Headset mit 0 bis 5 Sternen bewerten. Die Bewertung landet in tables.csv und steht sofort in den Filtern zur Verfügung.',False),
  ('Sauberer Wechsel zu VPX','Startet VPX direkt mit dem Tisch, hält den Fokus auf dem Spiel (auch bei VPX 10.9), räumt B2S und PinUP danach auf und bringt den Launcher zurück.',False),
  ('Setup mit Vorschau','Setup.exe: Pfade, VPX-Versionen, Anzeige und Filter in einem Fenster. Alle Tische mit Vorschaubild, VPX-Version per Rechtsklick.',False),
 ],
 h_worlds='Drei Welten zur Wahl',
 worlds=[('Menger-Schwamm','Fraktal in Blau, Violett und Gold mit spiegelnden Stahl- und Goldkugeln.'),
         ('Fliegende Flipper','Eine Hommage an „Flying Toasters“: Cabinets mit echten Tisch-Texturen und schlagenden Goldflügeln.'),
         ('Einfacher Himmel','Schlicht und sparsam für schwächere Grafikkarten.')],
 h_ctrl='Bedienung auf einen Blick',
 ctrl=[('Filter wechseln','Numpad 8 / 2'),('Tisch vor / zurück','Shift links / rechts – gedrückt halten blättert schnell'),('Nächster Buchstabe','Ctrl links / rechts – A bis Z'),('Sterne vergeben','Numpad 4 / 6'),('Ansicht umschalten','5'),('Tisch starten','Pfeil nach oben'),('Launcher beenden','ESC 3 Sekunden halten oder Q')],
 h_spec='Technische Daten',
 spec=[('System','Windows, 64 Bit'),('Voraussetzung','Visual Pinball X 10.8 oder 10.9 (VR), beide parallel nutzbar; OpenXR-fähiges Headset'),('Tischordner','Alle Tische in einem Ordner oder je ein Ordner pro Tisch (VPX 10.9), gemischt möglich'),('Tischliste','tables.csv (ANSI oder UTF-8), Sterne werden zurückgeschrieben'),('Vorschau','.png, .jpg, .webp (2:3) oder Ogg-Theora-Video (.ogv)'),('Einstellungen','launcher_settings.ini; Deutsch und Englisch, portabel'),('Getestet mit','Pimax-Headset, VPX 10.8 und 10.9, RTX 4090'),('Version','{V}')],
 cap2='Setup: Filter-Editor mit Live-Zählung und Tischliste.',
 h_inst='Installation',
 inst=[('Kopieren','Den Ordner VPX_VR_Launcher an einen festen Ort kopieren, z. B. neben Visual Pinball – nicht unter „Programme“.'),
       ('Einrichten','Setup.exe starten: VPX-Programme, Tischordner und Vorschaubilder angeben, Filter nach Wunsch anlegen.'),
       ('Starten','Im Setup „Start launcher“ klicken oder VPX_VR_Launcher.exe starten – Headset auf, fertig.')],
 tip_h='Tipp', tip='Bewerte deine Lieblingstische mit 5 Sternen – der Filter „5 Stars“ wird so zur persönlichen Bestenliste, die du im Headset mit einem Tastendruck erreichst.',
 end_h='VPX VR Launcher – deine ganze Flipper-Sammlung, ohne das Headset abzusetzen.',
 end='Filter, Sterne, grosse Vorschau und drei Welten für Visual Pinball X 10.8 und 10.9 in VR.',
 page='Seite {p} von 2', foot='VPX VR Launcher · Version {V} · by Speedygonzales · github.com/andrebiedermann63/VPX-VR-Launcher'),
'en': dict(lang='en', file='VPX-VR-Launcher-Product-Sheet-EN',
 tagline='The table launcher for Visual Pinball X in VR',
 sub='Browse your whole collection, filter it and start tables – without taking off the headset.',
 news_label='NEW', news='<b>Ready for VPX 10.9:</b> folder layout with one folder per table – and VPX 10.8 and 10.9 side by side.',
 intro='Anyone who plays Visual Pinball X in VR knows the routine: headset off, find the next table, headset on. The VPX VR Launcher brings table selection into virtual reality. A large table list with filters and preview pictures floats in front of you, everything is controlled with the cabinet buttons – and when the game is over, you are back in the launcher.',
 cap1='The launcher in the headset: filters on the left, table list in the middle, large preview on the right.',
 h_feat='What the VPX VR Launcher does',
 cards=[
  ('Built for VR','A large 3D panel with up to 21 rows, a filter column and a key legend. Endless scrolling like a wheel; Shift scrolls fast, Ctrl jumps letter by letter.',False),
  ('Large preview','Portrait pictures (2:3) or preview videos (.ogv) for every table, at 100 % or 150 %. Title, manufacturer, year and stars below.',False),
  ('Ready for VPX 10.9','Supports the VPX 10.9 folder layout with one folder per table – or all tables in one folder, mixed as you like.',True),
  ('Several VPX versions','Up to four VPX programs, e.g. 10.8 GL, 10.8 BGFX and 10.9. Each table starts with the version you assign to it – 10.8 and 10.9 run side by side.',True),
  ('Filters your way','Any number of filters by stars, years and manufacturers – including several manufacturers or “all except”. Two buttons flip through them in VR.',False),
  ('Rate your tables','Give tables 0 to 5 stars right in the headset. Ratings are saved to tables.csv and work in the filters immediately.',False),
  ('Clean hand-off to VPX','Starts VPX straight into the table, keeps the focus on the game (VPX 10.9 too), closes B2S and PinUP afterwards and brings the launcher back.',False),
  ('Setup with preview','Setup.exe: paths, VPX versions, display and filters in one window. Every table with its preview, VPX version by right-click.',False),
 ],
 h_worlds='Three worlds to choose from',
 worlds=[('Menger Sponge','A fractal in blue, violet and gold with mirror-polished steel and gold balls.'),
         ('Flying Cabinets','A tribute to “Flying Toasters”: cabinets with real table textures and flapping golden wings.'),
         ('Plain Sky','Simple and light for smaller graphics cards.')],
 h_ctrl='Controls at a glance',
 ctrl=[('Change filter','Numpad 8 / 2'),('Next / previous table','Shift left / right – hold to scroll fast'),('Next letter','Ctrl left / right – A to Z'),('Rate','Numpad 4 / 6'),('Switch view','5'),('Start table','Arrow up'),('Quit launcher','Hold ESC for 3 seconds, or Q')],
 h_spec='Specifications',
 spec=[('System','Windows, 64-bit'),('Requires','Visual Pinball X 10.8 or 10.9 (VR), both side by side; an OpenXR headset'),('Tables folder','All tables in one folder or one folder per table (VPX 10.9), can be mixed'),('Table list','tables.csv (ANSI or UTF-8), stars are written back'),('Previews','.png, .jpg, .webp (2:3) or Ogg Theora video (.ogv)'),('Settings','launcher_settings.ini; English and German, portable'),('Tested with','Pimax headset, VPX 10.8 and 10.9, RTX 4090'),('Version','{V}')],
 cap2='Setup: filter editor with live counts and table list.',
 h_inst='Installation',
 inst=[('Copy','Copy the VPX_VR_Launcher folder to a fixed place, e.g. next to Visual Pinball – not under “Program Files”.'),
       ('Set up','Run Setup.exe: choose the VPX programs, the tables folder and the preview pictures, add filters as you like.'),
       ('Start','Click “Start launcher” in the setup or run VPX_VR_Launcher.exe – put on the headset, done.')],
 tip_h='Tip', tip='Give your favourite tables 5 stars – the “5 Stars” filter becomes your personal hall of fame, one button away in the headset.',
 end_h='VPX VR Launcher – your whole pinball collection, without taking off the headset.',
 end='Filters, stars, large previews and three worlds for Visual Pinball X 10.8 and 10.9 in VR.',
 page='Page {p} of 2', foot='VPX VR Launcher · Version {V} · by Speedygonzales · github.com/andrebiedermann63/VPX-VR-Launcher'),
}
V = sys.argv[2]; L = T[sys.argv[1]]
def fill(s): return s.replace('{V}', V)
css = """
@page { size: A4; margin: 0; }
* { box-sizing: border-box; margin: 0; padding: 0; }
body { font-family: Inter, sans-serif; color: #1e2030; font-size: 10.2pt; line-height: 1.42; }
.page { width: 210mm; height: 297mm; position: relative; overflow: hidden; page-break-after: always; }
.hdr { background: linear-gradient(100deg, #0d1030 0%, #262a6e 55%, #43348f 100%); color: #fff; padding: 7mm 14mm 6mm 14mm; display: flex; align-items: center; gap: 10mm; border-bottom: 2.2mm solid #e2b34a; }
.hdr img { width: 31mm; height: 31mm; }
.hdr h1 { font-size: 34pt; font-weight: 800; letter-spacing: -0.5pt; line-height: 1.05; }
.hdr .tag { color: #e9b94f; font-weight: 700; font-size: 14.5pt; margin-top: 2mm; }
.hdr .sub { color: #d7d9f0; font-size: 11pt; margin-top: 2mm; }
.thin { height: 3mm; background: linear-gradient(100deg, #0d1030, #43348f); border-bottom: 1.4mm solid #e2b34a; }
.body { padding: 5mm 14mm 0 14mm; }
.news { display: flex; align-items: center; gap: 4mm; background: #fff7e3; border: 0.5mm solid #e2b34a; border-radius: 2.5mm; padding: 2mm 4mm; margin-bottom: 3.5mm; font-size: 10.8pt; }
.news .lbl { background: #e2b34a; color: #1b1d3a; font-weight: 800; font-size: 9pt; border-radius: 1.5mm; padding: 0.8mm 2.2mm; letter-spacing: 0.5pt; }
.intro { font-size: 10.4pt; line-height: 1.48; margin-bottom: 3mm; }
.shot { width: 100%; height: 47mm; object-fit: cover; object-position: center top; border-radius: 2.2mm; border: 0.8mm solid #1a1c38; display: block; }
.cap { font-style: italic; color: #6a6d80; font-size: 8.4pt; margin: 1.2mm 0 3mm 0; }
h2 { font-size: 16pt; font-weight: 700; border-left: 2mm solid #4b4fc0; padding-left: 4mm; margin: 0 0 3mm 0; line-height: 1.2; }
.cards { display: grid; grid-template-columns: 1fr 1fr; gap: 2.6mm 4.5mm; }
.card { background: #f3f3f8; border: 0.35mm solid #dedfea; border-radius: 2mm; padding: 2.2mm 3.6mm 2.5mm 3.6mm; font-size: 9pt; line-height: 1.36; }
.card h3 { font-size: 11.2pt; font-weight: 700; margin-bottom: 1mm; display: flex; align-items: center; gap: 2.5mm; }
.card h3 .sq { width: 4mm; height: 4mm; background: #e2b34a; border: 0.6mm solid #4b4fc0; border-radius: 0.8mm; flex: none; }
.card.new { background: #fff7e3; border-color: #e2b34a; }
.card.new h3 .nb { margin-left: auto; background: #e2b34a; color: #1b1d3a; font-size: 7.6pt; font-weight: 800; border-radius: 1.2mm; padding: 0.4mm 1.8mm; }
.foot { position: absolute; bottom: 7mm; left: 14mm; right: 14mm; border-top: 0.3mm solid #dedfea; padding-top: 2.2mm; display: flex; justify-content: space-between; color: #5b5e72; font-size: 8.4pt; }
.worlds { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 4.5mm; margin-bottom: 4.5mm; }
.worlds img { width: 100%; height: 28mm; object-fit: cover; border-radius: 2mm; border: 0.8mm solid #1a1c38; display: block; }
.worlds b { display: block; font-size: 11pt; margin-top: 1.5mm; }
.worlds p { font-size: 9.2pt; color: #3a3d52; line-height: 1.35; }
table.ctrl { width: 100%; border-collapse: collapse; margin-bottom: 4.5mm; font-size: 10pt; }
table.ctrl td { padding: 1.4mm 3.5mm; border-bottom: 0.3mm solid #dedfea; }
table.ctrl tr:nth-child(odd) td { background: #f3f3f8; }
table.ctrl td:first-child { font-weight: 700; width: 53mm; }
.cols { display: grid; grid-template-columns: 1.12fr 1fr; gap: 9mm; }
table.spec { width: 100%; border-collapse: collapse; font-size: 9.4pt; margin-bottom: 3mm; }
table.spec td { padding: 1.3mm 0; border-bottom: 0.3mm solid #dedfea; vertical-align: top; }
table.spec td:first-child { font-weight: 700; width: 29mm; padding-right: 2mm; }
.setup img { width: 100%; border-radius: 1.5mm; border: 0.4mm solid #c9cad8; display: block; }
.step { display: flex; gap: 3.5mm; margin-bottom: 3.6mm; font-size: 9.4pt; }
.step .n { width: 7mm; height: 7mm; border-radius: 50%; background: #3d45b8; color: #fff; font-weight: 700; display: flex; align-items: center; justify-content: center; flex: none; font-size: 10pt; }
.step b { font-size: 11pt; display: block; }
.tip { background: #0e1028; color: #fff; border-radius: 2.2mm; padding: 4mm 4.5mm; font-size: 9.6pt; margin-top: 1mm; }
.tip b { color: #e9b94f; display: block; font-size: 11pt; margin-bottom: 1mm; }
.end { display: flex; gap: 6mm; align-items: center; background: #f3f3f8; border: 0.35mm solid #dedfea; border-radius: 2.2mm; padding: 4mm 6mm; margin-top: 4.5mm; }
.end img { width: 17mm; height: 17mm; }
.end b { font-size: 12.5pt; display: block; line-height: 1.3; }
.end p { color: #555870; font-size: 9.6pt; }
"""
def foot(p): return f'<div class="foot"><span>{fill(L["foot"])}</span><span>{L["page"].replace("{p}",str(p))}</span></div>'
cards = ''.join(f'<div class="card{" new" if n else ""}"><h3><span class="sq"></span>{h}{"<span class=nb>"+L["news_label"]+"</span>" if n else ""}</h3>{t}</div>' for h,t,n in L['cards'])
worlds = ''.join(f'<div><img src="{BASE}/img/de-00{3+i}.png"><b>{h}</b><p>{t}</p></div>' for i,(h,t) in enumerate(L['worlds']))
ctrl = ''.join(f'<tr><td>{a}</td><td>{b}</td></tr>' for a,b in L['ctrl'])
spec = ''.join(f'<tr><td>{a}</td><td>{fill(b)}</td></tr>' for a,b in L['spec'])
inst = ''.join(f'<div class="step"><div class="n">{i+1}</div><div><b>{h}</b>{t}</div></div>' for i,(h,t) in enumerate(L['inst']))
html = (f"""<!DOCTYPE html><html lang="{L['lang']}"><head><meta charset="utf-8"><style>{css}</style></head><body>
<div class="page">
 <div class="hdr"><img src="{BASE}/icon.png"><div><h1>VPX VR Launcher</h1><div class="tag">{L['tagline']}</div><div class="sub">{L['sub']}</div></div></div>
 <div class="body">
  <div class="news"><span class="lbl">{L['news_label']}</span><span>{L['news']}</span></div>
  <p class="intro">{L['intro']}</p>
  <img class="shot" src="{BASE}/img/de-002.png">
  <p class="cap">{L['cap1']}</p>
  <h2>{L['h_feat']}</h2>
  <div class="cards">{cards}</div>
 </div>{foot(1)}
</div>
<div class="page">
 <div class="thin"></div>
 <div class="body">
  <h2>{L['h_worlds']}</h2><div class="worlds">{worlds}</div>
  <h2>{L['h_ctrl']}</h2><table class="ctrl">{ctrl}</table>
  <div class="cols">
   <div><h2>{L['h_spec']}</h2><table class="spec">{spec}</table>
    </div>
   <div><h2>{L['h_inst']}</h2>{inst}<div class="tip"><b>{L['tip_h']}</b>{L['tip']}</div></div>
  </div>
  <div class="end"><img src="{BASE}/icon.png"><div><b>{L['end_h']}</b><p>{L['end']}</p></div></div>
 </div>{foot(2)}
</div></body></html>""").replace("{BASE}", BASE)
os.makedirs(os.path.join(BASE,"build"), exist_ok=True)
open(os.path.join(BASE,"build",L['file']+".html"),'w',encoding='utf-8').write(html)
print(L['file'])
