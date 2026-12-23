# Changelog

Alle nennenswerten Änderungen an Gnotchi. Format nach [Keep a Changelog](https://keepachangelog.com/de/1.1.0/).

## [0.66.0] — 2026-12-23

### Hinzugefügt
- **Leiste unter der großen Insel.** Statt bis zu 15 runder Tasten ringsum steht jetzt eine Leiste mit vier Reitern unter der Insel: Musik, Ablage, Zwischenablage und Werkzeuge. Alle übrigen Funktionen liegen als Kacheln mit Namen unter „Werkzeuge“, dazu Anheften und Einstellungen. Unter Einstellungen → Tasten → „Bedienung“ wechselst du zurück zu den Tasten rundherum oder zu den kleinen Symbolen.
- **Größere Musikansicht.** Mit der Leiste ist die große Insel doppelt so hoch: großes Cover, kräftiger Fortschrittsbalken, große Tasten in der Mitte. Oben ist sie schwarz und läuft nach unten in Glas aus („Oben schwarz, unten Glas“, abschaltbar).

### Geändert
- **Kleine Insel ohne Notch etwas höher.** Mit der Leiste ist sie 32 statt 24 Punkt hoch.

## [0.65.0] — 2026-12-21

### Hinzugefügt
- **Akku von Maus und Tastatur (Logi Bolt).** Hängt eine Logitech-Maus oder -Tastatur am Logi-Bolt-Empfänger, liest Gnotchi ihren Akku: beim Einschalten, alle 30 Minuten und nach dem Aufwachen. Fällt er auf 20 %, meldet sich die Insel einmal mit Name und Prozent, etwa „MX Master 4 · 19 %“. Bei 10 % bleibt der Hinweis stehen, bis du „OK“ drückst. Erst wenn das Gerät wieder über 30 % geladen ist oder am Kabel hängt, wird neu gewarnt. Die Taste „Zubehör-Akku“ in der großen Insel und am Stream Deck liest sofort und zeigt alle Geräte am Empfänger, das schwächste zuerst; ein Gerät ohne Wert steht mit „meldet keinen Akku“ da. Einschalten unter Einstellungen → Aktivitäten → „Akku von Zubehör (Logi Bolt)“ (ab Werk aus), Warnschwellen und Farbe wählbar. Braucht keine Freigabe und läuft neben Logi Options+. Geräte per Bluetooth zeigt Gnotchi noch nicht.
- **Rückgängig in der Geräte-Rangfolge.** Entfernst du ein Gerät aus den Favoriten (Minus in den Einstellungen oder „Favoriten …“ im Mixer), steht unter der Liste „„AirPods Pro“ entfernt · Rückgängig“. Ein Klick setzt das Gerät an seinen alten Platz zurück, weitere Klicks holen die davor entfernten. Gnotchi merkt sich die letzten 12 je Liste, auch über einen Neustart.

### Behoben
- **Namen der Tasten in der Insel.** Fährt man mit der Maus über eine runde Taste der großen Insel, steht ihr Name daneben in der Insel, etwa „Downloads“ oder „Geräte-Automatik“. Den üblichen Hinweistext von macOS zeigt die Insel nicht, weil Gnotchi nie die aktive App ist.

## [0.64.0] — 2026-12-21

### Hinzugefügt
- **Downloads aus loadwlr.** Lädt loadwlr ein Video, zeigt die Insel den Fortschritt als Ring mit Prozent, bei mehreren Downloads „3 Downloads“ und den langsamsten Stand. Ist ein Download fertig, steht kurz „Fertig“. Schlägt einer fehl, bleibt „Fehlgeschlagen“ stehen, bis du daraufklickst. Ein Klick holt loadwlr nach vorn. Kommt 60 s lang keine Meldung, steht dort „loadwlr antwortet nicht“. Der Timer kann daneben stehen (Rechtsklick). Einschalten unter Einstellungen → Aktivitäten → „Downloads aus loadwlr anzeigen“ (ab Werk aus), Farbe des Fortschritts wählbar, Taste „Downloads“ in der großen Insel und am Stream Deck. Braucht loadwlr ab 0.4.0. loadwlr meldet nur Nummer, Anteil und Zustand eines Downloads, nie Titel oder Adresse.

## [0.63.0] — 2026-12-21

### Hinzugefügt
- **Geräte-Rangfolge.** Die Favoriten im Mixer sind jetzt eine Rangfolge, die du unter Einstellungen → Audio → „Geräte-Rangfolge“ per Ziehen sortierst. Mit „Ausgabe automatisch wählen“ und „Mikrofon automatisch wählen“ (beide ab Werk aus) stellt Gnotchi beim Anschließen oder Trennen eines Geräts auf das höchste angeschlossene Gerät der Liste um, etwa auf die AirPods, sobald sie verbunden sind. Ein Hinweis zeigt das neue Gerät, „Zurück“ stellt das vorherige wieder ein. Eine Wahl von Hand bleibt bis zum nächsten Anschließen oder Trennen stehen. Nach dem Aufwachen und beim Start stellt Gnotchi nicht um, und das Mikrofon wechselt nie, solange eine App es nutzt. Neue Taste „Geräte-Automatik“ in der großen Insel und am Stream Deck (ab Werk aus), Farbe des Hinweises wählbar.

## [0.62.0] — 2026-12-21

### Hinzugefügt
- **Aktivität festhalten.** Laufen mehrere Sachen gleichzeitig, zeigt ein Rechtsklick auf die Insel „Nur Musik zeigen“, „Nur Timer zeigen“ usw. Die gewählte Aktivität bleibt in der kleinen Insel stehen, bis sie endet. „Wieder abwechseln“ hebt die Wahl vorher auf.
- **Timer daneben.** Läuft ein Timer neben Musik oder Claude, setzt „Timer daneben zeigen“ (Rechtsklick) die Restzeit rechts neben diese Aktivität, statt beide abzuwechseln. Die Punkte für Mikrofon und Kamera gehen vor. Mit „Timer neben der Musik zeigen“ (Einstellungen → Aktivitäten, ab Werk aus) passiert das bei Musik von selbst. Die Farbe der Zeit ist wählbar.

## [0.61.1] — 2026-12-18

### Behoben
- **Passwörter aus Apples App Passwörter.** Die App markiert kopierte Passwörter nicht als vertraulich (gemessen unter macOS 27.3). Gnotchi hat sie deshalb in den Verlauf übernommen, und „Als reinen Text einfügen“ (⇧⌘V) hat das Passwort danach wieder in die Zwischenablage gelegt statt sie zu leeren. Jetzt gelten Kopien aus Passwörter (auch aus ihrem Menüleisten-Symbol) und aus der Schlüsselbundverwaltung immer als vertraulich: nie im Verlauf, nach ⇧⌘V geleert. Hast du schon ein Passwort im Verlauf, lösch den Eintrag dort von Hand.

## [0.61.0] — 2026-12-16

### Neu
- **„Zuklappen nach“.** Unter Einstellungen → Allgemein → Aufklappen wählst du, wie lange die große Insel offen bleibt, nachdem die Maus sie verlassen hat: 0,3 s (wie bisher), 0,6 s, 1 s oder 2 s. Praktisch, wenn man beim Greifen nach einer Taste kurz über den Rand rutscht.
- **Abtönung der ruhigen Insel.** Die Glas-Insel auf Bildschirmen ohne Notch gibt es jetzt klar (wie bisher), leicht oder kräftig abgetönt (Allgemein → Aussehen → „Abtönung“). Ist in den Bedienungshilfen „Transparenz reduzieren“ an, ist sie deckend dunkelgrau statt Glas.

## [0.60.1] — 2026-12-16

### Geändert
- **Freigabe-Name ab macOS 27.3.** Einstellungen, Insel-Hinweis und Hilfe nennen die Liste „Umgehen von Schutzfunktionen für System und Apps“ (bis 27.2 „Gerätesteuerung und Datenzugriff“). Die Hilfe rät, dem Hilfsprogramm „Schutzfunktionen des Systems umgehen“ zu geben statt nur einzelne Apps.

## [0.60.0] — 2026-12-16

### Hinzugefügt
- **AirPods-Akku.** Verbinden sich AirPods oder andere Bluetooth-Kopfhörer, zeigt der Kopfhörer-Hinweis den Akkustand, etwa „Verbunden · L 81 % · R 82 % · Etui 31 %“. Gnotchi liest ihn nur beim Verbinden, ohne neue Freigabe, und zeigt nur aktuelle Werte. Eine neue Taste „AirPods-Akku“ an der großen Insel (und am Stream Deck) zeigt den Akku jederzeit, solange die Kopfhörer verbunden sind. Die Farbe der Werte ist wählbar. Einstellungen → Aktivitäten, ab Werk aus.

## [0.59.0] — 2026-12-16

### Hinzugefügt
- **Klang.** Fünf Regler für die Musik, die gerade in der Insel läuft (Spotify, Musik, YouTube im Browser …): **Bass, Wärme, Stimme, Helligkeit** und **Impact** (breiter, druckvoller, lauter). Eine Kurve zeigt, was du gerade veränderst. Ein Begrenzer hält jeden Ton unter −1 dBFS, damit nichts übersteuert. Wechselt die Musik-App, wandert der Klang mit, auch nach einem Gerätewechsel. Einschalten unter Einstellungen → Audio → „Klang“, danach die neue Taste „Klang“ rechts an der großen Insel. Ab Werk aus. Braucht dieselbe Freigabe „Aufnahme von Bildschirm & Systemaudio“ wie der Regler je App; der Ton bleibt im Arbeitsspeicher. Farbe der Kurve wählbar. Auch am Stream Deck unter „Gnotchi-Funktion“ (Plugin einmal neu installieren).

## [0.58.0] — 2026-12-02

### Hinzugefügt
- **Schrittweite am Drehregler.** Für „App-Lautstärke“ auf einem Drehregler wählst du in der Stream-Deck-App unter „Schritt“, wie stark eine Raste die Lautstärke ändert: Fein (2 %, wie bisher und Voreinstellung), Mittel (5 %) oder Stark (10 %). Einstellbar je Regler. Nach dem Update das Plugin einmal neu installieren.

## [0.57.0] — 2026-12-02

### Hinzugefügt
- **webwlr auf dem Stream Deck.** In der App-Auswahl der Gnotchi-Tasten steht jetzt auch webwlr. Wie bei Search gehen Lautstärke, Stumm und Umleiten; Play/Pause nur, solange webwlr gerade spielt.

## [0.56.0] — 2026-12-02

### Geändert
- **Farbwerte ohne # werden erkannt.** Ein kopierter Hexwert wie `EEEEEE` oder `FEBF14` erscheint jetzt wie `#EEEEEE` als Farbfläche (Kachel, Liste, große Vorschau). Farbwähler und Design-Tools kopieren den Wert oft ohne Raute. Erkannt werden genau 6 Stellen mit mindestens einem Buchstaben A–F. Reine Zahlen wie ein 2FA-Code `482913` und 8-stellige Kennungen wie `c41701f8` bleiben Text, Werte mit Durchsichtigkeit brauchen weiter das `#`.

## [0.55.1] — 2026-12-02

Wartungs-Release: Der Baustein für Updates (Sparkle) ist auf Version 2.10.1 aktualisiert.

### Behoben
- In seltenen Fällen konnte ein Update zu früh installiert werden, wenn der Ordner mit dem Update Umlaute im Namen hatte. Der Fehler lag in Sparkle und ist dort behoben.

### Intern
- Sparkle 2.10.0 → 2.10.1 (`project.yml`, `Package.resolved`).
- Mixer schreibt ins Protokoll, wenn ein Regler je App aufgebaut wird und wenn nicht, mit Grund (keine Freigabe, Aufbau gescheitert mit Code, zu viele Regler, App spielt nicht mehr, Regler abgelehnt). Vorher stand ein gescheiterter Aufbau nur als Hinweis unter der Zeile. Anlass: Michael 01.12., „Die Lautstärkeregler gehen gerade gar nicht mehr“, ohne Spur im Protokoll.

## [0.55.0] — 2026-12-01

### Behoben
- **Lautstärke einzelner Apps sprang im Lauf des Tages zurück.** Mit „Lautstärke je App“ hat Gnotchi bei jeder Änderung der Audiogeräte-Liste alle Regler auf 100 % zurückgesetzt, nicht nur beim echten Wechsel des Lautsprechers. Diese Liste ändert sich tagsüber ständig, ohne dass du etwas tust: Das iPhone-Mikrofon kommt und geht, Wave Link, Teams und Zoom legen virtuelle Geräte an, ein Monitor mit Lautsprecher schläft ein. Gemessen am 01.12.: 20 Rücksetzungen an einem Nachmittag. Jetzt setzt Gnotchi nur noch zurück, wenn du das Ausgabegerät wechselst oder das Gerät verschwindet, auf dem ein Regler gerade arbeitet.

### Neu
- **Alle Gnotchi-Funktionen am Stream Deck.** Neue Aktion **„Gnotchi-Funktion“**: Rechts wählst du, was die Taste tut, und zwar jede Taste der Insel: Timer, Wach bleiben, Spiegel, Wetter, Ablage, Zwischenablage, Neuer Eintrag, Mixer, Mikrofon stumm, Bildschirmfoto, Geschwindigkeitstest, Terminal, Teleprompter, Einstellungen. Die große Insel geht dann am Bildschirm mit dem Mauszeiger auf und zeigt die Funktion, ohne Maus darin klappt sie nach sechs Sekunden wieder zu. Beim Teleprompter gibt es zusätzlich **Start/Pause**, **Schneller** und **Langsamer**. Auf einem Drehregler eines Stream Deck + ändert Drehen das Tempo des Teleprompters, Drücken startet und pausiert ihn bzw. öffnet die gewählte Funktion. Funktionen, die in Gnotchi aus sind (etwa Wetter), lösen nichts aus. Danach einmal Einstellungen → Audio → **„Plugin installieren“**.

### Intern
- Meeting-Leiser schreibt ins Protokoll (Kategorie `meetingleiser`), wann er senkt, zurückstellt oder eine eigene Änderung respektiert. Vorher war nicht feststellbar, ob er im Spiel war.
- Test hält Insel-Tasten und Stream-Deck-Funktionen gleich (Liste, Einstellungsseite, Tastenbild).

## [0.54.0] — 2026-12-01

### Neu
- **Teleprompter: Schriftfarbe wählbar.** Neben „Farbe“ stehen sechs Farbfelder (Gelb, Weiß, Hellblau, Grün, Orange, Rosa), dahinter öffnet das letzte Feld die freie Farbauswahl von macOS. Die gewählte Farbe hat einen weißen Ring und bleibt gespeichert. Ab Werk Gelb wie bisher.
- **Teleprompter-Taste in der Insel.** Unten links an der großen Insel öffnet eine Taste mit Schriftrolle den Teleprompter. Sie erscheint, solange „Teleprompter anbieten“ an ist, und lässt sich an zwei Stellen an- und abwählen: unter Einstellungen → Allgemein → Teleprompter („Taste in der großen Insel“) und unter Einstellungen → Tasten. Wer sie dort einschaltet, schaltet den Teleprompter gleich mit ein.

## [0.53.0] — 2026-12-01

### Neu
- **Teleprompter.** Einstellungen → Allgemein → „Teleprompter anbieten“ einschalten (ab Werk aus), dann unter „Funktionen“ auf „Teleprompter“. Oben fügst du deinen Text ein, darunter läuft er groß von unten nach oben, gelb auf Sternenhimmel und nach hinten gekippt wie ein Weltraum-Abspann. Eine dünne Linie in der Mitte zeigt, wo du gerade liest. Tempo und Schriftgröße stellst du mit Reglern ein, „Schräg“ aus macht ihn flach wie einen klassischen Teleprompter. Das Fenster liegt über allen anderen, auch über Vollbild-Apps, und „Durchsichtig“ macht den Hintergrund halb durchscheinend, die Schrift bleibt deckend. Aus jedem Programm: option + shift + Leertaste startet und pausiert, option + shift + Pfeil hoch und runter machen schneller und langsamer. Am Textende hält er an, der nächste Start beginnt von vorn. Text, Tempo und Schrift bleiben bis zum nächsten Mal gespeichert.

## [0.52.0] — 2026-12-01

### Behoben
- **Search, Mail, Outlook und andere WebKit-Apps fehlten im Mixer.** Ihr Ton kommt aus einem Hilfsprozess von macOS (WebKit), der in keiner App liegt, und Gnotchi hat ihn deshalb still übergangen. Jetzt fragt Gnotchi macOS, für welche App der Prozess arbeitet, und zeigt ihn unter deren Namen, mit Regler und Lautsprecherwahl wie bei jeder anderen App. Nur WebKit-Prozesse werden so zugeordnet, andere Systemdienste bleiben draußen.

### Neu
- **Stream Deck: Search in der App-Auswahl.** Drehregler „App-Lautstärke“, „App-Lautsprecher“ und die Taste „Wiedergabe“ lassen sich jetzt fest auf den Browser Search legen. Die Lautstärke braucht wie bei allen Browsern „Lautstärke je App“ (Einstellungen → Audio). YouTube-Tabs gezielt steuern geht bei Search weiterhin nicht: Search lässt Skripte nur Adresse und Titel lesen.

## [0.51.0] — 2026-11-28

### Neu
- **Sammlungen auf einen anderen Mac mitnehmen.** In den Einstellungen unter Zwischenablage → Daten gibt es „Sammlungen exportieren …“. Gnotchi sagt vorher, wie viele Sammlungen und Einträge mitkommen, und speichert eine Datei an einem Ort deiner Wahl. Auf dem anderen Mac liest „Aus PastePal oder Gnotchi importieren …“ sie wieder ein, danach liegt die Datei dort im Papierkorb. Mit kommt nur reiner Text, also keine Formatierungen und keine Bilder. Der Tresor und erkannte Schlüssel bleiben immer draußen. Die Datei enthält alles im Klartext, gib sie am besten per AirDrop oder USB-Stick weiter. Nötig, weil der Verlauf mit einem Schlüssel verschlüsselt ist, der nur auf dem jeweiligen Mac liegt: Eine kopierte Verlaufsdatei wäre auf einem anderen Mac unlesbar.

## [0.50.0] — 2026-11-28

### Neu
- **Karten der Zwischenablage zeigen, woher sie kommen.** Oben auf jeder Karte steht das Symbol der App, aus der kopiert wurde, in einer leicht getönten Kachel, daneben Art („Text“, „Link“, „Bild“, „Farbe“) und Alter. Die Karte schimmert oben ganz leicht in der Farbe dieser App (Safari blau, Nachrichten grün, Notizen gelb). Unten steht, was drin ist: „49 Zeichen“ bei Text, „2400 × 1600“ bei Bildern. Die Karten sind jetzt die festen Karten der App-Familie in Schiefer bzw. Weiß, mit Plus Jakarta Sans; die gewählte Karte hat einen Rahmen in Gnotchi-Gold. Die Farbe liest Gnotchi auf deinem Mac aus dem App-Symbol; bei grauen oder vielfarbigen Symbolen (Fotos, Chrome) und ohne Quell-App bleibt alles neutral. Gilt beim Herunterklappen und in der großen Ansicht. Idee aus Paste, umgesetzt in der eigenen Designsprache.

### Intern
- `AppTint` (Farbton-Histogramm über das Symbol in 32 × 32, Rot über die 0-Grenze gemittelt, vielfarbig ohne klaren Sieger → neutral) und `ClipMeta` (Art, Zeichen, Bildmaße aus den Kopfdaten per ImageIO, ohne Dekodieren). 11 neue Tests, Musterbogen `AppTintRenderTests` für installierte Apps. Vorführung der Bild-Testkopie mit Nachrichten, Fotos-Bild und Eintrag ohne Quell-App.
- Vier Testdateien importierten noch das App-Modul (`@testable import Gnotchi`), obwohl die Tests seit dem 29.10. ohne Host-App laufen; das ging nur, solange ein altes Modul im Build-Ordner lag.

## [0.49.0] — 2026-11-28

### Neu
- **Filter in der Zwischenablage.** Neben dem Suchfeld sitzt ein Filterknopf: Zeitraum (Heute, Letzte 7 Tage, Letzte 30 Tage) und App, aus der kopiert wurde (die häufigsten zuerst). Beides gilt zusammen mit dem Suchtext, also etwa „cinesocial“ nur aus Mail der letzten 7 Tage. Ist ein Filter aktiv, ist der Knopf gefüllt und nennt ihn („Safari · 7 Tage“); „Filter zurücksetzen“ steht im selben Menü. Gilt beim Herunterklappen und in der großen Ansicht, kommt beim Vergrößern mit und ist beim nächsten Öffnen wieder leer. Vorbild: Paste.

### Geändert
- **Neues Menüleisten-Symbol.** Gnotchi trägt in der Menüleiste jetzt eine eigene Silhouette, passend zu den anderen Apps der Familie.

### Intern
- `ClipFilter` (rein, getestet) filtert nur über Felder, die schon im Klartext stehen (Quell-App, `lastUsedAt`, G38), nichts wird dafür entschlüsselt. `ClipboardStore.entries(…filter:now:)`, 9 neue Tests inkl. Sommerzeitwechsel, Render-Test mit aktivem Filter.
- Bild-Testkopie (G45): `gnotchictl snapshot zwischenablage-notch|rand|ohne` zeigt die Zwischenablage mit erfundenen Einträgen im Arbeitsspeicher, nie den echten Verlauf.
- Tests legen keine Einstellungsdatei mehr je Lauf an (`throwawayDefaults`, fester Name je Test); vorher sammelten sich über 1 700 Dateien in `~/Library/Preferences`.

## [0.48.0] — 2026-11-28

### Neu
- **Ordner und Dateien ins Terminal ziehen.** Ziehst du einen Ordner oder eine Datei aus dem Finder ins Fenster von „Gnotchi Terminal“, steht der Pfad in der Eingabezeile, wie bei Apples Terminal: Leerzeichen und Sonderzeichen sind mit `\` geschützt, dahinter ein Leerzeichen. Mehrere auf einmal gehen auch. Der Pfad wird eingefügt wie mit ⌘V und führt nichts aus, bis du Return drückst. Namen mit Zeilenumbruch oder anderen Steuerzeichen werden nicht eingefügt.

### Intern
- `TerminalRules.shellEscapedPath`/`dropText` (Regel nach Ghostty `Ghostty.Shell.escape`, MIT), `GuardedTerminalView` nimmt nur Datei-URLs an und fügt über den Einsetzen-Weg ein (Klammermodus). SECURE-DESIGN G65 ergänzt, 4 neue Tests, einer davon prüft den Rundweg durch ein echtes zsh.

## [0.47.0] — 2026-11-27

### Neu
- **Türklingel-Livebild in der Insel.** Einstellungen → Mitteilungen → „Türklingel-Kamera“: Trägst du die Adresse eines Kamera-Einzelbilds ein (JPEG oder PNG über `http://` oder `https://`, z. B. von einem kleinen Dienst in deinem Heimnetz), zeigt die Insel beim Hinweis der Home-App das Bild darunter und holt es alle halbe Sekunde neu, solange der Hinweis zu sehen ist. Der Hinweis bleibt dann 30 Sekunden stehen. Ab Werk leer, also aus. „Testen“ holt ein Bild und nennt seine Größe, „Insel testen“ zeigt einen erfundenen Klingel-Hinweis mit Bild, ohne dass jemand klingelt. Gnotchi spricht kein RTSP; die Kamera direkt anzufragen störte im Test den Dienst, der sie schon abholte.
- **Türklingel: App automatisch öffnen.** Neuer Schalter unter Mitteilungen (ab Werk aus): Ein Hinweis der Home-App holt sofort die Klingel-App nach vorn, Aqara Home, falls installiert, sonst Home. Das nimmt dir den Fokus, auch mitten beim Tippen.
- **Klick auf einen Home-Hinweis** öffnet die Klingel-App (Aqara Home oder Home), dort läuft das Livebild. Vorher öffnete der gespiegelte iPhone-Hinweis am Mac nichts Brauchbares.
- **Timer-Ton „Gnotchi“.** Einstellungen → Tasten → „Timer und Spiegel“ → Timer-Ton bietet zusätzlich „Gnotchi“ an, den kurzen Ton der App-Familie (ein „Blubb“ mit fallender Tonhöhe, 0,22 s). Ab Werk bleibt „Glass“.

### Geändert
- **Neues App-Symbol:** das Gnotchi-Maskottchen der App-Familie statt des Glas-Symbols (Notch + Pegel). Auch die Hilfsprogramme „Gnotchi Mitteilungen“ und „Gnotchi Terminal“ tragen es.
- **Neues Menüleisten-Symbol:** Kopf mit Panda-Ohren, darin die Notch-Pille mit Play-Dreieck. Die Restzeit eines laufenden Timers steht weiter daneben.

### Intern
- Türklingel: `DoorbellCamera`/`DoorbellFeed` (nur `http`/`https`, keine Zugangsdaten in der Adresse, keine Weiterleitungen, kein Cache, höchstens 4 MB und 4096 px, nur JPEG/PNG), Bild nur im Arbeitsspeicher, im Protokoll nur der Statuscode. Test-Hinweis `gnotchi-test-tuerklingel` geht nie ans Hilfsprogramm. SECURE-DESIGN G66, 16 neue Tests.
- Klassischer Asset-Katalog `Gnotchi/Resources/Assets.xcassets` (AppIcon, Vorlagenbild `MenuBarGnotchi`); das alte Icon-Composer-Symbol liegt unter `design/AppIcon-glas-alt.icon`, die SVG-Vorlage der Menüleiste unter `design/menueleiste/`. Ton `gnotchi.caf` im Bündel, `CountdownTimer.sound(named:)` lädt ihn und protokolliert Fehlen (Kategorie „timer“). Selbsttest prüft Ton und Menüleisten-Bild, zwei neue Tests.

## [0.46.0] — 2026-11-25

### Neu
- **Bildschirme für die Insel wählen.** Einstellungen → Allgemein → Aussehen zeigt ab zwei Bildschirmen je Bildschirm den Schalter „Insel auf …“. Ab Werk erscheint die Insel überall wie bisher. Abgewählte Bildschirme bekommen keine Insel, die Änderung wirkt sofort. Der letzte gewählte Bildschirm lässt sich nicht abwählen. Ist ein gewählter Bildschirm abgesteckt und bliebe sonst keiner übrig, erscheint die Insel vorübergehend überall. Der Plattenspieler auf dem Schreibtisch hat weiter seine eigene Bildschirmwahl.

### Intern
- `Preferences.islandHiddenScreens` (UUIDs, geprüft), `IslandController.shownScreens` und `screensChanged()`, vier Tests.

## [0.45.0] — 2026-11-24

### Neu
- **YouTube am Stream Deck jetzt in mehreren Browsern.** Der Schalter heißt „YouTube in Browsern gezielt steuern“ und gilt für Chrome, Edge, Helium und Safari (bisher nur Helium). Jede Taste „Wiedergabe“ gehört dem Browser, dessen App sie gewählt hat; im Plugin kommt dafür „Chrome“ zur Auswahl dazu (Plugin neu installieren). Im Browser muss „JavaScript von Apple Events“ eingeschaltet sein; die Einstellungen nennen den Menüweg je Browser, und fehlt die Freigabe, zeigt die Taste „<Browser> freigeben“. Gnotchi fragt nur Browser ab, die laufen und auf dem Deck liegen, zusammen höchstens einmal je Sekunde, reihum und nie zwei gleichzeitig.
- **Search und Firefox sind nicht steuerbar** und stehen deshalb nicht in der Liste: Search erlaubt Skripten nur das Lesen von Adresse und Titel (kein JavaScript, kein Play/Pause), Firefox hat keine Skriptschnittstelle. Für beide bleibt der bisherige Weg über die macOS-Wiedergabe (nur als aktive Quelle). Die Einstellungen sagen das offen.

## [0.44.1] — 2026-11-24

### Neu
- **Terminal-Taste an der großen Insel.** Mit „Terminal-Fenster anbieten“ erscheint unten an der großen Insel eine runde Taste mit dem Symbol `>_`. Ein Klick schließt die Insel und öffnet das Terminal. Sie hat keinen eigenen Schalter unter „Tasten“, sie folgt „Terminal-Fenster anbieten“.

## [0.44.0] — 2026-11-24

### Neu
- **Terminalfenster.** Einstellungen → Allgemein → „Terminal-Fenster anbieten“ (ab Werk aus) zeigt unter „Funktionen“ den Knopf „Terminal“. Er öffnet ein verschiebbares Fenster mit deiner Anmelde-Shell, ⌘N für weitere Fenster, ⌘F Suche, ⌘+/⌘− Schriftgröße. Schließen mit laufendem Programm fragt vorher. Die Schrift ist von Anfang an groß (16 Punkt), mit ⌘0 kehrst du dorthin zurück.
- Das Terminal ist ein **eigenes Programm („Gnotchi Terminal“) ohne Berechtigungen**: Die Shell erbt nichts von Gnotchis Freigaben. Programme im Terminal können die Zwischenablage weder lesen noch schreiben (OSC 52 aus). Ordnerzugriffe fragt macOS unter „Gnotchi Terminal“ ab.

### Intern
- Neu `GnotchiTerminal/` (Fenster, Menü, `TerminalRules`, `GuardedTerminalView`), `Gnotchi/Terminal/TerminalLauncher` (Start nur nach Signaturprüfung), Test `TerminalTests` (13 Fälle). SwiftTerm v1.99.3 (MIT) als Quelltext in `Vendor/SwiftTerm`, kein Paket (Sparkle bleibt die einzige). Sicherheitsentwurf G65, Spec `specs/2026-11-24-gnotchi-terminal.md`. Signier- und Prüfskripte kennen den Helfer.

## [0.43.0] — 2026-11-23

### Neu
- **Umwandeln in der Ablage.** In der unteren Leiste (und per Rechtsklick auf eine Kachel) gibt es „Umwandeln“: Bilder auf 2048, 1280 oder 800 Pixel verkleinern, ins Format JPEG, PNG oder HEIC wandeln, oder mehrere Bilder und PDFs zu einem PDF zusammenfügen. Es wirkt auf die Auswahl, sonst auf alle. Das Ergebnis ist immer eine neue Datei in Downloads (Original bleibt, nie überschrieben, bei gleichem Namen „… 2“) und liegt danach auch in der Ablage. Alles läuft lokal. Ordner, Verknüpfungen, Dateien über 200 MB und Bilder über 400 Megapixel werden übersprungen und mit Grund gemeldet; die übrigen laufen weiter. „Abbrechen“ lässt nichts Halbes zurück.
- **Ortsdaten raus.** Beim Umwandeln von Bildern entfernt Gnotchi Orts- und Kameradaten ab Werk (Einstellungen → Dateiablage → „Beim Umwandeln Ortsdaten entfernen“).

### Intern
- Neu `ShelfConvert` (ImageIO, PDFKit, Grenzen, Hilfsdatei + `link`, Quarantäne wird übernommen), `ShelfLink+Convert`, Test `ShelfConvertTests` (räumt auch Hilfsdateien eines abgestürzten Laufs weg), Sicherheitsentwurf G63, Messprogramm `tools/transform-probe`.

## [0.42.0] — 2026-11-23

### Neu
- **Größere Vorschau in der Ablage.** Ruht der Zeiger etwa eine halbe Sekunde auf einer Bild- oder PDF-Kachel, erscheint die Datei groß in einem eigenen Fenster direkt unter der Insel (bis 760 × 560 Punkte, bei PDFs die erste Seite). Wegbewegen schließt sie. Einstellungen → Dateiablage → „Vorschau beim Überfahren“ (ab Werk an). Das Fenster nimmt weder Maus noch Tasten an und ist nie in einer Bildschirmfreigabe oder -aufnahme sichtbar. Bilder über 400 Megapixel und Dateien über 200 MB werden nicht geöffnet, die Kachel bleibt dann wie sie ist. Stapel, Ordner und andere Dateitypen haben keine Vorschau.

- **Mehrfachauswahl in der Ablage.** Umschalt- oder Befehl-Klick wählt Kacheln (blauer Rand), ein weiterer Klick nimmt sie heraus, ein normaler Klick hebt die Auswahl auf. Teilen, AirDrop, ZIP, ZIP mit Passwort und „Alle ziehen“ wirken dann nur auf die Auswahl, dazu „Entfernen“ und „Aufheben“. „Leeren“ gilt immer für alles. Mit Auswahl zeigt die Leiste nur Symbole.
- **Rückgängig nach Entfernen und Leeren.** Der Hinweis „Entfernt“ hat einen Knopf „Rückgängig“ (etwa 6 Sekunden). Er holt die Einträge ans Ende der Ablage zurück, soweit Platz ist (höchstens 50); nur der letzte Vorgang. Es gehen nur Verweise, nie Dateien. Eigene Kopien aus Dateiversprechen (zum Beispiel ein Mail-Anhang) löscht Gnotchi nach 8 Sekunden, wenn du nicht rückgängig machst.

### Intern
- Neu `ShelfPreview` mit Pixel- und Größengrenze, Test `ShelfPreviewTests`, Sicherheitsentwurf G64 (Vorschau).

## [0.41.0] — 2026-11-22

### Neu
- **Läuft gerade auf Tippis Schreibtischgerät.** Einschalten unter Einstellungen → Aktivitäten → „Tippi-Gerät“ (ab Werk aus) und den Schlüssel eintragen, der auch im Gerät steht. Gnotchi meldet dem Gerät im Heimnetz jede Sekunde Titel, Interpret und App, egal ob Spotify, Musik oder ein Video im Browser. Die Tasten am Gerät steuern die Wiedergabe (Zurück, Wiedergabe/Pause, Weiter) und die Lautstärke des Macs (Leiser, Stumm, Lauter). Unter dem Schalter steht, ob das Gerät erreichbar ist.
- **Sicher im Heimnetz.** Jede Meldung ist mit dem Schlüssel signiert, und Gnotchi führt eine Taste nur aus, wenn auch die Antwort des Geräts richtig signiert ist. Am Mac läuft dafür kein Server. Titel und Interpret gehen unverschlüsselt durchs WLAN, nur signiert: Wer im selben WLAN mitliest, sieht, was läuft.

## [0.40.0] — 2026-11-19

### Neu
- **Schnelleingabe: Termine und Erinnerungen in Alltagssprache.** Einschalten unter Einstellungen → Aktivitäten → „Schnelleingabe“ (ab Werk aus). control + option + N (änderbar) oder die Ring-Taste „Neuer Eintrag“ öffnet eine Zeile unter der Notch. Du tippst zum Beispiel „Zahnarzt morgen 15 Uhr“ oder „Rechnung zahlen bis 30.11.“, darunter siehst du beim Tippen, was daraus wird. Mit Uhrzeit wird es ein Termin (1 Stunde, „bis 17 Uhr“ oder „30 Min“ geht auch), sonst eine Erinnerung. „erinnere mich“ macht immer eine Erinnerung, „!“ am Ende macht sie dringend, Tab wechselt die Art. Uhrzeiten gelten wörtlich im 24-Stunden-Format („halb drei“ ist 02:30, „halb drei nachmittags“ 14:30), Uneindeutiges ist gelb mit „Prüfen“ markiert. ↵ speichert, danach steht kurz „Gespeichert · Rückgängig (⌘Z)“, dann geht die Zeile von selbst zu. Escape schließt ohne Speichern. Nur Deutsch.
- **Gespeichert wird über Kalli.** Gnotchi bekommt keinen Zugriff auf Kalender und Erinnerungen. Es schickt den Eintrag an Kalli, über dieselbe geprüfte Verbindung wie den nächsten Termin. Kalli prüft ihn selbst, legt ihn an und bestätigt erst, wenn er da ist. Läuft Kalli nicht oder antwortet es nicht, bleibt die Zeile offen und sagt das. Braucht Kalli ab 0.16.0.

## [0.39.0] — 2026-11-18

### Neu
- **Als reinen Text einfügen per Kürzel.** Einschalten unter Einstellungen → Zwischenablage → „Kürzel für reinen Text“ (ab Werk aus). ⇧⌘V fügt ein, was du gerade kopiert hast, nur eben ohne Formatierung. Eine Sekunde später liegt die Formatierung wieder in der Zwischenablage, ein normales ⌘V fügt also formatiert ein wie immer. Bei Passwörtern und erkannten Schlüsseln leert Gnotchi die Zwischenablage danach, statt sie zurückzuschreiben. Zweimal ⇧⌘V hintereinander fügt zweimal ein. Das Kürzel kannst du ändern, und es geht auch ohne Verlauf. Einfügen braucht „Mitteilungen in der Notch“. Ohne wandelt das Kürzel die Kopie nur in reinen Text um. Weil das Kürzel systemweit gilt, bekommt eine App, die ⇧⌘V selbst nutzt, es nicht mehr.

## [0.38.0] — 2026-11-18

### Neu
- **Stream Deck: Tasten „Ausgabe“ und „Mikrofon“.** Stellen das Gerät des ganzen Macs um, z. B. auf die AirPods. Rechts ein festes Gerät wählen: Ein Druck schaltet darauf, die Taste leuchtet, solange es eingestellt ist, und sagt „nicht da“, wenn es fehlt. Ohne festes Gerät schaltet jedes Drücken reihum weiter (Favoriten aus dem Mixer zuerst, höchstens 8). Auf dem Regler: drehen wählt vor, drücken übernimmt. Apps mit eigener Geräteauswahl wie Teams behalten ihr Gerät (Teams auf dem Mac bietet keinen Systemstandard).
- **Stream Deck: Teams in der App-Auswahl.** „App-Lautsprecher“ legt den Ton eines Teams-Anrufs auf ein anderes Gerät, z. B. die AirPods, obwohl Teams selbst ein festes Gerät eingestellt hat. Nur der Ton, nicht das Mikrofon; braucht „Lautstärke je App“. Auch „App-Lautstärke“ geht für Teams.

### Geändert
- **Hilfe: Widget zeigt nur graue Platzhalter.** Neuer Hinweis unter „Musik auf dem Schreibtisch“: Nach einem Update findet der Widget-Dienst von macOS die Daten manchmal nicht mehr; `killall chronod` im Terminal behebt das (gemessen am 18.11., macOS 27.2.1).

## [0.37.3] — 2026-11-18

### Behoben
- **Stream Deck: Cover von Spotify fehlte.** Detailreiche quadratische Cover (z. B. aus Spotify) waren nach dem Verkleinern zu groß für die Taste und wurden ohne Hinweis weggelassen, YouTube-Vorschaubilder passten. Gnotchi verkleinert solche Cover jetzt weiter (bis 96 oder 72 px), statt sie zu verwerfen. Das Plugin muss dafür nicht neu installiert werden.

## [0.37.2] — 2026-11-18

### Behoben
- **Stream Deck: mehrere YouTube-Tabs in Helium.** Ein Druck auf die Wiedergabe-Taste pausiert jetzt alle YouTube-Videos, die gerade spielen, und der nächste Druck startet wieder das Video, das zuletzt lief. Bisher startete er immer das Video im ersten Tab, und direkt nach einem von Hand gestarteten Video lief manchmal ein zweites mit los. Titel und Cover auf der Taste zeigen das zuletzt aktive Video.

## [0.37.1] — 2026-11-17

### Geändert
- **Neue Symbole am Stream Deck.** Alle Tasten, Regler und das Plugin-Symbol haben ein neues, einheitliches Aussehen: dunkle Glasfläche, klare weiße Linien und ein warmes Leuchten. Der Name der App steht weiter oben auf der Taste. Stumm erkennst du am abgeblendeten Lautsprecher mit rotem Punkt. Deine Belegung bleibt, du musst nichts neu zuweisen: nach dem Plugin-Update (Einstellungen → Stream Deck → „Plugin installieren“) wechseln die Tasten von selbst.

### Intern
- Stream-Deck-Symbole kommen aus einem gemeinsamen Generator für alle Plugins der App-Familie (Designsprache „Glas“); `tools/deck-icons.swift` ist abgelöst und trägt einen Stopp-Hinweis.

## [0.37.0] — 2026-11-17

### Neu
- **Stream Deck: YouTube in Helium gezielt steuern (ab Werk aus).** Läuft Spotify und daneben YouTube im Browser, bedient die Wiedergabe-Taste mit der App „Helium“ jetzt gezielt den YouTube-Tab, und die Leiste zeigt dessen Titel und Kanal. Einschalten unter Einstellungen → Stream Deck → „YouTube in Helium gezielt steuern“. In Helium muss „Darstellung → Entwickler → JavaScript von Apple Events erlauben“ an sein, macOS fragt beim ersten Mal nach der Steuerung von Helium. Gnotchi führt dort nur festes JavaScript in Tabs von youtube.com aus, liest Adressen nur zum Filtern und lädt nie selbst etwas aus dem Netz. Läuft nichts von YouTube, gilt der bisherige Weg.
- **Stream Deck: Cover auf der Wiedergabe-Taste (ab Werk aus).** Einstellungen → Stream Deck → „Cover auf dem Deck“. Die Taste zeigt das Cover der spielenden App, bei YouTube in Helium das Vorschaubild, mit einem kleinen Play/Pause-Zeichen. Das Bild geht dafür an Elgatos Stream-Deck-App. Gnotchi prüft jedes Bild, verkleinert es selbst auf 144 px und lädt nichts aus dem Netz; das YouTube-Vorschaubild holt der Browser im Tab. Braucht das aktualisierte Plugin.
- **Stream Deck: Hinweis statt stummer Taste.** Ist Heliums Schalter aus oder die Steuerung verweigert, zeigt die Wiedergabe-Taste „Helium freigeben“ und die Leiste beide möglichen Ursachen (Heliums Schalter oder die Steuerungs-Freigabe in den Systemeinstellungen), statt beim Drücken einfach nichts zu tun. Braucht das aktualisierte Plugin (Einstellungen → Stream Deck → „Plugin installieren“).

### Intern
- `release.sh` bricht ab, wenn die Version im Plugin-Manifest nicht zur App-Version passt (gleiche Version verwirft Stream Deck still als „schon installiert“).
- `make install` signiert das Stream-Deck-Plugin jetzt mit der Developer ID. Vorher blieb es in Testfassungen ohne gültige Signatur, Gnotchi hätte es weder übergeben noch angenommen.
- Bildtext-Test wird bei ausgelastetem Mac nicht mehr fälschlich rot: Der Test lässt die Texterkennung mit normaler Priorität laufen (die App bleibt bei „Hintergrund“, eigener Test sichert das ab) und wartet höchstens 90 s statt fest 10 s. Unter künstlicher Volllast in 0,23 s grün.

## [0.36.0] — 2026-11-17

### Neu
- **Lautsprecher je App.** Jede App kann auf einem eigenen Gerät spielen, zum Beispiel Spotify auf den Lautsprechern und der Browser auf den Kopfhörern. Im Mixer auf das Gerät in der Zeile der App klicken und ein anderes wählen. Am Stream Deck gibt es dafür die Aktion **App-Lautsprecher**: drehen = Gerät vorwählen, drücken = übernehmen, auf die Leiste tippen = zurück aufs eigene Gerät; auf einer Taste schaltet jedes Drücken zum nächsten Gerät. Braucht „Lautstärke je App“. Bei einem Gerätewechsel, beim Ausschalten und auch wenn Gnotchi abstürzt, spielt die App wieder auf ihrem eigenen Gerät.
- **Alle Stream Decks, nicht nur Stream Deck +.** „App-Lautstärke“ auf einer Taste hat jetzt das Feld „Taste“: Stumm, Lauter oder Leiser (je Druck 5 %). Damit gehen Lautstärke, Wiedergabe und Lautsprecher auch auf Stream Deck, Mini, XL, Neo, Mobile und Pedal.
- **Fertige Stream-Deck-Profile.** Das Plugin bringt je ein Profil „Gnotchi“ für Stream Deck + und Stream Deck Neo mit allen Funktionen mit; Stream Deck bietet sie beim Installieren an.
- **Neue Symbole.** Ein einheitlicher Satz im Stil der App-Familie (helle Zeichen, Schieferblau als Akzent). Tasten zeigen ihren Zustand als Bild (Pause, wenn etwas läuft; durchgestrichen, wenn stumm), der Text steht oben.
- **Hinweis „Plugin aktualisieren“.** Ist im Stream Deck ein älteres Gnotchi-Plugin installiert, sagen es die Einstellungen über dem Knopf „Plugin installieren“.

### Geändert
- **Freigabe für Systemaudio.** macOS fragt bei Gnotchi nicht immer von selbst nach (gemessen am Mac mini). Mixer, Einstellungen und Stream Deck sagen jetzt, wo du sie einträgst: Systemeinstellungen → Datenschutz & Sicherheit → „Aufnahme von Bildschirm & Systemaudio“ → „+“ → Gnotchi.

## [0.35.0] — 2026-11-17

### Neu
- **Stream Deck (ab Werk aus).** Gnotchi lässt sich jetzt über ein Elgato Stream Deck steuern, am besten mit Drehreglern (Stream Deck +). Einstellungen → Audio → „Stream Deck“ einschalten, dann „Plugin installieren“; Stream Deck fragt selbst nach. Zwei Aktionen:
  - **App-Lautstärke** (Regler oder Taste): Drehen = lauter/leiser, Drücken = stumm, gedrückt drehen = nächster/vorheriger Titel, auf die Leiste tippen = Play/Pause. Die Leiste zeigt App, Prozent, Balken und den laufenden Titel als ruhigen Lauftext.
  - **Wiedergabe** (Taste): Play/Pause, Weiter oder Zurück.
  - Je Aktion wählbar: Spotify, Musik, Safari, Helium, Edge oder „Gerade spielend“. Browser lassen sich nur steuern, solange sie gerade spielen; für ihre Lautstärke braucht es „Lautstärke je App“.
  - Gnotchi nimmt Befehle nur vom eigenen, signierten Plugin an, und nur, wenn Elgatos Stream-Deck-App es gestartet hat. Titel und Interpret gehen dafür an die Stream-Deck-App (kein Cover).
- **Lautstärke je App wird gemerkt.** Ein Regler, der nicht auf 100 % steht, gilt für diese App weiter, auch nach einer Pause, nach dem Neustart der App oder von Gnotchi und nach einem Gerätewechsel. Werte bis 5 % stellt Gnotchi nie von selbst wieder ein. „Gemerkte Lautstärken vergessen“ in den Einstellungen setzt alles zurück.

## [0.34.1] — 2026-11-16

### Neu
- **Unlesbare Verlaufseinträge werden gemeldet.** Fehlt der Schlüssel für den Zwischenablage-Verlauf (zum Beispiel nach einem Umzug der Datenbank auf einen neuen Mac), legt Gnotchi wie bisher einen neuen an, und die älteren Einträge lassen sich nicht mehr lesen. Früher stand das nur im Protokoll. Jetzt zeigen die Einstellungen der Zwischenablage „n Einträge im Verlauf lassen sich nicht mehr lesen …“ und einen Knopf „Unlesbare Einträge entfernen“. Das Schlüsselbund-Verhalten selbst ist unverändert.

## [0.34.0] — 2026-11-16

### Geändert
- **Die Insel ist in Bildschirmfreigabe und -aufnahme unsichtbar.** Teilst du den Bildschirm (Teams, Zoom, …), sehen die anderen die Insel nicht mehr, auch nicht Mitteilungstexte, Claude-Befehle oder Anrufernamen darin. Preis: Die Insel erscheint auch in deinen eigenen Bildschirmfotos und -aufnahmen nicht. Das Zwischenablage-Panel war schon so.

## [0.33.1] — 2026-11-16

### Behoben
- **Regler je App fiel still auf 100 % zurück**, wenn nur ein Audio-Helfer der App endete (z. B. ein Browser-Tab wurde geschlossen). Der Tap wird jetzt mit den übrigen Prozessen neu aufgebaut, der Regler bleibt.
- **Mikrofon stumm:** Wechselst du das Standard-Mikrofon, stellt Gnotchi das vorige Gerät wieder laut, wenn es selbst es stumm gemacht hatte. Vorher blieb es stumm zurück.
- **Mixer:** Regler springen beim Ziehen nicht mehr kurz zurück, wenn gerade eine langsame Abfrage (Spotify/Musik) fertig wird. Die Core-Audio-Abfrage läuft jetzt im Hintergrund statt im Hauptthread (weniger Ruckeln bei vielen Audio-Prozessen).
- **Entzogene Automation:** Entziehst du Gnotchi in den Systemeinstellungen die Steuerung von Spotify/Musik, zeigen Einstellungen und Meeting-Leiser das jetzt an, statt weiter „erlaubt“ zu behaupten.
- **Widget:** Es zeigt nie ein altes Cover zum neuen Titel; ein nicht geschriebenes Cover wird nicht mehr als vorhanden gemeldet. Gnotchi räumt die Widget-Dateien im Ruhezustand nicht mehr jede Sekunde auf.
- Die Meldung „Kein Ton angekommen“ nennt jetzt auch die Pause als mögliche Ursache.

### Intern
- Deep-Audit mit drei unabhängigen Prüfern (Korrektheit, Sicherheit, Performance), Ergebnis und offene Punkte in `docs/SECURE-DESIGN.md` („Deep-Audit 16.11.“). Keine kritischen oder hohen Funde. 844 Tests.

## [0.33.0] — 2026-11-16

### Neu
- **Regler für die Systemtöne im Mixer.** Unter „Systemtöne“ steht jetzt ein Regler (0 bis 100 %) für die Warnton-Lautstärke, also genau die „Warntonlautstärke“ aus Systemeinstellungen → Ton. Er gilt wie dort dauerhaft für den Mac, nicht nur für Gnotchi. Keine neue Freigabe. Auch im Mixer in der Insel.

## [0.32.2] — 2026-11-16

### Geändert
- **Mixer: Regler je App sind beschriftet.** Unter dem Regler steht jetzt, was er bedeutet: „Original, von Gnotchi nicht verändert“ bei 100 %, sonst „Von Gnotchi leiser (lauter) gestellt · 100 % = Original“. Der Regler ist Gnotchis eigene Stufe und wirkt zusätzlich zum Regler in der App (z. B. YouTube) und zur Systemlautstärke. Beim Regler für Spotify und Musik steht „Lautstärke im Player selbst“.

## [0.32.1] — 2026-11-16

### Behoben
- **Audio → Meeting-Leiser: „Musik jetzt erlauben“ wirkte kaputt.** Gemeint war die Apple-App „Musik“, nicht Spotify; sie lief nicht, und die Warnung samt Knopf stand trotzdem da. Jetzt erscheint Warnung und Knopf nur für eine **laufende** App, die Gnotchi noch nicht steuern darf. Läuft sie nicht, steht dort ein Hinweis ohne Knopf („Apple Musik läuft nicht, die Erlaubnis lässt sich erst anfordern, wenn sie läuft“). Der Name heißt jetzt „Apple Musik“, und eine alte Rückmeldung bleibt nach einem neuen Klick nicht stehen.

## [0.32.0] — 2026-11-16

### Geändert
- **Einstellungen neu geordnet.** Der Reiter „Aktivitäten“ war zu lang. Jetzt: **Audio** (neu: Mixer mit „Lautstärke je App“, Meeting-Leiser), **Aktivitäten** (was die Insel zeigt, Code & KI), **Tasten** (neu: Tasten um die Insel, Timer und Spiegel, Wetter; der Reiter „Wetter“ entfällt). Das Fenster ist dafür 60 pt breiter. Im Audio-Reiter steht, wie man Favoriten im Mixer festlegt.

### Behoben
- **„Musik jetzt erlauben“ tat nichts.** War die Musik-App nicht gestartet, blieb der Klick ohne Rückmeldung (macOS fragt nur bei laufender App). Der Knopf sagt jetzt „Musik läuft nicht. Starte die App und klicke dann noch einmal“ und nennt bei Ablehnung den Weg in die Systemeinstellungen.
- **Widget nach einem Update.** Der alte Widget-Prozess blieb nach dem Update am Leben, weil sein Pfad nicht mehr lesbar ist (die Programmdatei wird gelöscht): Der Neustart fand ihn nie („0 alte Prozesse“), das Widget blieb ohne Musik. Der Prozess wird jetzt zusätzlich an seinem Namen erkannt (nur mit leerem Pfad, nur eigener Nutzer, nur älter als Gnotchi) und beendet.

## [0.31.0] — 2026-11-16

### Neu
- **Favoriten im Mixer.** Im Auswahlfeld für Ausgabe und für Mikrofon gibt es unten den Eintrag „Favoriten …“; dort setzt oder entfernst du je Gerät ein Häkchen (Stern). Favoriten erscheinen als Tasten direkt unter dem Auswahlfeld, ein Klick schaltet um, das aktive Gerät ist hervorgehoben. Bis zu 6 je Liste, in der Reihenfolge des Festlegens. Gemerkt wird die feste Geräte-Kennung: Ein gerade abgestecktes Gerät (z. B. das CalDigit) verschwindet aus der Reihe, bleibt Favorit und ist beim Anstecken wieder da. Gilt auch für den Mixer in der Insel; dessen linke Spalte scrollt, wenn die Favoriten sie höher machen.

### Behoben
- **Widget zeigte nach einem Update keine Musik.** Nach dem Update vom 13.11. lief der Widget-Prozess weiter aus dem Zwischenordner von Sparkle statt aus `/Applications`; der Neustart nach dem Update fand ihn wegen des Pfadvergleichs nicht („0 alte Prozesse“). Er beendet jetzt auch Widget-Prozesse aus diesem Zwischenordner (nur die genaue Programmdatei, nur ältere als Gnotchi).

## [0.30.0] — 2026-11-16

*0.28.0 (Tasten-Ring) und 0.29.0 (Meeting-Leiser) sind nicht einzeln erschienen; dieses Release enthält beides, dazu den Mixer (0.30) und die Behebung des Einfrierens.*

### Neu
- **Tasten rund um die große Insel.** Die Werkzeuge (Timer, Wach bleiben, Spiegel, Wetter, Ablage, Zwischenablage) sitzen jetzt als runde Glas-Tasten links und rechts neben der schwebenden Insel, Anheften und Einstellungen unten. Eine laufende Sache zeigt einen Punkt (Timer läuft, Wach bleiben an, Spiegel offen), die Ablage eine Zahl. Der Weg von der Insel zu einer Taste klappt sie nicht zu. Die kleine Leiste in der Insel behält nur noch, was gerade läuft. Einstellungen → Aktivitäten → „Tasten um die Insel“: Hauptschalter und ein Schalter je Taste; ohne Tasten steht wieder die alte Leiste.
- **Mikrofon stumm** (neue Taste, ab Werk aus). Schaltet das Standard-Mikrofon stumm oder wieder laut, ohne neue Freigabe. Die Taste erscheint nur, solange eine App das Mikrofon nutzt oder es stumm ist (oder immer, wenn du es wählst), und wird beim Stummschalten rot. Geht „Stumm“ bei einem Gerät nicht, nimmt Gnotchi die Eingangslautstärke 0; geht auch das nicht, gibt es keine Taste. **Beim Beenden von Gnotchi wird entstummt**, wenn Gnotchi es stummgeschaltet hat.
- **Bildschirmfoto** (neue Taste, ab Werk aus). Öffnet die Screenshot-App des Systems. Gnotchi bekommt dafür keine Bildschirmaufnahme-Freigabe.
- **Geschwindigkeitstest** (neue Taste, ab Werk aus). Startet auf Klick das System-Programm `networkQuality` (höchstens 20 Sekunden) und zeigt Download, Upload, Latenz und Antwortfähigkeit in der großen Insel. Das Ergebnis wird nicht gespeichert. Wichtig: Dabei geht Datenverkehr zu Apples Testservern, nur während des Tests.
- **Batterie in der Ruhe-Insel** (Einstellungen → Aktivitäten, ab Werk aus). Prozent und Ladezustand, solange nichts anderes läuft. Nur auf Macs mit eingebauter Batterie, ohne Freigabe.

- **Meeting-Leiser** (Einstellungen → Aktivitäten, ab Werk aus). Nutzt eine gewählte Meeting-App das Mikrofon (ab Werk in der Liste: Teams, Zoom, FaceTime, Webex, Slack; weitere wählbar, auch ein Browser für Google Meet), senkt Gnotchi die Lautstärke von **Spotify und Musik** auf 20, 30 oder 50 % und blendet sie nach dem Meeting zurück. Tippi-Diktat zählt nicht. Gnotchi merkt sich die ursprüngliche Lautstärke und stellt sie nach dem Meeting, beim Beenden und beim nächsten Start wieder her; änderst du die Lautstärke selbst, gilt dein Wert. Es fragt nie mitten im Meeting nach einer Erlaubnis: Fehlt sie für Spotify oder Musik, steht das in den Einstellungen. Noch nicht: Unterscheidung mehrerer Ausgabegeräte (Teams auf eigenem Lautsprecher).

- **Menüleisten-Popover mit Mixer** (0.30). Ein Klick auf das Gnotchi-Symbol öffnet statt der Liste ein Fenster mit zwei Reitern. **Mixer:** Ausgabegerät, Lautstärke und Stumm, Gerät für Systemtöne, Mikrofon (Gerät, Pegel, Stumm) und eine Zeile je App, die gerade Ton ausgibt, mit ihrem Ausgabegerät (eingebaut, Bluetooth, AirPlay, USB farbig abgesetzt). Regler je App gibt es für Spotify und Musik. **Funktionen:** Timer, Wach bleiben, Bildschirmfoto, Geschwindigkeitstest und der Status (Wetter, Ablage, nächster Termin, Batterie). Unten Einstellungen, Hilfe, Updates, Beenden. Der Mixer fragt nur ab, solange das Fenster offen ist. Die Tastenkürzel des alten Menüs (⌘, und ⌘Q) entfallen.

- **Lautstärke je App** (Einstellungen → Aktivitäten → „Mixer“, ab Werk aus). Im Mixer bekommt jede App mit Ton einen Regler von 0 bis 200 %, auch Browser, FaceTime oder Teams. Dafür braucht Gnotchi die Freigabe **„Audio-Aufnahme“**: Sie erlaubt, den Ton einer App mitzuhören. macOS fragt erst beim ersten Verschieben eines Reglers. Gnotchi hört nur mit, solange ein Regler **nicht auf 100 %** steht; bei 100 %, beim Ausschalten, bei Gerätewechsel und beim Beenden enden alle Regler sofort und die Apps spielen wieder direkt. Der Ton bleibt im Arbeitsspeicher, wird nicht gespeichert, nicht gesendet, nicht protokolliert. Lauter als 100 % mit Weichbegrenzer. Einen Regler gibt es nur für Apps, die auf genau einem Gerät spielen.

- **Mixer auch in der Insel.** Neue Ring-Taste „Mixer“ (rechts, ab Werk an): Ein Klick zeigt Ausgabe, Mikrofon und die Apps mit Ton groß in der Insel, in zwei Spalten. Dieselben Regler wie im Menüleisten-Popover; die Abfrage läuft nur, solange einer von beiden den Mixer zeigt.

### Behoben
- Spotify/Musik erscheinen in der Insel auch dann, wenn macOS sie nicht als „Wiedergabe“ meldet (z. B. weil ein pausierter Browser davorsteht): Gnotchi fragt die App dann selbst, sofern die Automation schon erlaubt ist.
- **Einstellungen → Wiedergabe: Knopf „Spotify jetzt erlauben“.** Löst die Automation-Frage von macOS mit einem echten Lesebefehl aus und merkt sich die Zustimmung lokal. Verweigert macOS sie später, vergisst Gnotchi sie und beendet den Ersatzweg.
- **Das Einstellungsfenster scrollt**, wenn der Inhalt höher ist als der Bildschirm.
- **Gnotchi konnte dauerhaft einfrieren.** Die Abfrage „darf Gnotchi Spotify oder Musik steuern?“ (`AEDeterminePermissionToAutomateTarget`) lief auf dem Hauptthread und kann ohne Zeitgrenze blockieren; zweimal am 15.11. hing die ganze Insel darin, bis man Gnotchi beendete (Absturzbericht, Aufrufer `NowPlayingModel.refreshExtrasIfAllowed`, seit 0.17). Die Abfrage läuft jetzt nur noch im Hintergrund und liefert einen Zwischenspeicher (`AutomationStatus`); niemand wartet mehr darauf. **Dieser Fehler steckt auch in den veröffentlichten Fassungen bis 0.27.0.**

### Intern
- `RingButtons` (Plätze, Randzugabe, Zuklapp-Flächen, Sichtbarkeit), `ActivityModel+Ring`, `IslandView+Ring`, `MicMute`, `SpeedTest`, `Battery`; das Panel der schwebenden Insel wächst um den Ring (`RingLayout`, eine Rechnung für Fenster und Ansicht). Meeting-Leiser: `MeetingDucker`, `DuckLogic`, Lautstärke über `AppleScriptSource` (feste Bundle-IDs, nur bei schon erlaubter Steuerung). Mixer: `MixerAudio`, `MixerModel`, `MixerView`, `PopoverContent`, `WindowVisibility`. 110 neue Tests seit 0.27.0, 811 Tests. Mixer Stufe 2: `AppTapEngine` (Prozess-Taps, Lebenszyklus, Fehlerpfade), `TapMixer` (Verstärkung, Weichbegrenzer, Puffer-Kopie), `GainCell` (atomar, Echtzeit).
- SECURE-DESIGN G55 (Prozess-Taps, Audio-Aufnahme), G54 (Mixer und Popover), G53 (Meeting-Leiser: fremde Lautstärke ändern, nie leise hängen lassen), G51 (Geschwindigkeitstest: fester Pfad, feste Argumente, Zeit- und Ausgabegrenze) und G52 (Ring, Mikrofon, Bildschirmfoto, Batterie ohne neue Freigabe). `/code-audit` auf den Diff: Zeiger im Batterie-Rückruf nur noch schwach gehalten, Test-Prozess blockiert keinen Thread-Pool mehr und hinterlässt keinen Zombie, „Wach bleiben“ nur mit der Funktion.

## [0.27.0] — 2026-11-14

### Neu
- **Text in Bildern ist durchsuchbar.** Gnotchi liest Text aus kopierten Bildern und Bildschirmfotos, direkt auf deinem Mac und im Hintergrund. Suchst du im Verlauf nach einem Wort, findest du auch das Bild, in dem es steht. Rechtsklick auf ein Bild → „Text aus Bild kopieren“. Der erkannte Text liegt verschlüsselt wie der übrige Verlauf. Bilder, in denen Gnotchi einen Schlüssel oder ein Token erkennt, bleiben ohne Text. Tresor-Einträge werden nie gelesen. Abschalten unter Einstellungen → Zwischenablage → „Text in Bildern erkennen“, dabei wird der erkannte Text gelöscht.
- **Angeheftetes steht im Verlauf oben.** Was du anheftest (Stern), bleibt im Verlauf an erster Stelle, egal wie alt es ist, in der Notch-Reihe unter der Überschrift „Angeheftet“. Darunter folgt der Rest wie gewohnt nach Zeit. Lösen schiebt den Eintrag zurück an seinen Platz.
- **Große Ansicht am Mauszeiger.** Unter Einstellungen → Zwischenablage → „Große Ansicht“ gibt es neben Rechts, Links und Unten jetzt „Maus“. Die Ansicht öffnet dann dort, wo der Mauszeiger steht, und rückt am Bildschirmrand so weit nach innen, dass sie ganz sichtbar bleibt.

### Intern
- Neues Feld `sealedOCR` am Verlaufseintrag (leichte Migration, an einer echten Datei aus 0.26.1 geprüft), `ImageText` + `ImageTextIndexer` (seriell, Hintergrund, stapelweises Speichern), SECURE-DESIGN G50. 15 neue Tests, 701 Tests. Gemessen an 92 echten Bildern: Median 0,13 s je Bild; der erste Aufruf nach dem Start wartet rund 50 s auf das Erkennungsmodell von macOS.
- Tests: `@testable import Gnotchi` aus drei Testdateien entfernt, `make test` lief seit dem 29.10. nicht mehr durch.

## [0.26.1] — 2026-11-13

### Behoben
- **Das Schreibtisch-Widget bleibt nach einem Update nicht mehr grau.** Nach dem Update auf 0.26.0 zeigte es nur einen grauen Platzhalter statt der Musik, weil der Widget-Prozess der alten Fassung weiterlief. Gnotchi beendet ihn jetzt beim ersten Start einer neuen Version, macOS startet das Widget dann aus der neuen Fassung.

### Intern
- `WidgetRestart`: einmal je Version, nur der eigene Widget-Pfad, nur derselbe Nutzer, nur vor Gnotchi gestartet (SECURE-DESIGN G49). 3 neue Tests, einer davon liest die Prozessliste am echten System, 686 Tests.

## [0.26.0] — 2026-11-13

### Geändert
- **Musik auf dem Schreibtisch ist jetzt ein echtes macOS-Widget.** Es sieht aus wie Uhr und Kalender: gedämpft, wenn ein Fenster davor liegt (das Cover dann in Graustufen), farbig, wenn der Schreibtisch aktiv ist. Rechtsklick auf den Schreibtisch → „Widgets bearbeiten …“ → „Gnotchi“, dann eine Größe ablegen. Klein zeigt Cover und Titel, Mittel und Groß zusätzlich Zurück, Wiedergabe/Pause und Weiter. Die Darstellung heißt in den Einstellungen „Widget“ statt „Karte“. Ecke, Größe und Verschieben in Gnotchi entfallen, die Größe wählst du beim Hinzufügen. Ein Klick aufs Cover holt die Musik-App nicht mehr nach vorne, das kann ein Widget nicht. Der Plattenspieler bleibt, wie er war.

### Intern
- Neues Ziel `GnotchiWidget` (WidgetKit, Sandbox) und App-Gruppe `LTKJ6Z2VYB.dev.mwlr.gnotchi` für App und Widget. Gnotchi schreibt nur den aktuellen Titel und ein auf 256 px verkleinertes Cover hinein und löscht beides, sobald nichts läuft oder Gnotchi endet. Knöpfe: Befehl im Gruppen-Ordner + Darwin-Weckruf, nur frisch, nur einmal, nur drei Aktionen (SECURE-DESIGN G49). Positivliste und `release.sh` prüfen die neue Berechtigung an App und Widget.
- `scripts/widget-only.sh`: Bei `make dev` und `make install` meldet nur die benutzte Kopie das Widget an (macOS nahm sonst eine alte Kopie aus dem Build-Ordner).
- `make install` brach seit 0.11.0 ab, weil das Hook-Programm „Gnotchi Claude“ nicht signiert wurde, behoben.
- 6 neue Tests für Datenformat, Grenzen und doppelte Befehle, Tests der alten Fensterlage entfernt, 683 Tests.

## [0.25.0] — 2026-11-13

### Geändert
- **Bewegung wie in den anderen Apps der Familie.** In den Einstellungen gleitet die Markierung zum gewählten Reiter und dehnt sich dabei kurz, ein weicher Schatten zeigt, über welchem Reiter die Maus steht. In der Timer-Auswahl der Insel gleitet die helle Markierung zur gewählten Zeit. Die Wiedergabe-Knöpfe in der Insel und am Plattenspieler federn beim Drücken kurz nach, und unter der Maus liegt ein heller Schatten, der von Knopf zu Knopf gleitet. Dieselbe Optik haben Porter, Tippi, TippAI und Kalli.

### Intern
- Neue Datei `Gnotchi/UI/GlassEffects.swift` (gleich in Tippi und TippAI): `SlidingPicker` mit Farbsatz für dunkle Flächen, `glassGhostHost`/`glassGhostItem`, `GlassPressStyle`. 2 neue Tests (`GlassEffectsTests`), 681 Tests.

## [0.24.0] — 2026-11-13

### Neu
- **Ablage: Stapel.** Ziehst du mehrere Dateien auf einmal auf die Insel, liegen sie als **eine Kachel** in der Ablage: Symbol der ersten Datei, eine Zahl daran und „Name + 2“ darunter. Beim Herausziehen kommen alle Dateien des Stapels mit. Rechtsklick → **Stapel auflösen** macht wieder einzelne Kacheln daraus. Im Finder zeigen, Teilen, AirDrop und Entfernen gelten für den ganzen Stapel. Was schon vorher in der Ablage lag, bleibt einzeln.

### Geändert
- **Wach bleiben:** Die Zeile „Von Hand“ heißt jetzt **Ohne Zeitplan**. Sie gilt, wenn du selbst über die Tasse oder eine Dauer einschaltest.

### Intern
- Ablage-Stapel: optionale Kennung `stack` je Eintrag in `ablage.json` (fehlt oder keine UUID → einzeln), `ShelfStore.stacks` fasst sie zu Kacheln, 5 neue Tests (`ShelfStackTests`). Beim Rausziehen steht jetzt die Zahl der Dateien im Protokoll.

## [0.23.0] — 2026-11-09

### Geändert
- **Wach bleiben: Mausbewegung nach Tageszeit.** Im Zeitplan-Fenster (etwa Mo–Fr 9–18 Uhr) bleibt der Mac wach und der Zeiger bewegt sich, damit Teams und Slack dich als aktiv zeigen. Neu unter **Außerhalb**: **Wach, Bildschirm aus**. Dann bleibt der Mac auch abends und am Wochenende wach, der Bildschirm darf aber schlafen. Unter **Von Hand** wählst du **Ohne Maus** oder **Mit Maus** für das Einschalten über die Tasse oder eine Dauer. Die Ansicht ist dafür neu geordnet und auch auf hellem Hintergrund gut lesbar.
- Hattest du den Zeitplan schon ohne „Status in Teams/Slack aktiv halten“ an, bewegt sich der Zeiger im Zeitfenster ab jetzt. Willst du das nicht, schalte den Zeitplan aus und nutze die Dauer-Knöpfe.

### Behoben
- **Beenden von außen räumt jetzt auf.** Wurde Gnotchi von außen beendet (etwa mit `kill` im Terminal), lief der Hilfsprozess für die Mediensteuerung bis zum nächsten Gnotchi-Start weiter. Jetzt beendet Gnotchi ihn mit, wie beim normalen „Beenden“.

### Intern
- SIGTERM, SIGINT und SIGHUP gehen über `NSApp.terminate` (`TerminationSignals`, 2 Tests). Gemessen an der Testkopie: vorher 10 von 10 Läufen mit verwaistem `mediaremote-adapter.pl`, danach 0 von 10.
- Wach bleiben: Regeln in `StayAwake.Plan` (Modus aus/ohne Maus/mit Maus, nächster Fensterbeginn, Stummschalten nach „von Hand aus“), 4 neue Tests und ein Höhentest der Ansicht. SECURE-DESIGN G47 ergänzt.

## [0.22.0] — 2026-11-06

### Geändert
- **Die große Insel schwebt.** Sie hängt nicht mehr an Notch oder Pille, sondern schwebt 8 Punkte darunter in durchscheinendem Glas mit runden Ecken und Schatten. Die kleine Insel bleibt dabei an der Notch stehen. Alle großen Ansichten sind jetzt gleich breit (600 Punkte), die Timer-Auswahl ist dadurch niedriger. Mitteilungen, Anrufe, Hinweise, das Band und das Ablagefeld beim Ziehen bleiben an der Notch.
- **Verschieben.** Zieh die große Insel an einer freien Stelle, wohin du willst. Gnotchi merkt sich die Stelle für alle Bildschirme. Doppelklick auf eine freie Stelle oder Rechtsklick → „Insel zurücksetzen“ holt sie zurück, nah an der alten Stelle rastet sie ein.
- **Schließen.** Weiter durch Wegfahren mit der Maus, dabei zählt der Weg von der kleinen Insel hinüber mit, und nach dem Aufgehen bleiben 1,5 Sekunden, um sie zu erreichen. Neu: Ein Klick daneben schließt sie sofort, Esc im Namensfeld der Timer-Auswahl auch. Die Stecknadel hält sie weiter offen.

### Intern
- Zweites Panel je Bildschirm für groß (`IslandController+Detached`, `IslandView+Detached`, Rechnungen in `DetachedIsland`, 8 Tests). Fenster und Inselform rechnen mit derselben Funktion `IslandController.detachedSize`. Lage als Versatz `islandOffsetX/Y` in den Einstellungen. Die Lücke zwischen den Panels und „Klick daneben“ prüft eine Schleife über `NSEvent.mouseLocation` und `pressedMouseButtons`, nur solange die Maus außerhalb der Insel ist. Kein Ereignis-Mithörer, keine neue Freigabe. SECURE-DESIGN G48.

## [0.21.0] — 2026-11-06

Die Musik steht jetzt auch auf dem Sperrbildschirm, der Mac bleibt auf Wunsch wach, und der Timer hat eine neue Auswahl. 0.20.0 ist nicht einzeln erschienen.

### Neu
- **Musik auf dem Sperrbildschirm.** Auf Wunsch zeigt Gnotchi bei gesperrtem Mac eine kleine Karte mit Cover, Titel, Fortschritt und den Knöpfen Zurück, Wiedergabe/Pause und Weiter, mittig zwischen Uhr und Anmeldung. Ein Klick aufs Cover zeigt es groß. Einschalten unter Einstellungen → Wiedergabe (ab Werk aus). Mit „Titel verbergen“ bleiben nur die Knöpfe.
- **Wach bleiben.** Neues Kaffeetassen-Symbol in der großen Insel: Der Mac schläft nicht ein, für 1, 2 oder 4 Stunden, bis du ausschaltest oder nach Zeitplan (Wochentage, von–bis, ab Werk Mo–Fr 9–18 Uhr). Auf Wunsch hält Gnotchi deinen Status in Teams oder Slack auf „aktiv“: Hast du 4 Minuten nichts eingegeben, bewegt sich der Zeiger um einen Punkt hin und zurück, höchstens einmal pro Minute. Dafür braucht es das Hilfsprogramm „Gnotchi Mitteilungen“ mit seiner Freigabe. Gnotchi startet es auch dann, wenn „Mitteilungen“ aus ist, liest dann aber keine Mitteilungen.

### Geändert
- **Neue Timer-Auswahl.** In der großen Insel stehen jetzt ein Namensfeld mit Start, „− 25 min +“ mit einem Lineal zum Ziehen und die Voreinstellungen 1m, 5m, 10m, 25m, 45m und 1h. Die Insel wird dafür höher.

### Intern
- `LockScreenMusicLink` legt die Karte in einen eigenen Fensterbereich der privaten SkyLight-Schnittstelle (absolute Ebene 400). Öffentliche Ebenen, auch `CGShieldingWindowLevel()+1`, verschwinden beim Sperren (gemessen unter macOS 27.2). Fehlt eine der Funktionen, ist der Schalter aus. Sperrzustand aus den Meldungen von loginwindow plus sekündlicher Prüfung über `CGSessionCopyCurrentDictionary`, damit die Karte nach dem Entsperren nie über allem hängen bleibt. Nur dieses eine Fenster kommt in den Bereich, Klicks können nur die drei Knöpfe und das große Cover auslösen. SECURE-DESIGN G46.
- Wach bleiben: `StayAwake` hält `PreventUserIdleSystemSleep`. `IOPMAssertionDeclareUserActivity` (wie `caffeinate -u`) setzt die Leerlaufzeit nicht zurück, gemessen 8,9 → 9,2 s. Deshalb bewegt das Hilfsprogramm den Zeiger (`NudgePointer`, Befehl `nudge` ohne Inhalt). Gemessen: `HIDIdleTime` springt zur selben Zehntelsekunde auf 0. Neuer Filter-Schlüssel `notes`: false = Hilfsprogramm nur für die Mausbewegung, ohne Leser. SECURE-DESIGN G47.
- Timer-Auswahl und Wach-Seite bekommen eine eigene Höhe (`IslandController.tallHeight`), Fenster und Inselform rechnen mit derselben Höhe. Die Insel nimmt Tastatur nur auf der Timer-Auswahl an (`IslandPanel.allowsKey`).

## [0.19.0] — 2026-11-06

Der Timer zeigt seine Restzeit in der Menüleiste und kann einen Namen tragen.

### Neu
- **Restzeit in der Menüleiste.** Solange ein Timer läuft, steht die Zeit neben dem Gnotchi-Symbol, etwa „4:59“. Pausiert steht „‖ 4:59“ da. Ohne Timer bleibt es beim Symbol.
- **Timer mit Namen.** Unter **Timer → Eigene Zeit oder Name …** gibst du neben den Minuten auf Wunsch einen Namen ein, etwa „Tee“ (höchstens 30 Zeichen). Der Name steht in der Insel, im Timer-Menü („Läuft: Tee“) und beim Ablauf.
- **Neuerungen im Update-Fenster.** Bietet Gnotchi ein Update an, steht im Fenster, was die neue Version bringt.

### Geändert
- **Kräftigere Farben bei „Kontrast erhöhen“.** Ist die Bedienungshilfe in den Systemeinstellungen an, nutzen die Einstellungen Farben mit deutlich mehr Kontrast. Ohne den Schalter bleibt alles wie bisher.
- **Neuer Name der Freigabe.** Hilfe und Einstellungen nennen die Liste so, wie sie unter macOS 27 heißt: „Gerätesteuerung und Datenzugriff“.

### Intern
- Die Restzeit kommt fertig aus dem Modell (`ActivityModel.menuBarClock`) und wird nur gesetzt, wenn sie sich ändert. Eine `TimelineView` im `MenuBarExtra`-Label lief in eine Endlosschleife (Hauptthread 99 %, in einer Mess-App nachgestellt). Mit laufendem Timer kostet das Neuzeichnen etwa 3,5 % eines Kerns, ohne Timer nichts.
- Die Tests laufen ohne Host-App, beim Testlauf startet kein zweites Gnotchi mehr. Der Testschutz hängt an einem Kompilier-Kennzeichen statt an einer Umgebungsvariable.
- `scripts/release-notes.py` erzeugt die Neuerungen fürs Update-Fenster aus dem CHANGELOG-Abschnitt (ohne „Intern“).

## [0.18.2] — 2026-10-28

Der Timer-Ton hält Gnotchi nicht mehr an, und die Einstellungen zeigen alle Reiter vollständig.

### Behoben
- **Kein Stocken mehr beim Timer-Ton.** Jeder Ton hielt Gnotchi für 40 bis 150 Millisekunden an, beim Alarm alle zweieinhalb Sekunden, solange die Insel pulsiert. Das betraf auch die Tonauswahl in den Einstellungen und im Menü. Jetzt startet der Ton nebenher, die Insel läuft dabei ruhig weiter. Ton, Lautstärke und Wiederholung bleiben gleich.
- **Reiter „Zwischenablage“ in den Einstellungen nicht mehr abgeschnitten.** Der Name stand als „Zwischenabla…“ in der Leiste.
- **Weniger Weckrufe für den Akku.** Sieben regelmäßige Prüfungen (Ablage beim Ziehen, Zwischenablage, Musik auf dem Schreibtisch, Mitteilungen, Kennzeichen im Dock, Claude Code, Freigabe-Abfrage des Hilfsprogramms) dürfen jetzt um ein Zehntel ihres Abstands verschoben laufen. So kann macOS sie mit anderen Aufgaben bündeln, statt den Prozessor jedes Mal eigens zu wecken. Die Zwischenablage zum Beispiel bemerkt eine Kopie dadurch höchstens 0,05 Sekunden später.

### Intern
- `CountdownTimer.play` spielt in einer eigenen Warteschlange (`dev.mwlr.gnotchi.ton`). Dort läuft keine Ereignisschleife: Ein `NSSound(named:)` erfährt nie, dass er fertig ist, gilt weiter als „spielt“, und jede Wiederholung bliebe stumm (gemessen im Nachbau). Deshalb nach `duration` + 0,1 s selbst `stop()`. Messpunkt `timer`: „Ton gestartet in … ms“. In der Bild-Testkopie gemessen: 5 von 5 Tönen gestartet, derselbe Ton dreimal hintereinander.
- `Timer.tolerance` = Abstand ÷ 10 an `DragWatcher`, `ClipboardLink`, `DesktopMusic`, `NotificationWatcher`, `DockBadgeReader`, `ClaudeLink` und der Freigabe-Abfrage in `GnotchiMitteilungen/main.swift`. Fund aus dem Abgleich mit BAMA (`performance`).
- Bild-Testkopie mit Befehlskanal (G45, nur im Debug-Build): eigene Kennung `dev.mwlr.gnotchi.bild`, Fensterbilder von Einstellungen und Hilfe, Darstellung hell/dunkel umschalten. Im veröffentlichten Gnotchi nicht enthalten.
- Nicht übernommen nach Messung: eigener Zwischenspeicher für Datei-Symbole (macOS hält sie nach dem ersten Mal selbst vor, 0,04–0,1 ms je Abfrage) und ein Hinweis bei belegtem Kürzel (macOS nimmt Kürzel auch an, wenn eine andere App sie hält, nur ein doppeltes in derselben App scheitert).

## [0.18.1] — 2026-10-28

Der Plattenspieler wechselt die Coverfarben ohne Ruckler.

### Behoben
- **Kein Stocken mehr beim Titelwechsel im Plattenspieler.** Beim neuen Cover rechnet Gnotchi aus dessen Farben den Verlauf, den Lichtschein und die Neonschrift. Das hielt die App jedes Mal rund 75 Millisekunden an, genug für einen spürbaren Ruckler. Jetzt sind es rund 6 Millisekunden, die Farben bleiben genau gleich. Betrifft nur die Darstellung „Plattenspieler“.

### Intern
- `TurntableColors.average` nutzt einen gemeinsamen `CIContext` statt neun neuer je Cover. Gemessen per Nachbau der Berechnung (12 Cover, Median ~75 ms → ~6 ms, Ergebnis bitgleich). Fund aus dem Abgleich mit BAMA (`performance/recipes.md`: „Never make a `CIContext` per call“).

## [0.18.0] — 2026-10-28

Alle Dateien der Ablage auf einmal herausziehen, und Zurückholen, wenn am Ziel nichts ankommt.

### Neu
- **„Alle ziehen“.** In der großen Ablage steht unten links ein neuer Griff, sobald mindestens zwei Dateien darin liegen. Zieh ihn, und alle Dateien wandern in einem Zug ans Ziel, wie eine Mehrfachauswahl im Finder. Wie beim einzelnen Rausziehen wird kopiert, die Originale bleiben, wo sie sind.
- **„Zurückholen“ nach dem Rausziehen.** Nimmt Gnotchi Dateien nach dem Rausziehen aus der Ablage, zeigt die Insel 6 Sekunden lang „Rausgezogen“ mit der Anzahl und einem Knopf „Zurückholen“. Ein Klick legt genau diese Einträge zurück. Das hilft, wenn das Ziel die Übernahme meldet, aber nichts anlegt: Der Finder tut das zum Beispiel, wenn dort schon eine gleichnamige Datei liegt. Ist „Nach dem Rausziehen entfernen“ aus, erscheint kein Hinweis.

### Intern
- `DragSource` nimmt mehrere URLs (`init(urls:…)`, ein Ziehvorgang mit allen, leicht versetzter Stapel); `ShelfLink.draggedOut(_:[Item])`, `restoreLastDrag()`, `ShelfStore.restore(_:)` (eigene Kopien gelten wieder als benutzt, Höchstzahl gilt). `Notice.action` (`NoticeAction.restoreShelf`): nur Hinweise mit Knopf sind anklickbar, sie bleiben doppelt so lange; Überfahren klappt aus einem Hinweis weiterhin nichts auf. 7 neue Tests (`ShelfDragAllTests`), ein Render-Fall (`notch/pill-notice-restore`).

## [0.17.5] — 2026-10-27

Der Plattenspieler ist wieder klar statt milchig.

### Behoben
- **Kein grauer Schleier mehr auf dem Plattenspieler.** Das Gerät war blass, die Platte grau statt schwarz, je nach Cover mit grauem oder olivem Stich. Ursache war die Farbtönung des Raums: Sie sollte das Gerät nur leicht in die Coverfarbe tauchen, lag im echten Fenster aber als deckende Schicht darüber. Die Tönung ist entfernt. Farbverlauf, Lichtschein und Neonschrift nehmen die Coverfarbe weiter auf.

### Intern
- `TurntableView.deck` ohne Tönungs-Overlay, `layers(at:)` ohne den Parameter `shadows` (gab es nur für die Tönungsmaske). Die Testbilder (`ImageRenderer`) zeigten die Mischart `softLight` korrekt, das echte Fenster nicht, wahrscheinlich schon seit 0.17.0. Gefunden per Messschalter am Schreibtisch: ohne Tönung klar. Neues Testbild mit hellem Cover (`testRenderTurntableWhiteCover`).

## [0.17.4] — 2026-10-27

Der Tonarm steht wieder ganz auf dem Plattenspieler.

### Behoben
- **Tonarm ragt wieder über den Plattenspieler hinaus.** Lager und Gegengewicht waren an der Oberkante des Geräts abgeschnitten. Die Farbtönung des Raums bleibt trotzdem auf Gerät und Arm, die Luft daneben wird nicht gefärbt.

### Intern
- Die Maske begrenzt nur noch die Tönung (`TurntableView.deck`), nicht mehr alle Ebenen. Maskenform: `layers(at:shadows: false)`, also Gerät, Platte und Arm ohne die weichen Armschatten. Seit dem Tönungs-Fix von 0.17.0 schnitt die Maske alles außerhalb der Gerätefläche ab. Vorher/Nachher per `testRenderTurntable`.

## [0.17.3] — 2026-10-27

Hülle und Platte im richtigen Verhältnis.

### Behoben
- **Größere Hülle am Plattenspieler.** Die Hülle neben dem Plattenspieler war ein Viertel kleiner als die Platte und wirkte wie eine Single. Jetzt ist sie knapp so groß wie die Platte. Der echte LP-Maßstab, etwas größer als die Platte, wirkte aufrecht neben der schräg gesehenen Platte zu wuchtig. Damit alles bei einem Drittel des Bildschirms bleibt, ist der Plattenspieler etwas kleiner geworden.

### Intern
- Plattenbreite im Bild aus der gemessenen Perspektive (0,565 Gerätebreiten), Hülle 0,52 (vorher 0,42). Test prüft das Verhältnis und dass die Hülle nie größer als eine echte LP wird.

## [0.17.2] — 2026-10-27

Start und Stopp am Plattenspieler, so wie an einem echten.

### Behoben
- **Start/Stopp-Knopf statt Tonarm.** „Tonarm bedienen“ reagierte kaum: Starten ging, Stoppen nie. Jetzt bedienst du den Plattenspieler über den großen Start/Stopp-Knopf unten links am Gerät. Ein Klick hält die Musik an oder startet sie, der Knopf wird dabei kurz dunkler, und der Tonarm fährt von selbst. Der Schalter heißt jetzt Einstellungen → Wiedergabe → „Start/Stopp-Knopf bedienen“ (ab Werk aus, wer „Tonarm bedienen“ an hatte, hat ihn an).

### Intern
- Gemessen per Messpunkt: Die Farbtönung über dem Gerät fing jeden Klick ab; oben drauf gelegt kam beim Spielen trotzdem kein Klick an, weil der Griff zehnmal pro Sekunde mit dem Arm neu gesetzt wurde. Der Knopf steht fest, Test prüft seine Lage im Sockelbild.

## [0.17.1] — 2026-10-27

Die Zwischenablage öffnet wieder sofort.

### Behoben
- **Strg+< öffnet ohne Wartezeit.** Mit vielen Einträgen dauerte es spürbar, bis die Zwischenablage aufging, aus der Notch wie am Rand. Gnotchi baute beim Öffnen alle Karten auf einmal und verkleinerte dabei jedes gespeicherte Bildschirmfoto neu. Jetzt entstehen nur die Karten, die du siehst, und die Vorschaubilder liegen schon bereit: Gnotchi bereitet sie nach dem Start und bei jedem neuen Bild im Hintergrund vor.

### Intern
- Gemessen an 350 Einträgen (92 mit Bild): vorher rund 90 % der Wartezeit im Aufbau der Kartenreihe, davon über die Hälfte im Entpacken der Bilder. Vorbereiten danach: 88 Vorschaubilder in knapp 2 s, im Hintergrund. Protokoll (`zwischenablage`) nennt nur Anzahl und Dauer.

## [0.17.0] — 2026-10-27

Ein Plattenspieler auf dem Schreibtisch, und Shuffle in der Insel.

### Neu
- **Plattenspieler als Hintergrund.** Die Musik auf dem Schreibtisch gibt es jetzt auch als Plattenspieler: mittig, etwa ein Drittel des Bildschirms groß, links daneben die Hülle mit dem Cover, darunter Titel und Interpret. Die Platte dreht sich, solange Musik läuft. Der Tonarm fährt beim Start auf die Platte, wandert im Lauf des Titels langsam nach innen und geht beim Pausieren in die Ablage. Dahinter liegt ein Farbverlauf aus den Farben des Covers, der beim Titelwechsel weich überblendet. Er liegt unter deinen Schreibtisch-Symbolen, die bleiben sichtbar und klickbar. Einschalten unter Einstellungen → Wiedergabe → „Cover und Titel auf dem Schreibtisch“, dann „Darstellung: Plattenspieler“ (ab Werk bleibt es die Karte).
- **Bildschirm wählbar.** Für den Plattenspieler wählst du, auf welchem Bildschirm er steht (ab Werk der Hauptbildschirm). Ist der gewählte Bildschirm nicht angeschlossen, nimmt Gnotchi den Hauptbildschirm, bis er wieder da ist.
- **Neonschrift „Now Playing“.** Über dem Plattenspieler leuchtet auf Wunsch ein Neon-Schriftzug in der Farbe des Covers. Er zündet beim Start mit kurzem Flackern und brummt ab und zu leise nach. Abschalten unter Einstellungen → Wiedergabe → „Neonschrift „Now Playing““ (ab Werk an).
- **Tonarm bedienen.** Auf Wunsch startest und hältst du die Musik, indem du den Tonarm anfasst. Einschalten unter Einstellungen → Wiedergabe → „Tonarm bedienen“ (ab Werk aus).
- **Shuffle.** Bei Spotify und Musik steht in der großen Insel und unter dem Plattenspieler ein Shuffle-Knopf. Ist Shuffle an, ist der Knopf hell hinterlegt und hat einen Punkt darunter. Ist es aus, ist er gedimmt.

### Gut zu wissen
- Shuffle gibt es nur bei Spotify und Musik, nicht bei Videos im Browser. Der erste Klick kann die Frage von macOS auslösen, ob Gnotchi Spotify bzw. Musik steuern darf.
- Ein Favoriten-Herz fehlt noch: Musik nimmt den Befehl bei Apple-Music-Titeln an, ändert aber nichts, und Spotify lässt sich von außen gar nicht so steuern. Es kommt in einer späteren Version auf anderem Weg.
- Solange die Platte dreht, braucht Gnotchi etwa ein Zehntel eines Prozessorkerns (gemessen am Mac mini). Bei Pause steht alles still.

### Intern
- Plattenspieler aus KI-Fotos, in Ebenen zerlegt (Sockel, Platte, Glanz, Spindel, Tonarm, Schatten), Perspektive per gemessener Homografie (`TurntableGeometry`). Rohmaterial liegt nicht im Repo.
- Schrift Neonderthaw (SIL OFL 1.1) mitgeliefert, Lizenz unter „Fremdcode“.
- Shuffle per AppleScript, gleiche Regeln wie Spulen (G7): feste Kennungen, nur an laufende Apps, 3-s-Zeitgrenze, ein Befehl gleichzeitig, nur auf Klick. Den Stand liest Gnotchi nur, wenn macOS die Steuerung schon erlaubt hat (`AEDeterminePermissionToAutomateTarget` ohne Dialog).

## [0.16.0] — 2026-10-27

Eine ruhigere Insel ohne Notch und eine Ablage, die sich selbst aufräumt.

### Neu
- **Ruhige Insel ohne Notch.** Auf Bildschirmen ohne Notch war die Insel immer schwarz, auch wenn sie nur Wetter oder Ungelesen-Zahlen zeigte. Auf einer hellen Menüleiste fiel sie dann auf. Jetzt sieht sie in diesem Fall aus wie die Menüleiste, mit Glas und passender Schrift. Sobald etwas läuft (Musik, Timer, Termin, Anruf, Diktat, Mitteilung, Mikrofon oder Kamera), wird sie wieder schwarz. Abschalten unter Einstellungen → Allgemein → Aussehen → „Ruhige Insel ohne Notch“ (ab Werk an). Mit Notch bleibt die Insel schwarz.
- **Bildschirmfotos verschwinden wieder aus der Ablage.** Automatisch abgelegte Bildschirmfotos bleiben nur noch eine wählbare Zeit in der Ablage: 5, 15, 30 oder 60 Minuten oder immer (ab Werk 30). Die Datei selbst bleibt liegen, nur der Eintrag in Gnotchi geht. Einstellen unter Einstellungen → Ablage → „Bildschirmfotos behalten“. Dateien, die du selbst hineinziehst, laufen nie ab.

### Gut zu wissen
- Bildschirmfotos, die schon vor dem Update in der Ablage lagen, laufen nicht ab. Entferne sie bei Bedarf von Hand.

### Intern
- Messpunkt Fokus: Wechselt die vordere App, während eine Mitteilung oder ein Anruf zu sehen ist, steht im Protokoll (Kategorie `fokus`), ob Gnotchi oder sein Hilfsprogramm das war. Nur ja oder nein, keine App-Namen. Gemessen am 27.10.: Eine Mitteilung nahm keiner App den Fokus.
- `ablage.json` merkt sich bei automatisch abgelegten Bildschirmfotos den Zeitpunkt (`shot`, Schema weiter `v: 1`, ältere Versionen übergehen das Feld). Beim Lesen geprüft: nur eine endliche Zahl nach 2020.

## [0.15.1] — 2026-10-26

Drei Korrekturen, gefunden an der echten MacBook-Notch.

### Behoben
- **„Alle …“ öffnet vorne.** Der Knopf in der großen Insel öffnete die Zwischenablage hinter der Insel, sichtbar erst, wenn die Maus wegging. Jetzt öffnet er direkt die Seitenansicht am Rand.
- **Bilder statt Datei-Symbol.** Kopierst du ein Bildschirmfoto als Datei (etwa aus CleanShot), zeigen Karte, Insel und Vorschau jetzt das Bild. Die Vorschau nennt darunter den Pfad. Das gilt für alles, was ab jetzt kopiert wird. Ältere Einträge zeigen das Bild nur, wenn es damals mitgespeichert wurde.
- **Band klappt nicht mehr sofort zu.** Ein Klick auf die Ablage im linken Teil des Bands öffnete die große Insel, die schloss sich aber gleich wieder: Sie ist schmaler als das Band, und die Maus stand danach neben ihr. Jetzt bleibt sie kurz offen, bis du hineinfährst.

### Intern
- `ClipThumbnails.image` nimmt jetzt auch Datei-Einträge mit gespeichertem Bild an (`public.file-url` + `public.png`, gemessen an Clop). Gelesen wird nur das gespeicherte Bild, nie die Datei (G40). Text mit Bild bleibt eine Textkarte (getestet).
- `IslandController`: Schrumpft die Insel beim Aufklappen aus dem Band unter der Maus weg, wartet das erste Zuklappen 1,5 s statt 300 ms.

## [0.15.0] — 2026-10-26

Musik auf dem Schreibtisch, und eine Vorschau für die Zwischenablage.

### Neu
- **Musik auf dem Schreibtisch.** Gnotchi zeigt auf Wunsch Cover, Titel und Interpret auf dem Schreibtisch, hinter allen Fenstern. Einschalten unter Einstellungen → Wiedergabe → „Cover und Titel auf dem Schreibtisch“ (ab Werk aus), dort wählst du auch Ecke und Größe (Klein, Mittel, Groß). Die Anzeige ist da, solange Musik spielt oder pausiert, und geht nach 10 Minuten Pause weg. Fährst du darüber, erscheinen ganz unten Zurück, Pause und Weiter. Ein Klick aufs Cover holt die App nach vorne, die gerade spielt.
- **Frei verschiebbar.** Zieh die Anzeige mit der Maus, wohin du willst, bündig in eine Ecke und bis auf Höhe des Docks. Gnotchi merkt sich die Lage relativ zur nächsten Ecke, so bleibt sie beim Wechsel zwischen Bildschirmen, wo sie hingehört.
- **Vorschau per Leertaste.** In der Zwischenablage zeigt die Leertaste die markierte Karte groß: Text vollständig, Bild groß, Farbe mit HEX, RGB und HSL, Link als volle Adresse. ←/→ blättert weiter, Leertaste oder Esc schließt. Steht im Suchfeld schon Text, bleibt die Leertaste ein Leerzeichen.

### Gut zu wissen
- Die Schreibtisch-Anzeige erscheint nur auf dem Hauptbildschirm. Das Dock liegt immer darüber.
- Der Klick aufs Cover startet nie eine App. Er holt nur eine, die schon läuft, nach vorne.

### Intern
- `DesktopMusicLink`: randloses Fenster eine Ebene über den Schreibtisch-Symbolen, dieselben Daten wie die Insel (G4–G6), keine Berechtigung, kein Netz. Lage als Ecke + Abstand gespeichert, Zurückholen in den erlaubten Bereich nach dem Ziehen. `ClipPreview` mit HSL-Umrechnung (getestet). SECURE-DESIGN G44.

## [0.14.0] — 2026-10-26

Die Zwischenablage klappt jetzt aus der Notch herunter, und jede Karte zeigt ihren Inhalt so, wie er ist.

### Neu
- **Aus der Notch.** ⌃< klappt die Zwischenablage direkt aus der Notch herunter, auf Bildschirmen ohne Notch aus der Pille oben. Oben stehen die Suche und deine Sammlungen als Knöpfe mit Name und Anzahl, darunter eine Reihe Karten, getrennt nach „Heute“, „Gestern“ und älteren Tagen. ←/→ wählt, Doppelklick oder ↵ fügt ein. Fährt die Maus hinaus, klappt die Ansicht wieder zu.
- **Mehr Platz auf Wunsch.** Drückst du ⌃< nochmal oder klickst auf „Mehr“, öffnet sich die große Ansicht am Rand, mit derselben Suche und Sammlung. Ein drittes Mal schließt. Wer lieber gleich am Rand startet, schaltet unter Einstellungen → Zwischenablage „Zuerst aus der Notch“ aus.
- **Karten je Inhalt.** Ein kopierter Farbcode wie `#E50914` oder `rgb(…)` erscheint als Farbfläche mit Hex-Wert. Bilder füllen die Karte, Links zeigen die Domain groß und den Pfad klein, Dateien ihr Symbol. Schlüssel und Tresor-Einträge bleiben verdeckt. Auch die große Ansicht zeigt Farbfelder und Domains.
- **Stern und Papierkorb.** Fährst du über eine Karte, kannst du sie direkt anheften oder löschen.

### Gut zu wissen
- Links lädt Gnotchi nicht. Es gibt keine Vorschaubilder von Webseiten, die Domain steht nur als Text da.
- Eine Vorschau per Leertaste kommt in einer späteren Version.

### Intern
- `ColorCode` (nur ganze Kopie, höchstens 64 Zeichen, verankerte einfache Muster), `ClipDays` (Tagestrenner, getestet über die Zeitumstellung), `ClipTile`. Das Herunterklappen ist ein eigenes, nicht aktivierendes Fenster eine Ebene unter der Insel, oben bündig mit Notch bzw. Menüleiste, nicht in Bildschirmfreigaben. Die verspätete Fokusverlust-Meldung schließt beim Wechsel zur großen Ansicht nicht mehr das neue Fenster. Testbilder mit erfundenen Einträgen (`ClipboardRenderTests`). Keine neue Berechtigung, kein Netz.

## [0.13.0] — 2026-10-26

Kopierte Schlüssel stehen nicht mehr lesbar im Verlauf.

### Neu
- **Schlüssel und Tokens erkennen.** Kopierst du einen API-Schlüssel, ein Token oder einen privaten Schlüssel, erkennt Gnotchi das an der Form, etwa an der Vorsilbe des Anbieters. Rund 40 Dienste sind dabei, darunter OpenAI, Anthropic, GitHub, Cloudflare, Stripe, ElevenLabs und Rafter. In der Seitenansicht steht dann nur `••••••` mit der Art und der Restzeit. Der Eintrag erscheint nicht in der Notch und lässt sich nicht herausziehen. 5 Minuten nach der letzten Nutzung ist er weg. Liegt er dann noch in der Zwischenablage, leert Gnotchi sie auch. Doppelklick fügt weiter ein. Behalten willst du ihn? Rechtsklick → In Tresor.
- Erkannt wird nur, wenn die ganze Kopie der Schlüssel ist. Ein Schlüssel mitten in einem längeren Text bleibt ein normaler Eintrag. Schlüssel ohne feste Vorsilbe (etwa Hostinger, Mistral, ältere von Cloudflare) erkennt Gnotchi nicht.
- **In Sammlungen löscht Gnotchi nichts.** Liegen dort schon Schlüssel, erscheinen sie verdeckt, und die Seitenansicht bietet einmal an, sie in den Tresor zu verschieben.
- Ab Werk an. Abschalten unter Einstellungen → Zwischenablage → „Schlüssel und Tokens erkennen“.

### Behoben
- Der Hinweis in den Einstellungen sagte noch „Einfügen machst du selbst mit ⌘V“. Seit 0.12.0 fügt ein Doppelklick ein.

### Intern
- `SecretDetector` mit 41 festen, verankerten Mustern (gitleaks-Standardkonfiguration, MIT, plus Anbieter-Doku). Keine Entropie-Schätzung. Nur reiner Text bis 8 KB. Die Art wird aus dem entschlüsselten Inhalt im Arbeitsspeicher berechnet, nicht gespeichert, also kein neues Datenbankfeld. Automatisch gelöscht werden nur lose, erkannte, abgelaufene Einträge. Verlässt ein gespeichertes Geheimnis eine Sammlung, beginnt die Frist neu. Protokoll nur mit Zahlen. SECURE-DESIGN G43. 584 Tests.

## [0.12.0] — 2026-10-26

Gnotchi fügt jetzt selbst ein: Doppelklick in der Seitenansicht, und der Eintrag steht in deiner App.

### Neu
- **Einfügen per Doppelklick.** In der Seitenansicht der Zwischenablage fügen Doppelklick, ↵ und ⌘1 bis ⌘9 den Eintrag direkt in die App ein, in der du gerade arbeitest. ⇧ dazu fügt reinen Text ein. Das klappt auch mit dem Tresor, nach Touch ID oder deinem Mac-Passwort. Ein einfacher Klick markiert nur noch. „Nur kopieren“ steht im Rechtsklick-Menü.
- **Name der Sammlung oben.** Über den Karten steht jetzt, welche Sammlung offen ist. Unten bleiben die Reiter als Symbole.

### Gut zu wissen
- Das ⌘V drückt das Hilfsprogramm „Gnotchi Mitteilungen“, das die Bedienungshilfen-Freigabe schon hat. Gnotchi selbst bekommt weiter keine. Deshalb geht Einfügen nur, wenn „Mitteilungen in der Notch“ an ist. Sonst kopiert Gnotchi wie bisher, und du drückst ⌘V selbst. Die Zeile unten in der Seitenansicht zeigt, was gerade gilt.
- Die Kacheln in der Notch kopieren weiterhin nur.

### Intern
- Neuer Befehl `{"v":1,"paste":true}` über den beidseitig geprüften Socket `notify.sock`. Er trägt keinen Inhalt, keine Taste und kein Ziel. Das Hilfsprogramm drückt darauf genau ⌘V (`PasteKey.swift`, Tastencode 9, nur ⌘), höchstens einmal je 0,3 s, nicht wenn Gnotchi vorn ist, nur mit Freigabe. Die Lint-Regel `keine_eingaben_im_helfer` nimmt nur diese Datei aus. Beim Tresor hängt das Einfügen an `ClipboardLink`, nicht an der Seitenansicht. Die schließt sich, sobald der Passwort-Dialog den Fokus nimmt, und vorher ging das Einfügen dabei verloren. SECURE-DESIGN G42. 570 Tests.

## [0.11.1] — 2026-10-24

### Behoben
- **Im Band lag die Kontingent-Anzeige teilweise unter der Notch.** Das passierte, wenn links nur eine Claude-Sitzung stand und rechts nichts. Dann rutschte „Claude … · Codex …“ über die Mitte, und der Anfang verschwand hinter der Kamera. Jetzt bleibt alles links neben der Notch.

### Intern
- Rechte Hälfte des Bands immer als eigenes Element (`HStack` mit `Spacer`). Ein leeres `EmptyView` nahm trotz `.frame(maxWidth:)` keinen Platz, die Notch-Lücke saß dadurch nicht mehr über der Kamera. Neues Testbild `notch-band-claude-quota`. 568 Tests.

## [0.11.0] — 2026-10-24

Das Wichtigste: Gnotchi merkt sich jetzt, was du kopierst. Mit Sammlungen, einem Tresor für Geheimes und Import aus PastePal.

### Neu
- **Verlauf der Zwischenablage.** Einschalten unter Einstellungen → Zwischenablage (ab Werk aus). Gnotchi merkt sich Text, formatierten Text, Links, Bilder und Dateien, Dateien nur als Verweis. Mit ⌃< öffnet sich am Bildschirmrand eine Seitenansicht mit Suche, das Kürzel ist frei wählbar. Ob die Ansicht rechts, links oder unten sitzt, stellst du ein. ↑ und ↓ wählen, ↵ kopiert, ⇧↵ kopiert als reinen Text, ⌘1 bis ⌘9 holen die ersten neun. Einfügen machst du danach selbst mit ⌘V. Gnotchi drückt keine Tasten für dich und braucht deshalb auch keine Bedienungshilfen.
- **Zwischenablage in der Notch.** In der Leiste der großen Insel sitzt ein neues Symbol. Es zeigt Angeheftetes und die letzten Kopien als Kacheln. Ein Klick kopiert, ⇧-Klick kopiert als reinen Text, „Alle …“ öffnet die Seitenansicht.
- **Sammlungen und Angeheftetes.** Per Rechtsklick heftest du einen Eintrag an, legst ihn in eine Sammlung oder gibst ihm einen Titel. Du kannst eine Karte auch auf einen Reiter unten ziehen. Ein Eintrag darf in mehreren Sammlungen stecken. Die Suche findet Titel und Inhalt. Angeheftetes und Sammlungen bleiben, der übrige Verlauf hält 30 Tage oder 1 000 Einträge.
- **Tresor für Geheimes.** In einer Tresor-Sammlung stehen nur Titel und Punkte. Den Inhalt gibt es erst nach Touch ID oder deinem Mac-Passwort. Danach bleibt der Tresor fünf Minuten offen. Das Schloss oben sperrt ihn sofort, Bildschirmsperre und Ruhezustand ebenso. Was du aus dem Tresor kopierst, ist als vertraulich markiert, andere Verlaufs-Apps übernehmen es also nicht. Nach 60 Sekunden leert Gnotchi die Zwischenablage wieder, außer du hast inzwischen etwas anderes kopiert.
- **Aus PastePal importieren.** Unter Einstellungen → Zwischenablage → „Aus PastePal importieren …“ übernimmt Gnotchi deine Sammlungen samt Einträgen. Für jede Sammlung entscheidest du, ob sie in den Tresor kommt. PastePal exportiert nur reinen Text, Formatierungen gehen dabei verloren. Danach liegt die Exportdatei im Papierkorb. Leere ihn, denn sie enthält alles im Klartext.
- **Nie im Verlauf** landen Kopien, die eine App als vertraulich kennzeichnet (etwa die Passwörter-App), und alles aus Apps auf deiner Ausschlussliste. In den Einstellungen pausierst du das Mitlesen für 30 Minuten.

### Behoben
- **Gnotchi startete manchmal gar nicht.** 0.10.0 konnte direkt beim Start abstürzen. Die Insel ging los, während die App sich noch aufbaute. Jetzt startet sie einen Augenblick später.

### Intern
- Verlauf je Feld mit AES-256-GCM verschlüsselt, Datensatz-ID als zusätzliche authentifizierte Daten. Der Schlüssel liegt im Schutzklassen-Schlüsselbund in Gnotchis eigener Gruppe. Dafür trägt Gnotchi ab 0.11.0 ein eingebettetes Provisioning-Profil (einmal je Mac: `make profile`). Der Tresor-Schlüssel ist per `.userPresence` an Touch ID gebunden, die fünf Minuten misst Gnotchi selbst. Speicher: SwiftData in `~/Library/Application Support/Gnotchi/Zwischenablage` (0700), schon für den späteren iCloud-Abgleich aufgebaut. Feste Typenliste. HTML und RTF werden nie angezeigt oder geparst. Seitenansicht und Kacheln erscheinen nicht in Bildschirmfreigaben. Protokoll ohne Inhalte, Titel und Quell-Apps. Kürzel über `RegisterEventHotKey`, ohne Event-Tap. Der Tastencode wird aufgenommen, nicht fest eingetragen, denn „<“ hat auf deutschen ISO-Tastaturen den Code 50. SECURE-DESIGN G37–G41. 567 Tests.

## [0.10.0] — 2026-10-23

### Neu
- **Bildschirmfotos landen von selbst in der Ablage.** Einschalten unter Einstellungen → Ablage → „Bildschirmfotos automatisch ablegen“ (ab Werk aus). Jedes neue Bildschirmfoto erscheint als Kachel an der Notch, und du ziehst es von dort direkt in einen Chat, eine Mail oder ein Dokument, ohne es erst im Finder zu suchen. Das klappt mit macOS (⇧⌘3/4/5) und mit CleanShot, auch wenn CleanShot in iCloud Drive speichert. Ein Foto bleibt, bis du es herausziehst oder entfernst. Bildschirmvideos kommen nicht in die Ablage. Liegen die Fotos auf dem Schreibtisch, fragt macOS beim Einschalten einmal nach dem Zugriff. Fotos aus iCloud Drive brauchen manchmal bis zu einer Minute, bis Gnotchi sie sieht.

### Geändert
- **Rausziehen aus der Ablage kopiert immer.** Bisher konnte der Finder eine Datei dabei verschieben, ein Bildschirmfoto verschwand so aus seinem Ordner. Jetzt bleibt das Original, wo es war.

### Intern
- Spotlight-Live-Abfrage auf `kMDItemIsScreenCapture` (setzen macOS und CleanShot), Bereiche Benutzerordner **und iCloud Drive ausdrücklich** – für Apps deckt der Benutzerordner iCloud nicht ab (gemessen). Nur Dateien ab dem Einschalten, nur Bilder, keine App-internen Kopien unter `~/Library/` (CleanShot legt jedes Foto zusätzlich in seinen Verlauf), Kopien eines schon übernommenen Fotos (gleicher Erstellzeitpunkt + Größe) nicht erneut. Die Freigabe-Rückfrage für den Schreibtisch läuft im Hintergrund, auf dem Hauptthread fror Gnotchi bis zur Antwort ein. Protokoll nur mit Zahlen und Gründen, nie Namen oder Pfade. SECURE-DESIGN G36. 543 Tests.

## [0.9.2] — 2026-10-23

### Behoben
- **Anhänge aus Outlook und aus Gmail im Browser lassen sich in die Ablage ziehen.** Bisher ging die Ablage dabei gar nicht erst auf. Beide Programme geben den Anhang beim Ziehen nicht als fertige Datei mit, sondern schreiben ihn erst, wenn das Ziel danach fragt. Gnotchi fragt jetzt danach. Wie bei Fotos landet der Anhang als Kopie in Gnotchis eigenem Ordner und verschwindet mit dem Eintrag wieder. Getestet mit Gmail in Helium, einem Browser auf Chromium-Basis; in Chrome, Edge und Brave sollte es genauso gehen, geprüft ist es dort nicht.
- Das Feld „Hier ablegen“ konnte nach einem abgebrochenen Ziehen offen stehen bleiben. Der Abbruch passiert nicht mehr.

### Intern
- Ablagefläche als AppKit-Ansicht statt SwiftUI-`onDrop`, damit `NSDraggingInfo` zur Verfügung steht. Versprechen ohne `NSFilePromiseItemMetaData` (Outlook, Chromium) über `namesOfPromisedFilesDropped(atDestination:)` in einen frischen UUID-Ordner, angenommen wird nur, was danach geprüft darin liegt (≤ 120 s). `NSFilePromiseReceiver` bleibt für Fotos; bei Chromium hatte er eine Ausnahme geworfen und macOS den Ziehvorgang abgebrochen. Höchstens so viele Kopien wie Plätze frei, Überzähliges wird gelöscht; eigene Kopie nach dem Lesezeichen erneut geprüft. Protokoll beim Wechsel „Ziehen an/aus“ mit Tastenzustand (nur Zahlen). 534 Tests.

## [0.9.1] — 2026-10-23

### Behoben
- **Fotos aus der Fotos-App lassen sich in die Ablage ziehen.** Bisher öffnete sich die Ablage, nahm das Foto aber nicht an und meldete fälschlich „Schon in der Ablage“. Die Fotos-App gibt beim Ziehen nur eine Vorschau als Datei mit, das Original schreibt sie erst auf Anfrage. Gnotchi fragt jetzt danach und legt das Foto in voller Größe als Kopie in einen eigenen Ordner (nur für dich lesbar). Entfernst du das Foto aus der Ablage, löscht Gnotchi diese Kopie. Dateien aus dem Finder bleiben wie bisher, wo sie sind.
- Der Hinweis nach dem Ablegen stimmt jetzt: „Schon in der Ablage“ nur, wenn wirklich alles schon drin war, sonst „Nicht abgelegt“.

### Intern
- Dateiversprechen (`NSFilePromiseReceiver`) nach `~/Library/Application Support/Gnotchi/Ablage-Kopien/<UUID>/`, Ordner 0700, Kopie geprüft (direkt im eigenen Ordner, kein Link). Gelöscht wird nur dort, verwaiste Ordner beim Start (SECURE-DESIGN G32). Eine rausgezogene Kopie löscht Gnotchi erst beim nächsten Start, weil die Ziel-App sie vielleicht noch liest. 530 Tests.

## [0.9.0] — 2026-10-22

Das Wichtigste: Claude Code erscheint jetzt in der Notch. Dazu lehnst du Anrufe ab, ohne danach Apples Fenster wegklicken zu müssen, und siehst, wie viel ungelesen ist.

### Neu
- **Claude Code in der Notch:** Laufende Claude-Code-Sitzungen erscheinen in der Insel. Orange heißt „arbeitet“, gelb „wartet auf Erlaubnis“ (mit Werkzeug und Befehl), grün „fertig“ (mit dem Anfang der Antwort). Ist eine Antwort fertig, klappt die Insel kurz auf. Ein Klick auf die Sitzung holt das Programm nach vorn, in dem sie läuft, etwa Terminal oder Obsidian. Erlauben oder ablehnen musst du weiter in der Sitzung selbst, Gnotchi zeigt nur an. Einschalten unter Aktivitäten → „Claude Code in der Notch“. Gnotchi trägt dafür eigene Einträge in `~/.claude/settings.json` ein und nimmt genau diese beim Ausschalten wieder heraus. Der Rest der Datei bleibt Zeichen für Zeichen gleich. Ab Werk aus.
- **Anruf ablehnen ohne Apples Fenster:** Rot lehnt ab, und Apples Anruf-Fenster ist danach weg. Der Anrufer landet auf der Mailbox. Neu ist der Knopf **Mitlesen**: Der Anrufer spricht auf die Mailbox, und du liest in Apples Fenster mit. In der Notch kannst du dann noch annehmen oder das Mitlesen beenden. Solange es klingelt, ist Apples Anruf-Fenster versteckt, auch wenn dort gerade eine Erinnerung steht.
- **Ungelesen-Zahlen:** Die Zahlen auf den Dock-Symbolen der Apps, die du für Mitteilungen ausgewählt hast, stehen im Band und in der großen Insel. Ein Klick aufs Symbol öffnet die App. Läuft keine Musik, zeigt auch die kleine Insel die Summe (abschaltbar). Gnotchi übernimmt nur Ziffern, nie den Text eines Abzeichens. Es zählen nur Apps, die im Dock liegen. Ab Werk aus.
- **Qotti-Kontingent auch im Band**, beschriftet mit „Codex“ statt „GPT“ wie in Qotti. Zu sehen ist es, sobald Qotti es sendet (ab Qotti 1.5.0).

### Geändert
- Pausierte Musik verschwindet nach 5 Sekunden überall, auch im Band und in der großen Insel. Bisher blieb der letzte Titel stehen, solange etwas anderes die Insel offen hielt.
- Ohne Notch zeigt die kleine Insel den Titel in der freien Mitte, und das Band nutzt die ganze Breite.

### Intern
- Hook-Programm `Contents/Helpers/Gnotchi Claude.app` ohne Berechtigungen, Socket `claude.sock` mit beidseitiger Signaturprüfung. Gesendet werden nur Projektname, Status, Werkzeug, gekürzter Befehl und gekürzte Antwort, nie Eingabe, Verlauf oder Dateiinhalte (SECURE-DESIGN G34). `settings.json` wird nur geändert, wenn sie danach byte-genau gleich bleibt, mit Sicherung (G35). Dock-Abzeichen nur gelesen (G33). „Live-Voicemail stoppen“ nur direkt nach deinem Klick und am selben Anruf (G30). 519 Tests.

## [0.8.0] — 2026-10-22

Mitteilungen, Anrufe, Wetter und eine Ablage für Dateien. 0.6.0 und 0.7.0 sind nie einzeln erschienen, sie stecken hier mit drin.

### Neu
- **Mitteilungen in der Notch:** Mitteilungen der Apps, die du auswählst (etwa Nachrichten, WhatsApp, Telegram, Slack, Mail), erscheinen in der Notch statt oben rechts: App, Titel, Text und die Knöpfe der Mitteilung, zum Beispiel „Erledigt“. Ein Klick öffnet die App an der richtigen Stelle, × schließt sie. Kommen mehrere, zeigt die Insel „+2“. Apples Banner ist so lange weg. Danach liegt die Mitteilung wie immer in der Mitteilungszentrale. Ab Werk aus.
- **Anrufe in der Notch:** Ruft jemand dein iPhone an, zeigt die Notch Name und Anrufart mit grünem Annehmen und rotem Ablehnen. Nach dem Annehmen wird daraus eine Gesprächsleiste mit rotem Auflegen. Apples eigenes Anruf-Fenster bleibt vorerst trotzdem stehen.
- Mitteilungen und Anrufe liest ein eigenes kleines Hilfsprogramm, **„Gnotchi Mitteilungen“**. Nur es bekommt die Bedienungshilfen-Freigabe, Gnotchi selbst nicht. Gnotchi startet es erst, wenn du die Mitteilungen einschaltest.
- **Wetter:** In der großen Insel steht ein Wetter-Symbol. Ein Klick zeigt das Wetter für deinen Ort: Temperatur, gefühlt, Höchst- und Tiefstwert, die nächsten 8 Stunden, 7 Tage, Luftfeuchte, Wind, UV, Luftdruck, Sonnenauf- und -untergang. Den Ort suchst du in den Einstellungen, °C oder °F. Die Daten kommen von Open-Meteo.com, gesendet wird nur der gewählte Ort. Ab Werk aus.
- **Dateiablage:** Zieh Dateien oder Ordner zur Notch und lass sie bei „Hier ablegen“ los. Dort warten sie, bis du sie woanders wieder herausziehst. Die Ablage merkt sich nur, wo die Datei liegt, und vergisst sie nach dem Herausziehen. Liegt etwas darin, hängt unter der großen Insel eine Reihe mit den Dateien, im Band stehen sie neben dem Titel. Die volle Ablage kann Im Finder zeigen, Teilen, AirDrop und ZIP, auf Wunsch mit Passwort (AES-256; öffnen lässt es sich mit Keka, The Unarchiver oder 7-Zip, nicht per Doppelklick).
- **Ruhe-Insel:** Läuft gerade nichts, bleibt die kleine Insel trotzdem da, wenn das Wetter an ist oder etwas in der Ablage liegt. Sie zeigt dann Temperatur oder Anzahl.
- **Einstellungen in Reitern:** Allgemein, Wiedergabe, Aktivitäten, Mitteilungen, Wetter und Ablage statt eines langen Fensters.

### Behoben
- Gnotchi stürzte ab, wenn ein Programm mit Bedienungshilfen (etwa Thaw) die Insel abfragte, während etwas ohne Dauer lief.
- Nach dem Ablegen einer Datei klappte die Insel erst nach mehreren Klicks wieder auf.

### Intern
- Hilfsprogramm `Contents/Library/LoginItems/Gnotchi Mitteilungen.app` ohne Berechtigungen, Socket `notify.sock` mit beidseitiger Signaturprüfung, Mitteilungstexte nie im Protokoll (SECURE-DESIGN G28–G30). Wetter: zwei feste Adressen, keine Weiterleitungen, Antwort höchstens 64 KB und streng geprüft (G31). Ablage: Ziehen wird ohne Freigabe erkannt, ZIP im Programm über libarchive, das Passwort nie als Argument (G32). 479 Tests.

## [0.5.0] — 2026-10-21

Termine, Timer, Spiegel – und eine aufgeräumte große Insel.

### Neu
- **Eine Sache groß:** Die große Insel zeigt nur noch eine Sache, groß und 460 pt breit. Oben steht eine Leiste mit Symbolen für alles, was läuft; ein Klick zeigt diese Sache groß. Vorher stapelten sich Mikrofon, Kontingent, Updates und Musik übereinander.
- **Nächster Termin aus Kalli:** Ab Kalli 0.12.0 erscheint dein nächster Termin 15 Minuten vor Beginn in der Insel, mit Uhrzeit und Restzeit. Ein Klick öffnet den Apple Kalender. Der Titel kommt auf einem geschützten Weg, bei dem beide Apps die Signatur der anderen prüfen.
- **Timer:** 5, 10, 15, 25 Minuten oder eine eigene Zeit (1–180), über das Menü oder die Insel, mit Pause und Stopp. Ist die Zeit um, pulsiert die Insel orange, bis du klickst, und der Ton wiederholt sich höchstens eine Minute. Ton wählbar.
- **Spiegel:** Das Kamera-Symbol in der großen Insel zeigt dein Kamerabild gespiegelt, etwa vor einem Anruf. Die Kamera läuft nur, solange der Spiegel zu sehen ist.
- **Stecknadel:** hält die große Insel offen, dann durchscheinend.
- **Aufklappen als Band:** auf Wunsch seitlich breit in Menüleisten-Höhe statt nach unten.
- **Wiedergabe immer groß** und **Wiedergabe-Knöpfe in der kleinen Insel** als Einstellungen.

### Behoben
- Startet eine Familien-App nach einem Update neu, verschwindet ihr Update-Eintrag jetzt sofort. macOS meldet den Start von Apps ohne Dock-Symbol (Kalli, Tippi) nicht als App-Start; der Eintrag blieb so bis zur stündlichen Prüfung stehen.
- Neben der Notch passt die Restzeit jetzt in den schmalen Flügel („25′“ statt „25:00“, das unter die Notch lief).

### Intern
- Neue Berechtigung **Kamera** (`com.apple.security.device.camera`) nur für den Spiegel; Positivliste im Release-Skript angepasst (SECURE-DESIGN G27). Kalli-Termine über `kalli.sock` (G26), der Socket-Server von Tippis Live-Text ist dafür allgemein geworden. 420 Tests.

## [0.4.0] — 2026-10-21

Enthält auch alles, was für 0.3.0 geplant war. 0.3.0 ist nicht einzeln erschienen.

### Neu
- **Live-Aktivitäten:** Läuft mehr als eine Sache gleichzeitig, wechselt die kleine Insel alle 4 Sekunden zwischen ihnen: Musik, Kopfhörer und Updates. Bleibst du mit der Maus darauf, bleibt sie stehen. Die Tippi-Aufnahme und kurze Hinweise haben weiter Vorrang. Auf Bildschirmen ohne Notch passiert dasselbe in der Pille.
- **Kopfhörer bleiben sichtbar:** Solange der Ton über Bluetooth läuft, zeigt die Insel ein Kopfhörer-Symbol, ohne Notch auch den Namen.
- **Updates der App-Familie:** Meldet Tippi, Kalli, Qotti oder Seam ein bereites Update, steht es in der Insel, bis es installiert ist. Ein Klick öffnet die App bei ihrem Update-Fenster. Gnotchi öffnet dabei nur die echte, signierte App und prüft das vor jedem Start. Gnotchis eigenes Update erscheint dort auch. Die Familien-Apps brauchen dafür jeweils eine Version, die das unterstützt, Kalli kommt zuerst.
- **Neuer Titel:** Beginnt ein neuer Titel, wird die Insel 3 Sekunden breiter und zeigt Titel und Interpret.
- **Medienfilter:** In den Einstellungen bekommt jede Wiedergabe-App einen eigenen Schalter, zum Beispiel Spotify an und Safari aus.
- Neuer Bereich „Live-Aktivitäten“ in den Einstellungen mit „Rotation“, „Kopfhörer-Aktivität“, „Updates der App-Familie“ (alle ab Werk an) und dem Medienfilter.
- **Tippis Live-Vorschau in der Insel:** Ist in Tippi die Live-Vorschau an, klappt die Insel beim Diktat auf und zeigt die letzten zwei Zeilen deines Texts, ältere Wörter laufen vorne raus. Tippis eigene Anzeige bleibt dann weg. Der Text kommt über eine eigene Verbindung, die Gnotchi nur vom echten, signierten Tippi annimmt. Er landet weder in einer Datei noch im Protokoll und ist weg, sobald das Diktat endet. Braucht eine Tippi-Version, die das unterstützt.
- **Qotti-Kontingent:** Läuft Qotti, warnt die Insel kurz, wenn das 5-Stunden-Limit von Claude oder ChatGPT 80 % und 95 % erreicht oder Claude drosselt, mit der Zeit bis zur Zurücksetzung. In der großen Insel steht über der Musik „Claude 42 % · GPT 17 %“. Neuer Schalter „Qotti-Kontingent anzeigen“, ab Werk an. Braucht eine Qotti-Version, die das unterstützt.

## [0.2.1] — 2026-10-21

### Behoben
- **Gnotchi wurde mit der Zeit immer langsamer und hungriger.** Seit 0.2.0 meldete Gnotchi bei jeder Änderung an den Audio- oder Kamerageräten (Kopfhörer, iPhone als Kamera, Bildschirm mit Lautsprechern) alle Beobachter ab und neu an. macOS rief die alten trotzdem weiter auf, und jede Änderung vervierfachte die Arbeit. Nach einem Tag konnte Gnotchi so über 100 % CPU und viel Speicher brauchen, das Symbol in der Menüleiste verschwand. Jetzt bleibt die Arbeit pro Geräteänderung gleich (gemessen: 10 Änderungen ohne messbaren Mehraufwand, vorher nach 5 Änderungen tausendfach).

## [0.2.0] — 2026-10-20

### Neu

- **Tippi-Diktat in der Insel:** Diktierst du mit Tippi, zeigt die Insel ein rotes Mikrofon mit dem Pegel deiner Stimme und danach „wandelt um“. Ohne Notch steht auch die Laufzeit da. Tippi blendet seine eigene Anzeige dann aus. Die Aufnahme hat Vorrang vor Musik und klappt nicht auf. Ist in Tippi die Live-Vorschau an, bleibt Tippis eigene Anzeige, denn Gnotchi zeigt keinen Text. Braucht eine Tippi-Version, die das unterstützt.
- **Mikrofon und Kamera:** Nutzt eine App das Mikrofon, sitzt ein oranger Punkt an der Insel, bei der Kamera ein grüner. Fährst du darüber, steht da, welche App das Mikrofon nutzt. Bei der Kamera nennt macOS keine App.
- **Kopfhörer-Hinweis:** Wechselt der Ton auf Bluetooth-Kopfhörer, zeigt die Insel 3 Sekunden ihren Namen und „Verbunden“, beim Zurückwechseln das neue Gerät und „Kopfhörer getrennt“.
- **Audio-Ausgang wählen:** Oben rechts in der großen Insel sitzt jetzt immer das Ausgabe-Symbol. Ein Klick zeigt alle Ausgabegeräte, die Auswahl gilt sofort für den ganzen Mac.
- Neue Schalter in den Einstellungen: „Kopfhörer-Hinweis“, „Mikrofon & Kamera anzeigen“, „Tippi-Aufnahme anzeigen“, alle ab Werk an. „Musik in der Notch“ aus heißt jetzt nur noch: keine Musik. Die Insel bleibt für die anderen Anzeigen da.

### Behoben

- **Musik aller Apps kommt von allein zurück.** Gnotchi prüft beim Start, ob macOS die Wiedergabe für alle Apps lesen lässt. Scheiterte diese Prüfung einmal, etwa direkt nach dem Einschalten des Macs, blieb Gnotchi bis zum nächsten Start beim Ersatzweg: YouTube im Browser fehlte in der Notch, es liefen nur Spotify und Musik. Jetzt versucht Gnotchi es selbst erneut, nach 5 und 30 Sekunden, nach 2 Minuten und danach alle 5 Minuten, und schaltet um, sobald es klappt. Bis dahin funktionieren Spotify und Musik wie bisher.
- Scheitert die Prüfung, steht der Grund im Systemprotokoll: Zeitlimit, Fehlercode oder Startproblem. Nur Codes, keine Titel und keine App-Namen.

### Datenschutz & Sicherheit

- Keine neue Berechtigung: Ob Mikrofon oder Kamera laufen, liest Gnotchi ohne Freigabe. Gemessen: keine Kamera-Anfrage, beim Mikrofon nur eine stille Vorabprüfung von macOS, kein Dialog.
- Welche App Mikrofon oder Kamera nutzt und wie deine Geräte heißen, steht nur in der Insel, nie im Protokoll.
- Von Tippi erfährt Gnotchi nur Zustand und Pegel, nie Text. Nachrichten mit anderem Aufbau verwirft es, und ohne Meldung blendet es die Aufnahme nach 3 Sekunden aus.
- Den Audio-Ausgang ändert Gnotchi nur auf deinen Klick.

## [0.1.0] — 2026-10-18

Erste Version. Gnotchi ist aus Seam ausgelagert, damit die Mediensteuerung ohne
Bedienungshilfen-Freigabe auskommt.

### Neu

- **Insel in der Notch:** Läuft Musik oder ein Video, zeigt die Notch klein Cover und Pegel. Auf Bildschirmen ohne Notch erscheint dieselbe Insel als Pille oben in der Mitte, auf jedem Bildschirm eine eigene. 5 Sekunden nach dem Pausieren und bei Apps im Vollbild verschwindet sie.
- **Groß beim Darüberfahren:** Cover, App, Titel, Interpret, Zurück, Wiedergabe/Pause und Weiter, darunter ein dünner Fortschrittsbalken mit Zeiten wie im Kontrollzentrum.
- **Alle Quellen:** Spotify, Musik und Browser wie Safari, Edge oder Helium, auch Videos.
- **Spulen** per Klick oder Ziehen im Balken, gesendet beim Loslassen. In Spotify auch über Spotify Connect. Ohne Gesamtzeit (Livestream) ist der Balken gesperrt.
- **Welche App spielt:** Symbol und Name der App über dem Titel, klein ein Abzeichen am Cover.
- **Wo die Musik spielt:** „Auf anderem Gerät“ (etwa Spotify Connect), bei AirPlay oder Bluetooth der Name des Geräts. Bei anderem Gerät und AirPlay zeigt die kleine Insel einen Lautsprecher statt des Pegels.
- **Einstellung „Aufklappen nach“** (Sofort, 0,3 s, 0,6 s, 1 s; ab Werk 0,6 s): Die Insel geht erst auf, wenn die Maus so lange darüber bleibt.
- **Rechtsklick auf die Insel** (oder Ctrl-Klick): Menü mit „Einstellungen …“ und „Hilfe …“.
- **Hinweis bei einer zweiten Notch-App** (z. B. NotchNook) oben im Menü und in den Einstellungen.
- Menüleisten-Symbol mit Einstellungen („Musik in der Notch“, „Aufklappen nach“, „Bei Anmeldung starten“), Hilfe, Update-Suche und Beenden.
- **Ersatzweg:** Lässt macOS den systemweiten Zugriff nicht zu, zeigt und steuert Gnotchi Spotify und Musik direkt.

### Datenschutz & Sicherheit

- **Keine Bedienungshilfen-Freigabe.** Gnotchi fragt nie danach, liest keine Fenstertitel und erzeugt keine Eingaben.
- **Nichts verlässt den Mac** außer der Update-Prüfung. Titel, Interpret und Cover bleiben im Arbeitsspeicher, nie im Protokoll, nie auf der Festplatte.
- **Kein Mithören:** Für den Wiedergabeweg liest Gnotchi nur, ob eine App Ton ausgibt, und Art und Namen des Ausgabegeräts.
- **Automation nur für Spotify und Musik**, angefragt erst beim ersten Spulen in Spotify oder wenn der Ersatzweg greift.
- Der Medien-Adapter startet nur aus einem unveränderten, von Michaels Team signierten Programmpaket. Titel aus dem Strom werden bereinigt, Cover begrenzt dekodiert, Cover-Adressen nie geladen.
- Updates und die Update-Liste sind signiert. Gnotchi installiert nur, was mit Michaels Schlüssel signiert ist.
- Keine echten Hördaten im Quellcode: Beispiele und Testdaten sind erfunden, ein Prüfschritt bei jedem Commit und Release erzwingt das.
