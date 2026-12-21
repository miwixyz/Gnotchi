# Gnotchi – Sicherheitsentwurf

Stand 2026-10-18. Abgeleitet aus Seams Durchgang E17 „Mediensteuerung in der Notch“
(`rafter-secure-design`, 2026-10-18, vor dem Code) samt den Review-Fixes bis Seam-Commit `dc0e71d`
(Zweig `feature/notch-medien`). Format je Punkt: **entschieden / verworfen / warum**. Bei der
Umsetzung `rafter-code-review` gegen diese Liste laufen lassen.

Die Entscheidungen heißen hier **G1 …**. Wo eine aus Seam stammt, steht die alte Nummer dabei
(„vormals Seam E17a“), damit Verweise in Spezifikation, Plan und Seams Historie auffindbar bleiben.

| Gnotchi | vormals Seam | Thema |
|---|---|---|
| G1 | – (neu) | keine Bedienungshilfen, keine Eingaben |
| G2 | E17a | Bundle-Signatur + Identität vor jedem Adapter-Start |
| G3 | E17b | Start ohne Shell, feste Umgebung |
| G4 | E17c | Strom als nicht vertrauenswürdig lesen |
| G5 | E17d | Anzeige ohne Interpretation |
| G6 | E17e | Cover begrenzt dekodieren |
| G7 | E17f | AppleScript fest im Code |
| G8 | E17g, E11 | Protokoll ohne Inhalte |
| G9 | E17h | Kindprozess sauber führen |
| G10 | E17i | Insel stört nichts |
| G11 | E9 | Updates wie Kalli/Seam |
| G12 | E8 | Gnotchi härten, Berechtigungen per Positivliste |
| G13 | E7 | niemand außer dem Nutzer steuert Gnotchi |
| G14 | E10 | gespeicherte Daten |
| G15 | – (neu) | Wiedergabeweg aus Core Audio, nur lesen |
| G16 | – (neu) | keine echten Hördaten im Repo |
| G17 | – (neu, 0.2.0) | Tippi-Meldung: nur Anzeige, Schema, Zeitlimit |
| G18 | – (neu, 0.2.0) | Mikrofon/Kamera: nur „ob“ und „wer“, nie ins Protokoll |
| G19 | – (neu, 0.2.0) | Kopfhörer-Hinweis: nur Standard-Ausgang beobachten |
| G20 | – (neu, 0.2.0) | Ausgang setzen nur auf Klick, gegen frische Liste |
| G21 | – (neu, 0.3.0) | Tippis Live-Text: eigener Socket, beidseitig geprüft, nie protokolliert |
| G22 | – (neu, 0.3.0) | Qotti-Kontingent: nur Zahlen, Schema, nur Anzeige |
| G23 | – (neu, 0.4.0) | Update-Meldung der App-Familie: nur Schema, feste Texte, nur Anzeige |
| G24 | – (neu, 0.4.0) | Klick öffnet nur die echte, signaturgeprüfte App |
| G25 | – (neu, 0.4.0) | Medienfilter speichert nur App-Kennungen |
| G26 | – (neu, 0.5.0) | Kallis nächster Termin: eigener Socket, beidseitig geprüft, nie protokolliert |
| G27 | – (neu, 0.5.0) | Spiegel: Kamera nur sichtbar, Bild nur in der Vorschau-Ebene |
| G28 | – (neu, 0.6.0) | Hilfsprogramm „Gnotchi Mitteilungen“: einzige Bedienungshilfen-Freigabe, kleinstmöglich |
| G29 | – (neu, 0.6.0) | Mitteilungs-Weg: beidseitig geprüft, nur ausgewählte Apps, nie protokolliert |
| G30 | – (neu, 0.6.0) | Knöpfe und Anrufe: nur echter Klick, nur gemeldete Aktion, nur dieses Banner |
| G31 | – (neu, 0.7.0) | Wetter: zwei feste Adressen, nur der gewählte Ort geht raus, Antwort als Fremddaten |
| G32 | – (neu, 0.8.0; ergänzt 0.9.1, 0.9.2) | Dateiablage: Verweise, nichts ausführen, Ziehen ohne Beobachter, ZIP im Prozess; Dateiversprechen als eigene Kopie |
| G36 | – (neu, 0.10.0) | Bildschirmfotos in die Ablage: Spotlight-Merkmal, nur Verweis, kein Bildinhalt, ab Werk aus |
| G37 | – (neu, 0.11.0) | Zwischenablage mitlesen: ab Werk aus, nur bei Änderung, feste Typenliste, nie Vertrauliches, nie Inhalt ins Protokoll |
| G38 | – (neu, 0.11.0) | Verlauf speichern: eigene AES-GCM-Verschlüsselung, Schlüssel nur für Gnotchi (Schutzklassen-Schlüsselbund + Profil), Zurücksetzen = Schlüssel weg |
| G39 | – (neu, 0.11.0) | Tresor: Schlüssel an Touch ID/Passwort gebunden, nie in Notch/Suche/Ziehen, Kopie vertraulich markiert, 60-s-Leeren |
| G40 | – (neu, 0.11.0) | Anzeige und Rausgabe: nur reiner Text bzw. Vorschaubild, nichts rendern oder laden, nicht in Bildschirmfreigabe |
| G41 | – (neu, 0.11.0) | PastePal-Import: nur per Auswahl, strikt dekodiert, Grenzen, Werte nie sichtbar, danach Papierkorb |
| G42 | – (neu, 0.12.0) | Einfügen: Hilfsprogramm drückt nur ⌘V, ohne Inhalt, nur nach Doppelklick/↵, ohne Hilfsprogramm nur kopieren |
| G44 | – (neu, 0.15.0) | Musik auf dem Schreibtisch: dieselben Fremddaten wie die Insel, nur Anzeige, Klick holt nur laufende App |
| G43 | – (neu, 0.13.0) | Geheimnisse erkennen: feste Muster, ganze Kopie, verdeckt, lose Einträge nach 5 Min. weg, Sammlungen nie automatisch |
| G49 | – (neu, 0.26.0) | Schreibtisch-Widget: nur aktueller Titel im Gruppen-Ordner, Knöpfe nur als frischer Befehl aus dem Ordner |
| G50 | – (neu, unveröffentlicht) | Bildtext-Suche: lokal mit Vision, verschlüsselt wie G38, Geheimnis-Zeilen → kein Text, seriell im Hintergrund, nie Tresor |
| G51 | – (neu, 0.28.0) | Geschwindigkeitstest: fester Pfad `/usr/bin/networkQuality`, feste Argumente, keine Shell, nur auf Klick, Zeit- und Ausgabegrenze; Netz nur während des Laufs |
| G52 | – (neu, 0.28.0) | Mikrofon stumm: Core Audio ohne Freigabe, Zustand aus dem Gerät, beim Beenden entstummen; Tasten-Ring ohne neue Freigabe, Batterie über IOKit ohne Freigabe |
| G53 | – (neu, 0.29.0) | Meeting-Leiser: Lautstärke von Spotify/Musik per AppleScript nur bei bereits erlaubter Steuerung, feste IDs, gemerkter Ursprungswert, Wiederherstellung bei Ende/Beenden/Start, eigene Änderung gilt |
| G54 | – (neu, 0.30.0) | Mixer und Menüleisten-Popover: Standard-Core-Audio ohne Freigabe, Ändern nur auf Klick/Ziehen, Abfrage nur bei sichtbarem Popover, Regler je App nur Spotify/Musik |
| G56 | – (neu, 0.30.0) | Ersatzquelle Spotify/Musik per AppleScript, wenn hörbar aber nicht bei MediaRemote gemeldet; nur bei bereits erteilter Automation, nie neuer Dialog |
| G55 | – (neu, 0.30.0) | Mixer Stufe 2: Regler je App über Prozess-Taps, Freigabe „Audio-Aufnahme“ ab Werk aus, Tap nur bei Regler ≠ 100 %, Ton nur im Speicher, nie stumm hängen lassen |
| G59 | – (neu, unveröffentlicht) | Stream Deck: G13 gelockert für genau einen Absender – eigenes Plugin (Developer ID) **und** Elternprozess Elgatos Stream Deck; feste Befehle, Titel bewusst an Elgato, gemerkte Lautstärken; Punkt 10: YouTube in Chrome, Edge, Helium und Safari gezielt per Apple Events (eigener Schalter, nur youtube.com; ab 0.45 mehrere Browser, 10g), 10e: Cover auf dem Deck (eigener Schalter, ≤ 144 px, Gnotchi skaliert) |
| G66 | – (neu, 0.47.0) | Türklingel-Livebild: Einzelbild von einer vom Nutzer eingetragenen Adresse (ab Werk leer), nur `http`/`https`, ohne Zugangsdaten, keine Weiterleitungen, kein Cache, ≤ 4 MB und ≤ 4096 px, nur JPEG/PNG, nur solange der Hinweis zu sehen ist, Bild nur im Speicher, Adresse nie im Protokoll |
| G67 | – (neu, unveröffentlicht) | Sammlungen exportieren: nur auf Klick, Ziel nur per Speichern-Dialog, Datei 0600, nur reiner Text, nie Tresor und nie erkannte Geheimnisse, Format für den strengen Import G41, Import legt die Datei danach in den Papierkorb |
| G65 | – (neu, 0.44.0) | Terminalfenster: echte Shell nur im eigenen Hilfsprogramm ohne Berechtigungen (erbt nichts von Gnotchi), Schalter ab Werk aus, Start nur signaturgeprüft, OSC 52 Lesen/Schreiben aus, SwiftTerm als Quelltext ohne Paket |
| G61 | – (neu, 0.40.0) | Schnelleingabe: kein Kalenderzugriff für Gnotchi, Eintrag nur auf ↵ an das geprüfte Kalli, Kalli prüft selbst und löscht nur Frisches, Eingaben nie im Protokoll, Zeile nicht in Bildschirmfreigaben |
| G60 | – (neu, 0.39.0) | Reiner Text per Kürzel: eigener Schalter ab Werk aus, nur echter Tastendruck, ⌘V über G42, Original nach 1 s zurück, vertrauliche Kopien nie zurück |

## Was Gnotchi ist und welche Macht es hat

Menüleisten-App für macOS 27. Eine Insel in der MacBook-Notch (auf Bildschirmen ohne Notch eine
Pille oben mittig) zeigt den laufenden Titel jeder Quelle und steuert die Wiedergabe. Apple bietet
dafür keine öffentliche Schnittstelle; Gnotchi nutzt wie Boring Notch/Cyclop `mediaremote-adapter`
(BSD-3), der über den systemeigenen `/usr/bin/perl` an `MediaRemote.framework` kommt. Rückfall:
AppleScript für Spotify und Musik; Spotify spult außerdem immer per AppleScript (G7).

**Warum eine eigene App:** Entworfen wurde das in Seam. Seam hält die Bedienungshilfen-Freigabe,
und der Perl-Kindprozess könnte Seams Freigaben erben (vermutet, siehe G2). Eine Freigabe, mit der
ein Prozess die Oberfläche aller Apps lesen und Eingaben auslösen kann, gehört nicht in die Nähe
eines Interpreters, der Fremdcode lädt. Gnotchi trennt das.

**Befugnisse von Gnotchi:**

- **Keine Bedienungshilfen-Freigabe.** Gnotchi fragt sie nie an und prüft sie nie (G1). Ab 0.6.0 hält sie
  ausschließlich das eingebettete Hilfsprogramm „Gnotchi Mitteilungen“, ein eigener Prozess mit eigener
  Kennung, nur bei eingeschalteten Mitteilungen (G28).
- **Apple Events** (Berechtigung `com.apple.security.automation.apple-events`), tatsächlich
  benutzt nur für Spotify und Musik (Rückfall G7) und fürs Spulen in Spotify. Welche App Gnotchi steuern darf, erteilt der Nutzer je
  Ziel-App im macOS-Dialog (Automation).
- **Ein Kindprozess:** `/usr/bin/perl` mit dem Adapter-Skript und -Framework aus dem eigenen
  Bundle. Er liest systemweit, was gerade spielt, und sendet Steuerbefehle (Play/Pause, Weiter,
  Zurück, Spulen).
- **Netz:** die Update-Prüfung (Sparkle, G11); ab 0.7.0 bei eingeschaltetem Wetter Open-Meteo (G31).

Die wertvollsten Güter sind damit (1) **was Michael hört und sieht** (Titel, Interpret, Cover –
privat), (2) die **Automation-Freigabe für Spotify/Musik** und (3) die **Unversehrtheit dessen,
was unter Gnotchis Verantwortung im Perl-Prozess läuft**.

## Datenfluss und Vertrauensgrenzen

```
[Websites / Apps] ─(1) Now-Playing-Daten─▶ [MediaRemote] ─▶ [/usr/bin/perl + Adapter (Bundle)]
                                                                 │ (2) JSON-Zeilen, stdout
                                                                 ▼
[Nutzer: Klick in Insel] ─(3)─▶ [Gnotchi: MediaAdapter / NowPlayingInfo] ─(4) feste Befehle─▶ [Adapter]
                                        │ (5) AppleScript (fest im Code) ─▶ [Spotify / Musik]
                                        ▼
                                 [Insel: Text(verbatim:), Cover]
[Gnotchi] ─(6) Einstellungen ─▶ [UserDefaults, nur dieser Mac] ─(6a) Schalter tippiRecording ─▶ [Tippi liest]
[Gnotchi] ─(7) Update-Prüfung ─▶ [GitHub: appcast.xml, Release-ZIP]
[Tippi / jeder lokale Prozess] ─(8) distnoted com.tippi.app.aufnahme ─▶ [Gnotchi: TippiLink → Insel]
[Core Audio / CoreMediaIO] ─(9) „nimmt auf“, Kamera läuft, Standard-Ausgang ─▶ [Gnotchi]
[Nutzer: Klick im Ausgabe-Menü] ─(10) Standard-Ausgabegerät setzen ─▶ [Core Audio]
[Tippi, geprüft] ─(11) Unix-Socket live.sock, Live-Vorschau-Text ─▶ [Gnotchi: LiveTextServer → Insel]
[Qotti / jeder lokale Prozess] ─(12) distnoted app.qotti.local.kontingent ─▶ [Gnotchi: QottiLink → Insel]
[Familien-App / jeder lokale Prozess] ─(13) distnoted app.mwlr.familie.update ─▶ [Gnotchi: FamilyUpdateLink → Insel]
[Nutzer: Klick auf Update] ─(13a) Signaturprüfung, App öffnen, distnoted …update.show ─▶ [echte Familien-App]
[Mitteilungszentrale] ─(14) AX: Banner lesen, Fenster verschieben, Aktion ─▶ [Gnotchi Mitteilungen (eigene Freigabe)]
[Gnotchi Mitteilungen, geprüft] ─(14a) Unix-Socket notify.sock: Mitteilungen ⇄ Filter/Befehle ─▶ [Gnotchi: NotifyLink → Insel]
[beliebige App: Ziehen] ─(16) Datei-URLs beim Loslassen auf der Insel ─▶ [Gnotchi: ShelfLink → ablage.json (Lesezeichen)]
[Gnotchi: Ablage] ─(16b) Rausziehen / Teilen / AirDrop / ZIP (libarchive) ─▶ [Ziel-App, Downloads]
[Gnotchi: WeatherLink] ─(15) HTTPS, gerundete Koordinaten / Ortsname ─▶ [api. / geocoding-api.open-meteo.com] ─(15a) JSON ─▶ [Insel]
```

Grenzen: (1)/(2) fremde Herkunft → Gnotchi – Titel, Interpret, Cover und Bundle-ID sind **nicht
vertrauenswürdig** (bei Browsern frei von jeder Website gesetzt) · (2)/(4) Gnotchi ↔ Kindprozess ·
(5) Gnotchi → andere Apps · (7) Gnotchi ↔ Netz · (8) jeder lokale Prozess → Gnotchi (G17) ·
(9) System → Gnotchi, App-Namen sind Fremddaten (G18, G19) · (10) Gnotchi → Systemeinstellung (G20) ·
(6a) Gnotchis Einstellungsdatei → Tippi (G17) · (11) Tippi ↔ Gnotchi über den Socket, Diktattext,
beidseitig signaturgeprüft (G21) · (12) jeder lokale Prozess → Gnotchi, nur Zahlen (G22) · (13) jeder lokale
Prozess → Gnotchi, nur Kürzel und Versionsnummer (G23) · (13a) Gnotchi → andere App, nur auf Klick, nur die
signaturgeprüfte (G24) · (14) Mitteilungszentrale → Hilfsprogramm, fremde Inhalte jeder App, das Hilfsprogramm
hält Bedienungshilfen (G28) · (14a) Hilfsprogramm ↔ Gnotchi über den Socket, beidseitig signaturgeprüft, Befehle
nur aus Klicks (G29, G30).

## Entscheidungen

### G1 – Keine Bedienungshilfen, keine Eingaben (neu, 2026-10-18)
- **Entschieden:** Kein `AXIsProcessTrusted`, keine Freigabe-Anfrage, keine AX-Elemente oder
  -Beobachter, keine Event-Taps, kein globaler Ereignis-Beobachter, keine künstlichen Eingaben.
  Maschinell: SwiftLint-Regel `keine_bedienungshilfen` (Fehler, auch in Tests; Gegenprobe
  18.10.: Regel schlägt bei `AXIsProcessTrusted()` an).
- **Warum:** Das ist der Grund für die Auslagerung aus Seam. Was Gnotchi nicht hat, kann der
  Perl-Prozess nicht erben.
- **Kein Widerspruch, gemessen 18.10.:** Im TCC-Protokoll steht Gnotchi als *anfragend* bei
  `kTCCServiceAccessibility`, mit `accessing` = Seam, Vorssaint o. Ä. Das ist der AX-Server von
  macOS in jeder App: Liest ein Bedienungshilfen-Programm Gnotchis Fenster, prüft er dessen
  Freigabe. Belegt mit `tools/ax-probe.swift`: 15 s Ruhe → 0 Einträge; Abfrage an Gnotchi →
  40 ms später „Gnotchi prüft ax-probe“; dieselbe Abfrage an Finder → „Finder prüft ax-probe“.
  Gnotchi fragt dabei nichts für sich selbst an und liest nichts.
- **Ergänzt 22.10. (0.6.0, G28):** Mitteilungen brauchen Bedienungshilfen. Sie liegen **nicht** bei Gnotchi, sondern
  beim eingebetteten Hilfsprogramm `Gnotchi Mitteilungen.app` (`dev.mwlr.gnotchi.mitteilungen`), gestartet über
  LaunchServices, also eigener verantwortlicher Prozess. Gemessen 22.10. mit `tools/responsible-pid.swift`:
  Hilfsprogramm → verantwortlich es selbst, Gnotchi → Gnotchi. Die Lint-Regel gilt weiter für Gnotchi und die
  Tests, nur `GnotchiMitteilungen/` ist ausgenommen. Verworfen: XPC-Dienst im Gnotchi-Paket (dort wäre Gnotchi
  verantwortlich und bekäme die Freigabe, samt Perl-Kind).

### G2 – Bundle-Signatur und Identität vor jedem Start (vormals Seam E17a, Kern)
- **Entschieden:** `/usr/bin/perl` prüft keine Signatur und lädt das Framework ohne
  Bibliotheksprüfung (belegt: die Homebrew-Fassung des Adapters ist nur ad hoc signiert und läuft
  trotzdem, 18.10.). Gnotchi ist für den Kindprozess „verantwortlich“; **gemessen 18.10.
  (Sichttest unten):** TCC rechnet dem Perl-Prozess Gnotchis Freigaben zu. Deshalb prüft Gnotchi vor
  **jedem** Perl-Start (Strom, Test, Befehl, Neustart) per `SecStaticCodeCheckValidity` das eigene
  Bundle (verschachtelter Code + Ressourcen, strikt, alle Architekturen) **gegen eine feste
  Anforderung**:
  `anchor apple generic and identifier "dev.mwlr.gnotchi" and certificate leaf[subject.OU] = "LTKJ6Z2VYB"`
  (Apple Development und Developer ID tragen beide die Team-OU). Die Prüfung läuft außerhalb des
  Hauptthreads (30–50 ms gemessen, Review 18.10.). Code: `Gnotchi/Media/BundleIntegrity.swift`,
  `BundleIntegrity.appRequirement`.
- **Warum die Identität:** Gültigkeit ohne Identität stellt jeder mit Schreibrecht per
  `codesign -fs -` wieder her – gemessen 18.10. Ad hoc signiert besteht die Anforderung nicht
  (-67050, Test `testAdHocSignedBundleRejectedByDefaultRequirement`). Ungültig → kein
  Adapter-Start, Rückfall G7, Hinweis in den Einstellungen, Protokolleintrag mit OSStatus
  (-67050 Anforderung nicht erfüllt: falsches Team, ad hoc, Dev-Build ohne Team;
  -67056/-67062 unsigniert bzw. ohne Siegel; -67054/-67021 verändert).
- **Verworfen:** eingebaute SHA-256-Prüfsumme – das Signieren verändert die Framework-Datei nach
  dem Kompilieren, die Konstante wäre nie gültig (Fund 18.10. beim Planen).
  `responsibility_spawnattrs_setdisclaim` – private Schnittstelle.
- **Restrisiko:** Rennen zwischen Prüfung und dem Lesen des Skripts bzw. `dlopen` des Frameworks
  durch Perl; per Dateiüberwachung gewinnbar. Hürde ist das Schreibrecht auf Gnotchi.app (bei
  notarisierten Apps in /Applications zusätzlich der App-Verwaltungs-Schutz von macOS – vermutet,
  nicht gemessen).
- **Gemessen im Sichttest 18.10. (v0.1.0 Build 45, notarisiert, per `open` aus /Applications
  gestartet): Ja, der Perl-Prozess erbt Gnotchis Freigaben.** Belege:
  1. `tools/responsible-pid.swift` (liest `responsibility_get_pid_responsible_for_pid`, nur lesend):
     Adapter `/usr/bin/perl` pid 49976 (Eltern-PID 49962) → verantwortlich **49962 =
     /Applications/Gnotchi.app**. Gegenprobe: ein Perl aus der Claude-Shell → verantwortlich
     Obsidian. Die Abfrage unterscheidet also wirklich.
  2. tccd entscheidet über den verantwortlichen Prozess: Im TCC-Protokoll stehen Anfragen von
     Hilfsprozessen als `attribution={responsible={… Music …}, accessing={… AUHostingService …}}`.
     Eine TCC-Anfrage des Adapters würde also gegen Gnotchis Freigaben (Automation Spotify/Musik)
     entschieden.
  3. Der Adapter selbst stellte seit dem Start keine TCC-Anfrage (0 Einträge zu pid 49976) –
     Now-Playing über MediaRemote ist nicht TCC-geschützt.
  Nicht ausgeübt: Ein Apple Event aus dem Adapter heraus ginge nur mit verändertem Skript, und genau
  das verhindert G2. **Folge:** G2 bleibt die tragende Sperre; der Schaden bei Umgehung ist auf
  Gnotchis eigene Freigaben begrenzt (siehe Angriffstabelle Zeile E), Bedienungshilfen hat Gnotchi
  nicht (G1). Die Seam-Messung steht weiter aus und folgt nicht aus dieser.

### G3 – Start ohne Shell, feste Umgebung (vormals Seam E17b)
- **Entschieden:** `Process` mit `executableURL = /usr/bin/perl` (SIP-geschützt) und festem
  Argument-Array; Pfade nur aus `Bundle.main` (`Contents/Resources/mediaremote-adapter.pl`,
  `Contents/Frameworks/MediaRemoteAdapter.framework`, `Contents/MacOS/MediaRemoteAdapterTestClient`).
  Steuerbefehle nur als feste IDs; `seek` als ganze Mikrosekunden (Int64), ≥ 0, endlich, höchstens
  7 Tage; die Obergrenze Dauer setzt die Oberfläche (Regler, Spulen erst beim Loslassen). Nie Daten
  aus dem Strom in Argumente. Jeder Kindprozess (Perl, pgrep) startet mit fester Umgebung
  `PATH=/usr/bin:/bin` – sonst lädt Perl über geerbte `PERL5OPT`/`PERL5LIB` (z. B. per
  `launchctl setenv`) fremden Code, ganz ohne Eingriff ins Bundle (Review 18.10., gemessen).
  Einzige Stelle, die einen Perl-Prozess baut: `MediaAdapter.perlProcess`. Maschinell:
  SwiftLint-Regel `kindprozess_nur_im_adapter` (kein `Process()`, `posix_spawn`, `system(`,
  `popen(` außerhalb von `MediaAdapter.swift`).
- **Ergänzt 18.10. (Security-Review B11):** Lint-Regel `kindprozess_nur_im_adapter` erkennt jetzt auch
  `Process (…)`/`Process(…)` mit Argumenten und die Klassenmethode `Process.run(…)`; Gegenprobe 18.10.
  an einer Probedatei: alle drei Formen Fehler, `ProcessInfo` und Kommentare nicht. Dabei fiel
  `AudioRoute.Process` auf (gleichnamig mit Foundation) → umbenannt in `AudioProcess`.

### G4 – Strom als nicht vertrauenswürdig lesen (vormals Seam E17c)
- **Entschieden:** Zeilenweise, **max. 4 MB je Zeile** (längere verwerfen + zählen, auch über
  Paketgrenzen, `LineSplitter`); `JSONDecoder` in ein `Codable`-Struct mit optionalen Feldern
  (kein `[String: Any]`). Texte: höchstens 2000 Skalare ansehen, Steuer-/Format-/Richtungszeichen
  (U+202A–202E, U+2066–2069, LRM/RLM, BOM …) und Zeilentrenner entfernen, ZWJ/ZWNJ nur zwischen zwei
  behaltenen Zeichen und höchstens 8 je Feld (Emoji-Sequenzen, persische Schrift), höchstens 4
  kombinierende Zeichen in Folge (Zalgo), auf 300 Zeichen **und** 1200 UTF-8-Bytes kürzen.
  Dauer nur endlich, > 0, ≤ 48 h; Position immer endlich und in [0, Dauer]. Bundle-ID nur, wenn
  `BundleID.isValid` (ASCII-Buchstaben/-Ziffern, Punkt, Bindestrich, ≤ 255; aus Seams Link-Regeln
  übernommen); Safari meldet den WebKit-Hilfsprozess, deshalb zuerst die Eltern-App (Mitschnitt
  18.10., `spike/`). Eine unlesbare Zeile leert die Anzeige nicht (sonst Flackern), sie wird
  gezählt; leeres `payload` heißt „nichts läuft“.
- **Ergänzt 18.10. (Security-Review B3):** Zeilen schneiden und JSON dekodieren laufen auf dem
  Lese-Thread (`StreamReader`), nicht auf dem MainActor; zum Hauptthread geht nur das Ergebnis. Je
  Paket zählt nur die letzte brauchbare Zeile (von hinten dekodiert, `MediaAdapter.latestEvent`,
  Test) – frühere sind überholt. Leeres `payload` leert weiterhin, unlesbare Zeilen nicht.

### G5 – Anzeige ohne Interpretation (vormals Seam E17d)
- **Entschieden:** Titel/Interpret nur über `Text(verbatim:)` – SwiftUI würde Markdown in
  `LocalizedStringKey` auswerten. Kein `AttributedString(markdown:)`, keine Links. (Umsetzung mit
  der Insel, Plan Aufgabe 10.)
- **Ergänzt 18.10. (Security-Review B9):** Auch die Versionsnummer aus dem Appcast („Update … verfügbar“
  im Menü) nur per `Text(verbatim:)`.

### G6 – Cover begrenzt dekodieren (vormals Seam E17e)
- **Entschieden:** Base64 ≤ 2 MB, sonst kein Cover. Dekodieren über ImageIO
  (`CGImageSourceCreateWithData`, ohne Zwischenspeicher), nur Typ JPEG/PNG/HEIC. **Vor** dem
  Dekodieren den Header lesen: je Seite ≤ 8192 px und ≤ 16 Mio. Pixel – ein winziges (z. B.
  interlaced) PNG kann 30000 × 30000 px deklarieren und beim Dekodieren hunderte MB und Sekunden
  kosten (Dekompressionsbombe). Dann `CGImageSourceCreateThumbnailAtIndex` mit max. 256 px,
  außerhalb des Hauptthreads (bis ~0,3 s). **Nie URLs aus dem Strom laden** (kein
  `artworkURL`-Abruf → kein SSRF, kein Tracking-Pixel).
- **Ergänzt 18.10. (Security-Review B3):** Höchstens ein Dekodieren gleichzeitig; was währenddessen
  kommt, wartet – nur das neueste (`LatestWins`, Test). Ein wartendes Cover eines schon abgelösten
  Titels wird nicht mehr dekodiert.

### G7 – AppleScript fest im Code (vormals Seam E17f)
- **Entschieden:** Rückfall-Skripte sind Konstanten; einzige variable Größe ist die Spulposition
  als formatierte Zahl. Automation nur für Spotify und Musik, angefragt erst, wenn der Rückfall
  greift oder zum ersten Mal in Spotify gespult wird (siehe unten). Dafür trägt die App die Berechtigung `com.apple.security.automation.apple-events` und
  `NSAppleEventsUsageDescription` (G12). (Umsetzung Plan Aufgabe 11a.)
- **Umgesetzt (`Gnotchi/Media/AppleScriptSource.swift`):** Skripte nur an `com.spotify.client`/
  `com.apple.Music` – jede andere Bundle-ID ergibt kein Skript (Test); nur an Apps, die schon
  laufen (sonst würde `tell application` sie starten) – geprüft vor dem Senden und noch einmal im
  Skript selbst (`if application id … is running`), damit eine gerade beendete App nicht neu startet;
  eigene serielle Queue, weil die erste Abfrage auf den Automation-Dialog wartet; Befehle mit
  3-s-Zeitgrenze, höchstens einer in der Warteschlange. Die Abfrage liefert eine AppleScript-Liste
  (keine Trennzeichen im Text); Antworten laufen durch `NowPlayingInfo.sanitize` und dieselbe
  Dauerprüfung wie der Adapter (G4). Verweigert der Nutzer (Fehler -1743), fragt Gnotchi diese App
  bis zum nächsten Start des Rückfalls nicht mehr.
- **Ergänzt 18.10. – Spotify spult immer per AppleScript, auch während der Adapter läuft:** Spielt
  Spotify über Spotify Connect (externer Lautsprecher), übernimmt das Gerät den MediaRemote-
  Spulbefehl nur kurz und meldet dann die alte Position – die Zeit springt zurück. Gemessen 18.10.:
  fünf Varianten des Adapter-`seek` (brew `media-control`, Gnotchis Skript und Framework, saubere
  Umgebung) wirkungslos; `set player position` per AppleScript wirkt, MediaRemote folgt nach
  ~3 s ohne Rücksprung. Play/Pause/Weiter/Zurück über den Adapter wirken auch über Connect und
  bleiben dort. Ein Weg für lokal und Connect: Entscheidung `NowPlayingModel.seekRoute` (Test),
  Versand `AppleScriptSource.sendSeek` – dasselbe konstante Skript, dieselbe Queue, dieselben
  Prüfungen (nur `com.spotify.client`/`com.apple.Music`, App muss laufen, 3-s-Zeitgrenze, höchstens
  ein Befehl), unabhängig davon, ob der Rückfall läuft. Der erste Spulvorgang löst einmal den
  Automation-Dialog für Spotify aus. Scheitert das Skript (verweigert -1743, Zeitgrenze), spult
  Gnotchi über den Adapter (lokal wirksam, über Connect nicht) und protokolliert die Fehlernummer
  je Nummer einmal, nur mit Bundle-ID (G8). Der Rücksprung des Connect-Geräts selbst ist nicht
  testbar – getestet ist die Weichenstellung.
- **Ergänzt 18.10. (Security-Review B7, B10):** Die Statusabfrage läuft ohne Zeitgrenze nur, bis sie für
  eine App einmal ohne Fehler zurückkam (Zustimmung erteilt); danach `with timeout of 5 seconds` – eine
  hängende App blockiert die Queue nicht mehr unbegrenzt. App-Namen im Hinweis „Automation … nicht
  erlaubt“ laufen durch `AppIcons.cleanName` (bereinigt, gekürzt).

### G8 – Protokoll ohne Inhalte (vormals Seam E17g/E11)
- **Entschieden:** `os.Logger`, Subsystem `dev.mwlr.gnotchi`. Ins Protokoll nur Zustandswechsel
  (Adapter an/aus, Neustart, Rückfall, Signatur ungültig mit OSStatus, Zeilen verworfen,
  Selbsttest gescheitert mit Ursache/Exit-Code/Signal, Versuchsnummer und Pause; ab 0.2.0
  Tippi-Aufnahme angezeigt/beendet, Ausgabegerät gesetzt mit Übertragungsart oder OSStatus,
  Beobachter nicht angemeldet mit OSStatus) und die
  Bundle-ID der Quelle – **nie Titel, Interpret oder Cover**: was Michael hört und sieht, ist privat.

### G9 – Kindprozess sauber führen (vormals Seam E17h)
- **Entschieden:** Beim Beenden `terminate()`, nach 1 s `kill`. Neustart nach Abbruch mit Pausen
  1 s und 5 s, beim 3. Abbruch in Folge Schluss (Rückfall G7). Nur ein Lauf ≥ 30 s setzt den
  Zähler zurück – nicht jede gelesene Zeile: der Strom meldet direkt nach dem Start `payload:{}`,
  ein „eine Zeile, dann Absturz“-Adapter liefe sonst endlos im 1-s-Takt (Review 18.10.). Eine
  Generationsnummer verwirft veraltete Rückmeldungen nach schnellem `stop()`+`start()`. `test` mit
  10 s Zeitlimit (danach `terminate()`, nach 1 s `kill`). Beim Start verwaiste Adapter-Prozesse
  **dieses** Bundles beenden – Waisen nur per `pgrep -P 1 -f '^/usr/bin/perl <escaped Skriptpfad> '`
  ohne Shell, PID ≤ 1 und eigene PID ausgeschlossen – nicht per `pkill -f` auf einen Kurznamen
  (trifft sonst Fremdes, z. B. `less …/mediaremote-adapter.pl` oder den Adapter einer zweiten
  Instanz). Gemessen 18.10.: ein per `Process` gestartetes, verwaistes Perl erscheint als
  `/usr/bin/perl <Skript> …` mit Eltern-PID 1.
- **Ergänzt 18.10. (Security-Review B4):** Höchstens ein Befehls-Prozess (Play/Pause, Weiter, Zurück,
  Spulen) gleichzeitig; weitere Klicks werden verworfen, nicht angestaut (`OneAtATime`, Test) – wie
  beim AppleScript-Weg.
- **Ergänzt 20.10. (0.1.1) – gescheiterter Selbsttest wird wiederholt:** Am 19.10. scheiterte der
  `test` 1,7 Min. nach dem Booten (Gnotchi als Anmeldeobjekt); der Rückfall blieb 20 Std. stehen,
  ein Neustart von Gnotchi behob es. Ursache unbekannt. Jetzt neuer Versuch nach 5 s, 30 s, 2 Min.,
  danach alle 5 Min. ohne Ende (`MediaAdapter.retestDelay`, Test) – jeder Versuch wieder mit
  Signaturprüfung (G2) und Waisensuche. Währenddessen bleibt der Zustand `unavailable`, der
  Rückfall (G7) läuft weiter; erst ein bestandener Test startet den Strom. `stop()` (Schalter aus)
  und ein Signaturfehler erhöhen die Generation und beenden die Kette – kein zweiter Strom.
  Das Protokoll unterscheidet die Ursache: Zeitlimit, Exit-Code, Signal, Start fehlgeschlagen
  (`MediaAdapter.testOutcome`, Test) – nur Codes, Versuchsnummer und Pause (G8).

### G10 – Insel stört nichts (vormals Seam E17i)
- **Entschieden:** `NSPanel` nicht aktivierend; im Zustand „unsichtbar“ `ignoresMouseEvents = true`,
  damit die Menüleiste darunter klickbar bleibt. (Umsetzung Plan Aufgabe 11.)
- **Entschieden (Fensterliste, 18.10.):** Für die Vollbild-Erkennung liest Gnotchi aus
  `CGWindowListCopyWindowInfo` nur Ebene, Lage und Eigentümer-PID – die PID ausschließlich, um
  normale Apps (`activationPolicy == .regular`) zu erkennen, nie Namen oder Titel (Lint-Regel
  `keine_fenstertitel`); keine Bildschirmaufnahme-Freigabe nötig.
- **Ergänzt 18.10. – zweite Notch-App erkennen:** Im selben Durchgang (nur bei sichtbarer Insel,
  außerdem bei App-Start/-Ende, Space-Wechsel und beim Öffnen der Einstellungen) liest Gnotchi aus der
  Fensterliste weiterhin **nur PID, Ebene und Lage**. Ein fremdes Fenster zählt nur, wenn alles gilt:
  Ebene ≥ 25 (über der Menüleiste; eigenes Panel 27, Thaw 23/24 gemessen), oben bündig (± 2 pt),
  schmaler als 90 % des Bildschirms, deckt waagrecht mindestens die halbe Notch-/Pillenbreite ab.
  Für die PID eines solchen Fensters – und **nur für diesen Hinweis** – holt Gnotchi über
  `NSRunningApplication(processIdentifier:)` lokal Name, Bundle-ID, Bundle-Pfad und Art; zählen nur
  Menüleisten-Apps (`.accessory`) außerhalb von macOS (`com.apple.` bzw. `/System/`). **Der App-Name
  kommt nur aus NSRunningApplication(PID), nie aus der Fensterliste; nie Fenstertitel oder
  `kCGWindowOwnerName`** (Lint-Regel `keine_fenstertitel`). Hinweis erst, wenn eine zweite Prüfung
  ~1,5 s später dieselbe App findet; ohne Treffer sofort weg. Der Name (bereinigt wie Strom-Texte,
  höchstens 40 Zeichen) erscheint nur per `Text(verbatim:)` in Menü und Einstellungen, nicht im
  Protokoll. Entscheidung `IslandController.competingNotchApp`/`confirmedCompetitor` (Test).

### G11 – Updates wie Kalli/Seam (vormals Seam E9)
- **Entschieden:** Sparkle 2.10.0 `exactVersion`, `Package.resolved` im Repo (Sparkle-Revision
  `eef1a539`), Appcast im Repo: `SUFeedURL` =
  `https://raw.githubusercontent.com/miwixyz/Gnotchi/main/appcast.xml`. `SUPublicEDKey` derselbe
  öffentliche Schlüssel wie Kalli/Tippi/Seam, `SUVerifyUpdateBeforeExtraction` = YES,
  `SURequireSignedFeed` = YES von Anfang an, `SUEnableAutomaticChecks` nicht gesetzt (Sparkle
  fragt beim ersten Mal). Keine Mitteilung bei gefundenem Update, stattdessen Menüeintrag; im
  Testlauf startet der Updater nicht. `release.sh` prüft die Appcast-Signatur kryptografisch gegen
  das ausgelieferte ZIP und die Feed-Signatur.
- **Einziger Netzwerkzugriff** der App ist diese Update-Prüfung. **Ab 0.7.0 (G31):** dazu, nur bei eingeschaltetem
  „Wetter in der Notch“ (ab Werk aus), Open-Meteo an zwei festen Adressen.

### G12 – Gnotchi härten, Berechtigungen per Positivliste (vormals Seam E8)
- **Entschieden:** Hardened Runtime **ohne** Ausnahmen (keine `disable-library-validation`, keine
  `allow-dyld-environment-variables`, kein JIT), Developer ID, notarisiert, keine Sandbox (Perl als
  Kindprozess und MediaRemote gehen darin nicht). Berechtigungen: die App **genau**
  `com.apple.security.automation.apple-events` (ab 0.5.0 zusätzlich `com.apple.security.device.camera`
  für den Spiegel, G27); eingebetteter Code (Adapter-Framework,
  Test-Programm) **keine**. `release.sh` prüft das am exportierten Build als Positivliste
  (geduldet nur die von Xcode beim Export eingesetzten `com.apple.application-identifier`/
  `com.apple.developer.team-identifier`); Gegenprobe 18.10. an einer ad hoc signierten Kopie:
  Berechtigung am Test-Programm, `disable-library-validation` an der App und fehlende
  Apple-Events-Berechtigung brechen jeweils ab.
- **Ab 0.6.0:** Das Hilfsprogramm `Contents/Library/LoginItems/Gnotchi Mitteilungen.app` hat **keine**
  Berechtigungen (Bedienungshilfen sind keine, der Nutzer erteilt sie), Hardened Runtime, Developer ID. Es fällt
  unter die rekursive Positivliste (`entitlement-gate.sh`: alles nicht Genannte darf keine haben); `release.sh`
  prüft zusätzlich, dass es da und gültig signiert ist.
- **Signierreihenfolge:** `dev-signed.sh` und `install-signed.sh` signieren von innen nach außen
  ohne `--deep` – Sparkles Teile mit ihren eigenen Berechtigungen, dann Test-Programm und
  Framework ohne, zuletzt die App mit `Gnotchi.entitlements`.
- **Verworfen:** Seams `codesign --deep --entitlements` in `dev-signed.sh` – das hätte Gnotchis
  Berechtigung auch dem Test-Programm und dem Framework gegeben, also genau den Teilen, die unter
  `/usr/bin/perl` laufen.
- **Warum:** Wer Code in Gnotchi einschleust, erbt dessen Automation-Freigaben und dessen
  Verantwortung für den Perl-Prozess.
- **Ergänzt 18.10. (Security-Review B2, B5, B12):** Die Positivliste prüft jetzt **jeden** eingebetteten
  Code-Teil rekursiv (`scripts/entitlement-gate.sh`, von `release.sh` eingelesen): jedes Bundle (.app,
  .xpc, .framework, .appex, .bundle, .plugin) und jede lose Mach-O-Datei unter `Contents/`, ohne
  Symlinks – vorher nur `MacOS/*` und die oberste Ebene der Frameworks, Sparkles XPC-Dienste,
  Updater.app und Autoupdate blieben ungeprüft. Sparkle 2.10.0 gemessen (Release-Build): keine
  Berechtigungen außer `com.apple.application-identifier` an Autoupdate (geduldet). Trockenlauf
  18.10.: Release-Build 12 Teile sauber, signierte Testkopie 14 Teile sauber; Gegenprobe:
  `disable-library-validation` an Downloader.xpc bzw. an einer losen Datei unter
  `Contents/Library/` bricht ab (Exit 1). `release.sh` vergleicht `sparkle:shortVersionString`
  im Appcast und im veröffentlichten Feed genau statt als Teilstring. `dev-signed.sh`/
  `install-signed.sh` schreiben ihr Build-Log in eine per `mktemp` frisch angelegte Datei unter
  `build-dev/` statt an einen festen `/tmp`-Pfad.

### G13 – Niemand außer dem Nutzer steuert Gnotchi (vormals Seam E7)
- **Entschieden:** Kein URL-Schema, kein `NSAppleScriptEnabled`, keine `NSServices`, keine
  XPC-Schnittstelle. Distributed Notifications nur **empfangend und nur zur Anzeige** (ab 0.2.0,
  G17: Tippi-Aufnahme) – eine Meldung löst nie einen Befehl, nie Apple Events, nie einen Prozess-
  start aus, nur Text und Pegel in der Insel. Ab 0.3.0 dazu der Live-Text-Socket (G21): ebenfalls nur
  Anzeige, nur von einem Developer-ID-signierten Tippi angenommen, keine Befehle. Ab 0.4.0 (G23/G24):
  Update-Meldungen der App-Familie ebenfalls nur Anzeige; erst ein **Klick des Nutzers** öffnet die
  gemeldete App – die fest im Code zugeordnete, signaturgeprüfte, nie einen Pfad aus der Meldung.
  Ab 0.6.0 (G29/G30): Über `notify.sock` kommen vom geprüften Hilfsprogramm nur Mitteilungen zur Anzeige; Befehle
  laufen in die **andere** Richtung (Gnotchi → Hilfsprogramm) und entstehen nur aus einem Klick in der Insel.
  **Ausnahme ab G59 (Stream Deck):** Befehle von genau einem Absender – dem eigenen, signierten Stream-Deck-Plugin, gestartet von
  Elgatos Stream Deck – in festem, engem Umfang. Details dort.
- **Warum:** Sonst könnten andere Programme Gnotchi als Werkzeug benutzen und über dessen
  Automation-Freigabe Spotify/Musik steuern, ohne selbst gefragt zu werden.

### G14 – Gespeicherte Daten (vormals Seam E10)
- **Entschieden:** Nur Schalter in UserDefaults (`notchMedia`, `expandDelay`; ab 0.2.0
  `headphoneNotice`, `micCamera`, `tippiRecording` – letzteren liest Tippi, G17; ab 0.3.0 `qottiQuota`; ab 0.4.0
  `liveRotation`, `headphoneActivity`, `familyUpdates` – liest jede Familien-App vor dem Senden, G23 – und
  `mediaExcluded`, eine Liste von Bundle-IDs, G25). Update-Meldungen (G23) und gesehene Wiedergabe-Apps leben nur
  im Speicher. Titel, Interpret, Cover und
  Verlauf bleiben im Speicher und sind nach dem Beenden weg.
- **Verworfen:** „Zuletzt gehört“-Liste. Das wäre ein Protokoll von Michaels Hörgewohnheiten;
  erst mit eigenem Durchgang, falls je gewünscht.
- **Ergänzt 18.10. (Security-Review) – keine echten Hördaten im Repo:** Testzeilen, Spezifikation und
  `spike/nowplaying-beispiel.jsonl` haben Aufbau, Zahlen und Zeitpunkte des Mitschnitts vom 18.10.,
  aber erfundene Titel, Interpreten, Alben, Werbetitel und IDs. Neue Mitschnitte vor dem Einchecken
  genauso umschreiben; echte Werte nur lokal außerhalb des Repos. Seit dem 18.10. maschinell geprüft, siehe G16.

### G15 – Wiedergabeweg aus Core Audio, nur lesen (neu, 2026-10-18)
- **Entschieden:** Um „Auf anderem Gerät“ (Spotify Connect) und AirPlay/Bluetooth anzuzeigen, liest
  Gnotchi über die öffentliche Core-Audio-API (keine Freigabe nötig, gemessen 18.10.) nur
  Eigenschaften: aus `kAudioHardwarePropertyProcessObjectList` je Prozess **PID, Bundle-ID und
  `kAudioProcessPropertyIsRunningOutput`** (gibt Ton aus ja/nein), vom Standard-Ausgabegerät nur
  **Transportart und Namen**. Es wird **kein Ton aufgenommen**, kein Tap, kein Aggregat-Gerät, nichts
  geändert (`Gnotchi/Media/AudioRoute.swift`, nur `AudioObjectGetPropertyData[Size]`). Abgefragt alle
  2 s, nur solange die Insel sichtbar ist und Musik läuft; Lesen außerhalb des Hauptthreads.
  Gerätenamen vergibt der Nutzer frei → bereinigt wie Strom-Texte (G4), höchstens 40 Zeichen, nur
  `Text(verbatim:)` (G5); nicht ins Protokoll (G8). Die PID der Quell-App kommt von
  `NSRunningApplication` (lokal), nicht aus dem Strom.
- **Fehlalarm vermeiden:** „Anderes Gerät“ erst nach > 2 s Stille bei laufender Wiedergabe; Helfer-
  Prozesse derselben App (`<id>.…`) zählen mit; spielt der geteilte `com.apple.WebKit.GPU`-Prozess,
  gilt Stille der App als unbekannt (Safari); kein Core-Audio-Objekt → unbekannt → nichts angezeigt.

### G16 – Keine echten Hördaten im Repo (neu, 2026-10-18)
- **Vorfall 18.10.:** Ein echter Now-Playing-Mitschnitt von Michaels Mac (was er an dem Morgen
  gehört und gesehen hat) wurde als Messgrundlage in `spike/` eingecheckt, echte Titel standen in
  Testzeilen und Spezifikation. Bemerkt im Security-Review desselben Tages. Die Daten wurden
  durch erfundene ersetzt (G14) und die Git-Historie mit `git filter-repo` umgeschrieben, damit
  die echten Werte in keinem Commit mehr stehen. Das Repo war zu dem Zeitpunkt nur lokal, nichts
  wurde veröffentlicht. Die Regel aus G14 („vor dem Einchecken umschreiben“) gab es da schon als
  Vorsatz – er hat nicht gereicht.
- **Regel:** **Messdaten nur nach `/tmp`, nie in einen Repo-Ordner.** Ins Repo kommt ein Beispiel
  erst, wenn Titel, Interpreten, Alben, Werbetitel und IDs erfunden sind.
- **Entschieden – Mechanismus statt Vorsatz:** `scripts/privacy-gate.sh` (POSIX sh) lehnt ab:
  (a) Pfade mit „mitschnitt“ oder „capture“ im Namen (Groß-/Kleinschreibung egal), `.jsonl`
  außerhalb von `spike/` und jede Datei in `spike/`, deren Zeile 1 nicht `SYNTHETISCH` enthält
  (bei `.jsonl` die Zeile `{"_hinweis":"SYNTHETISCH – …"}`, ohne `payload` – der Adapter-Leser
  überspringt sie, Test `testSyntheticMarkerLineIsSkipped`); (b) Dateien unter `GnotchiTests/`
  mit einer Now-Playing-Zeile (`"payload"` und `"title"` in einer Zeile) ohne `// SYNTHETISCH` in
  den ersten 10 Zeilen. Jeder Fund nennt Datei und „→ ZU TUN“. Kein Übergehen per Variable.
- **Verdrahtet an drei Stellen:** `make lint` (Index und ungetrackte Dateien), `scripts/release.sh`
  vor dem Bauen, `.githooks/pre-commit` nur auf den gestagten Inhalt (`--staged`, liest aus dem
  Index). Den Hook schaltet `make hooks` ein (`git config core.hooksPath .githooks`), einmal je
  Klon. Gegenprobe 18.10.: eine gestagte `spike/test-mitschnitt.jsonl` blockiert den Commit.
- **Grenze:** Ob ein Titel echt ist, kann kein Skript erkennen. Die Markierung `SYNTHETISCH` ist
  eine bewusste Unterschrift dessen, der die Daten umgeschrieben hat; das Gate erzwingt, dass
  niemand sie vergisst, und fängt die naheliegenden Dateinamen ab. Spezifikationen (`specs/`)
  prüft es nicht – dort gilt die Regel weiter als Vorsatz.

### G17 – Tippi-Meldung: nur Anzeige, Schema, Zeitlimit (neu, 2026-10-20, 0.2.0)
- **Weg:** Tippi (nicht sandboxed, Team LTKJ6Z2VYB wie Gnotchi) sendet `com.tippi.app.aufnahme` über
  `DistributedNotificationCenter`, `userInfo = ["v": 1, "state": …, "level": …]`, beim Aufnehmen
  10 Hz, beim Umwandeln 1 Hz, `idle` am Ende. `TippiLink` empfängt.
- **Jeder lokale Prozess kann senden und mitlesen.** Antwort: Schema statt Vertrauen – `v` = 1,
  `state` ∈ {recording, transcribing, idle}, `level` endliche Zahl, kein Bool, auf 0…1 begrenzt;
  alles andere verworfen, unbekannte Schlüssel ignoriert (`TippiLink.parse`, Test). Die Insel zeigt
  nur feste Texte („nimmt auf“, „wandelt um“) und Gnotchis eigene Laufzeit; nichts aus der Nachricht
  wird als Text angezeigt. Pegel höchstens 30×/s an die Ansicht, Zustand und Pegel getrennt (die
  Insel-Steuerung liest keine 10-Hz-Werte). Ohne Meldung 3 s → beendet (Tippi-Absturz lässt die
  Insel nicht hängen). Gemessen 20.10. mit `tools/fake-tippi.swift`: Ablauf angezeigt/beendet
  sekundengenau, verstummt → nach 3 s weg, sechs kaputte Nachrichten → keine Insel, kein Protokoll.
- **Restrisiko (hingenommen):** Ein fremder Prozess kann eine Aufnahme vortäuschen (Anzeige fester
  Texte) und mitlesen, **dass** diktiert wird (nie was).
- **Tippi blendet seine Pille aus, wenn Gnotchi anzeigt:** Tippi prüft beim Start jedes Diktats, ob
  ein Prozess `dev.mwlr.gnotchi` läuft, mit Team LTKJ6Z2VYB signiert ist, Version ≥ 0.2.0 hat und
  der Schalter `tippiRecording` nicht aus ist (CFPreferences, fehlend = an). Restrisiko: Wer als
  derselbe Nutzer Gnotchis Einstellung schreiben kann, kann Tippis Pille ausblenden – macOS' oranger
  Mikrofon-Punkt bleibt immer (hingenommen; ein solcher Angreifer kann ohnehin mehr).
- **Vollbild:** Die Aufnahme zeigt Gnotchi auch über Apps im Vollbild – sonst wäre sie nirgends zu
  sehen, weil Tippi seine Pille ausblendet.

### G18 – Mikrofon/Kamera: nur „ob“ und „wer“, nie ins Protokoll (neu, 2026-10-20, 0.2.0)
- **Entschieden:** Core Audio `kAudioProcessPropertyIsRunningInput` je Prozess (PID, Bundle-ID) und
  CoreMediaIO `kCMIODevicePropertyDeviceIsRunningSomewhere` je Kamera, nur lesend, Beobachter plus
  2-s-Abfrage nur solange das Mikrofon an ist. Kein Ton, kein Bild. App-Name aus dem lokalen Bundle
  (äußerste `.app` im Pfad aus `proc_pidpath`, bereinigt wie Strom-Texte), WebKit → „Webseite“,
  sonst „Unbekannte App“; angezeigt nur per `Text(verbatim:)`, **nie protokolliert**.
- **Gemessen 20.10. am echten Gnotchi (Testkopie, PID 45250):** Kamera keine TCC-Anfrage; Mikrofon
  nur `kTCCServiceMicrophone` mit `preflight=yes` (stille Vorabprüfung, kein Dialog). Keine neue
  Berechtigung, Positivliste G12 unverändert.

### G19 – Kopfhörer-Hinweis: nur Standard-Ausgang beobachten (neu, 2026-10-20, 0.2.0)
- **Entschieden:** Beobachter auf `kAudioHardwarePropertyDefaultOutputDevice`; Hinweis nur beim
  Wechsel auf bzw. von Bluetooth, nicht beim Start, nicht nach eigener Auswahl (2-s-Fenster).
  Kein IOBluetooth (bräuchte die Bluetooth-Freigabe). Gerätenamen bereinigt, nicht protokolliert.

### G20 – Ausgang setzen nur auf Klick, gegen frische Liste (neu, 2026-10-20, 0.2.0)
- **Entschieden:** `kAudioHardwarePropertyDefaultOutputDevice` setzt Gnotchi nur aus dem Menü des
  Ausgabe-Knopfs. Vor dem Setzen wird die Geräteliste neu gelesen; ein inzwischen verschwundenes
  Gerät wird nicht gesetzt (`OutputDevices.canSelect`, Test). Protokoll nur Übertragungsart bzw.
  OSStatus. Keine Automatik, kein Merken „Lieblingsgerät“.

### G21 – Tippis Live-Text: eigener Socket, beidseitig geprüft, nie protokolliert (neu, 2026-10-20, 0.3.0)
- **Warum ein eigener Weg:** Diktattext ist so privat wie das Mikrofon selbst. distnoted (G17) kann
  jeder lokale Prozess mitlesen, deshalb dort nie Text. Leitsatz: Ein Prozess ohne Mikrofon-Freigabe
  kommt über diesen Weg nicht an Gesprochenes.
- **Weg:** Unix-Stream-Socket `~/Library/Application Support/Gnotchi/live.sock` (`LiveTextServer`,
  `LiveTextLink`), läuft mit dem Schalter „Tippi-Aufnahme anzeigen“. Ordner 0700 (angelegt bzw.
  nachgeschärft, muss echter Ordner des Nutzers sein, kein Link), Socket 0600. Eine fremde Datei oder
  ein Link am Pfad wird **nicht** gelöscht – dann bleibt die Funktion aus. Lokal, kein Netz, keine
  Berechtigung (Positivliste G12 unverändert).
- **Gnotchi prüft Tippi** vor dem ersten gelesenen Byte: `LOCAL_PEERTOKEN` → Audit-Token →
  `SecCodeCopyGuestWithAttributes(kSecGuestAttributeAudit)` → `SecCodeCheckValidity` gegen
  `LiveText.tippiRequirement`: **Developer ID** (Zwischenzertifikat `1.2.840.113635.100.6.2.6`),
  Kennung `com.tippi.app`, Team LTKJ6Z2VYB. Nicht nur `anchor apple generic`: Apple-Development-Builds
  tragen `get-task-allow` und ließen sich vom gleichen Nutzer anhängen. Audit-Token statt PID: kein
  Wettlauf mit wiederverwendeten Prozessnummern. Bestanden → Antwort `{"v":1,"ok":true}`, sonst zu.
- **Tippi prüft Gnotchi** genauso (Server-Seite des Sockets, Kennung `dev.mwlr.gnotchi`) und schickt erst
  nach Gnotchis `ok` Text; sonst zeigt Tippi seine eigene Pille. Ein Prozess, der den Pfad vor Gnotchi
  belegt, bekommt also nichts.
- **Schema statt Vertrauen, auch nach der Prüfung:** 4 Byte Länge + JSON ≤ 4 KB, `v` = 1 (Zahl, kein
  Bool), `text` String; sonst Verbindung zu. Steuer-, Format- und Richtungszeichen raus (außer
  Emoji-Verbinder), Leerraum zusammengefasst, höchstens 400 Zeichen behalten, angezeigt das Ende
  (≈ 85 Zeichen, zwei Zeilen), nur `Text(verbatim:)`. Höchstens 4 Stände/s an die Ansicht.
- **Lebensdauer:** Text nur, solange Tippi über distnoted „nimmt auf/wandelt um“ meldet (G17, eigenes
  3-s-Zeitlimit) und die Verbindung offen ist; danach sofort verworfen. Kein eigenes Zeitlimit, weil
  Tippis Vorschau-Takt keine Obergrenze hat (`nextInterval = max(1, Dauer × 2)`). Nie gespeichert,
  nie protokolliert – Protokoll nur „bereit/verbunden/abgelehnt (OSStatus)/getrennt“.
- **Gemessen 20.10.:** Spike beidseitiges `LOCAL_PEERTOKEN` (PIDs korrekt); Anforderung nimmt
  `/Applications/Tippi.app` und `Gnotchi.app` an, lehnt vertauschte Kennung und TextEdit ab (-67050);
  Gegenprobe je Repo: ohne Prüfung wird der Ablehnungs-Test rot; echtes System: ad-hoc-signierter
  Client → „abgelehnt (-67050)“, kein ok; Michaels Diktat mit Live-Vorschau → Text in der Insel,
  Protokoll beider Apps ohne Diktattext.
- **Restrisiko (hingenommen):** Root; Apps mit Bildschirmaufnahme-/Bedienungshilfen-Freigabe sehen
  den Text wie zuvor in Tippis Pille; ein Prozess des gleichen Nutzers kann den Socket löschen und
  die Funktion stören (Ausfall auf Tippis Pille), aber nicht mitlesen.

### G22 – Qotti-Kontingent: nur Zahlen, Schema, nur Anzeige (neu, 2026-10-20, 0.3.0)
- **Weg:** Qotti (`app.qotti.local`, SwiftPM, keine Sandbox, Team LTKJ6Z2VYB) sendet
  `app.qotti.local.kontingent` über distnoted: `v` = 1, je Anbieter `claude…`/`codex…` 5-h-Prozent,
  Zurücksetzung (Unix-Sekunden), Zustand ok/stale/throttled. Bei Änderung + Herzschlag 60 s, und nur,
  wenn ein Developer-ID-signiertes Gnotchi ≥ 0.3.0 läuft und `qottiQuota` nicht aus ist. **Nie** Konto,
  E-Mail, Plan, Fehlertexte (Qotti-Test prüft die Schlüsselmenge).
- **Gnotchi** (`QottiLink`): Schema wie G17 – Zahlen ohne Bool, endlich, auf 0…100 begrenzt, Zeitpunkt
  nur plausibel (−1 Tag … +8 Tage), Zustand aus Positivliste, sonst Anbieter verworfen. Höchstens
  1 Auswertung/s, nach 5 Min. ohne Meldung verworfen. Anzeige nur feste Texte + Zahlen; keine Befehle.
  Werte nie im Protokoll (nur „empfangen/verworfen“).
- **Gemessen 20.10.:** Qotti-Testbuild (Developer ID, gleiche Anforderung wie installiert, kein
  Schlüsselbund-Dialog) → Mithörer sah nur `v`, `*5h`, `*Reset5h`, `*State`; Gnotchi „empfangen“;
  Michael sah die Zeile mit Qottis Werten und beide Warnungen (`tools/fake-qotti.swift warnung`).
- **Restrisiko (hingenommen):** Jeder lokale Prozess kann die Prozente mitlesen und ein Kontingent
  vortäuschen (feste Texte, kurzer Hinweis).

### G23 – Update-Meldung der App-Familie: nur Schema, feste Texte, nur Anzeige (neu, 2026-10-21, 0.4.0)
- **Weg:** distnoted, Name `app.mwlr.familie.update`. Jeder lokale Prozess kann senden und mitlesen (wie
  G17/G22) → nur öffentliche Angaben: `{"v":1, "app":"kalli", "version":"0.11.0", "ready":true}`.
- **Gnotchi** (`FamilyUpdates.parse`, `FamilyUpdateLink`): `v` Zahl 1 (kein Bool), `app` aus der festen
  Positivliste `tippi · kalli · qotti · seam` (Gnotchi selbst nie über diesen Weg), `version` passt auf
  `^[0-9]{1,3}(\.[0-9]{1,3}){1,2}$` (nur ASCII-Ziffern), `ready` echter Wahrheitswert. Alles andere verworfen,
  **bevor** irgendetwas gespeichert wird; unbekannte Schlüssel ignoriert. Je App ein Eintrag (höchstens 4),
  je App höchstens 1 Meldung/s (schnellere verworfen).
- **Anzeige** nur „<Name aus der Positivliste> <geprüfte Version> bereit“, nie Text aus der Meldung.
- **Erledigt-Regel:** `ready:false` entfernt; nicht angezeigt bzw. entfernt, sobald die installierte App
  (Info.plist der App, die LaunchServices zur festen Bundle-ID kennt) mindestens diese Version hat – geprüft bei
  jeder Meldung, bei jedem Start einer Familien-App und stündlich; nach 14 Tagen ohne neue Meldung weg.
- **Gnotchis eigenes Update** kommt aus Sparkle im eigenen Prozess (G11), Version ebenfalls nur in geprüfter Form.
- **Sender** (je App eigenes Release): sendet nur, wenn ein Developer-ID-signiertes Gnotchi ≥ 0.4.0 läuft und
  `familyUpdates` nicht aus ist (wie G22); sendet erneut, wenn Gnotchi startet (Gnotchi speichert keine Meldungen).
- **Restrisiko (hingenommen):** Ein fremder Prozess kann „Kalli 9.9 bereit“ vortäuschen → falsche Anzeige, Klick
  öffnet das echte Kalli (G24). Die installierte Version wird ohne Signaturprüfung gelesen: Eine Attrappe mit hoher
  Versionsnummer kann höchstens eine Anzeige unterdrücken.

### G24 – Klick öffnet nur die echte App (neu, 2026-10-21, 0.4.0)
- **Entschieden:** Kürzel → Bundle-ID **fest im Code** (`FamilyApp.bundleID`, gemessen 21.10. an den installierten
  Apps: `com.tippi.app`, `com.kalli.app`, `app.qotti.local`, `dev.mwlr.seam`, alle Team LTKJ6Z2VYB). Alle Fundorte über
  `NSWorkspace.urlsForApplications(withBundleIdentifier:)`, geöffnet wird der erste mit gültiger **statischer Signaturprüfung** (`SecStaticCode`,
  alle Architekturen, mit Ressourcen) gegen dieselbe Anforderung wie G21: Developer ID + Team + Kennung. Scheitert
  sie → nichts starten, Hinweis „App nicht gefunden“. Prüfung außerhalb des Hauptthreads.
- **Danach** `app.mwlr.familie.update.show` mit `{"v":1,"app":"kalli"}` (1,5 s nach dem Öffnen, damit eine frisch
  gestartete App lauscht). Die App reagiert nur, wenn sie selbst ein Update bereit hat, und zeigt ihr eigenes
  Sparkle-Fenster. Eine Fälschung durch Dritte kann höchstens das echte Update-Fenster öffnen.
- **Gemessen (Test):** Attrappe mit Kennung `com.kalli.app`, ad hoc signiert → abgelehnt; Gegenprobe: nur mit der
  Kennung als Anforderung ginge sie durch; ohne die Prüfung im Code werden zwei Tests rot. Das installierte Kalli
  besteht.
- **Restrisiko (hingenommen):** Zwischen Prüfung und Start könnte ein Prozess mit Nutzerrechten das Bundle
  austauschen. Wer das kann, kann die App ohnehin ersetzen.

### G25 – Medienfilter speichert nur App-Kennungen (neu, 2026-10-21, 0.4.0)
- **Entschieden:** UserDefaults `mediaExcluded`: Liste von Bundle-IDs, nur `[A-Za-z0-9.-]`, je 1…255 Zeichen,
  ohne Doppelte, höchstens 64 – beim Lesen und Schreiben geprüft, Ungültiges fällt weg. Keine Titel, keine
  Zeitpunkte (G14). Die Liste „seit Start gesehene Apps“ (höchstens 64) lebt nur im Speicher.
- **Wirkung:** Wiedergabe einer ausgeschlossenen App wird vor jeder Verarbeitung verworfen (kein Cover-Dekodieren,
  keine Wiedergabeweg-Abfrage).

### G26 – Kallis nächster Termin: eigener Socket, beidseitig geprüft, nie protokolliert (neu, 2026-10-21, 0.5.0)
- **Warum ein eigener Weg:** Termintitel sind privat, distnoted (G13/G17) kann jeder Prozess mitlesen.
  Weg wie G21: Unix-Socket `~/Library/Application Support/Gnotchi/kalli.sock`, Gnotchi ist Server
  (`PeerSocketServer`, seit 0.5.0 allgemein; Tippis Live-Text läuft unverändert darüber), Ordner 0700,
  Socket 0600, fremde Datei am Pfad → Funktion aus. Läuft mit „Termine aus Kalli anzeigen“.
- **Beidseitige Prüfung:** Gnotchi prüft Kalli vor dem ersten Byte über das Audit-Token gegen
  Developer ID + `com.kalli.app` + Team LTKJ6Z2VYB; Kalli prüft Gnotchi genauso und sendet erst nach
  dem `ok` (0,5 s). Kein Rückkanal nach dem `ok` (Klick öffnet Apple Kalender in Gnotchi selbst).
- **Schema:** `v` Zahl 1, `event` null oder `{title, start, color?}`; Titel bereinigt (wie G21), ≤ 120
  Zeichen, nur `Text(verbatim:)`; Beginn außerhalb −1 Tag … +400 Tage → verworfen; Farbe nur `#RRGGBB`;
  alles andere → Verbindung zu. Kalli kürzt den Titel schon auf 200 Zeichen (Review 21.10.).
- **Lebensdauer:** nur Arbeitsspeicher; sichtbar 15 Min. vor bis Beginn, verworfen bei Beginn,
  Trennung, Ausschalten. Protokoll ohne Titel.
- **Wiederverbindung:** Kalli erkennt Gnotchis Start über `NSWorkspace.runningApplications` (KVO).
  `didLaunchApplicationNotification` kommt für Apps ohne Dock-Symbol nicht (gemessen 21.10.: 0×, KVO 1×).
- **Gemessen 21.10.:** beidseitig verbunden; nachgebauter Client → „abgelehnt (OSStatus -67050)“, kein
  `ok`, echte Verbindung blieb; Testtermin in der Insel sichtbar (Michael); Protokoll beider Apps ohne Titel.

### G27 – Spiegel: Kamera nur sichtbar, Bild nur in der Vorschau-Ebene (neu, 2026-10-21, 0.5.0)
- **Berechtigung:** `com.apple.security.device.camera` + `NSCameraUsageDescription`; Freigabe-Dialog erst
  beim Klick auf den Spiegel. G12 ändert sich: App genau Apple Events **und** Kamera.
- **Bild:** `AVCaptureSession` → nur `AVCaptureVideoPreviewLayer`; kein Video-/Foto-Ausgang, kein Puffer
  im eigenen Code, keine Datei, kein Netz. Protokoll nur „an/aus/nicht erlaubt/keine Kamera“.
- **Laufzeit:** Kamera nur, solange der Spiegel groß sichtbar ist (`onDisappear`, Einklappen, anderes
  Symbol, Schalter aus). Review 21.10.: Wurde die Insel während des Freigabe-Dialogs geschlossen, startete
  die Kamera danach trotzdem – behoben (`wanted` auf der Kamera-Warteschlange, `run` prüft es).
- **Kindprozess:** `/usr/bin/perl` (Medien-Adapter) wird Gnotchi zugerechnet und könnte dessen
  Kamera-Freigabe nutzen. Antwort: G2 (Skript und Framework vor jedem Start auf Unversehrtheit geprüft),
  der Adapter hat keinen Kamera-Code. Restrisiko hingenommen.
- **Gemessen 21.10.:** Testkopie mit genau zwei Berechtigungen; Michael: Bild gespiegelt, LED aus nach
  Einklappen (Protokoll an 19:26:49, aus 19:27:06).

### G28 – Hilfsprogramm: einzige Bedienungshilfen-Freigabe, kleinstmöglich (neu, 2026-10-22, 0.6.0)
- **Entschieden:** `Gnotchi Mitteilungen.app` beobachtet **nur** den Prozess `com.apple.notificationcenterui`
  (AXObserver + Abfrage im Sekundentakt). Es schreibt genau zwei Dinge: `AXPosition` von Banner-Fenstern dieses
  Prozesses (verstecken/zurück) und `AXPerformAction` an einem gemeldeten Banner bzw. dessen Anruf-Knopf. Kein
  `AXValue` setzen (kein Tippen), keine Event-Taps, keine künstlichen Eingaben, keine Prozesse, kein AppleScript,
  kein Netz. Maschinell: Lint-Regeln `keine_eingaben_im_helfer` und `kindprozess_nur_im_adapter` (gilt auch hier).
  **Einzige Ausnahme ab 0.12.0:** genau ⌘V auf Gnotchis Befehl `paste` (G42, nur `PasteKey.swift`).
- **Fail-open:** Ein Fenster wird nur versteckt, wenn **alle** seine Banner gerade in Gnotchi zu sehen sind
  (sonst verschwände eine nicht ausgewählte Mitteilung mit). Ohne Banner, bei geöffneter Mitteilungszentrale, beim
  Beenden (auch SIGTERM/SIGINT/SIGHUP) → alles zurück. Ohne Verbindung zu Gnotchi wird nichts versteckt.
- **Lebensdauer:** Gnotchi startet es (nur signaturgeprüft, nur aus dem eigenen Paket) bei eingeschaltetem
  Schalter; es beendet sich, wenn Gnotchi trennt oder 10 s nicht erreichbar ist.
- **Gemessen 22.10.:** eigener verantwortlicher Prozess (G1); Banner-Fenster per `AXPosition` weg und zurück
  (`tools/nc-park.swift`); Gnotchi beendet → Hilfsprogramm „Ende: Gnotchi getrennt“ nach < 1 s.
- **Anrufe:** Apples Anruf-Banner wird in 0.6.0 **nicht** versteckt, solange „Ablehnen aus der Notch“ nicht am
  echten Anruf gemessen ist – sonst ließe sich ein Anruf bei einem Fehler gar nicht mehr wegdrücken.
- **Erweitert 0.9.0 (22.10.):** Ablehnen ist gemessen → Apples Anruf-Banner wird **nur beim Klingeln** versteckt,
  sobald eine Insel den Anruf zeigt. Zurück beim Mitlesen (Abschrift nur bei Apple), im Gespräch (Apples Leiste hat
  Stumm, Ziffernblock …), bei unbekanntem Zustand und 3 s nach der Folgeaktion (fail-open). Während eines Anrufs
  dürfen Banner mit weg, die Gnotchi **früher schon gezeigt** hat (stehengebliebene Erinnerung, Michael „B“) – nie
  solche, die Gnotchi nie gezeigt hat (`NotifyWire.mayHideWindow`, getestet).
- **Zweiter beobachteter Prozess (0.9.0): Dock, nur lesen.** `com.apple.dock`, nur `AXURL` + `AXStatusLabel` von
  `AXApplicationDockItem`; kein Schreiben, keine Aktion. Nur bei eingeschalteten „Ungelesen-Zahlen“ (ab Werk aus) und
  erteilter Freigabe, alle 5 s, ≤ 300 Knoten (G33).

### G29 – Mitteilungs-Weg: beidseitig geprüft, nur ausgewählte Apps, nie protokolliert (neu, 2026-10-22, 0.6.0)
- **Weg:** Unix-Socket `~/Library/Application Support/Gnotchi/notify.sock`, Gnotchi ist Server (derselbe
  `PeerSocketServer` wie G21/G26, hier ungedrosselt: jede Nachricht zählt, höchstens 10/s, Rahmen ≤ 8 KB).
- **Hilfsprogramm prüft Gnotchi** vor dem ersten Inhalt (Audit-Token, Developer ID, `dev.mwlr.gnotchi`, Team
  LTKJ6Z2VYB, `ok` binnen 0,5 s). Wichtigste Prüfung: Ein falscher „Gnotchi“ bekäme sonst alle Mitteilungen.
  **Gegenprobe 22.10.:** Python-Server am Pfad, sendet `ok` → 21 Versuche „kein echtes Gnotchi (OSStatus -67050)“,
  **0 Bytes** empfangen, Hilfsprogramm nach 10 s beendet.
- **Gnotchi prüft das Hilfsprogramm** genauso (`dev.mwlr.gnotchi.mitteilungen`). Test
  `testNotifyRequirementRejectsOtherProcess`: Testlauf ist nicht das Hilfsprogramm → kein `ok`, nichts angezeigt.
- **Filter im Hilfsprogramm:** Inhalte nicht ausgewählter Apps verlassen es nie; vor dem ersten Filter von Gnotchi
  wird nichts gemeldet. Zuordnung App-Name → Kennung nur eindeutig (laufende Apps, sonst installierte nach
  angezeigtem Namen); zwei Apps gleichen Namens → keine Kennung → nicht gezeigt. Gemessen 22.10.: leere Liste →
  Apples Banner blieb auf (0,0), Gnotchi klein.
- **Schema statt Vertrauen, beide Seiten** (`NotifyWire`, dieselbe Datei in beiden Zielen): unbekannte Schlüssel →
  ungültig, `v` Zahl 1, Kennungen nur `[A-Za-z0-9_-]` ≤ 64, Bundle-IDs `[A-Za-z0-9.-]`, Texte bereinigt wie G21
  und gekürzt (App 40, Titel/Untertitel 120, Text 500), ≤ 6 Aktionen à ≤ 40 Zeichen, Eingabe-Aktionen
  („Antworten“, „Mit Nachricht ablehnen“, „Details einblenden“, Live-Voicemail) werden auf beiden Seiten entfernt.
  Anzeige nur `Text(verbatim:)`. Warteschlange ≤ 20.
- **Nur im Arbeitsspeicher**, nie gespeichert, nie protokolliert. Protokoll: verbunden/abgelehnt (OSStatus)/
  Beobachtung/„Gemeldet: note|call, n Knöpfe, nach x ms“/„Aktion „<Beschriftung>“ ausgeführt (AXError)“. Die
  Beschriftung ist ein macOS-Text („Annehmen“), kein Inhalt. Gemessen 22.10.: Protokoll nach Testmitteilung
  0 Treffer auf Titel/Text/App. Die App-Liste speichert nur Kennungen (wie G25).

### G30 – Knöpfe und Anrufe: nur echter Klick, nur gemeldete Aktion, nur dieses Banner (neu, 2026-10-22, 0.6.0)
- Gnotchi schickt `act` nur aus einem SwiftUI-Knopf/Tipp in der Insel (G13), nie zeitgesteuert. Anruf-Knöpfe erst
  0,5 s nach dem Erscheinen klickbar; nach einem Klick grau, bis macOS neue Knöpfe meldet.
- Das Hilfsprogramm führt `act` nur an einem **gerade sichtbaren, gemeldeten** Banner aus, und nur eine Aktion, die
  macOS **jetzt** dafür meldet; Anrufe nur Annehmen/Ablehnen/Beenden (de/en) an einem frisch gesuchten `AXButton`.
- **Gemessen 22.10. (iPhone-Anruf über Continuity):** Banner `FACETIME_NOTIFICATION` ist in der ersten Zehntelsekunde
  leer (Knöpfe nach 245–1496 ms) → Hilfsprogramm liest bis 3 s alle 0,2 s nach. Nach „Annehmen“ wird dasselbe Banner
  nach ~5 s zur Gesprächsleiste (Beenden, Weitere, Ziffernblock, Stumm, FaceTime-Video); angeboten wird nur
  Beenden. Michael 11:09: „Annehmen“ und „Beenden“ aus der Notch wirken (Protokoll AXError 0). **Nicht gemessen:**
  Ablehnen aus der Notch, FaceTime-Audio/-Video.
- **Erweitert 0.9.0 – Folgeaktion nur als Teil eines Klicks.** Gemessen 22.10.: „Ablehnen“ schickt den Anrufer bei
  eingeschalteter Live-Voicemail auf die Mailbox mit Mitlesen; das Banner bleibt mit „Live-Voicemail stoppen“ +
  „Annehmen“. „Stoppen“ beendet nur das Mitlesen. Rot = `act` „Ablehnen“ mit `then:"stopVoicemail"`; das Schema lässt
  `then` nur mit Ablehnen am Anruf zu. Das Hilfsprogramm drückt „Live-Voicemail stoppen“ **einmal**, nur am selben
  Banner, nur wenn „Ablehnen“ dort verschwunden ist, nur binnen 2 s (`NotifyWire.followUp`, getestet, Gegenprobe ohne
  Bannerbindung rot). Schlimmster Fehlgriff: Mitlesen endet – kein Annehmen, kein Mikrofon. Sichttest 15:13/15:56:
  Folgeaktion 0,12 s nach Ablehnen, Apples Fenster blieb versteckt.

### G33 – Ungelesen-Zahlen: Zahl, nicht Inhalt (neu, 2026-10-22, 0.9.0)
- **Quelle:** Dock-Abzeichen (G28 erweitert). Abzeichen-Texte setzt jede App selbst (`NSDockTile.badgeLabel`,
  beliebig) → **unvertraut**: nur ASCII-Ziffern zählen (höchstens 9999), jedes andere Abzeichen = 1, Text verlässt das
  Hilfsprogramm nie (`NotifyWire.badgeCount`, getestet).
- **Weg:** `{"v":1,"badges":[{"bundle","count"}]}`, Schema streng (ganze Zahl 1…9999, kein Wahrheitswert, keine
  Doppelten, ≤ 100, keine Zusatzschlüssel). Filter im Hilfsprogramm **und** in Gnotchi (nur ausgewählte Apps – Review
  22.10.: sonst könnte ein falsches Hilfsprogramm per Klick beliebige installierte Apps öffnen lassen).
- **Klick** öffnet die installierte App mit genau dieser Kennung über LaunchServices – wie ein Klick aufs Dock-Symbol.
- **Nie gespeichert, nie protokolliert** (Protokoll nur „Ungelesen: n App(s)“).

### G31 – Wetter: zwei feste Adressen, nur der gewählte Ort geht raus (neu, 2026-10-22, 0.7.0)
- **Ziele:** nur `https://api.open-meteo.com/v1/forecast` und `https://geocoding-api.open-meteo.com/v1/search`,
  gebaut mit `URLComponents`; Nutzereingabe nur als Query-Wert `name` (bereinigt, ≤ 100 Zeichen), Koordinaten nur
  als Zahlen. Keine Weiterleitungen (Delegate gibt `nil`), Host der Antwort muss der angefragte sein. Test
  `testSearchURLOnlyQueryValueEncodedAndCapped`: „…?x=1&host=evil.example“ bleibt Wert, Host unverändert.
- **Sitzung:** `ephemeral`, keine Cookies, kein Cache, 10 s/15 s Zeitlimit, User-Agent „Gnotchi/<Version>“, kein
  Schlüssel, keine Kennung.
- **Antwort = Fremddaten:** Status 200, ≤ 64 KB **beim Lesen** abgebrochen, Schema streng (Zahlen endlich und im
  Bereich, Arrays gleich lang ≤ 200, Zeiten lesbar – auch Sonnenauf-/-untergang, Fund im Test 22.10.; unbekannter
  WMO-Code → verworfen). Ortsnamen bereinigt wie G21, ≤ 60 Zeichen, `Text(verbatim:)`.
- **Datensparsamkeit:** nur der in den Einstellungen gewählte Ort, Koordinaten auf 2 Stellen gerundet; keine
  Standort-Berechtigung. Ortssuche nur auf Klick. Open-Meteo protokolliert IP und Koordinaten bis 90 Tage
  (Bedingungen, 22.10.) – Hinweis in Einstellungen, Hilfe, README.
- **Gespeichert:** Ort (Name, Region, Land, gerundete Koordinaten), Einheit; beim Lesen geprüft
  (`Preferences.validPlace`). Vorhersage nur im Arbeitsspeicher. Protokoll: „Wetter aktualisiert“ /
  „Wetter-Fehler (status(n)|network|invalid|…)“ – kein Ort, keine Werte.
- **Last/Lizenz:** ≤ 1 Abruf je 5 Min, normal 30 Min (Bedingung < 10 000/Tag); nicht-kommerziell (Gnotchi kostenlos,
  quelloffen); Quellenangabe CC BY 4.0 in der Insel, Hilfe, README, `THIRD-PARTY-LICENSES.md`.
- **Berechtigungen:** keine neue (keine Sandbox). **Gemessen 22.10.:** Parser gegen echte Antworten (°C, °F,
  Ortssuche mit 5 Treffern, kein Treffer = Schlüssel `results` fehlt); Testkopie „Wetter aktualisiert“ Sekunden
  nach dem Start, danach keine offene Verbindung.

### G32 – Dateiablage: Verweise, nichts ausführen, ZIP im Prozess (neu, 2026-10-22, 0.8.0)
- **Ziehen erkennen ohne Beobachter (G1 bleibt):** alle 0,1 s `NSEvent.pressedMouseButtons` und Zähler/Typen der
  Zieh-Zwischenablage, Inhalte erst beim Loslassen auf der Insel. Gemessen 22.10. (`tools/drag-probe.swift`): drei
  Finder-Ziehvorgänge → Zähler +1 ~200 ms nach dem Drücken, Typ `public.file-url`; ~40 Klicks → unverändert.
- **Nur Datei-URLs**, gespeichert als Lesezeichen in `ablage.json` (Ordner 0700, Datei 0600, ≤ 50, Schema beim Lesen).
  Nichts wird geöffnet/ausgeführt (kein `NSWorkspace.open`), Entfernen/Leeren löscht nie eine Datei. Rausziehen über
  eine AppKit-Ziehquelle, die nur die URL übergibt; „angekommen“ (Operation ≠ keine) → aus der Ablage.
- **ZIP ohne Kindprozess (G3 bleibt):** libarchive (SDK `libarchive.tbd`, `-larchive`, eigene Deklarationen), nur
  relative Pfade, Links übersprungen und beim Öffnen per `O_NOFOLLOW` abgelehnt (Review 22.10.), ≤ 10 000 Dateien /
  4 GB, Ziel `~/Downloads`, nie überschreiben, halbes ZIP wird gelöscht, Quarantäne-Merkmal übernommen. AES-256 mit
  Passwort (≥ 8 Zeichen, doppelt); Passwort nur im Speicher, nie Argument/Protokoll/Datei. Gemessen 22.10.: richtiges
  Passwort entpackt, falsches nicht; macOS `ditto`/`unzip` öffnen AES-ZIPs nicht (Hinweis im Dialog).
- **Protokoll:** nur Zahlen. **Berechtigungen:** keine neue.
- **Restrisiko (hingenommen):** Eine App kann beim Ziehen eine präparierte Datei (z. B. `.app`) anbieten – sie liegt
  dann als Verweis in der Ablage und wird nur weitergereicht, nie gestartet.
- **Ergänzung 0.9.1 (23.10., specs/2026-10-23-gnotchi-0.9.1-fotos-ablage.md): Dateiversprechen → eigene Kopie.**
  Gemessen 23.10.: Fotos bietet beim Ziehen Versprechen + `public.file-url`, der Verweis zeigt aber auf eine Vorschau
  in der Mediathek (`resources/derivatives/…`); Gnotchi verwarf sie still („0 abgelegt“). Jetzt: Element mit
  Versprechen → `NSFilePromiseReceiver` schreibt nach `Ablage-Kopien/<UUID>/` (je Versprechen frischer Ordner 0700 über
  `prepareDirectory`), angenommen nur, wenn das Ergebnis **direkt** in diesem Ordner liegt, kein Link ist und uns
  gehört. Höchstens so viele Versprechen wie Plätze frei, Zeitlimit 120 s. **Löschen** nur UUID-Ordner direkt im
  Kopien-Ordner, auf die kein Eintrag mehr zeigt (Prüfung zum Löschzeitpunkt am aufgelösten Lesezeichen → eine
  rausgeschobene Kopie liegt draußen und bleibt); beim Start und nach Entfernen/Leeren. Verweise (Finder) unverändert:
  nie gelöscht. Keine neue Berechtigung, Protokoll nur Zahlen. Größe ungedeckelt (eigene App des Nutzers, Videos) –
  hingenommen. Sichttest 23.10.: Foto → „1 abgelegt“ (Original 5 MB statt Vorschau), Entfernen → „1 Kopien gelöscht“,
  Ordner leer; erster Lauf stürzte ab (Rückruf erbte die Hauptthread-Bindung, Swift-6-Laufzeitprüfung) → Rückruf
  außerhalb gebaut, Test vom Hintergrund aus.
  **Review 0.9.1 (`rafter-code-review`, 23.10.):** kein Weg gefunden, außerhalb von `Ablage-Kopien/` oder die Datei
  hinter einem Verweis zu löschen. Behoben: (1, mittel) Rausziehen löschte die Kopie sofort, auch wenn die Ziel-App
  (Browser-Upload, Mail) sie erst später liest → Eintrag weg, Kopie erst beim nächsten Start; (2) Aufräumen nur, wenn
  Gnotchi- und Kopien-Ordner echte eigene Ordner sind (`lstat`, kein Link); (3) `ablage.json` unvollständig gelesen →
  nichts aufräumen; (5) Aufräumen beim Start auch bei ausgeschalteter Ablage. Gegenprobe: ohne (2)/(3) zwei Tests rot.
  Hingenommen: (4) schreibt eine App nach dem 120-s-Zeitlimit noch, liegt die Datei bis zum nächsten Aufräumen.
  `rafter run` Scan `b3d950a6` auf `fa2ebce`: keine Befunde.
- **Ergänzung 0.9.2 (23.10.): alte Dateiversprechen (Outlook, Gmail in Chromium/Helium).** Gemessen
  (`tools/drag-types.swift`): beide bieten nur `promised-file-url` + `promised-file-content-type`, ohne
  `public.file-url` und ohne `NSFilePromiseItemMetaData` → Ablage ging nicht auf. Mit SwiftUI-`onDrop` +
  `NSFilePromiseReceiver` warf AppKit bei Chromium `NSInternalInconsistencyException` (`NSFilePromiseReceiver.m:351`),
  macOS brach den Ziehvorgang ab, danach blieb das Ablagefeld offen. Jetzt: Erkennung zählt Versprechen-Typen mit;
  Ablagefläche ist eine AppKit-Ansicht (`registerForDraggedTypes`), damit `NSDraggingInfo` da ist. Versprechen ohne
  Metadaten → `namesOfPromisedFilesDropped(atDestination:)` in einen frischen UUID-Ordner (0700); angenommen nur, was
  danach als sichtbare Datei direkt darin liegt, kein Link ist und uns gehört (`arrivedCopies` → `isValidCopy`),
  Abfrage alle 250 ms bis 120 s. Löschen/Aufräumen unverändert (nur UUID-Ordner im Kopien-Ordner). Eine
  Download-Datei, die Chromium noch füllt, gilt schon als da – hingenommen (wird erst beim Rausziehen gelesen).
  Gemessen: Outlook ✓, Gmail 4/4 ✓ (ein früherer Versuch nannte 0 Dateien, Ursache offen → jetzt sofort „Nicht
  abgelegt“), Fotos ✓, Feld schließt jedes Mal. Messpunkt: „Ziehen an/aus“ mit Tastenzustand AppKit/System (nur
  Zahlen). Ein Carbon-Notweg (`PasteboardSetPasteLocation`) wurde gebaut, griff in keinem Versuch und ist wieder raus.
  **Review 0.9.2 (`rafter-code-review`, 23.10.):** kein Weg, außerhalb von `Ablage-Kopien/` zu löschen oder zu
  schreiben (Namen der App werden nie zu Pfaden). Behoben: (1, mittel) Flut – höchstens so viele Kopien wie Plätze
  frei, > 2 × 50 Einträge im Ordner → Abbruch; (2) Überzähliges sofort gelöscht statt unsichtbar liegen zu lassen;
  (3) eigene Kopie nach dem Lesezeichen erneut geprüft (Tausch gegen Link zwischen Prüfung und Lesezeichen → nicht
  abgelegt; Gegenprobe ohne Prüfung: Test rot); (6) Ablage inzwischen aus → nichts mehr ablegen. Hingenommen:
  (4) eine ObjC-Ausnahme aus `namesOfPromisedFilesDropped` würde Gnotchi beenden (in 5 Messungen nie geworfen);
  (5) der Aufruf fragt die liefernde App synchron – so ist Apples Schnittstelle. Sichttest nach den Fixes: Gmail ✓,
  Fotos ✓ (Gmail damit 5/5). `rafter run` Scan `8288d9ea` auf `84fd1c9`: keine Befunde.
- **Ergänzung 0.18 (28.10.): „Alle ziehen“ und „Zurückholen“.** Die Ziehquelle übergibt jetzt alle aufgelösten
  Lesezeichen in einer Sitzung, weiter nur Datei-URLs, nur `.copy` nach außen. „Angekommen“ nimmt die mitgezogenen
  Einträge heraus und merkt sie sich **nur im Speicher**; „Zurückholen“ legt genau diese `Item`s unverändert zurück
  (kein neues Lesezeichen, keine neue Datei), höchstens 50, Doppelte ausgeschlossen. Eine zurückgeholte eigene Kopie
  (Ablage-Kopien) wird aus der Merkliste „beim nächsten Start löschen“ genommen und gilt wieder als benutzt; nach einem
  Neustart ist sie schon gelöscht, das Zurückholen gibt es dann nicht mehr (Merkliste nur im Speicher). Anlass: der
  Finder meldet bei gleichnamiger Datei am Ziel „kopiert“ und legt nichts an (gemessen 23.10. und 28.10.).
  **G10:** Ein Hinweis ist nur dann anklickbar (`ignoresMouseEvents = false`), wenn er einen Knopf trägt, und nur
  für 6 s; Überfahren klappt aus dem Hinweis nichts auf (`hover` nur aus klein/breit). Alle übrigen Hinweise lassen
  Klicks weiter durch. Protokoll unverändert (nur Zahlen), keine neue Berechtigung.

### G34 – Claude-Hook-Weg: nur Status und gekürzter Text, beidseitig geprüft (neu, 2026-10-22, 0.9.0)
- **Hook-Programm „Gnotchi Claude“** (`dev.mwlr.gnotchi.claude`, `Contents/Helpers/`, Developer ID, keine
  Berechtigungen) wird von Claude Code je Ereignis gestartet (`async: true`), liest stdin (≤ 4 MB), prüft Gnotchi über
  das Audit-Token **bevor** es sendet (Claudes Antwort kann Vault-Inhalte enthalten), endet. Gnotchi prüft den
  Absender genauso (`claude.sock`). Gibt **nie** etwas auf stdout aus → nie eine Entscheidung an Claude Code.
- **Datensparsam:** Sitzungs-Kennung, Ereignis, Projektname (letzter Pfadteil), App-Kennung + PID, Werkzeugname,
  Kurzfassung (Bash-Befehl ≤ 120 Zeichen, sonst nur Dateiname), Antwort ≤ 300 Zeichen. Nie `transcript_path`, Prompt,
  Dateiinhalte (`ClaudeWire`, getestet). Protokoll nur Ereignis-Art, App-Kennung, Zahl der Sitzungen.
- **Klick** holt nur das laufende Programm mit genau dieser PID **und** Kennung über LaunchServices nach vorn
  (`activate()` ignoriert macOS, wenn Gnotchi nicht vorn ist – Sichttest 22.10.).
- **Hingenommen:** Der Socket nimmt eine Verbindung zur Zeit; gleichzeitige Ereignisse mehrerer Sitzungen können
  selten eines verlieren, der 30-Minuten-Ablauf räumt auf.

### G35 – `~/.claude/settings.json`: nur eigene Einträge, byte-genau oder gar nicht (neu, 2026-10-22, 0.9.0)
- Reihenfolgetreuer Leser/Schreiber (Format `json.dumps(indent=2, ensure_ascii=False)`); geschrieben wird nur, wenn
  Lesen + Zurückschreiben das Original **byte-gleich** ergibt (Gegenprobe ohne diese Sperre → Test rot). Gemessen an
  Michaels Datei 22.10.: Rundlauf byte-gleich, Eintragen + Entfernen = Original, zweite Implementierung (Python)
  bestätigt seine 20 Hooks unverändert.
- Nur Einträge mit `Gnotchi Claude.app` im Befehl; Pfad in `'…'`, ein `'` im Pfad wird verweigert.
- Sicherung `settings.json.gnotchi-backup` (0600), dann temporäre Datei **mit den Zielrechten** + `rename` (Review:
  `.atomic` legte sie kurz mit Standardrechten an); unmittelbar davor erneut gelesen – geändert → nichts schreiben
  (Review: sonst ginge eine gleichzeitige Änderung von Claude Code verloren). Link, > 1 MB, kein JSON → nichts.
- Schalter aus entfernt die Einträge; Start mit „aus“ entfernt übrig gebliebene (gemessen 22.10.: 5 → 0, Datei wieder
  byte-gleich). Beenden von Gnotchi lässt sie stehen (Hook endet dann still).
- **Prüfung 0.9.0 (22.10.):** `rafter-code-review` beider Stufen (Rest Mitteilungen: 3 Funde, Code & KI: 2 Funde,
  alle behoben); `rafter run` Scan `86131b95` auf `b35371d`: keine Befunde.

### G36 – Bildschirmfotos automatisch in die Ablage: Spotlight-Merkmal, nur Verweis (neu, 2026-10-23, 0.10.0)
- Spezifikation + Messungen: `specs/2026-10-23-gnotchi-0.10.0-bildschirmfotos.md`. Schalter **ab Werk aus**, nur bei
  eingeschalteter Ablage.
- **Erkennung:** `NSMetadataQuery` (Benutzerordner + iCloud Drive ausdrücklich – für Apps deckt der
  Benutzerordner-Bereich iCloud nicht ab, gemessen; keine externen Laufwerke) auf `kMDItemIsScreenCapture == 1`, nur
  Dateien erstellt ab dem Einschalten. Das Merkmal setzen macOS und CleanShot – aber jeder Prozess des Nutzers kann es
  setzen, also gilt ein Treffer als **fremde Datei**: Filter (reguläre Datei, kein Link, `UTType.image`, im
  Benutzerordner, nicht Papierkorb, nicht Gnotchis Kopien-Ordner, nicht App-intern unter `~/Library/` außer iCloud;
  Kopie eines schon übernommenen Fotos = gleicher Erstellzeitpunkt + Größe → nicht erneut), dann `ShelfStore.add` wie beim Ziehen (G32: nur
  Verweis, nie öffnen/ausführen). Gelesen werden nur Metadaten und Dateieigenschaften, **kein Bildinhalt**.
- **Mengen:** ≤ 10 pro Spotlight-Meldung, Ablage ≤ 50; jedes Foto pro Sitzung nur einmal. Voll → Meldung, nicht still.
- **Freigabe:** keine neue Berechtigung im Bundle. Spotlight verschweigt Treffer in TCC-geschützten Ordnern (Schreibtisch)
  ohne Freigabe (gemessen). Beim Einschalten einmal die Namensliste des macOS-Bildschirmfoto-Ordners lesen (verworfen)
  löst die macOS-Rückfrage aus – **im Hintergrund**, auf dem Hauptthread fror Gnotchi bis zur Antwort ein (gemessen).
- **Protokoll:** nur Zahlen, nie Namen/Pfade (Bildschirmfotos zeigen oft Privates). **Netz:** keins.
- **Restrisiko (hingenommen):** Ein Prozess legt eine präparierte Datei mit dem Merkmal ab → sie liegt als Verweis in der
  Ablage und wird nur auf Michaels Ziehen weitergereicht, wie eine hineingezogene (G32).
- **Prüfung 0.10.0 (23.10.):** `rafter-secure-design` vor dem Code (Spezifikation), `rafter-code-review` des Diffs
  ohne Befund; `rafter run` Scan `73d18132` auf `c90a8fe`: keine Befunde. Sichttest mit echten CleanShot-Fotos
  (iCloud) und Schreibtisch, Rausziehen kopiert (Ziel meldet 1, Original bleibt).

- **0.16.0 (27.10.): Bildschirmfotos laufen ab.** `ablage.json` speichert je automatisch abgelegtem Foto den Zeitpunkt
  (`shot`); beim Lesen nur eine endliche Zahl nach 2020 (`ShelfStore.shotDate`), sonst nil = läuft nie ab. Nach der
  gewählten Zeit (5/15/30/60 Min., ab Werk 30, 0 = nie) fällt **nur der Verweis** weg (G32: die Datei wird nie gelöscht);
  Prüfung beim Start und alle 30 s. Selbst abgelegte Einträge haben keinen Zeitpunkt. Protokoll nur die Zahl.
  Spezifikation `specs/2026-10-27-gnotchi-0.16.0-ruhige-insel.md`. Ebenda: ruhige Insel (nur Optik) und Messpunkt
  `FocusProbe` (liest nur die Meldung „App wurde aktiv“ von macOS, protokolliert nur ja/nein für Gnotchi/Hilfsprogramm,
  keine App-Namen, speichert nichts).
  **Prüfung 0.16.0 (27.10.):** `rafter run` Scan `7f1889a2` auf `4a06235`: keine Befunde. ZIP Build 154: notarisiert
  (`spctl`: Notarized Developer ID), Berechtigungs-Positivliste von `release.sh` bestanden. Sichttest am Mac mini
  (Ablauf in der echten App, Fokus mit `tools/app-activations`).

### G37 – Zwischenablage mitlesen: ab Werk aus, nur bei Änderung, feste Typenliste (neu, 2026-10-24, 0.11.0)
- Spezifikation: `specs/2026-10-24-gnotchi-0.11.0-zwischenablage.md`. Schalter im Reiter „Zwischenablage“, **ab Werk
  aus**. Aus → `NSPasteboard.general` wird **nie** gelesen, auch nicht `types` (Abnahme per Mess-Fassung).
- **Takt:** alle 0,5 s nur `changeCount` vergleichen; Inhalt erst bei Änderung lesen. Pausenschalter (30 Min.) und
  Ausschlussliste wirken **vor** dem Lesen. Ob macOS 27 dabei nachfragt und ob die `detect…`-Methoden ohne Nachfrage
  reichen, wird in der App gemessen, nicht angenommen (Regel 6 D).
- **Nie aufnehmen (fest, nicht abschaltbar):** Einträge mit `org.nspasteboard.ConcealedType`, `…TransientType`,
  `…AutoGeneratedType`; Gnotchis eigene Tresor-Kopien (G39) fallen darunter. **Ab 0.61.1 zusätzlich nach Quell-App**
  (`ClipboardCapture.confidentialSources`): `com.apple.Passwords`, `com.apple.Passwords.MenuBarExtra`,
  `com.apple.keychainaccess`. Gemessen 18.12.2026, macOS 27.3: Passwörter legt beim Kopieren nur
  `public.utf8-plain-text` ab, ohne Markierung – Passwörter landeten bis 0.61.0 im Verlauf (Handtest Michael).
- **Feste Typenliste**, alles andere wird verworfen: `public.utf8-plain-text`, `public.rtf`, `public.html`,
  `public.url`, `public.file-url` (nur Verweis, Datei wird nicht geöffnet, wie G32), `public.png`, `public.tiff`,
  `public.jpeg`, `public.heic`. Nicht übernommen: Browser-interne Typen (`org.chromium.*`, WebKit-Sonderdaten),
  `com.apple.webarchive`, SVG/PDF (aktiver Inhalt bzw. Parser-Fläche).
- **Grenzen:** Text ≤ 1 MB, alle Formate eines Eintrags zusammen ≤ 20 MB, Bild ≤ 20 MB; darüber nicht aufnehmen und
  im Protokoll nur „zu groß“. Verlauf ≤ 1 000 unangeheftete Einträge, ≤ 30 Tage, Abräumen beim Start und stündlich.
- **Quell-App** = vorderste App im Moment der Änderung (die Zwischenablage nennt keine Quelle). Restrisiko: Kopie und
  App-Wechsel innerhalb von 0,5 s → falsche Zuordnung, ein Eintrag aus einer ausgeschlossenen App kann durchrutschen.
  Hingenommen. Die frühere Annahme „vertrauliche Apps setzen ohnehin die Concealed-Markierung“ war für Apples
  Passwörter falsch (18.12.2026); dasselbe Restrisiko gilt jetzt für die Quell-App-Liste oben.
- **Protokoll:** nur Art + Größenklasse + Grund („vertraulich“, „ausgeschlossen“, „zu groß“), **nie** Inhalt, Titel,
  Quell-App oder URL.
- **Restrisiko (hingenommen, `rafter-code-review` 24.10.):** `NSPasteboard` nennt die Größe eines Formats erst nach dem
  Lesen. Eine sehr große Kopie (z. B. 1 GB) wird deshalb einmal in den Speicher gelesen und dann verworfen – nichts
  gespeichert, nur eine Speicherspitze. Gelesen werden nur die Typen der Liste oben.
- **Nicht beteiligt:** Mitteilungs-Hilfsprogramm (G28), Claude-Hook (G34), Kalli-Socket (G26) und Perl-Adapter
  bekommen keinen Weg zum Verlauf; kein neuer Socket, kein Netz.

### G38 – Verlauf speichern: eigene Verschlüsselung, Schlüssel nur für Gnotchi (neu, 2026-10-24, 0.11.0)
- **Warum Verschlüsselung in der App, obwohl FileVault läuft:** (a) Jeder Prozess des Nutzers – auch Gnotchis eigener
  Perl-Kindprozess mit Fremdcode (G2) – kann `~/Library/Application Support/Gnotchi/` lesen; den Schlüssel bekommt er
  nicht. (b) Time-Machine-Sicherungen enthalten nur Chiffrat. (c) Der spätere CloudKit-Abgleich (eigener Eintrag)
  liegt bei Apple, einer anderen Vertrauensgrenze.
- **Verfahren:** CryptoKit `AES.GCM`, 256-Bit-Schlüssel, zufällige Nonce je Feld, Datensatz-ID als zusätzliche
  authentifizierte Daten (vertauschte Chiffrate fallen auf). Verschlüsselt: Inhalt aller Formate, reiner Text, Titel,
  Bilddaten. Klar: Zeitstempel, Art, Bundle-ID der Quell-App, Sammlungs-Zugehörigkeit, Sortierung.
- **Schlüssel:** im **Schutzklassen-Schlüsselbund** (`kSecUseDataProtectionKeychain`), `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`
  in 0.11.0 (Abgleich-Version: synchronisierbar, eigener Eintrag). Der Schutzklassen-Schlüsselbund verlangt
  Berechtigungen, die ein **Provisioning-Profil** freigibt (Apple TN3137/TN3125) → **Gnotchi bekommt ab 0.11.0 ein
  eingebettetes Developer-ID-Profil**, Verfahren wie TippAI (`release.sh` prüft Profil + Berechtigungen). Damit kommt
  kein anderer Prozess an den Schlüssel, auch nicht das Mitteilungs-Hilfsprogramm (eigene Kennung).
- **Speicher:** SwiftData-Datei + Bilder als einzelne Chiffrat-Dateien unter zufälligem Namen (UUID), Ordner `0700`.
  CloudKit-tauglich: alles optional/mit Standard, kein `.unique`.
- **Löschen:** „Verlauf löschen“ entfernt Datensätze + Bilddateien. „Zwischenablage zurücksetzen“ löscht zusätzlich
  den Schlüssel → auch Sicherungen und freie SQLite-Seiten sind danach unlesbar. Schalter aus → Verlauf bleibt
  (verschlüsselt), Hinweis mit Knopf „auch löschen“.
- **Suche:** Inhalte nur im Speicher entschlüsselt, solange Gnotchi läuft; nie ein Klartext-Index auf der Platte.
- **Restrisiko (hingenommen):** Wer Code **in** Gnotchi ausführt (kompromittiertes Update, eingeschleuste Bibliothek),
  liest den Verlauf. Schutz dagegen sind die bestehenden Grenzen: Sparkle mit EdDSA, Hardened Runtime, Notarisierung,
  G2 für den Adapter.

### G39 – Tresor: an Touch ID gebunden, nie sichtbar ohne Freigabe (neu, 2026-10-24, 0.11.0)
- **Eigener Tresor-Schlüssel** im Schutzklassen-Schlüsselbund mit `SecAccessControl(.userPresence)` (Touch ID, sonst
  Mac-Passwort; Mac mini ohne Touch ID → Passwort). Die Sperre ist damit **kryptografisch**, nicht nur ein Dialog
  vor der Anzeige. `LAContext.touchIDAuthenticationAllowableReuseDuration = 300` (5 Min.); Ruhezustand,
  Bildschirmsperre oder Benutzerwechsel beenden die 5 Min. sofort (`LAContext` verwerfen).
- **Nie sichtbar ohne Freigabe:** Titel + `••••`; nie in der Notch, nie im Verlauf, nie im Suchindex (Suche nur
  Titel), **nicht ziehbar** aus der Seitenansicht, keine Vorschau.
- **Kopieren:** Inhalt + `org.nspasteboard.ConcealedType` → Gnotchis eigener Verlauf (G37) und andere Manager
  übernehmen ihn nicht. **60 s** später leeren – nur wenn `changeCount` noch der eigene ist (sonst hat Michael
  inzwischen etwas anderes kopiert, das bleibt). Beendet sich Gnotchi vorher, wird beim Beenden geleert (gleiche
  Bedingung).
- **Titel Pflicht.** Vorschläge beim Import nur aus einem festen Präfix-Katalog (`sk-ant-` → „Anthropic“ …),
  berechnet im Speicher; Wert und Präfix erscheinen nie in Protokoll, Fehlertext oder Absturzbericht.
- **Restrisiko (hingenommen):** In den 60 s kann jede App des Nutzers die Zwischenablage lesen (das gilt für jedes
  Einfügen); ein Manager, der die Concealed-Markierung ignoriert, speichert den Wert.

### G40 – Anzeige und Rausgabe: nichts rendern, nichts laden (neu, 2026-10-24, 0.11.0)
- Zwischenablage-Inhalte sind **Fremddaten** (jede App und jede Website kann sie setzen).
- **Vorschau:** Text nur als reiner Text (gekürzt). HTML/RTF werden **nie** geparst oder angezeigt – kein
  `NSAttributedString(html:)` (lädt über WebKit entfernte Inhalte), kein Web-View. Sie werden nur unverändert in die
  Zwischenablage zurückgeschrieben. Bilder: Vorschaubild per `CGImageSourceCreateThumbnailAtIndex` mit
  Höchstgröße, im Hintergrund; nur die Typen aus G37. Links: keine Vorschau aus dem Netz.
  **Korrektur 0.17.1 (27.10., gemessen):** „im Hintergrund“ stimmte bis dahin nicht – das Verkleinern lief beim
  Öffnen auf dem Hauptthread, für alle Karten auf einmal (Strg+< wartete deshalb sekundenlang). Jetzt verkleinert
  `ClipThumbnails.prewarm` nach dem Start und je neuem Bild in einer Hintergrund-Aufgabe; Eingabe sind nur die schon
  entschlüsselten gespeicherten Bilddaten (nie Tresor, nie die Datei), Ergebnis nur im Speicher (`NSCache`). Listen
  sind lazy. Protokoll nur Anzahl und Dauer (G8). **Prüfung 0.17.1:** `rafter run` Scan `01a729ec` ohne Befund,
  ZIP Build 160 notarisiert, Berechtigungen unverändert. Sichttest Michael ✓ („Viel schneller“).
- **Seitenansicht und Notch-Liste:** `sharingType = .none` → in Bildschirmfreigabe/-aufnahme (Teams, Zoom) nicht
  sichtbar. (Messung über Bedienungshilfen bleibt möglich.)
- **Rausziehen:** schreibt die gespeicherten Formate ins Zieh-Pasteboard; Datei-Verweise nur, wenn die Datei noch
  existiert (wie G32). Tresor: nie (G39).
- **„Als reiner Text“** schreibt nur `public.utf8-plain-text`.
- **Ergänzt 0.14.0 (Kartenbild, Herunterklappen):** Oberflächen-Check (`rafter-secure-design`): keine neue Fläche –
  kein Netz, keine Berechtigung, kein Prozess, keine Datenhaltung. Links: Domain/Pfad nur aus dem Text
  (`URL.host()`), nichts geladen. Farbcode: Fremdtext ≤ 64 Zeichen, verankerte einfache Muster (`ColorCode`,
  getestet). Datei-Karte: `NSWorkspace.icon(forFile:)` nur, wenn die Datei existiert (wie G32). Das Herunterklappen
  ist dasselbe `KeyPanel` (`sharingType = .none`), Tresor/Geheimnis bleiben verdeckt, Ziehen bei Geheimnissen nur
  prozessintern (G43), Stern/Papierkorb rufen dieselben Speicherfunktionen wie das Kontextmenü.
  **Prüfung 0.14.0 (26.10.):** `rafter secrets .` ohne Fund, `rafter run` Scan `ecabf0ba` auf `b50d5d4`: keine
  Befunde. ZIP Build 145: notarisiert, Profil eingebettet, Hilfsprogramm ohne Berechtigungen, Testhilfen
  (`attachForRendering`, `debugSecretSeconds`) nicht im Release-Programm. Sichttest Mac mini (Pille) ✓; an der
  MacBook-Notch noch nicht live angesehen.
- **Ergänzt 0.15.1 (Bild bei Datei-Einträgen):** Oberflächen-Check: keine neue Fläche. Datei-Einträge zeigen das
  **mitgespeicherte** Bildformat (G37-Typen, derselbe `CGImageSourceCreateThumbnailAtIndex`-Weg mit Höchstgröße);
  die verwiesene Datei wird **nicht** gelesen, kein neuer Dateizugriff, kein Netz. Prüfung nur nach Art
  (`.image`/`.file`) – Text mit Bild bleibt Text. Sichttest MacBook-Notch 26.10. ✓ (auch 0.14/0.15 dort jetzt gesehen).
  **Prüfung 0.15.1 (26.10.):** `rafter run` Scan `2bec242f` auf `d8f5feb`: keine Befunde. ZIP Build 151: notarisiert,
  Berechtigungen nur `automation.apple-events`, `device.camera`, `keychain-access-groups`.

### G41 – PastePal-Import: strikt, begrenzt, danach Papierkorb (neu, 2026-10-24, 0.11.0)
- Datei nur über `NSOpenPanel` (Michaels Auswahl), nie automatisch gesucht. Größe ≤ 50 MB vor dem Lesen.
- `JSONDecoder` in feste `Codable`-Typen (Ordner, Einträge); unbekannte Felder ignoriert, fehlende Pflichtfelder →
  Eintrag übersprungen und gezählt. Grenzen: ≤ 10 000 Einträge, Text ≤ 1 MB, Name ≤ 100 Zeichen. Farben und
  Symbole nur über eine feste Zuordnungstabelle, Unbekanntes → Standard.
- Vor dem Schreiben eine **Vorschau mit Zahlen** (Sammlungen, Einträge je Sammlung), je Sammlung „normal“ oder
  „Tresor“ wählbar; Tresor-Werte erscheinen dabei nie. Alles oder nichts: Fehler → nichts übernommen.
- Nach erfolgreichem Import **Exportdatei in den Papierkorb** (`NSWorkspace.recycle`) mit Meldung „Datei liegt im
  Papierkorb – Papierkorb leeren, sie enthält Klartext“.
- Protokoll: nur Zahlen.
- **Prüfung 0.11.0 (24.10.):** `rafter-secure-design` vor dem Code (Spezifikation), `rafter-code-review` des Diffs
  (ein Restrisiko, G37 eingetragen), `rafter secrets .` ohne Fund; `rafter run` Scan `998d43dc` auf `c80fea2`: keine
  Befunde. Ausgeliefertes ZIP (Build 133) geprüft: App nur Apple Events, Kamera und `keychain-access-groups` =
  `LTKJ6Z2VYB.dev.mwlr.gnotchi`, Profil eingebettet; Hilfsprogramm ohne Berechtigungen. Sichttest mit Michael
  (Spec, Abschnitt „Sichttest 24.10.“).
- **Prüfung 0.11.1 (24.10.):** nur Layout-Fix im Band (keine neue Sicherheitsfläche); `rafter run` Scan `a95aba02`:
  keine Befunde. ZIP Build 136 am Artefakt geprüft (gleiche Berechtigungen, Profil eingebettet).

### G42 – Einfügen: nur ⌘V, nur nach Doppelklick/↵, über das Hilfsprogramm (neu, 2026-10-26, 0.12.0)
- **Anlass:** Michael, 26.10.: Doppelklick in der Seitenansicht soll sofort einfügen, „ohne Umweg über ⌘V“. Das
  hebt die Entscheidung vom 24.10. („nur kopieren“) auf. Michaels Wahl: Weg über „Gnotchi Mitteilungen“ (hat die
  Freigabe schon), **nicht** Gnotchi selbst freigeben (G1 bleibt) und **kein** zweites Hilfsprogramm.
- **Datenfluss:** Doppelklick/↵/⌘1–9 in der Seitenansicht → Gnotchi legt den Eintrag in die Zwischenablage (wie
  bisher, Tresor mit Touch ID, G39) → Seitenansicht schließt → Gnotchi schickt `{"v":1,"paste":true}` über
  `notify.sock` (G29) → Hilfsprogramm drückt einmal ⌘V an die vordere App.
- **Befehl ohne Inhalt:** Der Befehl trägt **nichts** außer „einfügen“ – keinen Text, keine Taste, kein Ziel. Das
  Hilfsprogramm kann darüber nur genau ⌘V drücken (Tastencode 9 + ⌘, fest im Code), nichts anderes tippen. Der
  Inhalt geht nur über die Zwischenablage, wie bei Michaels eigenem ⌘V. Schema strikt: genau `v` + `paste` = `true`.
- **Nur echter Klick (wie G30):** Gnotchi schickt `paste` nur aus Doppelklick, ↵ oder ⌘1–9 in der Seitenansicht,
  nie zeitgesteuert, nie aus der Notch-Kachel. Einfacher Klick markiert nur noch.
- **Hilfsprogramm prüft vor dem Drücken:** Freigabe erteilt; vordere App ist **nicht** Gnotchi und nicht das
  Hilfsprogramm; höchstens ein ⌘V je 0,3 s (sonst verworfen). Protokoll: nur „Einfügen“ bzw. Grund fürs Verwerfen,
  nie Inhalt, nie App-Name.
- **Ohne Hilfsprogramm = nur kopieren:** „Mitteilungen“ aus, Hilfsprogramm nicht verbunden oder ohne Freigabe →
  Gnotchi kopiert wie bisher, die Fußzeile sagt „danach ⌘V“. Kein eigener Start des Hilfsprogramms fürs Einfügen.
- **Lint:** `keine_eingaben_im_helfer` bleibt; ausgenommen ist **nur** `GnotchiMitteilungen/PasteKey.swift` (eine
  Funktion, fester Tastencode). Gnotchi selbst bleibt unter `keine_bedienungshilfen` (G1).
- **STRIDE an der neuen Grenze:**
  - *S:* fremder Prozess gibt sich als Gnotchi aus und lässt einfügen → Hilfsprogramm prüft Gnotchi vor dem
    ersten Befehl (G29, unverändert). Der Perl-Adapter (G2) ist `/usr/bin/perl` mit eigener Signatur → abgewiesen.
  - *T:* Befehl manipuliert, um anderes zu tippen → Befehl hat kein Feld dafür; zusätzliche Schlüssel → ungültig.
  - *R:* Protokoll „Einfügen“ mit Zeit, ohne Inhalt (G8).
  - *I:* Einfügen in die falsche App (z. B. Passwort in einen Chat) → Ziel ist die App, die vor dem Öffnen der
    Seitenansicht vorn war (Seitenansicht aktiviert Gnotchi nicht); dasselbe wie Michaels ⌘V. Restrisiko, siehe unten.
  - *D:* Befehlsflut → 0,3-s-Sperre im Hilfsprogramm, Socket ohnehin ≤ 10 Nachrichten/s (G29).
  - *E:* Gnotchi bekommt indirekt „Tippen“ → nur ⌘V, nur mit vorher gesetzter Zwischenablage. **Restrisiko,
    bewusst getragen:** Ein Angreifer mit Code in Gnotchi könnte Text in die Zwischenablage legen und ⌘V auslösen,
    z. B. in ein Terminal. Wer Code in Gnotchi ausführt, hat aber schon Nutzerrechte (Dateien, Startobjekte) –
    der Zugewinn ist klein, und zsh fügt Text ohne Ausführen ein (Bracketed Paste).
- **Restrisiken:** (1) Tastencode 9 ist „V“ auf QWERTZ/QWERTY; bei Dvorak ohne „⌘-QWERTY“ träfe ⌘V eine andere
  Taste – nicht gemessen, bei Bedarf über `UCKeyTranslate`. (2) Steht beim Doppelklick eine andere App vorn als
  erwartet (Mission Control, Touch-ID-Dialog beim Tresor), landet ⌘V dort – gemessen wird es im Sichttest.
- **Zu messen vor dem Release:** ⌘V landet nach dem Schließen der Seitenansicht in der vorherigen App (TextEdit,
  Safari-Adressleiste, Terminal); Tresor nach Touch ID; ohne Mitteilungen → nur Kopieren + Fußzeile.
- **Prüfung (26.10.):** `rafter-code-review` des Diffs ohne Befund – `paste` wird erst nach der Serverprüfung
  verarbeitet (`GnotchiConnection`: `connect` prüft, danach `readIncoming`), Schema strikt (Tests
  `testPasteRejectsAnythingElse`), Protokoll ohne Inhalt. Lint-Gegenprobe: `CGEvent(` in `main.swift` → Regel schlägt
  an. `rafter secrets .` ohne Fund. Sichttest Michael: Doppelklick fügt ein (TextEdit, Terminal ohne Ausführen). **Tresor-Fund behoben:** Der
  Passwort-Dialog nahm der Seitenansicht den Fokus, sie schloss und verwarf ihren Zustand → das Einfügen nach der
  Freigabe ging verloren (Protokoll: kein Befehl beim Hilfsprogramm). Jetzt hängt es an `ClipboardLink`; nachgeprüft
  12:57 (ein Doppelklick, „Einfügen“ im Protokoll). `rafter run` Scan `2eb095c6` auf `1e6dd31`: keine Befunde.
  Ausgeliefertes ZIP (Build 139) geprüft: notarisiert, Profil eingebettet, Hilfsprogramm ohne Berechtigungen.

### G43 – Geheimnisse erkennen: verdeckt, kurz, nie Gespeichertes löschen (neu, 2026-10-26, 0.13.0)
- **Anlass und Entscheidungen:** `specs/2026-10-26-gnotchi-0.13.0-geheimnisse.md` (Michael per `/grill-me`). Lücke:
  Schlüssel aus Terminal, Textdatei oder Web-Konsole tragen kein `ConcealedType` (G37) und lagen offen im
  30-Tage-Verlauf.
- **Einordnung:** Zugangsdaten. Aufbewahrung so kurz wie vertretbar: **5 Minuten nach der letzten Nutzung**
  (Kopieren/Einfügen aus Gnotchi zählt als Nutzung). Für Altbestand und nach dem Wiedereinschalten zählt frühestens
  der Zeitpunkt des Einschaltens (`clipboardSecretsSince`), damit nichts ohne Vorwarnung sofort verschwindet.
- **Erkennung (`SecretDetector`, rein, getestet):** nur feste Muster mit eindeutiger Vorsilbe/Struktur, verankert
  `^…$`, angewandt auf die **ganze** Kopie nach Trimmen von Leerraum. Eingebettete Schlüssel in längerem Text bleiben
  normal (Fehlalarm würde einen bewusst kopierten Text verdecken und löschen). Keine Entropie-Schätzung. Nur reiner
  Text, höchstens 8 KB (PEM-Schlüssel bis RSA-4096 passen). Muster ohne verschachtelte Quantoren (kein ReDoS), Test
  mit langen Eingaben. Ergebnis wird **nicht gespeichert**, sondern aus dem entschlüsselten Inhalt im Arbeitsspeicher
  berechnet: kein neues Datenbankfeld, keine Migration, nichts Zusätzliches für den späteren iCloud-Abgleich.
- **Löschen – Umfang hart begrenzt:** automatisch gelöscht werden **nur** Einträge, die (a) erkannt sind, (b) in
  keiner Sammlung stecken (auch nicht „Angeheftet“), (c) nicht im Tresor liegen, (d) abgelaufen sind. Bewusst
  Gespeichertes wird nie automatisch gelöscht, nur verdeckt und einmal zum Verschieben in den Tresor angeboten.
  Missbrauchsfall: Eine fremde App legt eine passende Zeichenkette in die Zwischenablage → Gnotchi verdeckt diesen
  einen neuen Eintrag und löscht ihn nach 5 Min. Damit lässt sich nichts anderes löschen.
- **Gelöscht heißt:** Datensatz aus SwiftData und aus den Speicher-Caches (`payloads`, `titles`). Restrisiko,
  bewusst getragen: SQLite kann freie Seiten bis zum nächsten Aufräumen behalten. Der Inhalt darin ist mit dem
  Hauptschlüssel AES-GCM-verschlüsselt (G38), also nicht lesbarer als jeder andere gelöschte Eintrag.
- **System-Zwischenablage leeren:** nur, wenn ihr `changeCount` noch derselbe ist wie bei der erkannten bzw. von
  Gnotchi geschriebenen Kopie (gleiches Muster wie beim Tresor, G39). Hat Michael inzwischen etwas anderes kopiert,
  bleibt es. Kopien eines erkannten Geheimnisses aus Gnotchi sind als vertraulich markiert (`ConcealedType`).
- **Anzeige:** Wert nie sichtbar (`••••••`), nur Art + Restzeit. Nicht in den Notch-Kacheln, nicht herausziehbar
  (Ziehen nur prozessintern auf den Tresor-Reiter), Suche nur über die Art. Einfügen ohne Touch ID (Michael: der
  Eintrag lebt 5 Min., dieselbe Person käme per ⌘V ohnehin an die Zwischenablage).
- **Protokoll:** nur Zahlen („2 Geheimnisse abgelaufen“), nie Art, Quell-App oder Inhalt. Die Art verrät, welcher
  Dienst benutzt wird.
- **Schalter:** ab Werk an (speichert nur weniger, gibt nichts preis). Aus → Verhalten wie 0.12.0, Hinweis in den
  Einstellungen.
- **Wird ein gespeichertes Geheimnis wieder lose** (aus Sammlung genommen, Lösen, Sammlung gelöscht), startet die
  Frist neu. Sonst wäre ein seit Wochen gespeicherter Schlüssel nach dem Herausnehmen binnen 5 s weg gewesen
  (Fund beim Review 26.10., Test `testLeavingCollectionRestartsLifetime`, Gegenprobe rot ohne Fix).
- **Gemessen an der App (26.10., Testfassung):** echter Lauf 5 Min. → „1 Geheimnis(se) abgelaufen“ nach 5:03;
  mit Mess-Schalter `debugSecretSeconds` (nur DEBUG) 20 s → Eintrag weg nach 22 s, Zwischenablage 40 → 0 Zeichen.
  Gegenprobe Lösch-Umfang: ohne `isLoose` in `secretExpiry` → `testPruneScopeIsLooseDetectedOnly` rot.
- **Prüfung 0.13.0 (26.10.):** `rafter-secure-design` vor dem Code, Review mit Fund (Frist beim Herausnehmen,
  behoben), `rafter secrets .` ohne Fund, `rafter run` Scan `bc68a6c3` auf `24d6d39`: keine Befunde. Ausgeliefertes
  ZIP (Build 142): notarisiert, Profil eingebettet, Hilfsprogramm ohne Berechtigungen, `debugSecretSeconds` nicht im
  Release-Programm. Sichttest Michael bestanden (inkl. Angebot „Alle in den Tresor“).
- **STRIDE:** *T* Zwischenablage als Fremdeingabe → nur Regex über begrenzte Länge, nichts ausgeführt. *I* Art im
  Protokoll → ausgeschlossen. *D* große Kopie → 8-KB-Grenze vor der Regex. *E* Löschen fremder/gespeicherter Daten
  durch präparierte Kopie → Umfang (a)–(d). *R/S* nicht berührt (keine neue Grenze, kein neuer Prozess).

### G44 – Musik auf dem Schreibtisch (neu, 2026-10-26, 0.15.0)
- **Was:** randloses Fenster auf Schreibtischhöhe (`desktopIconWindow + 1`), Hauptbildschirm, Ecke + Abstand per Ziehen,
  bis zum unteren Bildschirmrand (Dock liegt darüber, wird nie verdeckt), nie unter die Menüleiste. Ab Werk aus, nur mit „Musik in der Notch“. Spec
  `specs/2026-10-26-gnotchi-0.15.0-schreibtisch-vorschau.md`.
- **Oberflächen-Check (`rafter-secure-design`):** keine neue Berechtigung, kein Netz, kein Prozess, keine
  Datenhaltung. Titel/Interpret/Album/Cover sind dieselben Fremddaten wie in der Insel und laufen durch dieselben
  Prüfungen (G4 Strom nicht vertrauenswürdig, G5 ohne Interpretation – `Text(verbatim:)`, G6 Cover begrenzt
  dekodiert). Hörverlauf nie ins Protokoll (G8/G16); Testbild nur mit erfundenen Titeln.
- **Steuerung** nur per Klick auf die Knöpfe (G13), derselbe Weg wie die Insel.
- **Klick aufs Cover:** `NSRunningApplication.runningApplications(withBundleIdentifier:).first?.activate()` – holt
  nur eine **schon laufende** App nach vorne, startet nie etwas. Die Kennung stammt aus dem Medienstrom
  (Fremddaten); ein falscher Wert kann damit höchstens eine laufende App mit dieser Kennung aktivieren.
- **Prüfung 0.15.0 (26.10.):** `rafter secrets .` ohne Fund, `rafter run` Scan `1ce84483` auf `6015fe5`: keine
  Befunde. ZIP Build 148: notarisiert, Profil eingebettet, Hilfsprogramm ohne Berechtigungen, keine Testhilfen im
  Release-Programm. An der App gemessen: Fenster auf Ebene Schreibtisch-Symbole + 1. Sichttest Michael ✓
  (Vorschau, Verschieben bis Dock-Höhe, Knöpfe unten).
- **Ab 0.17.0: Plattenspieler** (Spec `specs/2026-10-27-gnotchi-0.17.0-plattenspieler.md`). Zwei Fenster: Farbverlauf
  auf `desktopWindow + 1` (unter den Schreibtisch-Symbolen, nimmt keine Klicks), Plattenspieler wie die Karte auf
  `desktopIconWindow + 1` (Ebenen gemessen mit `tools/desktop-layers.swift`). Bildschirm per Display-UUID gemerkt
  (`desktopMusicScreen`, nur Anzeige-Kennung, keine Inhalte), fehlt er → Hauptbildschirm. Neue Schalter in
  UserDefaults: `desktopMusicStyle`, `desktopMusicScreen`, `desktopMusicNeon`, `desktopMusicTonearm` (G14: nur
  Schalter). Coverfarben aus dem schon begrenzt dekodierten Cover (G6), nur im Speicher. Start/Stopp-Knopf (ab 0.17.2, vorher Tonarm-Griff) löst nur
  Start/Pause aus, derselbe Weg wie der Knopf (G13). Bilder: KI-Fotos ohne KI-Plakette – ausdrückliche einmalige
  Ausnahme von Michael (27.10.), Rohmaterial und Prompts außerhalb des Repos. Schrift Neonderthaw (SIL OFL 1.1),
  Lizenz in THIRD-PARTY-LICENSES. Keine neue Berechtigung, kein Netz, kein Prozess.
- **Ab 0.17.0: Shuffle** (G7-Regeln): neue **Schreibaktion** per AppleScript (`set shuffling` bzw. `set shuffle enabled
  to not …`), Skript konstant im Code, nur `com.spotify.client`/`com.apple.Music`, nur an laufende Apps, 3-s-Zeitgrenze,
  höchstens ein Befehl, nur auf Klick (G13). Lesen des Stands ohne Klick nur, wenn macOS die Steuerung schon erlaubt hat
  (`AEDeterminePermissionToAutomateTarget(…, askUserIfNeeded: false)` – zeigt nie einen Dialog). Antwort als
  AppleScript-Liste mit genau einem Wahrheitswert, alles andere verworfen (Test). Protokoll nur Bundle-ID und
  Fehlernummer (G8). **Favorit verworfen:** Musik ignoriert `set favorited` bei Apple-Music-Titeln, Spotify `starred`
  nur lesbar; ein späterer Weg über das Hilfsprogramm bekommt eine eigene Prüfung.
- **Prüfung 0.17.0 (27.10.):** `rafter secrets .` ohne Fund, `rafter run` Scan `373eff20` auf dem Release-Commit:
  keine Befunde. ZIP Build 157: notarisiert, App-Berechtigungen unverändert (`automation.apple-events`,
  `device.camera`, `keychain-access-groups`), 11 Plattenspieler-Dateien im Paket. Sichttest Michael ✓ (Plattenspieler,
  Tonarm, Neon, Shuffle in Musik; Shuffle in Spotify noch nicht live geprüft).
- **Prüfung 0.17.2 (27.10.):** Start/Stopp-Knopf statt Tonarm-Griff – gleiche Aktion wie der Knopf (G13), keine neue
  Fläche. `rafter run` Scan `dcf5be75` ohne Befund, ZIP Build 163 notarisiert, Berechtigungen unverändert. Sichttest
  Michael ✓ („passt“).
- **Prüfung 0.17.3 (27.10.):** nur Größenwerte der Hülle und das Fensterlayout – keine Sicherheitsfläche (keine
  Eingabe, kein Netz, keine Datei, keine Berechtigung), daher Oberflächen-Check statt `rafter run` (Kontingent).
  ZIP Build 166 notarisiert, Berechtigungen unverändert.
- **Prüfung 0.17.4 (27.10.):** nur die Maske der Farbtönung am Plattenspieler (`TurntableView.deck`) – keine
  Sicherheitsfläche (keine Eingabe, kein Netz, keine Datei, keine Berechtigung), daher Oberflächen-Check statt
  `rafter run` (Kontingent).
- **Prüfung 0.17.5 (27.10.):** nur Entfernen der Farbtönung am Plattenspieler (`TurntableView.deck`) – keine
  Sicherheitsfläche (keine Eingabe, kein Netz, keine Datei, keine Berechtigung), daher Oberflächen-Check statt
  `rafter run` (Kontingent).
- **Vorschau per Leertaste (Zwischenablage, 0.15.0):** zeigt nur, was schon gespeichert ist; Text als reiner Text
  (`Text(verbatim:)`, kein Markdown/HTML), Bild als Vorschaubild (G40), nichts geladen; Tresor/Geheimnis verdeckt
  (G39/G43).

### G45 – Bild-Testkopie mit Befehlskanal: nur Debug, eigene Kennung, feste Befehle (neu, 2026-10-28, nach 0.18.1)
- **Wozu:** Sichttests sollen Fenster selbst prüfen können (hell/dunkel), statt die Optik Michael zu übergeben.
  Fensterbilder macht die App aus sich heraus per ScreenCaptureKit; das Claude-Terminal darf keine Bildschirmfotos.
- **Nie ausgeliefert:** Kanal, Bild-Kennung und Steuerkennung stehen nur in `#if DEBUG` (`Debug/DebugBridge.swift`,
  `App/AppDirectory.swift`). Gemessen 28.10. am Release-Build (`make build CONFIG=Release`): `strings` findet
  `debug.sock`, `dev.mwlr.gnotchi.bild`, `dev.mwlr.gnotchi.ctl`, „Befehlskanal“ 0×, ScreenCaptureKit nicht gelinkt;
  im Debug-Build je ≥ 1× (Gegenprobe).
- **Eigene Kennung `dev.mwlr.gnotchi.bild`** (Michael, 28.10.): Die Bildschirmaufnahme-Freigabe hängt an Kennung +
  Signatur-Anforderung. Mit `dev.mwlr.gnotchi` hätte auch das veröffentlichte Gnotchi die Freigabe (gleiche
  Anforderung, gemessen per `codesign -d -r-`), entgegen G12. Gestartet wird der Kanal nur, wenn Debug-Build **und**
  diese Kennung zusammenkommen; eine `make dev`-Kopie (echte Kennung) hat ihn nicht.
- **Keine echten Daten, keine Wirkung nach außen:** eigener Ordner `~/Library/Application Support/Gnotchi Bild`
  (`AppDirectory.name`; vorher war „Gnotchi“ fest verdrahtet → die Kopie hätte Ablage, Zwischenablage-Speicher und
  Sockets des echten Gnotchi benutzt), eigene Einstellungen (eigene Kennung). Die Kopie startet nur Fenster +
  Kanal: kein Updater, keine Insel, kein Adapter, kein Aufräumen in `~/.claude/settings.json` (ihre leeren
  Einstellungen hätten die Hooks des echten Gnotchi entfernt – G35). **Keine Berechtigungen** (leere Entitlements:
  kein Apple Events, keine Kamera, keine Schlüsselbund-Gruppe).
- **Wer darf steuern:** `debug.sock` über `PeerSocketServer` (Ordner 0700, Socket 0600, Audit-Token vor dem ersten
  Byte) gegen Developer ID + Kennung `dev.mwlr.gnotchi.ctl` + Team LTKJ6Z2VYB. `gnotchictl` prüft umgekehrt die
  Kopie, bevor es sendet. Gemessen 28.10.: signiert → Antwort; ad-hoc-signierte Kopie desselben Programms → kein `ok`.
- **Feste Befehle** (`DebugCommand.parse`, Tests `DebugCommandTests`): `status`, `snapshot` nur für die Fenster
  `einstellungen`/`hilfe` (Insel, Zwischenablage, Ablage zeigen echte Inhalte – G16/G40 – und sind nicht wählbar;
  ab 0.49.0 zusätzlich `zwischenablage-notch|rand|ohne`: `DebugClipboardDemo` mit ERFUNDENEN Einträgen in einem
  Speicher im Arbeitsspeicher, Wegwerf-Schlüssel ohne Schlüsselbund, eigene benannte Ablage statt `.general`,
  Wegwerf-Einstellungen – der echte Verlauf wird dabei nie geöffnet),
  `appearance` light/dark/system, `selftest` (seit 16.11.2026, ohne Parameter: prüft Abschottung, Ressourcen,
  Siegel, Einstellungen in Wegwerf-Suite, beide Fenster, 3 s Rauchtest der Beobachter für Kopfhörer und
  Mikrofon/Kamera – startet nichts mit Seiteneffekten wie Claude-Hooks, Wetter-Netz, Ablage, Zwischenablage).
  `id` 1–32 Zeichen A–Z/a–z/0–9, sie wird Dateiname (kein Pfad-Ausbruch). Alles
  andere: verworfen, keine Antwort (gemessen: `snapshot zwischenablage` → keine Antwort). Höchstens 10 Befehle/s,
  Rahmen ≤ 4 KB (PeerSocketServer).
- **Ausgaben:** `Antworten/<id>.json` und `Bilder/<id>-<fenster>.png` im eigenen 0700-Ordner, nur Zahlen/Kennungen,
  keine Inhalte. `gnotchictl` löscht die gelesene Antwort; Bilder bleiben bis zum Aufräumen liegen.
- **Ort:** `~/Applications/Gnotchi Bild.app` statt `/tmp` – unter `/tmp` fanden die Systemeinstellungen die App
  nicht über ihre Kennung (`Failed to find application for bundle_id`, gemessen 28.10.) und zeigten den Schalter nie.
- **Restrisiko (hingenommen):** Ein Prozess des gleichen Nutzers kann den Socket löschen (Kanal fällt aus) und die
  PNGs lesen, solange er Lesezugriff auf den 0700-Ordner hätte – also nur als derselbe Nutzer; sie zeigen nur
  Einstellungs-/Hilfefenster mit leeren Einstellungen. Die Freigabe für „Gnotchi Bild“ bleibt in den
  Systemeinstellungen stehen; entfernen per `tccutil reset ScreenCapture dev.mwlr.gnotchi.bild`.
- **Prüfung:** `rafter-code-review` (28.10.): Pfade aus fester Liste bzw. geprüfter id, kein Shell-Aufruf in der App,
  Peer-Prüfung beidseitig, keine Geheimnisse (`rafter secrets`). `rafter run` (28.10., Scan `837051df`, Standardmodus, Stand `5d1f6d8`): keine Funde.

### G46 – Musik auf dem Sperrbildschirm (neu, 2026-11-06, 0.20.0)
- **Was:** kleine Karte (Cover, Titel, Interpret, Fortschritt, ⏮ ⏯ ⏭) bei **gesperrtem** Mac, mittig zwischen Uhr und
  Anmeldung; Klick aufs Cover → großes Cover, zurück per Klick oder nach 30 s. Ab Werk aus, nur mit „Musik in der
  Notch“. Spec `specs/2026-11-06-gnotchi-0.20.0-sperrbildschirm.md` (STRIDE dort).
- **Neue Grenze:** gesperrter Mac ↔ **unangemeldete Person vor dem Bildschirm**. Preisgabe von Titel/Cover bewusst
  (Michael 06.11.), Hinweis im Schalter; Unterschalter „Titel verbergen“ zeigt nur Musiknote + Knöpfe, auch kein
  großes Cover.
- **Private Schnittstelle:** SkyLight per `dlopen`/`dlsym` (`SLSSpaceCreate`, `SLSSpaceSetAbsoluteLevel` 400,
  `SLSShowSpaces`, `SLSSpaceAddWindowsAndRemoveFromSpaces`, `SLSRemoveWindowsFromSpaces`, `SLSHideSpaces`,
  `SLSSpaceDestroy`). Fehlt eine Funktion oder scheitert der Aufbau → Funktion aus (Schalter ausgegraut bzw. kein
  zweiter Versuch im Lauf), kein Absturz. Keine neue Berechtigung (gemessen 06.11., Mess-Apps ohne TCC-Anfrage).
- **Nur ein Fenster** im Sperr-Space (`LockScreenSpace.windows`, Test `testSpaceHostsExactlyOneWindow`). Andere
  Gnotchi-Teile (Zwischenablage, Ablage, Mitteilungen, Claude Code, Live-Text) kommen nie hinein.
- **Klicks:** nur ⏮ ⏯ ⏭ (derselbe Weg wie die Insel, G13) und klein ↔ groß innerhalb des eigenen Fensters. Kein
  App-Aktivieren (anders als G44), kein Menü, kein Rechtsklick, kein Ziehen, keine Texteingabe
  (`canBecomeKey = false`) – also auch keine nachgemachte Passwortabfrage möglich.
- **Hängen bleiben verhindert:** Ebene 400 liegt über allem. Sichtbar nur bei `CGSSessionScreenIsLocked == true`
  (`CGSessionCopyCurrentDictionary`, jede Sekunde) – die Meldungen `com.apple.screenIsLocked/Unlocked` beschleunigen
  nur; verpasste Meldungen ändern nichts.
- **Fremddaten** wie in der Insel (G4/G5/G6, `Text(verbatim:)`), Titel nie ins Protokoll (G8/G16): protokolliert wird
  nur „Sperrkarte gezeigt/entfernt“ und Fehler der Schnittstelle.
- **Restrisiko (getragen):** Apple kann die private Schnittstelle ändern oder sperren.
- **Prüfung (06.11.):** `rafter-code-review` ohne Fund (Signaturen `UInt64`/`Void`, Klickfläche nur Knöpfe + Umschalten, „Titel verbergen“ zeichnet weder Text noch Cover, Protokoll ohne Titel), `rafter secrets .` ohne Fund. `rafter run` Scan `000555d1` auf `05f93e2` (06.11., vom Guthaben): keine Funde. Sichttest Michael ✓ (Mac mini 3440×1440): Lage, Knöpfe, großes Cover, Entsperren → weg. Großes Cover bis 440 pt (Michael), **ohne Schatten**: macOS zeichnet ihn auf dem Sperrbildschirm als Rechteck (Mess-Fassung ohne Schatten → sauber).

### G47 – Wach bleiben: zeitgesteuerte Mausbewegung über das Hilfsprogramm (neu, 2026-11-06, 0.21.0)
- **Was:** `StayAwake` hält `PreventUserIdleSystemSleep` (keine Freigabe) – von Hand oder nach Zeitplan (Tage, von–bis,
  nur lokal in UserDefaults). Mit „Status in Teams/Slack aktiv halten“ (ab Werk aus, Michael 06.11.) schickt Gnotchi
  höchstens alle ~60 s `{"v":1,"nudge":true}`. Spec `specs/2026-11-06-gnotchi-0.21.0-wachbleiben-timer.md`.
- **Warum über das Hilfsprogramm:** `IOPMAssertionDeclareUserActivity` setzt `HIDIdleTime` nicht zurück (gemessen
  8,9 → 9,2 s). Ein echtes Mausereignis braucht Bedienungshilfen – nur „Gnotchi Mitteilungen“ hat sie (G1 bleibt).
- **Erste zeitgesteuerte Eingabe** (bisher nur nach Klick, G30/G42) – eng gefasst: Befehl ohne Inhalt (Schema strikt,
  Test), Bewegung fest 1 pt hin und zurück (`NudgePointer`, einzige weitere Lint-Ausnahme von
  `keine_eingaben_im_helfer`), nur bei ≥ 4 Min. `HIDIdleTime` (misst das Hilfsprogramm selbst), nie gesperrt, höchstens
  1/60 s (Regel getestet). Klickt nie, tippt nie. Protokoll nur „Zeiger bewegt (Leerlauf vorher …)“.
- **Hilfsprogramm eigens gestartet** (Michael 06.11.), wenn „Mitteilungen“ aus ist: Filter `notes: false` → weder
  Mitteilungs- noch Abzeichen-Leser laufen. Abweichung von G42 (Einfügen startet es nicht eigens), bewusst so.
- **STRIDE:** S fremder Absender → Peer-Prüfung G29 · T Zusatzfelder → verworfen · R Protokoll ohne Inhalte ·
  I Zeitplan nur lokal · D Zeiger zuckt beim Arbeiten → Leerlauf-Prüfung im Hilfsprogramm · E Gnotchi bekommt indirekt
  „Maus bewegen“ → nur 1 pt hin und zurück, kein Klick. **Getragen:** Die Funktion täuscht Anwesenheit vor – Michaels
  Wahl für seinen Mac.
- **Messung 06.11. (Mac mini):** Mess-Fassung mit 30-s-Grenze, `HIDIdleTime` von außen jede 0,5 s gelesen:
  Rücksprung 86,8 → 0,1 s und 59,5 → 0,0 s zur selben Zehntelsekunde wie „Zeiger bewegt“. Teams/Slack nicht live
  geprüft.
- **Timer-Namensfeld:** Die Insel (`IslandPanel`) nimmt Tastatur nur auf der Timer-Auswahl an; fällt die Erlaubnis weg,
  gibt sie den Fokus ab. Name reiner Text, höchstens 30 Zeichen, `Text(verbatim:)` (wie 0.19.0).
- **Prüfung (06.11.):** `rafter-code-review` ohne Fund (Bewegung fest, vier Bedingungen vor jeder Bewegung, Leser im
  Hilfsprogramm erst nach Filter mit `notes: true`, Schema strikt), `rafter secrets .` ohne Fund. `rafter run` Scan `000555d1` auf
  `05f93e2` (06.11., vom Guthaben): keine Funde.
- **Änderung 09.11. (Michael): Mausbewegung je Phase.** Zeitplan-Fenster = immer mit Bewegung; neuer Schalter
  „Außerhalb wach bleiben“ (`awakeOutside`, ab Werk aus) = wach ohne Bewegung; `awakeNudge` gilt nur noch für das
  Einschalten von Hand. **Folge für G47:** Wer den Zeitplan einschaltet, bekommt die Bewegung ohne eigenen Schalter,
  und das Hilfsprogramm startet dann (`StayAwake.needsHelper` = Hand-Schalter oder Zeitplan). Bestand: ein Zeitplan
  aus 0.21/0.22 ohne Teams-Schalter bewegt ab jetzt im Fenster – im CHANGELOG genannt. Unverändert: Befehl ohne
  Inhalt, 1 pt, ≥ 4 Min. Leerlauf, nie gesperrt, ≤ 1/60 s; außerhalb des Fensters (`.quiet`) geht kein `nudge` raus
  (Regel `StayAwake.Plan.mode`, getestet).

### G48 – Schwebende große Insel: Mauslage statt Ereignis-Mithörer (neu, 2026-11-06, 0.22.0)
- **Was:** Die große Insel schwebt im eigenen Panel, verschiebbar (Spec
  `specs/2026-11-06-gnotchi-0.22.0-abgekoppelte-insel.md`). Gespeichert wird nur der Versatz (zwei Zahlen,
  `islandOffsetX/Y`, auf ±20 000 pt und endliche Werte geprüft, sonst Grundlage).
- **Klick daneben ohne Mithörer:** `NSEvent.addGlobalMonitorForEvents` bräuchte keine Freigabe, widerspricht aber G1
  (Lint `keine_bedienungshilfen`). Stattdessen fragt die Zuklapp-Schleife alle 50 ms `NSEvent.mouseLocation` und
  `NSEvent.pressedMouseButtons` ab – dieselben Klassenwerte, die das Zuklappen seit 0.1 beim Ziehen über den Rand nutzt –
  und **nur**, solange die Maus die Insel verlassen hat und groß offen ist. Gelesen wird nur „gedrückt ja/nein“ und die
  Lage, nie Tasten, nie Ziel-App, nichts gespeichert oder protokolliert.
- **Esc nur mit Fokus** (Michael 06.11.): `IslandPanel.cancelOperation`, kommt nur an, wenn die Insel den Fokus hat
  (Namensfeld der Timer-Auswahl, G47). Kein Tasten-Mithörer, keine Eingabeüberwachung.
- **STRIDE:** S – · T kaputter Versatz in den Einstellungen → geprüft, Rückfall Grundlage · R – · I keine neuen Daten ·
  D Schleife läuft nur außerhalb der Insel bei offener Insel, endet beim Zuklappen oder Wiedereintritt · E keine neue
  Freigabe, kein neuer Prozess, kein Netz.

### G49 – Schreibtisch-Widget: Gruppen-Ordner, Weckruf, frischer Befehl (neu, 2026-11-13, 0.26.0)
- **Was:** Die Darstellung „Karte“ von G44 ist jetzt ein echtes WidgetKit-Widget (Spec
  `specs/2026-11-13-gnotchi-0.26.0-schreibtisch-widget.md`). Gnotchi schreibt den **aktuellen** Titel (`WidgetWire.Now`:
  Titel, „Interpret · Album“, spielt ja/nein) und ein auf 256 px neu gezeichnetes PNG in den Ordner der App-Gruppe
  `LTKJ6Z2VYB.dev.mwlr.gnotchi`, das Widget liest und zeigt es an.
- **Neue Berechtigungen:** App `com.apple.security.application-groups` (genau diese Gruppe). Widget-Erweiterung genau
  `com.apple.security.app-sandbox` + dieselbe Gruppe, eigene Signatur von innen nach außen (`dev-signed.sh`,
  `install-signed.sh`), Positivliste in `entitlement-gate.sh` (Paket **und** Programmdatei), `release.sh` prüft die
  Gruppe an App und Widget genau. Kein Netz, kein Prozess, keine Bedienungshilfen.
- **G14 gelockert:** Titel und Cover liegen jetzt auf der Platte – nur der aktuelle Titel, kein Verlauf. Gelöscht, sobald
  nichts läuft (nach 10 Min. Pause), die Funktion aus ist, der Plattenspieler gewählt wird oder Gnotchi endet
  (`stopNotch` → `stop()` → `clear()`, gemessen). macOS legt gezeichnete Widgets ohnehin selbst ab.
- **Fremddaten (G4–G6):** Lesen mit Obergrenze (JSON ≤ 16 KB, Befehl ≤ 1 KB, Cover ≤ 512 KB), Schema-Fassung `v == 1`,
  Texte auf 300 Zeichen gekürzt, Anzeige nur `Text(verbatim:)`. Cover nur PNG, Kopf **vor** dem Dekodieren geprüft
  (≤ 512 px je Seite). Schreiben atomar (ein Symlink im Ordner wird ersetzt, nicht verfolgt).
- **Knöpfe (G13):** Der `AppIntent` im Widget (`isDiscoverable = false`, nicht in Kurzbefehlen) legt
  `{id, action, at}` in den Gruppen-Ordner und sendet eine Darwin-Mitteilung. Die Mitteilung kann jeder senden – sie ist
  nur ein Weckruf. Gnotchi liest dann die Befehlsdatei (nur Programme mit Michaels Team-Signatur oder mit ausdrücklicher
  Freigabe für den Ordner kommen hinein, gemessen), löscht sie, nimmt nur `previous`/`playPause`/`next`, nur höchstens
  3 s alt, nur einmal je Kennung (32 gemerkt), nur solange das Widget beliefert wird. Protokoll nur die Aktion.
- **Protokoll (G8):** nur Aktion bzw. Fehlerart beim Lesen, Stufe `notice`. Nie Titel, nie Pfade.
- **STRIDE:** S gefälschter Weckruf → nur Lesen, Befehl fehlt oder ist alt · T manipulierte Dateien → nur Anzeige,
  Grenzen, Schema · R Knopf protokolliert · I Titel auf der Platte (siehe G14 oben) · D Riesen-/Bombendateien →
  Obergrenzen vor dem Lesen bzw. Dekodieren; FIFO als Befehlsdatei blockiert, braucht aber Team-Signatur/Freigabe ·
  E Widget in der Sandbox ohne Netz, Befehle nur die drei festen.
- **Alter Widget-Prozess nach Update (0.26.1, `WidgetRestart`):** Beim ersten Start einer neuen Version beendet
  Gnotchi mit SIGTERM nur Prozesse, deren Programmdatei exakt die eigene `GnotchiWidget.appex/Contents/MacOS/GnotchiWidget`
  ist, die demselben Nutzer gehören und vor Gnotchi gestartet sind (nie PID ≤ 1, nie sich selbst). Einmal je Version
  (Merker in den Einstellungen). Keine Eingabe von außen; schlimmster Fall ist ein Widget-Neustart, den macOS selbst
  übernimmt. Restrisiko: PID-Wiederverwendung zwischen Lesen und `kill` (Millisekunden, gleicher Nutzer).

## Bedrohungsmodell (STRIDE, je Grenze)

| | Grenze | Bedrohung | Antwort |
|---|---|---|---|
| **S** | Bundle → Perl | ausgetauschtes Skript/Framework gibt sich als Adapter aus | G2 |
| **S** | Netz → Gnotchi | gefälschtes Update | G11: EdDSA vor dem Entpacken, signierter Feed, Schlüssel nur im Schlüsselbund |
| **T** | Website → Titel | manipulierte Titel (Steuerzeichen, RTL-Tricks, Zalgo, Markdown) | G4, G5 |
| **T** | anderer Prozess → Gnotchi | Code-Einschleusung | G12: Hardened Runtime ohne Ausnahmen, Bibliotheksprüfung |
| **T** | anderer Prozess → Perl | Code über geerbte Umgebung (`PERL5OPT`) | G3: feste Umgebung |
| **R** | – | Wechsel auf Rückfall ohne Spur | G8: jeder Wechsel einmal protokolliert |
| **I** | Gnotchi → Protokoll | Hörgewohnheiten im Log | G8 |
| **I** | Strom → Netz | Cover-URL lädt Tracking-Pixel | G6: keine URLs |
| **D** | Adapter → Gnotchi | Flut, Riesenzeilen, Dekompressionsbombe, Hänger, Absturzschleife | G4, G6, G9, `--debounce=100` |
| **E** | Perl als Kind | fremder Code mit Gnotchis Freigaben | G2, G3. **Neu bewertet:** Ohne Bedienungshilfen (G1) schrumpft der Schaden auf das, was Gnotchi selbst darf – Apple Events an Spotify/Musik, sofern der Nutzer sie erteilt hat, und Now-Playing lesen, was der Adapter ohnehin tut. Er erbt – gemessen 18.10. (G2, Sichttest) |
| **E** | Gnotchi → Spotify/Musik | AppleScript-Einschleusung | G7 |
| **E** | andere Programme → Gnotchi | Gnotchi als Werkzeug missbrauchen | G13 (Meldungen nur zur Anzeige) |
| **S** | lokaler Prozess → Gnotchi (8) | vorgetäuschte Tippi-Aufnahme | G17: feste Texte, hingenommen |
| **T** | lokaler Prozess → Gnotchi (8) | kaputte/übergroße `userInfo` | G17: Schema, Begrenzung |
| **D** | lokaler Prozess → Gnotchi (8) | Nachrichtenflut, hängende Anzeige | G17: 30 Hz, 3-s-Zeitlimit |
| **I** | Gnotchi/Tippi → distnoted (8) | „diktiert gerade“ mitlesbar | G17: nur Zustand + Pegel, hingenommen |
| **I** | Gnotchi → Protokoll (9) | App-Namen der Mikrofon-Nutzer, Gerätenamen | G18, G19: nie protokolliert |
| **S** | lokaler Prozess → Tippi (6a) | Tippis Pille ausblenden | G17: Signaturprüfung; Schreiben in die Einstellung hingenommen (macOS-Punkt bleibt) |
| **T** | Gnotchi → Core Audio (10) | Ausgang auf falsches/verschwundenes Gerät | G20 |
| **S** | lokaler Prozess → Gnotchi (12) | vorgetäuschtes Kontingent | G22: feste Texte, hingenommen |
| **I** | Qotti → distnoted (12) | Prozente mitlesbar | G22: nur Zahlen, nur bei laufendem Gnotchi, hingenommen |
| **S** | lokaler Prozess → Tippi (11) | belegt den Socket-Pfad, gibt sich als Gnotchi aus, will Diktattext | G21: Tippi prüft den Server (Developer ID), Text erst nach `ok` |
| **S** | lokaler Prozess → Gnotchi (11) | schiebt Text in die Notch (Phishing) | G21: Gnotchi prüft den Client, sonst zu |
| **T** | lokaler Prozess → Gnotchi (11) | kaputte/übergroße Rahmen, Steuer-/Richtungszeichen | G21: Rahmen ≤ 4 KB, Schema, Bereinigung |
| **I** | Gnotchi/Tippi → Protokoll (11) | Diktattext im Log | G21: nie protokolliert |
| **D** | lokaler Prozess → Gnotchi (11) | fremde Datei am Pfad, Socket gelöscht, Flut | G21: Funktion aus bzw. Rückfall auf Tippis Pille, 4/s |
| **S** | lokaler Prozess → Gnotchi (13) | vorgetäuschtes Update einer Familien-App | G23: feste Texte, Positivliste; Klick öffnet nur die echte App (G24) |
| **T** | lokaler Prozess → Gnotchi (13) | überlange Version, Steuer-/Richtungszeichen, fremde App | G23: Schema vor jeder Verarbeitung, nur geprüfte Version angezeigt |
| **I** | Familien-App → distnoted (13) | installierte Apps und Versionen mitlesbar | G23: öffentliche Angaben, hingenommen (wie G22) |
| **D** | lokaler Prozess → Gnotchi (13) | Meldungsflut | G23: Schema-Abbruch, 1/s je App, höchstens 4 Einträge, Takt 4 s fest |
| **E** | Gnotchi → andere App (13a) | Klick startet eine Attrappe gleicher Kennung | G24: Signaturprüfung vor dem Öffnen |
| **S** | lokaler Prozess → Hilfsprogramm (14a) | gibt sich als Gnotchi aus, liest alle Mitteilungen | G29: Hilfsprogramm prüft den Server vor dem ersten Inhalt (Gegenprobe 22.10.) |
| **S** | lokaler Prozess → Gnotchi (14a) | falscher Anruf/Phishing-Text in der Notch | G29: Gnotchi prüft den Client |
| **S** | fremde App (14) | nennt sich „WhatsApp“, erscheint mit dessen Symbol | G29: nur eindeutige Zuordnung; Rest hingenommen (Apples Banner zeigt dasselbe) |
| **T** | lokaler Prozess → Hilfsprogramm (14a) | beliebige Aktion auslösen | G30: nur geprüfte Gegenseite, nur gemeldete Aktion am sichtbaren Banner |
| **I** | Hilfsprogramm/Gnotchi → Protokoll (14) | Mitteilungstexte im Log | G29: nie protokolliert |
| **I** | Hilfsprogramm → Gnotchi (14a) | Inhalte nicht ausgewählter Apps | G29: Filter im Hilfsprogramm |
| **D** | Mitteilungszentrale → Hilfsprogramm (14) | Flut, Gnotchi hängt → Mitteilungen weg | G28/G29: verstecken erst nach `shown`, 10/s, ≤ 20, alles zurück beim Beenden |
| **E** | Hilfsprogramm (14) | Bedienungshilfen als Hebel | G28: nur Mitteilungszentrale, nur Position + Aktion, keine Eingaben/Prozesse/Netz |
| **E** | Gnotchi/Perl (14) | erben die Freigabe | G1/G28: eigenes Paket, eigener verantwortlicher Prozess (gemessen) |
| **T** | Netz → Gnotchi (15a) | Riesen-JSON, NaN, Steuerzeichen im Ortsnamen | G31: 64 KB beim Lesen, Schema, Bereiche, Bereinigung |
| **I** | Gnotchi → Open-Meteo (15) | Ort und IP beim Anbieter | G31: nur gewählter Ort, gerundet, ab Werk aus, Hinweis |
| **S** | App → Ablage (16) | präparierte Datei/`.app` | G32: nichts wird geöffnet, nur weitergereicht |
| **T** | Ablage → ZIP (16b) | Link/`..` im ZIP, Austausch gegen Link | G32: relative Pfade, Links übersprungen, `O_NOFOLLOW` |
| **I** | Ablage → Platte/Protokoll | Dateinamen, Passwort | G32: `ablage.json` 0600, Protokoll nur Zahlen, Passwort nie gespeichert |
| **E** | Eingabe → Anfrage (15b) | Ortsname als URL/Host | G31: nur Query-Wert, feste Hosts, keine Weiterleitungen |

## Negativraum: was wir stillschweigend annehmen

1. **Apple duldet den Perl-Weg weiter.** Wenn nicht, greift der Rückfall G7, nichts bricht.
2. **Der Adapter-Autor bleibt vertrauenswürdig.** Deshalb Quelltext eingespielt statt geladen,
   jede neue Version per Diff gelesen (Skript 290 Zeilen, Stand 0.7.7) und vom Build neu signiert
   (`Vendor/mediaremote-adapter/VENDOR.md`).
3. **Gnotchi hat keine Bedienungshilfen-Freigabe: erbt der Perl-Prozess Gnotchis Rechte, sind das
   nur Apple Events an Spotify/Musik.** Ob er erbt, ist nicht gemessen; der Sichttest muss es mit
   Gnotchi selbst messen, nicht aus dem Terminal (G2).
4. **Schlimmster Einzelfall: Benutzerkonto kompromittiert** → kann ohnehin Gnotchi.app ersetzen;
   dann bricht die Signatur und TCC entzieht die Automation-Freigabe. G2 schließt die Lücke, dass
   der Perl-Weg diese Signaturprüfung umgehen würde – aber nur mit der festgenagelten Identität;
   ohne sie würde ein Angreifer mit Schreibrecht das Bundle per `codesign -fs -` neu versiegeln.
   Offen bleibt das Rennen zwischen Prüfung und Laden (Restrisiko G2).
5. **Michaels GitHub-Konto wird übernommen.** Ohne den EdDSA-Schlüssel (nur im Schlüsselbund) kann
   der Angreifer kein Update ausliefern, das Gnotchi annimmt.
6. **Im Ernstfall:** In den Einstellungen „Musik in der Notch“ ausschalten (kein Perl-Start mehr,
   sobald verdrahtet) und unter Systemeinstellungen → Datenschutz & Sicherheit → Automation die
   Freigabe für Spotify/Musik entziehen.

## Abhängigkeiten

| Abhängigkeit | Entscheidung | Warum |
|---|---|---|
| Sparkle | übernehmen, Version und Commit-SHA in `Package.resolved` festgeschrieben (Kalli-Muster mit eingespieltem Lockfile) | einzige ausgereifte Update-Lösung außerhalb des App Stores, bei Kalli und Seam erprobt |
| `mediaremote-adapter` (BSD-3, `github.com/ungive/mediaremote-adapter`) | **Quelltext eingespielt** (`Vendor/mediaremote-adapter/`, Commit `0e82bf1c`, Lizenz in `THIRD-PARTY-LICENSES.md`), Framework von Gnotchis Build gebaut und mit Gnotchis Developer ID signiert, **nicht gelinkt** (nur Perl lädt es); neue Version nur per gelesenem Diff, die Bundle-Signatur deckt sie ab (G2) | einziger bekannter Weg zu systemweiten Now-Playing-Daten seit macOS 15.4; ein Autor, ~290 Sterne → nicht aus der Registry, sondern eingespielt und geprüft. Kein vorgebautes Binary |
| Schrift Plus Jakarta Sans | wie Kalli/Seam, SIL OFL | App-Familie |
| Notch-Apps Boring Notch, DynamicNotch, Atoll, FunNotch, NotchMore (GPL-3.0) | **nur lesen**, kein Code | GPL wäre mit Gnotchis MIT-Lizenz unverträglich |

Kein Paket wird nach einem von einem Sprachmodell vorgeschlagenen Namen installiert, nur nach der
Adresse aus dem offiziellen README (Slopsquat).

## Ausstiegskriterien 0.5.0 (Termine, Timer, Spiegel, große Insel)

- [x] Tests: 420 (Schema G26, Anzeigefenster, Rotation, Spiegel-Zustand, Timer/Alarm/Töne, Band, Größen),
      Gegenprobe Server lehnt fremde Kennung ab
- [x] Echtes System: G26 und G27 wie oben gemessen; Timer-Alarm, Stecknadel, Band (Michael)
- [x] `rafter-code-review` 21.10. (CWE Top 25, beide Diffs Gnotchi/Kalli): keine Shell, nur feste URLs/Pfade,
      Schema-Prüfung, keine Titel im Protokoll; zwei Funde behoben (Kamera nach Freigabe-Dialog, lange Titel)
- [x] `rafter run` 21.10. am gepushten Stand `9d185cb`: Scan `0eaad162`, keine Befunde (Kalli `87c8493`: Scan
      `fee0de22`, keine Befunde)
- [x] Positivliste `release.sh` mit `device.camera` am exportierten Build; am heruntergeladenen 0.5.0 (Build 106)
      gemessen: genau `automation.apple-events` + `device.camera`, `Notarized Developer ID`

## Ausstiegskriterien 0.4.0 (Live-Aktivitäten)

Spezifikation: `specs/2026-10-21-gnotchi-0.4.0-live-aktivitaeten.md`.

- [x] Tests 21.10.: Schema G23 (gültig/ungültig, Bool statt Zahl, fremde App, Versionsform), Erledigt-Regel,
      Drossel je App, Rotationsfolge + Pause beim Überfahren, Trackwechsel nur bei anderem Titel, Medienfilter
      (G25), G24 (Zuordnung fest, ad-hoc-signierte Attrappe abgelehnt, Gegenprobe ohne Prüfung rot, echtes Kalli
      besteht). 365 Tests grün.
- [x] Sichttest 21.10. Mac mini (zwei Bildschirme ohne Notch, Testkopie Developer ID): Meldung → Pille auf beiden
      Bildschirmen, Protokoll „Update gemeldet: kalli“; 6 kaputte Meldungen (`fake-update kaputt`) → nichts;
      `ready:false` → weg; „Kalli 0.10.0“ bei installierter 0.10.0 → nicht angezeigt. Klick (echtes CGEvent, Helium
      vorn) auf „Öffnen“ in der großen Insel → „kalli geöffnet“, Kalli aktiv, 1,5 s später `…update.show`
      `{"v":1,"app":"kalli"}` beim Lauscher; Klick auf die kleine Insel nach 0,3 s Verweilen ebenso. Medienfilter per
      Bedienungshilfen umgeschaltet → `mediaExcluded = ("com.apple.Safari")`, zurück → leer.
- [x] Sichttest Michael 21.10. 14:05 (Mac mini, Pille): Rotation Musik ↔ Kopfhörer ↔ Update, Pause beim Überfahren, große Insel mit Update-Zeile, Trackwechsel breit, Pause ohne Aufblitzen – „Alles getestet und funktioniert“
- [ ] Sichttest mit Notch (MacBook)
- [x] `rafter-code-review` 21.10. (CWE-Top-25, lokale IPC + App-Start) für `3bd4a5b..ebf2cb6`: **kein kritischer/
      hoher Fund.** App-Start nur aus Klick (`IslandView` → `IslandController` → `AppModel.openUpdate`), nie aus einer
      Meldung (G13); aus der Meldung fließen nur Positivlisten-Kürzel und geprüfte Version weiter
      (`FamilyUpdates.parse`); Protokoll nur feste Kürzel; Berechtigungen, Info.plist, Abhängigkeiten unverändert;
      `rafter secrets .` nichts. **Niedrig, behoben:** LaunchServices' bevorzugter Fundort konnte eine Attrappe sein →
      Klick blockiert („App nicht gefunden“) statt das echte Kalli zu öffnen; jetzt alle Fundorte, der erste
      signaturgültige (Test). Hingenommen: kein Widerrufs-Check (wie G21), Rennen Prüfung/Start (G24).
- [x] `rafter run` 21.10. auf `4bd3555`: Scan `603c9415`, keine Befunde.
- [ ] Positivliste der Berechtigungen unverändert (`entitlement-gate.sh` beim Release; im Diff unverändert)

## Ausstiegskriterien 0.3.0 (Live-Text)

Liste und Stand: `specs/2026-10-20-gnotchi-0.3.0-live-text.md`. Erfüllt 20.10.: Tests + Gegenproben,
echtes System (fremder Client abgelehnt), Protokoll ohne Diktattext, Sichttest Mac mini.

- [ ] Sichttest mit Notch (MacBook) und über Vollbild
- [x] `rafter-code-review` 21.10. (CWE-Top-25-Liste, lokaler IPC) für Gnotchi `v0.2.0..HEAD`, Tippi
      `64b2cd9^..ecf8613`, Qotti `7c39ede..fd1f316`: **kein kritischer/hoher Fund.** G21: Peer-Prüfung per
      Audit-Token vor dem ersten Byte auf beiden Seiten (`LiveTextServer.checkPeer`, Tippi
      `GnotchiLiveLink.serverPasses`), Developer-ID + Team + Kennung; abgelehnter Client verdrängt die
      bestehende Verbindung nicht (Prüfung vor `closeClient`); Ordner 0700/Socket 0600, `lstat` statt
      Link-Folgen; Rahmen ≤ 4 KB, Länge 0/zu groß → Trennung; Text nur `Text(verbatim:)`. G22: Schema mit
      Positivliste, Zahlen begrenzt (0…100, Reset-Fenster), Qotti sendet nur endliche Werte
      (`Usage.swift` `init?`). Bekannt und hingenommen (niedrig, nur lokal mit Nutzerrechten): Fremdprozess
      kann Qotti-Hinweise vortäuschen (wie G17) und den Socket mit Verbindungen fluten (Prüfung kostet je
      Verbindung, Tippi fällt dann auf die eigene Pille zurück); Qottis Gnotchi-Prüfung läuft über die PID
      (nur Sendesperre für ohnehin öffentliche Zahlen). `rafter secrets .`: Gnotchi/Qotti nichts, Tippi nur
      Testdateien fremder Pakete in ungetrackten `build*/`-Ordnern.
- [x] `rafter run` nur Gnotchi + Tippi (Qotti ist privat, geht nicht an Rafter – Michael 10.10.): Gnotchi 21.10.
      Scan `ad9c49ba`, keine Befunde; Tippi 21.10. am gepushten Stand `ecf8613` (Code von 2.30.0), Scan `1c6a5bd3`,
      kein Fund im App-Code (6 Hinweise nur in `scripts/autocomplete-messung/`, nicht ausgeliefert).
- [x] **Ressourcenfund 21.10. behoben (kein Sicherheitsfund):** Testkopie nach 15 Std. 120 % CPU, 800 MB,
      ohne Menüleisten-Symbol. Ursache (`/diagnose`, Messschleife `tools/listener-probe.swift`): `PrivacyMonitor.
      devicesChanged` meldete die System-Beobachter („Geräteliste geändert“, Audio + Kamera) im eigenen Rückruf ab und
      neu an; Core Audio rief die alten trotz `noErr` weiter auf → Meldungen je Geräteänderung ×4 (3, 12, 48, 192, 768).
      Widerlegt: Abmelden scheitert (200/200 ok); nur verschieben reicht nicht (weiter +6 je Runde). Fix: System-
      Beobachter nur in `start()`/`stop()`, je Gerät verschoben + gebündelt tauschen. Regressionstest
      `PrivacyMonitorListenerTests` (echte Geräteänderung über Aggregat-Gerät): vorher 1023, nachher ≤ 30.
      Gegenprobe echte App: alt nach 5 Änderungen 89 % CPU/292 MB, neu nach 10 Änderungen 0 Stichproben in
      Beobachterlisten. **Betrifft auch die veröffentlichte 0.2.0.** Kamera-Seite nur über denselben Code abgedeckt
      (keine CMIO-Geräte im Test erzeugbar).

## Ausstiegskriterien 0.2.1 (Hotfix, veröffentlicht 21.10. vom Zweig `release/0.2.1`)

- [x] Nur der `PrivacyMonitor`-Fix aus `d184f3c` (Ressourcenfund, siehe 0.3.0), Regressionstest, Messwerkzeug.
- [x] `rafter run` am `main` mit demselben Fix: Scan `ad9c49ba`, keine Befunde.
- [x] Veröffentlicht mit `HOTFIX=1 make release` (neu in `release.sh`), Appcast danach von Hand auf `main`.

## Ausstiegskriterien 0.2.0

- [x] Sicherheitsentwurf (rafter-secure-design) vor dem Code: `specs/2026-10-20-gnotchi-0.2.0.md`
- [x] Tests G17 (Schema, Begrenzung, Zeitlimit-Logik), G18 (Namen, Pfad), G19 (Hinweis-Regeln,
      eigenes Umschalten), G20 (nur gelistete Geräte) grün
- [x] TCC am echten Gnotchi gemessen (G18): keine Kamera-Anfrage, Mikrofon nur Vorabprüfung
- [x] Tippi-Weg mit `tools/fake-tippi.swift` am echten Gnotchi gemessen (G17)
- [x] Sichttest Michael 20.10. (Mac mini, Testkopie Build 58): Kamera (FaceTime-Vorschau, nur grün –
      richtig, kein Ton), Mikrofon (orange beim Tippi-Diktat), kein Berechtigungsdialog, Ausgabe-Menü
      wechselt den Ton, Kopfhörer-Hinweis, echtes Tippi-Diktat (Testbuild `64b2cd9`, Live-Vorschau aus):
      Tippis Pille weg, Insel zeigt Aufnahme, Ende per `idle`. Mit Live-Vorschau bleibt Tippis Pille (gewollt)
- [x] Aufnahme über eine App im Vollbild – 20.10., 16:35, am veröffentlichten 0.2.0: Obsidian im
      Vollbild (Ebene 0, 3440×1440, keine Menüleiste), Gnotchi-Pille Ebene 27 eingeblendet, Michael sah
      sie. Erst nach dem Release gemessen → Aussage stand nicht im 0.2.0-CHANGELOG, README/HILFE ergänzt.
      Messfalle: Seam hält ein bildschirmgroßes Fenster auf Ebene 0 – nicht als Vollbild zählen
- [x] `rafter-code-review` 20.10. gegen G13, G17–G20 am Diff `v0.1.0..HEAD`: kein kritischer/hoher Fund.
      Fremde Namen nur `Text(verbatim:)`, keine neuen Prozesse/URLs/Skripte, Protokoll nur Statuscodes,
      Ausgang nur aus frischer Geräteliste. Bekannt (G17): jeder lokale Prozess kann eine Aufnahme-Anzeige
      vortäuschen – feste Texte, 3 s Zeitlimit. `rafter secrets .`: nichts gefunden
- [x] `rafter run` am 0.2.0-Stand – 20.10. nicht gelaufen: Kontingent Schnell-Scans erschöpft (16/16),
      Plus nicht im Tarif (0/0). Michael: ohne Scan veröffentlichen, Scan nachholen (Vault-Task). Nachgeholt
      21.10. am `main` (enthält den 0.2.0-Code): Scan `ad9c49ba`, keine Befunde.
- [ ] Positivliste der Berechtigungen am ausgelieferten 0.2.0 unverändert (`release.sh`)

## Ausstiegskriterien vor dem ersten Release

- [x] Lint-Regeln für G1 und G3, Gegenprobe 18.10.: beide schlagen an
- [x] Tests für G2, G3, G4, G6, G9 (`GnotchiTests/`, aus Seam übernommen) grün
- [x] Berechtigungs-Gate in `release.sh` (G12), Gegenprobe 18.10. an ad hoc signierter Kopie
- [x] G5, G7, G10 umgesetzt (Plan Aufgaben 10, 11, 11a), am Code geprüft 18.10.: Inhalte nur
      `Text(verbatim:)`, kein `AttributedString(markdown:)`; Rückfall `AppleScriptSource.swift`;
      Panel `.nonactivatingPanel` + `ignoresMouseEvents` im unsichtbaren Zustand
- [x] Sichttest: Erbt der Perl-Prozess Gnotchis Freigaben? Mit Gnotchi selbst gemessen, nicht aus
      dem Terminal (G2) – 18.10. an v0.1.0: **ja** (verantwortlicher Prozess = Gnotchi, Gegenprobe
      Shell-Perl = Obsidian), siehe G2
- [x] `codesign -d --entitlements - --xml` am signierten Build: App nur Apple Events, eingebetteter
      Code ohne – gemessen 18.10. am heruntergeladenen v0.1.0-ZIP (Build 45): App nur
      `automation.apple-events`; Test-Programm und Sparkle-Autoupdate tragen nur den von Xcode
      eingesetzten `com.apple.application-identifier`, alle anderen Teile nichts
- [x] Datenschutz-Gate (G16) in `make lint`, `release.sh` und Pre-Commit-Hook, Gegenprobe 18.10.
- [x] `rafter-code-review` gegen G1–G16 (18.10., kein kritischer/hoher Fund, Härtungen B1–B12
      umgesetzt) und `rafter run` (18.10., Scan `c4fa8f06`, Standardmodus): 1 Warnung R-33E2F
      `release.sh` „curl in Interpreter“ – Fehlalarm (Feed wurde nur als Daten geparst), trotzdem
      umgestellt auf Datei laden, dann parsen

### G50 – Bildtext-Suche: lokal, verschlüsselt, Geheimnisse ohne Text (neu, 2026-11-14, unveröffentlicht)
- **Was:** Bild-Einträge (`.image`, `.file` mit mitkopiertem Bild) bekommen einmalig eine Texterkennung mit Apple Vision
  (`VNRecognizeTextRequest`, `.accurate`, `de-DE`/`en-US`/`es-ES`). Die Suche findet sie darüber, das Kontextmenü bietet
  „Text aus Bild kopieren“. Schalter „Text in Bildern erkennen“, **ab Werk an** (nichts verlässt den Mac). Spec und
  `rafter-secure-design`-Antworten: `specs/2026-11-14-gnotchi-bildtext-suche.md`.
- **Speicher (wie G38):** neues optionales Feld `ClipEntry.sealedOCR`, AES-GCM mit dem Verlauf-Schlüssel, AAD = ID.
  Klartext nur im Speicher. `nil` = offen, Chiffrat von `""` = erledigt ohne Text – auch bei keinem Text, Dekodier- oder
  Vision-Fehler, damit nichts bei jedem Start neu gerechnet wird. Höchstens 20 000 Zeichen. Migration an einer echten
  Datei im Schema von 0.26.1 gemessen (14.11.): Altbestand bleibt, Bild wird danach erkannt und gefunden. Rückweg ebenfalls gemessen: 0.26.1 öffnet einen Store mit
  `sealedOCR` ohne Fehler, Altbestand vollständig (Downgrade gefahrlos).
- **Geheimnisse:** Ganzer Text, jede Zeile und jedes Stück einer Zeile (getrennt an Leerraum, `=`, `:`, `,`, `;`,
  Anführungszeichen) gehen durch `SecretDetector` (G43-Muster). Ein Treffer → **kein** Text gespeichert, das Bild
  bleibt. **Restrisiko (hingenommen):** umbrochene oder verlesene Schlüssel passen auf kein Muster und werden
  durchsuchbar gespeichert – verschlüsselt, nur in Gnotchis Suche.
- **Nie:** Tresor-Einträge (G39), erkannte Geheimnisse (G43), die verwiesene Datei bei `.file` (G40). Suche und Kopieren
  nur bei `!isVault`, ohne Geheimnis-Art, mit eingeschaltetem Schalter.
- **Rechenlast (Vorfall 0.17.1):** nie im Öffnen-Pfad. `ImageTextIndexer`: eine Aufgabe zur Zeit,
  `Task.detached(priority: .background)`, seriell, Bild vorher per ImageIO auf ≤ 2 560 px Kante verkleinert, Ergebnis
  stapelweise (10) auf dem Hauptthread gespeichert. Zurückgeschrieben wird nur für Einträge, die es noch gibt, und nur
  bei eingeschaltetem Schalter (Löschen/Abräumen/Zurücksetzen dazwischen). Gemessen (MacBook M5, Akku, 14.11.,
  Gnotchis `ImageText.recognize` über 92 echte Bilder aus dem Vault): 66 s gesamt, Median 0,13 s, ohne das erste Bild
  höchstens 0,32 s (auch 4536×5670 px), 75 von 92 mit Text. Der **erste** Aufruf in einem neuen Prozess wartet
  50–57 s (macOS lädt das Erkennungsmodell, nur ~7 s Rechenzeit) – nach jedem Gnotchi-Start einmal, im Hintergrund.
- **Schalter aus:** Erkennung stoppt, alle `sealedOCR` werden gelöscht. Wieder an → neu erkennen. Auch wenn er ausgeschaltet
  wurde, während die Zwischenablage aus war: dann beim nächsten Start.
- **„In Tresor“ löscht den Bildtext** (`moveToVault`): Er ist mit dem Verlauf-Schlüssel verschlüsselt und wäre am
  Tresor-Eintrag ohne Touch ID lesbar. Fund `/code-audit` 14.11., Test `testMoveToVaultDropsImageText`, Gegenprobe ohne
  Fix rot.
- **Keine neue Fläche:** kein Netz, kein Prozess, keine Berechtigung; Bilddaten sind die gespeicherten G37-Formate, ImageIO
  wie bei den Vorschaubildern (G40). „Text aus Bild kopieren“ schreibt nur `public.utf8-plain-text` und wird wie jede
  eigene Kopie nicht erneut aufgenommen.
- **Protokoll (G8):** nur Anzahl Bilder, Dauer und Anzahl mit Text; nie Text oder Länge je Bild; Vision-Fehler ohne
  Fehlertext.
- **STRIDE:** *T* präpariertes Bild → nur ImageIO + Vision im Prozess, Ergebnis reiner Text, nie gerendert. *I* Bildtext
  macht Bilder sichtbarer über die Suche → Geheimnis-Filter, Tresor nie, `sharingType = .none` unverändert, Chiffrat
  auf der Platte. *D* große/viele Bilder → Verkleinern, seriell, `.background`, einmal je Eintrag, Textdeckel.
  *S/R/E* nicht berührt.

### G51 – Geschwindigkeitstest: ein Systemprogramm, nur auf Klick (neu, 2026-11-15, 0.28.0)
- **Was:** Ring-Taste „Geschwindigkeitstest“ (ab Werk aus) startet `/usr/bin/networkQuality -c -M 20` und zeigt Download,
  Upload, Latenz und Antwortfähigkeit in der großen Insel. Spec: `specs/2026-11-15-gnotchi-0.28.0-tasten-ring.md` (A3).
- **Prozess:** `Process` mit **festem absolutem Pfad**, **festen Argumenten** (keine Nutzereingabe, keine Shell, kein
  `PATH`), Eingang und Fehlerausgabe auf `/dev/null`. Ein Lauf gleichzeitig (`state == .running` → zweiter Start wird
  ignoriert). **Zeitgrenze** 60 s (`terminate`), `-M 20` begrenzt die Messzeit (gemessen 15.11.: ohne `-M` 45 s und über
  1 GB Datenverkehr). **Ausgabegrenze** 64 KB: Überschreitung beendet den Prozess und meldet einen Fehler.
- **Auswertung:** JSON, nur vier Felder (`dl_throughput`, `ul_throughput`, `base_rtt`, `responsiveness`), nur endliche,
  nicht negative Zahlen bis 1 Tbit/s; alles andere → „Kein Ergebnis“. Angezeigt wird nur, was `parse` liefert, per
  `Text(verbatim:)`.
- **Netz (neu, eine Ausnahme von „nichts verlässt den Mac“):** Apples Testserver (`*.aaplimg.com`), **nur während eines
  vom Nutzer gestarteten Laufs**, bis zu 20 s. Das Ergebnis steht nur im Arbeitsspeicher, nichts wird gespeichert oder
  protokolliert. README und Hilfe nennen den Verkehr.
- **STRIDE:** S Server-Antwort gefälscht → nur Zahlen im Anzeige-Bereich, kein Code · T – · R – · I Apple sieht Ihre
  IP und den Test (wie bei „Systemeinstellungen → Netzwerkqualität“) · D hängender Prozess → Zeitgrenze 60 s ·
  E keine neue Freigabe, kein Aufruf mit Nutzerdaten.

### G52 – Tasten-Ring: keine neue Freigabe; Mikrofon stumm, Bildschirmfoto, Batterie (neu, 2026-11-15, 0.28.0)
- **Ring:** reine Darstellung und Plätze (`Ring`, getestet). Die Tasten benutzen vorhandene Funktionen; **kein** neuer
  Ereignis-Mithörer (G1/G48): Die Zuklapp-Fläche kommt aus Rechnungen, nicht aus Ereignissen. Gespeichert wird nur eine
  Liste fester Kennungen (`ringButtons`, unbekannte Werte fallen weg, getestet).
- **Mikrofon stumm:** Standard-Eingabegerät über Core Audio, Eigenschaft „Stumm“, sonst Eingangslautstärke 0, sonst nicht
  nutzbar. **Gemessen 15.11. (MacBook, nur lesend):** eingebautes Mikrofon hat beides, setzbar; das iPhone-Mikrofon
  (Continuity) keins. Keine Freigabe nötig (Eigenschaft des Geräts). Zustand kommt aus dem Gerät (Property-Listener nur
  am Standard-Eingang und dessen Stumm/Lautstärke, nur solange die Taste gebraucht wird, Umhängen nur beim Gerätewechsel).
  **Nie stumm hängen lassen:** `setActive(false)` (Taste aus, Beenden über `stopNotch`) stellt wieder laut, **nur** wenn
  Gnotchi stummgeschaltet hat; fremdes Stummschalten (Systemeinstellungen) bleibt. Gerätewechsel vergisst die eigene
  Stummschaltung. **Restrisiko:** Stürzt Gnotchi ab, bleibt das Mikrofon stumm (Zustand liegt im Gerät, nicht in Gnotchi);
  die Taste erscheint beim nächsten Start wieder und zeigt „stumm“. Ein Tippi-Diktat bei stummem Mikrofon nimmt Stille auf.
- **Bildschirmfoto:** öffnet die **Screenshot-App** des Systems (`NSWorkspace`); Gnotchi bekommt keine
  Bildschirmaufnahme-Freigabe und startet kein `screencapture`.
- **Batterie (Ruhe-Insel):** `IOPSCopyPowerSourcesInfo` plus `IOPSNotificationCreateRunLoopSource`, **ohne Freigabe**, nur
  die eingebaute Batterie, nur Prozent und Ladezustand, nur Arbeitsspeicher. Zubehör-Akkus (Bluetooth) bewusst nicht.
- **Einstellungen:** „Mikrofon-Taste immer zeigen“ und „Batterie in der Ruhe-Insel“ ab Werk aus. Neue Tasten mit
  Nebenwirkung (Mikrofon, Bildschirmfoto, Geschwindigkeitstest) ab Werk aus.
- **STRIDE:** S – · T `defaults write` mit Fremdwerten → Positivliste · R – · I Batterie und Mikrofonzustand nur lokal ·
  D Listener-Last gemessen klein (ein Eintrag je Gerät) · E Mikrofon-Zustand ändern nur auf Klick, Rückweg beim Beenden.

### G53 – Meeting-Leiser: fremde Lautstärke ändern, nie leise hängen lassen (neu, 2026-11-15, 0.29.0)
- **Was:** Nutzt eine gewählte Meeting-App das Mikrofon (Teams, Zoom, FaceTime, Webex, Slack ab Werk in der Liste, weitere
  wählbar), senkt Gnotchi die Lautstärke von **Spotify und Musik** auf 20/30/50 % und blendet sie danach zurück. Ab Werk aus.
  Spec: `specs/2026-11-15-gnotchi-lautstaerkemixer-meeting-leiser.md` Stufe 1. Kein Tap, kein Mitschnitt, keine neue Freigabe.
- **Auslöser:** `PrivacyMonitor` kennt die Mikrofon-Apps schon (Core Audio, ohne Freigabe). Verglichen wird der **Anzeigename**
  genau (ohne Groß/Klein, kein Teilstring) mit der Liste. Eine fremde App, die sich „Microsoft Teams“ nennt, könnte die Musik
  leiser machen – mehr nicht (nur eine Lautstärke, kein Datenfluss).
- **AppleScript:** Skript nur aus den **festen Bundle-IDs** `com.spotify.client`/`com.apple.Music`, der Wert ist eine auf
  0…100 begrenzte Ganzzahl; keine Nutzereingabe im Skript. 3-s-Zeitgrenze, `if … is running`, startet nie eine App. **Nur wenn
  macOS die Steuerung schon erlaubt hat** (`AEDeterminePermissionToAutomateTarget(askUserIfNeeded: false)`): kein Dialog
  mitten im Meeting. Fehlt die Erlaubnis, bleibt diese App unverändert, die Einstellungen sagen es.
- **Nie leise hängen lassen:** Erst **merken** (Bundle-ID → [vorher, gesenkt] in den Einstellungen, geprüft: nur Spotify/Musik,
  0…100, gesenkt ≤ vorher), dann senken. Wiederherstellen: Meeting zu Ende, Schalter aus, **Beenden** (synchron), **nächster
  Start**. Ein Wächter prüft alle 5 s, solange ein Meeting läuft **oder** etwas gemerkt ist (läuft der Player nicht, bleibt
  es gemerkt, bis er wieder läuft). **Ändert Michael die Lautstärke selbst** (weiter als ±3 vom gesenkten Wert), gilt sein
  Wert; Gnotchi überschreibt ihn nie.
- **Nie blockieren (Fund 15.11., Absturzberichte):** `AEDeterminePermissionToAutomateTarget` hat keine Zeitgrenze und hing zweimal dauerhaft auf dem
  Hauptthread (Aufrufer `NowPlayingModel.refreshExtrasIfAllowed`, seit 0.17; mein Mixer und der Leiser hätten dieselbe Stelle häufiger getroffen). Die
  Abfrage läuft jetzt **nur** in `AutomationStatus` auf einer Hintergrund-Warteschlange und liefert einen Zwischenspeicher (unbekannt = nein);
  `mayRead`, `volume`, `volumeSync` und die Einstellungen lesen nur noch daraus. Blockiert sie dauerhaft, bleibt die Steuerung aus, statt die
  App einzufrieren. Beim Beenden wird nie auf sie gewartet.
- **Nie auf 0:** Gesenkt wird höchstens bis 1, bei 0 oder 1 nichts (das wäre stumm, nicht leiser; Fund des Tests).
- **Restrisiko (hingenommen):** Stürzt Gnotchi im Meeting ab und Spotify bleibt leise, stellt der nächste Start wieder her;
  bis dahin bleibt es leise. Spotify Connect (Ton auf anderem Gerät): `sound volume` wirkt auf den Spotify-Client, ob auch auf
  das Zielgerät, ist **nicht gemessen**. Mehrere Ausgabegeräte (Mac mini: Teams auf eigenem Lautsprecher) werden noch
  **nicht** unterschieden, die Spec-Regel „nur bei gleichem Gerät“ folgt nach der Messung am Mac mini.
- **Persistenz:** Neu gespeichert werden die gewählten Meeting-**Namen** (`meetingApps`, höchstens 32, geprüft) und die
  gemerkte Lautstärke (`meetingDuckSaved`). Welche Apps in diesem Lauf das Mikrofon genutzt haben (`micAppsSeen`, für die
  Auswahl), steht nur im Arbeitsspeicher.
- **STRIDE:** S Name gefälscht → s. o. · T Fremdwerte in den Einstellungen → geprüft, Rückfall · R – · I keine neuen Daten
  nach außen · D Wächter 5 s, nur mit Meeting oder gemerktem Wert, AppleScript nur bei laufender App · E keine neue Freigabe.

### G54 – Mixer und Menüleisten-Popover: Standard-Core-Audio, nur auf Klick (neu, 2026-11-15, 0.30.0)
- **Was:** Das Menü des Menüleisten-Symbols ist ein Popover (Fenster-Stil) mit den Reitern **Mixer** und **Funktionen**. Der Mixer
  zeigt Ausgabe, Systemtöne und Mikrofon (Gerät, Lautstärke, Stumm) und eine Zeile je App mit Ton samt Gerät und Übertragungsart
  (eingebaut, Bluetooth, AirPlay, USB). Spec: `specs/2026-11-15-gnotchi-lautstaerkemixer-meeting-leiser.md` (Darstellung).
- **Keine neue Freigabe, kein Tap:** nur öffentliche Core-Audio-Eigenschaften (Standardgeräte, Lautstärke, Stumm,
  Prozessliste mit Ausgabegerät). Gemessen 15.11. am MacBook: Hauptkanal Lautstärke und Stumm des Lautsprechers setzbar; das
  Ausgabegerät je Prozess ist ohne Freigabe lesbar. Geräte ohne Hauptkanal: Mittel aus Kanal 1/2 lesen, beide setzen.
- **Ändern nur auf Klick oder Ziehen:** Lautstärke, Stumm und Standardgeräte (Ausgabe, Systemtöne, Eingabe). Ein Gerät wird nur
  gesetzt, wenn es in der frischen Geräteliste steht (`MixerAudio.setDefault`). Werte werden auf 0…1 bzw. 0…100 begrenzt.
- **App-Regler nur für Spotify und Musik:** AppleScript `sound volume` wie G53 (feste IDs, 3 s, nur bei schon erlaubter
  Steuerung, nie ein Dialog). Beim Ziehen **höchstens ein Aufruf je App gleichzeitig, immer mit dem neuesten Wert** (kein Stau
  von Apple Events). Alle anderen Apps zeigen nur ihr Gerät; ein Regler je App braucht Prozess-Taps und eine eigene Freigabe
  (Mixer Stufe 2, Spike 15.11. bestanden).
- **Abfrage nur bei sichtbarem Popover:** `MixerModel` pollt alle 1,5 s, **solange das Popover-Fenster sichtbar ist**
  (`WindowVisibility`, KVO auf `NSWindow.isVisible`; SwiftUI meldet `onDisappear` bei Fenster-Menüs nicht zuverlässig). Kein
  Dauer-Beobachter, kein Listener.
- **Prozesse:** Nur Prozesse, die gerade Ton ausgeben, nur solche in einer App (kein Systemdienst), nicht Gnotchi selbst;
  Prozesse derselben App werden zusammengefasst (höchstens 12 Zeilen). App-Namen aus dem lokalen Programmpaket, nie aus dem
  Netz; Gerätenamen vergibt der Nutzer frei → `Text(verbatim:)`.
- **Popover-Funktionen:** dieselben Aktionen wie der Ring (Timer, Wach bleiben, Bildschirmfoto, Geschwindigkeitstest), alle nur
  auf Klick; Geschwindigkeitstest wie G51.
- **Mixer auch in der Insel (Michael 15.11.: „auch in der normalen Notch erreichbar“):** Ring-Taste „Mixer“ (rechts, ab Werk an) zeigt dieselbe Ansicht
  groß in der Insel (`BigContent.mixer`, zwei Spalten, 330 pt hoch). **Ein** `MixerModel` für Popover und Insel; die Abfrage läuft, solange
  mindestens einer von beiden ihn zeigt (`setVisible`, je Besitzer), sonst nicht. Keine neue Berechtigung.
- **Wegfall:** Tastenkürzel des alten Menüs (⌘, ⌘Q) gibt es im Fenster-Stil nicht mehr.
- **STRIDE:** S – · T Fremdwerte → Begrenzung, Positivliste der Geräte · R – · I Namen laufender Apps nur lokal im Popover ·
  D Abfrage nur bei sichtbarem Popover, AppleScript nur bei laufendem Player · E keine neue Freigabe.

### G55 – Mixer Stufe 2: Prozess-Taps, die schwerste Freigabe (neu, 2026-11-15, 0.30.0)
- **Was:** Einstellung „Lautstärke je App (Audio-Aufnahme)“, **ab Werk aus**. Eingeschaltet bekommt im Mixer jede App mit Ton einen Regler
  von 0 bis 200 %. Ein **Prozess-Tap** (`AudioHardwareCreateProcessTap`, Geräte-Tap, privates Aggregat-Gerät) greift den Ton der App im
  Arbeitsspeicher ab, schaltet das Original stumm und gibt ihn mit Verstärkung auf demselben Gerät wieder aus. Spec und
  `rafter-secure-design`-Antworten: `specs/2026-11-15-gnotchi-mixer-stufe2.md`. Michael: „auch lauter“ (Weichbegrenzer).
- **Die Freigabe:** „Audio-Aufnahme“ (TCC, `NSAudioCaptureUsageDescription`, Text im Einstellungs- und im macOS-Dialog nennt den Zweck).
  Sie erlaubt Gnotchi, **den Ton jeder App mitzuhören**; es ist die weitreichendste Freigabe, die Gnotchi je angefragt hat. Deshalb: ab Werk aus,
  nie automatisch, macOS fragt erst beim **ersten Ziehen** eines App-Reglers. **Zu messen (Mess-Fassung):** ob zusätzlich die Berechtigung
  `com.apple.security.device.audio-input` nötig ist; wenn ja, Positivliste G12 und `entitlement-gate.sh` anpassen.
- **Tap nur, solange er etwas tut:** Ein Tap existiert nur, solange der Regler **nicht auf 100 %** steht (Einrasten ±3 %, `MixerRows.snap`).
  Bei 100 %, beim Ausschalten der Einstellung, bei Gerätewechsel und beim Beenden werden **alle** Taps zerstört, die App spielt wieder direkt.
  Im Normalzustand hört Gnotchi **nichts** mit, auch bei eingeschalteter Einstellung. Höchstens 6 Taps gleichzeitig.
- **Ton:** nur Arbeitsspeicher, nie in eine Datei, nie ins Netz, **nie protokolliert** (Protokoll nur Anzahl und OSStatus, nie App- oder
  Gerätename, nie Pegel). Der Echtzeit-Rückruf kopiert und multipliziert (`TapMixer.render`, ohne Speicherzuweisung, ohne Sperre); er kennt
  **keinen Pegel und kein Spektrum**. Einzige Auswertung: ein Wahrheitswert „kam je ein Wert ≠ 0?“ (`GainCell.sawSignal`), damit eine **fehlende
  Freigabe** auffällt (macOS liefert dann Nullen statt eines Fehlers): Kommt innerhalb von 1,5 s nichts an, wird der Tap abgebaut und die Zeile
  zeigt „Kein Ton angekommen: Prüfe die Freigabe“. Die App spielt dabei unverändert.
- **Nie stumm hängen lassen:** Tap und Aggregat-Gerät gehören dem Prozess: **Beenden oder Absturz zerstört sie** (Beenden gemessen im Spike;
  Absturz **in der Mess-Fassung zu messen**). Gerätewechsel (Standard-Ausgang, Geräteliste) und Wegfall der App-Prozesse zerstören den Tap sofort
  (Core-Audio-Beobachter nur, solange Taps leben); eine Karenzzeit von 1 s nach dem eigenen Anlegen/Zerstören verhindert, dass die Meldung des
  eigenen privaten Aggregat-Geräts den frischen Tap abbaut (`shouldReact`, getestet). Jeder Fehler beim Aufbau → kein Tap, App unverändert, Hinweis.
- **Begrenzer (lauter):** Verstärkung 0…2. Bei g ≤ 1 nur Multiplikation (bitgenau skaliert, auch Spitzen über 1,0); darüber Weichbegrenzer ab
  Amplitude 0,8 (`tanh`-Knie, nie ≥ 1,0, stetig, monoton – getestet). Lauter als das Quellmaterial gibt es nur mit Kompression bei lauten Stellen.
- **Gerät:** Nur Apps, die auf **genau einem** bekannten Ausgabegerät spielen, bekommen einen Regler (sonst unklar, wohin der Ton muss). Kanalzahl-
  Abgleich je Gerät (mono → Stereo und zurück, getrennte Puffer) getestet; **echte Geräte außer dem MacBook-Lautsprecher nicht gemessen**.
- **Prozessliste ändert sich (neuer Browser-Tab, neuer Helfer):** Sonst zeigte der Regler 50 %, und die neue Quelle spielte mit 100 %. Bei jeder
  Änderung der Prozessliste, solange ein Tap lebt, führt der Mixer das Ziel nach (`retargetTaps`, Tap nur bei geändertem Ziel neu). Fund
  `/code-audit` 15.11.
- **Gerätewechsel ist sichtbar:** Der Regler springt auf 100 % **mit Hinweis** „Gerät gewechselt …“ (`Failure.reset`), nicht still.
  **Ohne Beobachter kein Tap:** Schlägt die Anmeldung der Core-Audio-Beobachter fehl, wird der Tap gar nicht erst behalten. Leeres Ziel → `noTarget`.
- **Gemessen 15.11. (Michael, Mess-Fassung am MacBook): „Funktioniert“.** Der Regler je App arbeitet ohne die Berechtigung `device.audio-input`; die
  Entitlements bleiben bei vier. Einzelbefunde zu Dialog, Gerätewechsel und Absturz nannte Michael nicht; sie gelten als nicht beanstandet, aber nicht
  einzeln protokolliert.
- **Zu messen (nur am echten System, Mess-Fassung):** Dialog und Text für Gnotchi; Verweigern; Absturz mit laufendem Tap (`kill -9`); Gerätewechsel;
  Bluetooth/AirPlay/USB; Teams-Gerät (mono); kopiergeschützte Inhalte; drei Taps gleichzeitig (CPU).
- **STRIDE:** S Ziele kommen aus Core Audio, nicht aus Eingaben · T Verstärkung auf 0…2 begrenzt, Prozess-IDs nur aus der aktuellen Liste, Aggregat
  privat · R kein Protokoll mit Inhalt, Zustand in der Zeile sichtbar · **I Hauptrisiko: Mithören** → ab Werk aus, nur bei Regler ≠ 100 %, nie
  gespeichert/gesendet/protokolliert, keine Analyse · D hängender Tap → zerstören statt weiterlaufen, Wächter bei fehlendem Ton · E die Freigabe ist
  die Erhöhung; sie gilt Gnotchi, kein Hilfsprogramm und kein Befehl von außen erreicht den Tap-Motor.

### G56 – Ersatzquelle für Spotify/Musik (neu, 2026-11-15, 0.30.0)

- **Anlass (gemessen 15.11.):** Spotify gab hörbar Ton aus, macOS führte als Now-Playing-Client aber einen pausierten Browser; die Insel zeigte nichts, die Medientaste ging an den Browser.
- **Was:** Meldet der Adapter nichts Spielendes und ist Spotify oder Musik laut Core Audio hörbar (`kAudioProcessPropertyIsRunningOutput`, nur gelesen, keine Freigabe), fragt Gnotchi die App per AppleScript – derselbe Weg und dieselben Konstanten-Skripte wie der Rückfall G7.
- **Grenzen:** nur die zwei festen Bundle-IDs · nur wenn die Automation für die App **schon erlaubt** ist (`AutomationStatus`, Zwischenspeicher, nie ein neuer Dialog, nie ein Start der App) · zwei Treffer in Folge (~3 s) · Prüfung im 3-s-Takt, nur solange Spotify/Musik laufen, Core Audio nicht auf dem Hauptthread · Ende, sobald der Adapter selbst Wiedergabe meldet, die App endet oder 10 s Pause · keine Inhalte im Protokoll.
- **Neue Freigabe:** keine. **Zu messen:** Spotify spielen, Browser pausiert → Titel in der Insel, Medientaste.
- **Erlaubnis (gemessen 15.11.):** `AEDeterminePermissionToAutomateTarget` hängt für Spotify immer, auch mit „nicht fragen“ (Chromium-App beantwortet den Vorab-Ruf nicht), und mit „fragen“ zeigt es aus dem Hintergrund keinen Dialog. Deshalb: Knopf „Spotify jetzt erlauben“ (Einstellungen → Wiedergabe) schickt einen harmlosen Lesebefehl (`player state`) – so fragt macOS. Ein echtes Ja oder Nein wird lokal gemerkt (`automationGranted.<id>`, UserDefaults, nie gesendet). Die Prüfung wartet höchstens 3 s, höchstens eine hängende je App, nicht laufende Apps werden gar nicht abgefragt.
- **Merker veraltet (Fund /code-audit 15.11.):** Verweigert macOS später (-1743, z. B. Entzug in den Systemeinstellungen), vergisst Gnotchi die Zustimmung sofort und beendet den Ersatz (`onDenied` → `forget`); danach kein Wiederholen und kein Dialog. Nach einem `tccutil`-Reset ohne Verweigerung kann macOS beim nächsten Ersatz-Befehl einmal fragen – der Knopf ist dann der saubere Weg.

### G57 – Warnton-Lautstärke im Mixer (neu, 2026-11-16, 0.33.0)

- **Was:** Unter „Systemtöne“ im Mixer steht ein Regler 0…100 % für die Warnton-Lautstärke (Systemeinstellungen → Ton →
  „Warntonlautstärke“). Gelesen mit `alert volume of (get volume settings)`, gesetzt mit `set volume alert volume N`.
- **Neue Freigabe:** keine. Beides sind Standardbefehle von AppleScript ohne Zielprogramm (`tell application` kommt nicht vor, getestet);
  es gibt keinen Automation-Dialog. Entitlements bleiben bei vier.
- **Eingabe:** Die Skripte sind feste Texte. Eingesetzt wird nur eine auf 0…100 begrenzte Ganzzahl (`clamp`, getestet auch mit
  `Int.max`/`Int.min`); nie ein Wert aus Datei, Netz oder Eingabe. Kein `do shell script` (getestet).
- **Hauptthread:** Lesen und Setzen laufen auf einer Hintergrund-Warteschlange, höchstens 3 s (`with timeout`). Beim Ziehen
  höchstens ein Aufruf gleichzeitig, immer mit dem neuesten Wert. Der Mixer liest nur, solange er sichtbar ist.
- **Fund /code-audit 16.11.:** NSAppleScript verträgt gleichzeitige Aufrufe nicht (gemessen: 320 Aufrufe aus 8 Threads, 1 Fehler). Lesen und
  Setzen laufen deshalb über **eine** serielle Queue. Die Tests setzen nie die echte Lautstärke (Setter ist ersetzbar, `Recorder`).
  Nach dem Lesen wird `holdUntil` erneut geprüft, der Regler springt beim Ziehen nicht zurück.
- **Folge:** Der Regler ändert eine Systemeinstellung des Nutzers (dauerhaft, wie in den Systemeinstellungen), nicht nur für Gnotchi.
  Es gibt keinen Rücksetz-Mechanismus beim Beenden; das ist gewollt, es ist dieselbe Einstellung wie in macOS.
- **STRIDE:** S/T festes Skript, Wert begrenzt · R/I kein Protokoll mit Werten, nichts gesendet · D Zeitgrenze, nie Hauptthread ·
  E keine neue Freigabe. Zu messen: Regler ziehen → Systemeinstellungen → Ton zeigt denselben Wert.

### Deep-Audit 16.11. (0.33.1): Ergebnis, behobene und offene Funde

Drei unabhängige Prüfer (Korrektheit/Robustheit, Sicherheit, Performance/Stabilität) lasen den Code seit 0.27.0, nur lesend. Ihre Funde
wurden einzeln im Code nachgeprüft. Keine kritischen oder hohen Funde.

**Behoben in 0.33.1 (im Code bestätigt, mit Tests wo möglich):**
- Tap-Motor: Stirbt nur ein Audio-Helfer der App (Browser-Tab zu), wird der Tap mit den übrigen Prozessen neu aufgebaut statt still
  abgebaut (`trimmed`, getestet). Vorher fiel die App unbemerkt auf 100 % zurück.
- Mikrofon-Stumm: Beim Wechsel des Standard-Mikrofons stellt Gnotchi das **alte** Gerät wieder laut, wenn es selbst es stumm gemacht hatte
  (vorher blieb es stumm, die Zusage „beim Beenden wird entstummt“ griff dann nicht). Getestet mit zwei Geräten.
- Mixer: Zeichnet nach den langsamen Abfragen nicht mehr mit altem Stand über (zweite `holdUntil`-Prüfung). Die Core-Audio-Abfrage läuft
  nicht mehr auf dem Hauptthread (Nachbau-Messung des Prüfers: 60–70 ms je Durchlauf, Spitzen > 250 ms bei vielen Audio-Prozessen).
- Automation entzogen (-1743) im Mixer-Pfad: Merker und Zwischenspeicher werden gelöscht, die Einstellungen zeigen nicht mehr „erlaubt“.
- Widget: `hasCover` nur, wenn das Cover wirklich geschrieben ist; nie ein altes Cover zum neuen Titel. `clear()` läuft nicht mehr jede
  Sekunde ohne Wirkung.
- Meldung „Kein Ton angekommen“ nennt jetzt auch die Pause als häufigere Ursache. **Die Abbau-Frist (1,5 s) bleibt unverändert:** Sie ist die
  Zusage „nie stumm hängen lassen“ (der Tap läuft mit `mutedWhenTapped`). Offen: Ob ein pausierender Player den Tap wegen der Frist
  abbaut, ohne dass die Freigabe fehlt, ist Absicht, kein Fehler; ein Aufweichen braucht eine Messung mit echtem Gerät.

**Dokumentabweichungen (Doku an den Code angepasst, Stand 16.11.):**
- G39: Im Code ist `touchIDAuthenticationAllowableReuseDuration = 0` (`ClipboardKeys.swift:54`), nicht 300. Die 5 Minuten zählt Gnotchi
  selbst (Angabe des Prüfers). Das Verhalten ist nicht schwächer als beschrieben.
- G37: Es gibt **keinen Stundentakt** für das Abräumen. Abgeräumt wird beim Start und bei jedem neuen Eintrag (`prune`); ohne neue Kopie
  bleiben abgelaufene Einträge liegen. `pruneSecrets` läuft alle 5 s.
- G39 „beim Beenden geleert“ gilt nur für geordnetes Beenden, nicht nach Absturz, SIGKILL oder Stromausfall.

**Offen, Produktentscheidung oder Messung nötig (nicht geändert):**
- 🟡 **Insel in der Bildschirmfreigabe sichtbar:** Nur das Zwischenablage-Panel hat `sharingType = .none`. Die Insel zeigt bei Teams/Zoom-
  Freigabe Mitteilungstexte, Claude-Befehle (bis 120 Zeichen) und Anrufernamen. Fix wäre `sharingType = .none` am Insel-Panel;
  Preis: Die Insel erscheint auch in eigenen Screenshots und Aufnahmen nicht mehr. Entscheidung Michael.
- 🟡 **Fehlender Schlüssel im Schlüsselbund:** `loadOrCreate` legt bei `errSecItemNotFound` still einen neuen Schlüssel an, auch wenn
  schon Chiffrat im Verlauf liegt (z. B. Datenbank per Time Machine auf einen anderen Mac). Alle Einträge sind dann unlesbar, nur ein
  Protokolleintrag. Fix: Nur anlegen, wenn der Speicher leer ist, sonst Problemmeldung. Berührt Schlüsselbund-Abläufe, vor dem Umbau mit
  einer Mess-Fassung prüfen.
- ⚪ Claude-Hook zeigt auf den absoluten Pfad des laufenden Programms, ohne Prüfung des Ortes (DMG, flüchtiger Pfad).
- ⚪ `SecretDetector` erkennt nur die ganze getrimmte Kopie, nicht `"ghp_…"` oder `KEY=sk-…` (Bildtext zerlegt weiter; bewusste Entscheidung
  vom 26.10.).
- ⚪ Mitteilungs-Banner werden über den angezeigten App-Namen zugeordnet, nicht über die Absender-Kennung (Phishing in der Notch, knappes
  Zeitfenster).
- ⚪ Verschobene/gelöschte Verlaufseinträge bleiben als altes Chiffrat in SQLite-Freiseiten/WAL (kein `secure_delete`); Vermutung des
  Prüfers, nicht an den Dateien gemessen.
- ⚪ Zwischenablage-Formate werden synchron auf dem Hauptthread gelesen, die Größenprüfung folgt erst danach.
- Performance-Backlog (Vermutung/Nachbau, nicht in der App gemessen): Zwischenablage-Suche holt je Tastendruck alle Einträge (~50 ms bei
  1 000 Texten), Insel-Refresh bei jedem App-Wechsel (~29 ms), Tap-Aufbau auf dem Hauptthread, Start-Entschlüsselung des Verlaufs, ~14
  Timer-Wakeups pro Sekunde im Ruhezustand.
- **Nicht gemessen (Hardware nötig):** Hat das Ausgabegerät selbst Eingänge (USB-Headset, AirPods), könnte `inData` des Aggregats zuerst
  Mikrofon-Kanäle enthalten (falscher Ton im Regler). Vermutung des Prüfers (~60 %), mit echtem Headset messen.
- Randfall: Echte Geräteänderung innerhalb von 1 s nach dem Anlegen/Zerstören eines Taps wird ignoriert (Karenzzeit gegen das eigene Aggregat).

### G58 – Insel unsichtbar in Bildschirmfreigabe und -aufnahme (neu, 2026-11-16, 0.34.0)

- **Anlass:** Deep-Audit 16.11. Nur das Zwischenablage-Panel hatte `sharingType = .none` (G40). Die Insel zeigt Titel und Text von
  Mitteilungen (G29), Claude-Befehle bis 120 Zeichen (G34) und Anrufernamen; bei Teams-/Zoom-Freigabe sah das Publikum sie.
- **Was:** `IslandPanel` setzt `sharingType = .none` im eigenen `init`. Das gilt für jedes Insel-Fenster (klein, groß, weitere
  Bildschirme); kein Aufrufer kann es vergessen. Getestet für beide Erzeugungswege.
- **Preis:** Die Insel erscheint auch in eigenen Bildschirmfotos und -aufnahmen nicht mehr (Entscheidung Michael 16.11.). Nicht betroffen:
  das Menüleisten-Fenster mit dem Mixer, das Zwischenablage-Panel (schon G40), Plattenspieler-/Sperrbildschirm-Fenster (zeigen nur Musik).
- **Gemessen 16.11. (Michael, macOS 27.2.1, Mac mini):** QuickTime-Bildschirmaufnahme (ScreenCaptureKit) mit aufgeklappter Insel →
  **Insel in der Aufnahme unsichtbar.** Damit wirkt `sharingType = .none` auf diesem System auch gegen ScreenCaptureKit.
- **Vorbehalt:** Foren-Berichte (Apple Developer Forums, Thread 792152 und 808016) melden, dass `.none` ab macOS 15.4 von ScreenCaptureKit
  nicht zuverlässig beachtet wird. Das Verhalten hängt von der macOS-Version ab und ist nur ein Hinweis an die Aufnahme-App, keine
  Garantie. **Nicht gemessen:** Teams, Zoom und andere Apps mit eigener Aufnahmetechnik; ein anderer Mac mit anderer macOS-Version. Nach
  einem macOS-Update erneut mit QuickTime prüfen.


### G59 – Stream Deck: Befehle von genau einem geprüften Absender (neu, 2026-11-17, unveröffentlicht)

Spezifikation und Messungen: `specs/2026-11-17-gnotchi-stream-deck-plus.md` (M1, M2, M4, M6 bestanden, M3 teilweise).

- **Was neu ist:** Erstmals darf etwas anderes als ein Klick des Nutzers Gnotchi steuern (Lockerung von G13). Über `deck.sock`
  nimmt Gnotchi Befehle an: Lautstärke je App ±, stumm, Play/Pause, Weiter, Zurück.
- **Absender:** Nur, wenn (1) der Peer per Audit-Token die Anforderung Developer ID + `dev.mwlr.gnotchi.deck` + Team `LTKJ6Z2VYB`
  erfüllt **und** (2) sein Elternprozess `com.elgato.StreamDeck` mit Team `Y93VXCB8Q5` ist. Gemessen 17.11.: dasselbe echte Plugin,
  aus der Shell gestartet, wird abgelehnt (Elternprüfung −67050). Elterncode per PID (für den Elternprozess gibt es kein
  Audit-Token); Restrisiko PID-Wiederverwendung zwischen Abfrage und Prüfung, angenommen, weil es Code-Ausführung als Nutzer
  voraussetzt. Das Plugin prüft umgekehrt Gnotchis Developer-ID-Signatur, bevor es etwas sendet.
- **Befehle:** feste Liste, Schema mit Grenzen (`delta` −20…20, Bundle-ID nach Muster, höchstens 8 beobachtete Apps), höchstens
  50 Befehle/s, eine Verbindung. Kein Befehl startet Apps, öffnet URLs, spult oder schickt Apple Events an andere Ziele als die
  fest verdrahteten Spotify und Musik (G7). Browser nur über MediaRemote und nur, wenn sie die aktive Quelle sind; einzige Ausnahme: YouTube in Helium über den Schalter „Browser-Tab“ (Punkt 10 unten).
- **Rückkanal:** App-Name, Prozent, stumm, spielt, Zustand und – **bewusst, Entscheidung Michael 17.11.** – Titel und Interpret
  (je höchstens 200 Zeichen, bereinigt, kein Cover). Damit kennt Elgatos Stream-Deck-App, was gerade läuft. Gemessen (M6):
  Stream Deck schreibt `setFeedback`/`setTitle`-Inhalte nicht in seine Protokolle. Es führt aber je Plugin eine eigene
  Protokolldatei → das Plugin schreibt **nie** etwas auf stdout/stderr, nur `os_log` mit festen Texten.
- **Gemerkte Lautstärken (Erweiterung G14):** `appGains` in UserDefaults, Bundle-ID → Prozent (0–200 ohne 100), höchstens
  50 Einträge, beim Lesen validiert. Ein gemerkter Wert setzt ohne neuen Klick einen Tap auf – nur bei eingeschalteter
  „Lautstärke je App“; Werte ≤ 5 % nie automatisch (nie stumm hängen, G53). Stummschalten am Stream Deck wird nicht gemerkt.
- **Einstellung „Stream Deck“ ab Werk aus;** aus = kein Socket. Sie erweitert keine Freigabe. „Plugin installieren“ übergibt ein
  im Prozess gepacktes Paket (libarchive, wie G32) an Stream Deck; Gnotchi schreibt nie in Elgatos Ordner.

**Nachtrag 0.36.0 (17.11., Stufe 2 „Lautsprecher je App“):**
- Neuer Befehl `route(app, device)`: Geräte-UID nur druckbares ASCII ≤ 200, Gnotchi prüft sie gegen die **frische**
  Ausgabeliste (G20); `nil` = zurück aufs eigene Gerät. Wirkt nur mit „Lautstärke je App“ und erteilter Freigabe – derselbe
  Prozess-Tap wie G55, das private Aggregat-Gerät gibt auf dem Zielgerät aus statt auf dem eigenen.
- Rückmeldung bekommt zusätzliche Felder (`outputs`, `output`, `canRoute`, `needsCapture`), keine neue Nachrichtenart –
  ein Plugin 0.35 ignoriert sie. Gerätenamen sind keine Hördaten; sie gehen an Elgatos App wie der Titel.
- Gemessen (M5): Umleitung hält; nach `kill -9` von Gnotchi spielt die App von selbst wieder auf ihrem Gerät (macOS räumt
  privates Aggregat und Tap mit dem Prozess ab). Gerätewechsel hebt Umleitungen auf (G55, nie hängen lassen).
- Gefunden: macOS 27 fragt bei Gnotchi **nicht** von selbst nach der Freigabe für Systemaudio; ohne sie liefert der Tap Stille,
  der Wachhund baut nach 1,5 s ab (gewollt). Hinweise in Mixer, Einstellungen und auf der Leiste nennen den Weg zum Eintragen.
- Umleiten protokolliert jeden Abbruchgrund (ohne Geräte- oder App-Namen, G8), damit es nie still scheitert.

**Nachtrag 0.38 (18.11., Tasten „Ausgabe“ und „Mikrofon“):**
- Kein neuer Befehl und keine neue Nachrichtenart: `watch` und `route` nehmen zusätzlich die festen Kennungen
  `dev.mwlr.gnotchi.system-output` / `…system-input` an der Stelle einer App (Gnotchis eigener Namensraum, keine fremde App
  trägt sie). `route` mit einer davon setzt das **Standardgerät des Macs** (Ausgabe bzw. Eingang) – dasselbe, was ein Klick im
  Mixer oder in der Insel tut, keine neue Fähigkeit und keine Freigabe. `nil` wird ignoriert.
- Geräte-UID wie bisher geprüft (druckbares ASCII ≤ 200); Gnotchi sucht sie in der **frisch** gelesenen Geräteliste (G20) und
  setzt nichts, wenn sie fehlt (Protokoll mit festem Text, ohne Gerätenamen, G8).
- Rückmeldung: Geräteliste (≤ 8, Favoriten zuerst, das eingestellte Gerät immer dabei) und das eingestellte Gerät – nur
  Gerätenamen, keine Hördaten; gehen an Elgatos App wie bei „App-Lautsprecher“. Das Einstellungsfeld des Plugins bekommt die
  Liste per `sendToPropertyInspector` und setzt Texte nur per `textContent`; gespeichert werden UID und Name des festen Geräts
  in Stream Decks eigenen Einstellungen (das Plugin prüft beides beim Lesen erneut).
- Feste App-Auswahl um Teams (`com.microsoft.teams2`) erweitert: nur Lautstärke und Umleiten über den Prozess-Tap (G55);
  Teams bekommt keine Apple Events (die gehen weiter nur an Spotify und Musik, G7).
- 2026-12-01: ebenso um Search (`com.officecommun.search`) erweitert: Lautstärke und Umleiten über den Prozess-Tap,
  Play/Pause über macOS. Kein Apple Event, nicht in der Browser-Tab-Tabelle (G59 Punkt 10, sdef nur lesend).
- 2026-12-01 (G55, Zuordnung): WebKit-Prozesse (`com.apple.WebKit.*`) außerhalb einer .app zählen für die App, die macOS über
  `responsibility_get_pid_responsible_for_pid` (libSystem, nicht dokumentiert, per `dlsym`; fehlt es → wie vorher unsichtbar)
  als verantwortlich führt. Nur WebKit, damit kein Systemdienst einer App zugeschlagen wird; Gnotchis eigener WebKit-Ton
  bleibt draußen. Gemessen am Mac mini: je App ein eigener WebKit.GPU-Prozess (Search, Mail, Outlook, Google Drive), ein Tap
  trifft also nur diese App. Kein neuer Datenfluss: nur PID und Programmpfad, wie bei allen anderen Zeilen.

#### G59 Punkt 10 – Browser-Tab als eigene Quelle (neu, 2026-11-17, unveröffentlicht)

Spezifikation, Messungen und STRIDE: `specs/2026-11-17-gnotchi-stream-deck-plus.md` (G59 Punkt 10). Code: `Gnotchi/Deck/BrowserTab.swift`.

- **Anlass:** macOS (MediaRemote) kennt nur eine aktive Quelle. Läuft Spotify, ist ein YouTube-Tab im Browser für das Deck unsichtbar
  und nicht steuerbar. Gemessen 17.11. (Mac mini, Helium, macOS 27): Helium nimmt Apple Events an; JavaScript im Tab nur, wenn
  „Darstellung → Entwickler → JavaScript von Apple Events erlauben“ an ist (sonst Fehler 12); gezieltes Pause/Play neben Spotify 10 von 10.
- **Neue Vertrauensgrenze:** Gnotchi führt JavaScript in einem Browser-Tab aus. Deshalb: eigener Schalter „YouTube in Browsern gezielt
  steuern“ (`deckBrowserTab`, bis 0.44 „…in Helium…“), **ab Werk aus**, unabhängig von „Stream Deck“. Aus = Helium bekommt nie ein Apple Event.
  Gnotchi schaltet Heliums Schalter nie selbst.
- **Nur YouTube:** JavaScript läuft ausschließlich in Tabs mit dem Host `www.youtube.com` oder `music.youtube.com` (geparste URL,
  https, ohne Zugangsdaten, nie „enthält“). Zusätzlich prüft das Skript im Tab selbst `location.hostname` und tut sonst nichts; so
  trifft ein verschobener Tab nie eine fremde Seite. Tabs werden über Heliums stabile Fenster-/Tab-IDs angesprochen
  (Positionen wandern, sobald ein anderes Fenster nach vorn kommt).
- **Feste Skripte:** Alle AppleScript- und JavaScript-Texte sind Konstanten ohne Anführungszeichen. Variabel sind nur zwei
  Ganzzahlen (Fenster-ID, Tab-ID, Bereich 1…Int32.max). Vom Deck kommt kein Text; der vorhandene Befehl `play` mit `toggle` genügt.
- **Fremde Daten:** Titel und Kanal der Seite werden auf 200 Zeichen gekürzt und bereinigt (`LiveText.sanitize`); die Antwort ist
  JSON mit Schema (`p` muss ein echter Wahrheitswert sein), Überlänge oder unbekannte Form wird verworfen.
- **Tab-Adressen** werden nur zum Filtern gelesen und danach verworfen: nie gespeichert, protokolliert oder gesendet.
- **Takt:** höchstens eine Abfrage je Sekunde, nur bei verbundenem Plugin und solange Helium auf dem Deck beobachtet wird;
  Abfragen stauen sich nicht an (auch nicht, solange der Automation-Dialog von macOS offen ist). Zeitgrenze 5 s.
- **Rückkanal:** wie bisher App-Name, Titel, Interpret, Zustand; neu das Zusatzfeld `needsBrowser` (Schalter in Helium aus oder
  Automation verweigert). Kein neuer `state`-Wert, damit ältere Plugins nicht getrennt werden. **Kein Cover** in dieser Stufe.
- **Restrisiko, bewusst angenommen:** Wer Heliums Schalter einschaltet, öffnet Helium für jedes Programm mit Automation-Freigabe,
  nicht nur für Gnotchi (JavaScript in allen Tabs, auch angemeldeten). Gnotchi kann das nicht begrenzen, nur selbst eng bleiben.
  Ohne den Schalter bleibt der Rückfall: Browser nur als aktive Quelle.
- **Noch nicht gemessen:** Weg über die echte Deck-Taste, Netz am Gnotchi-Prozess (`nettop`), mehrere YouTube-Tabs, Verhalten bei
  ausgeschaltetem Helium-Schalter im laufenden Gnotchi, Erstnutzung mit dem Automation-Dialog.
- **Stufe 2 (Cover, 17.11., Spec 10e):** Schalter `deckCover` „Cover auf dem Deck“, ab Werk aus. Code: `Gnotchi/Deck/DeckCover.swift`,
  Cover-Teil in `BrowserTab`, `DeckController.cover(_:)`, `DeckLink.pushCovers`.
  - Quelle: YouTube-Tab (Browser lädt das Artwork der Media-Session ohne Cookies, verkleinert per Canvas auf 144 px, legt die
    `data:`-Adresse in `window.__gnotchiCover`; Gnotchi liest sie eine Abfrage später und löscht die Variable) oder das Cover der
    Insel für die aktive Quelle (schon nach G6 dekodiert). Gnotchi sieht die Artwork-Adresse nie und öffnet keine Verbindung.
  - Fremdes Bild: nur `data:image/jpeg|png;base64`, ≤ 16 KB, Kopfdaten-Prüfung vor dem Dekodieren (JPEG/PNG, ein Bild, Seiten
    1…256 px), ImageIO. Gnotchi skaliert neu (≤ 144 px, nie größer) und kodiert JPEG ≤ 5000 Byte; nur das geht ans Plugin.
  - Transport: eigene Nachricht `cover` (Gnotchi → Plugin) mit eigenem Rahmen ≤ 7168 Byte; Befehle bleiben bei 512. Nur an ein
    Plugin, das im `hello` `cover: true` meldet (älteres Plugin würde den Rahmen als ungültig werten und trennen). Sende- und
    Empfangspuffer 64 KB (lokale Sockets ab Werk 8 KB, gemessen; Teil-Schreiben schließt die Verbindung). Nur bei Änderung.
  - Plugin: nur JPEG ≤ 5000 Byte angenommen, nur im Speicher, nie auf Platte oder stdout/stderr.
  - 0.37.3 (18.11.): Passt ein Cover bei 144 px auch mit Qualität 0,4 nicht in 5000 Byte, wird es in Stufen 120/96/72 px neu skaliert (Spotify 600 × 600: 6786 Byte bei 144 px → 3682 Byte bei 96 px). Grenzen unverändert, Plugin prüft sie weiter.
  - Gemessen 17.11.: Tab-Skripte 144×81 / 4182 Byte, Variable danach `undefined`; Cover an der Taste und Wechsel beim nächsten Video (Michael, Plugin 0.36.0.4); keine Netzverbindung
    am Gnotchi-Prozess (`lsof -a -i`), Plugin blieb verbunden. Restrisiko: Fetch, der nach 5 Nachfragen noch läuft, hinterlässt die
    Variable bis zum nächsten Start im Tab (eigenes Vorschaubild der Seite, harmlos).

#### G59 Punkt 10g – Mehrere Browser (neu, 2026-11-24, 0.45, unveröffentlicht)

Erweitert Punkt 10 von Helium auf Chrome, Edge, Helium und Safari. Code: `DeckBrowser` und `BrowserTab` in `Gnotchi/Deck/BrowserTab.swift`, Reihum-Takt in `DeckLink.tickBrowser`.

- **Messgrundlage (24.11., Mac mini):** Bundle-IDs aus der `Info.plist` der installierten Apps; Dialekt aus dem sdef der App. Chrome 158, Edge 158 und Helium 0.22: Chromium-Dialekt wie Punkt 10 (`execute tab id N of window id M javascript`, Fenster und Tabs mit ID). Safari 27.2: `do JavaScript … in tab N of window id M`, Fenster mit ID, **Tabs nur mit Position**.
- **Search und Firefox sind nicht steuerbar und stehen nicht in der Tabelle** (`DeckBrowser.all`, Test `testBrowserTableHasOnlyMeasuredScriptableBrowsers`). Search (`com.officecommun.search`, 1.0.19): das sdef ist ausdrücklich nur lesend (URL und Titel der Tabs, Fenster-ID, privates Fenster nie gelistet), kein JavaScript, kein Play/Pause. Firefox hat keine Skriptschnittstelle. Beide bleiben beim Weg über MediaRemote, also nur als aktive Quelle. Es gibt kein „Titel nur lesen“: Search würde Adresse und Titel aller Tabs liefern, ohne dass das Deck damit etwas steuern könnte; der Gewinn wäre eine Lesefläche ohne Nutzen.
- **Fragen aus `rafter-secure-design`:**
  - *Eingaben:* Vom Deck kommt kein Text, nur die feste App-Kennung. Die Kennung muss in `DeckBrowser.all` stehen, sonst kein Apple Event (Tabelle statt Durchreichen: `controller.browsers[app]`).
  - *Skript-Einschleusung:* AppleScript- und JavaScript-Texte sind Konstanten ohne Anführungszeichen und Rückwärtsschrägstrich; variabel nur Fenster-ID und Tab-ID/Position als geprüfte Ganzzahlen 1…Int32.max. Die Bundle-ID wird aus der Tabelle in den Skripttext gesetzt, nie von außen (Test `testScriptsNameOnlyTheirOwnBrowser`).
  - *Safari-Tab-Position:* Safari kennt keine Tab-IDs. Zwischen Liste und Befehl kann sich die Position verschieben. Folge: Das JavaScript landet im falschen Tab desselben Fensters. Gegenmaßnahme wie bei Punkt 10: Das Skript prüft `location.hostname` selbst und tut in jedem anderen Host nichts; ein verschobener Tab kann so höchstens einen anderen YouTube-Tab im selben Fenster treffen (Pause/Play dort).
  - *Dienstverweigerung und Takt:* **Eine** Warteschlange und **ein** Takt für alle Browser (`BrowserTab.queue`, `lastStart`, `anyBusy`): höchstens eine Abfrage je Sekunde insgesamt, nie zwei gleichzeitig, auch nicht an zwei Browser. Abgefragt wird nur ein Browser, der läuft **und** auf dem Deck beobachtet wird; mehrere werden reihum bedient (je Browser dann etwa alle 2 s). Läuft ein Browser nicht, geht kein Apple Event raus.
  - *Welcher Browser steht auf der Taste:* Der, dem die Taste in den Plugin-Einstellungen zugewiesen ist (`watch`-Kennung). „Gerade spielend“ geht nie über den Browser-Weg. Ein Druck wirkt nur auf den Browser der Taste.
  - *Automation-Dialog:* macOS fragt je Browser beim ersten Apple Event einmal. Verweigert → `needsBrowser`, Taste zeigt „<Browser> freigeben“; kein Wiederholen in Schleife (nächster Versuch erst im regulären Takt).
  - *Browser-Schalter:* Gnotchi schaltet „JavaScript von Apple Events erlauben“ in keinem Browser selbst. Restrisiko je Browser wie Punkt 10: Wer den Schalter einschaltet, öffnet ihn für jedes Programm mit Automation-Freigabe.
  - *Fremde Daten, Rückkanal:* unverändert (Punkt 10): Titel und Kanal gekürzt und bereinigt, JSON mit Schema, kein neuer `state`-Wert, `needsBrowser` bleibt ein optionales Zusatzfeld.
- **Gemessen 24.11.:** Tab-Listen in Edge, Helium, Safari; Fehler bei ausgeschaltetem Schalter (Edge 12, Safari 8). **Nicht gemessen:** Play/Pause, Titel und Cover an einem zweiten Browser neben Helium (Schalter in Edge/Safari aus, das laufende Chrome ist der Headless-Prozess des KVB-Wächters), Reihum-Takt an der echten Taste, Automation-Dialog je Browser. Details: Spec, Abschnitt „10g“.
- **Bekannte Grenze:** Ein Headless-Chrome zählt als laufender Browser; Apple Events laufen dort in die Zeitgrenze (5 s, `Failure.other`), ohne etwas auszuführen.

### G60 – Als reinen Text einfügen per Kürzel (neu, 2026-11-18, 0.39.0)
- **Anlass:** Michael, 18.11.: „als Tastenkürzel, zum Beispiel ⇧⌘V“. Danach soll die Zwischenablage ihre
  Formatierung zurückhaben (Michaels Wahl „Ja, zurückholen“).
- **Datenfluss:** echter Tastendruck (Carbon `RegisterEventHotKey`, keine Freigabe, G1) → Gnotchi liest
  `NSPasteboard.general` einmal: alle Elemente und Typen als Momentaufnahme **nur im Arbeitsspeicher** →
  schreibt nur `public.utf8-plain-text` + `org.nspasteboard.TransientType` → wartet, bis ⇧/⌥/⌃ losgelassen sind
  (höchstens 1 s) → Befehl `paste` an das Hilfsprogramm (G42, unverändert: Befehl ohne Inhalt, nur ⌘V, 0,3-s-Sperre,
  nicht wenn Gnotchi vorn) → nach 1 s Original zurück, ebenfalls mit `TransientType`.
- **Eigener Schalter, ab Werk aus,** Kürzel frei wählbar, Vorschlag ⇧⌘V. Unabhängig vom Verlauf (G37): Ohne Verlauf
  liest Gnotchi die Zwischenablage nur in dem Moment, in dem Michael das Kürzel drückt.
- **G42 erweitert:** `paste` kommt jetzt auch aus diesem Kürzel – weiterhin nur aus einer echten Eingabe von Michael,
  nie zeitgesteuert. `PasteKey.swift` und die Lint-Ausnahme bleiben unverändert.
- **Zurückholen nur, wenn nichts dazwischenkam:** nur bei unverändertem `changeCount` seit Gnotchis Schreiben – hat
  Michael oder eine App inzwischen kopiert, bleibt deren Kopie.
- **Vertrauliche Kopien nie zurück:** Trägt das Original `org.nspasteboard.ConcealedType` (Passwort-Apps, Gnotchis
  Tresor G39), stammt es aus einer Quell-App der G37-Liste (ab 0.61.1: `ConfidentialOrigin` merkt sich nur beim
  App-Wechsel den `changeCount`, liest keinen Inhalt, läuft unabhängig vom Verlauf) oder erkennt Gnotchi bei eingeschaltetem Verlauf einen Schlüssel darin (G43), wird der reine Text ebenfalls als vertraulich markiert und die
  Zwischenablage nach 1 s **geleert** statt zurückgeschrieben. Grund: Zurückschreiben änderte `changeCount`, die
  Leer-Uhren der Passwort-Apps und Gnotchis eigene (G39/G43) liefen dann ins Leere – das Passwort bliebe unbegrenzt
  in der Zwischenablage.
- **Ohne Hilfsprogramm** („Mitteilungen“ aus oder ohne Freigabe): nur umwandeln, reiner Text bleibt, nichts zurück
  (sonst wäre die Taste wirkungslos). Vertrauliches wird auch hier nach 60 s geleert, wenn unverändert.
- **Grenzen:** Momentaufnahme über 50 MB → reiner Text wird eingefügt, Original nicht zurückgeholt (Protokoll nur
  „zu groß“). Kein reiner Text vorhanden (nur Bild/Datei) → nichts tun. Zweiter Druck während der Wartezeit: fügt
  noch einmal ein und schiebt das Zurückholen um 1 s hinaus, aber nur, solange Gnotchis reiner Text noch drinliegt;
  sonst verworfen.
- **Protokoll:** nur feste Texte („umgewandelt“, „eingefügt“, „zurückgeholt“, „geleert“, Grund fürs Verwerfen), nie
  Inhalt, Typen oder App-Name (G8).
- **STRIDE:**
  - *S:* Wer löst aus? Nur Carbon-Kürzel im eigenen Prozess; der `paste`-Weg zum Hilfsprogramm bleibt G29/G42.
  - *T:* Inhalt wird nur verkürzt (Formatierung weg), nie verändert; Zurückgeschriebenes = gelesene Bytes.
  - *R:* Protokoll wie oben.
  - *I:* Momentaufnahme lebt ≤ 1 s im Speicher, nie auf Platte, nie im Verlauf (TransientType – auch andere
    Verlaufs-Apps übernehmen weder Zwischenstand noch Rückschrift). Vertrauliches siehe oben.
  - *D:* Tastenwiederholung → höchstens ein ⌘V je 0,3 s im Hilfsprogramm; Zurückholen nur verschoben, nie verloren.
  - *E:* kein neuer Weg: ⌘V geht an die App, die beim Tastendruck vorn ist – dieselbe, die Michaels eigenes ⇧⌘V
    bekommen hätte. Restrisiko aus G42 (Code in Gnotchi kann Text + ⌘V auslösen) unverändert.
- **Restrisiken:** (1) Liest eine langsame App die Zwischenablage erst nach 1 s, bekommt sie das formatierte
  Original. (2) Das Kürzel gilt systemweit: Apps, die ⇧⌘V selbst belegen, bekommen es nicht mehr (Chrome, Slack,
  Notion nutzen es ohnehin für „ohne Formatierung“). (3) Daten, die eine App erst auf Anfrage liefert (Zusagen), werden
  beim Lesen erzeugt; Typen ohne Daten fehlen beim Zurückschreiben.
- **Zu messen vor dem Release:** formatierter Text aus Safari → TextEdit (Rich Text) kommt ohne Format an, danach ⌘V
  wieder mit Format; ⇧ bleibt gedrückt → kein ⇧⌘V-Kreislauf; Passwort aus Passwörter-App → danach leer; ohne
  Mitteilungen → nur umgewandelt; Gnotchi-Verlauf bekommt keinen neuen Eintrag.
- **Prüfung (18.11.):** `/code-audit` (Default) mit zwei Funden, beide behoben, Tests mit Gegenprobe rot → grün:
  (1) ein von Gnotchi erkannter Schlüssel (G43, ohne Concealed-Markierung) wurde zurückgeschrieben – dabei lief
  Gnotchis 5-Minuten-Uhr ins Leere, der Schlüssel blieb unbegrenzt; jetzt geleert wie Vertrauliches.
  (2) Zweiter Druck innerhalb 1 s ging verloren; jetzt fügt er noch einmal ein. osv, Swift-Advisories, gitleaks sauber.

### G63 – Umwandeln fremder Dateien (neu, 2026-11-23, 0.43.0, Spec `specs/2026-11-23-gnotchi-ablage-umwandeln.md`)
- **Datenfluss:** Auswahl (oder alle) → Lesezeichen aufgelöst (wie ZIP) → `ShelfConvert.run` auf einem Hintergrund-Faden → Hilfsdatei `.gnotchi-umwandeln-….tmp` in Downloads → `link()` auf einen eindeutigen Namen (scheitert, wenn er existiert; nie überschreiben) → Hilfsdatei weg → Ergebnis wird in die Ablage gelegt.
- **Nur Systemdecoder im Prozess** (ImageIO, PDFKit), keine Shell, kein ffmpeg, keine Argumente aus Dateinamen. Dateiname des Ergebnisses aus dem Original, über `ShelfZip.safeComponent` gesäubert.
- **Grenzen je Datei:** kein symbolischer Link (`lstat`), kein Ordner, nicht leer, ≤ 200 MB, ≤ 400 Megapixel (sonst abgelehnt, ohne zu öffnen), PDF ≤ 500 Seiten, Bild auf PDF-Seite ≤ 2480 px, passwortgeschützte PDF abgelehnt. Gemessen: 16000×16000-PNG 68 MB Speicherspitze (ImageIO liest gestreift), zehn Bilder nacheinander 130 MB.
- **Ortsdaten:** Umwandeln läuft immer über das Vorschaubild (trägt weder Ort noch Kamera, Ausrichtung eingerechnet). Ab Werk bleibt es so (`shelfStripLocation` an); aus = übrige Angaben werden übernommen (Maße und Ausrichtung nie).
- **Abbruch und Fehler:** Abbrechen räumt die Hilfsdatei weg (Test); Hilfsdateien eines abgestürzten Laufs (älter als 1 Stunde, eigener Name, eigene Datei) räumt der nächste Lauf weg (Audit 23.11.); jede Datei meldet ihren Grund, die übrigen laufen weiter („Nicht umgewandelt“/„N umgewandelt“ mit erstem Grund). Protokoll nur Zahlen, nie Namen.
- **Quarantäne-Merkmal** der Quellen wird aufs Ergebnis übertragen (`ShelfZip.copyQuarantine`). Ein Ergebnis kann so nie „sauberer“ sein als sein Original.
- **Restrisiko:** ImageIO/PDFKit lesen fremde Dateien im Prozess (wie G64); ein bösartiges Bild kann den Prozess zum Absturz bringen. Video ist nicht Teil von 0.43.0.

### G64 – Vorschau in der Ablage (neu, 2026-11-23, Teil 1 des Feinschliffs, Spec `specs/2026-11-23-gnotchi-ablage-feinschliff.md`)
- **Datenfluss:** Zeiger ruht 0,6 s auf einer Einzel-Kachel → Lesezeichen aufgelöst (wie ZIP) → `ShelfPreview.load` (ImageIO-Vorschaubild bzw. erste PDF-Seite, längste Seite 1600 px) → Anzeige in einem eigenen Vorschau-Fenster unter der Insel, nur im Speicher.
- **Grenzen:** Nur Bilder und PDFs (UTType), Ordner und symbolische Links nie; Datei ≤ 200 MB, Bild ≤ 400 Megapixel (sonst keine Vorschau); Laden abseits des Hauptthreads, Fehler → Kachel bleibt. Schalter „Vorschau beim Überfahren“ (ab Werk an).
- **Eigenes Fenster** wie die große Ansicht der Zwischenablage (G40): `sharingType = .none` (nie in Freigabe/Aufnahme, G58), `nonactivatingPanel`, `ignoresMouseEvents`, nie Tastatur; **kein Tasten-Beobachter** (G1). Nichts im Protokoll, nichts auf der Platte, kein Dateiname im Titel.
- **Auswahl und Rückgängig (Teil 2/3):** Modifikator-Tasten kommen aus dem Klick-Ereignis der Kachel (`mouseUp`), kein Tasten-Beobachter (G1). Auswahl nur im Speicher, nie gespeichert, nie im Protokoll, weg beim Schließen der Insel. Rückgängig hält nur Verweise des letzten Vorgangs im Speicher (Hinweis ~6 s, verfällt beim Beenden); eigene Kopien aus Dateiversprechen bleiben dafür nur 8 Sekunden stehen (`undoWindow`), danach löscht `discardKept` sie (Audit 23.11.: ohne das blieben entfernte Anhänge bis zum nächsten Start auf der Platte), es wird nie eine Datei hinter einem Verweis gelöscht.
- **Restrisiko:** ImageIO/PDFKit lesen fremde Dateien im Prozess (wie bei Bildtext-Suche und Kacheln); Absturz bei bösartiger Datei nicht ausgeschlossen, Pixel- und Größengrenze mindern es.

### G62 – „Läuft gerade“ an Tippis Schreibtischgerät (neu, 2026-11-22, 0.41.0)
- **Anlass:** Michael, 22.11.: „Now Playing Widget mit Spotify, Music, YouTube“, dann „Ja, bau das mit Gnotchi so“.
  Geräteseite: tippi-firmware `SICHERHEIT.md`, „Entwurf 0.10“ (privates Repo).
- **Datenfluss:** `TippiDeviceLink` (Schalter `tippiDevice`, ab Werk aus) → jede Sekunde `POST http://<IPv4 von
  tippi.local>/jetzt` mit `{"t","a","q","s"}` (Titel ≤ 80, Interpret ≤ 60, App-Name ≤ 24, spielt 0/1). Header
  `x-tippi-zeit` (Unix-Sekunden, strikt steigend) und `x-tippi-sig` = HMAC-SHA256(Schlüssel, zeit + "\n" + body).
- **Tasten zurück nur signiert:** Antwort `{"k":[…]}`, Header `x-tippi-sig` = HMAC über zeit + "\n" + Antwort.
  `TippiDevice.commands` vergleicht laufzeitgleich, nimmt höchstens 4 Einträge und nur `prev`, `toggle`, `next`,
  `lauter`, `leiser`, `stumm`. Wiedergabe über dieselben Wege wie die Insel, Lautstärke über das Standard-Ausgabegerät
  (Schritt 1/16). Antwort nach dem Ausschalten wird verworfen.
- **Schlüssel:** eigener Schlüsselbund-Eintrag `dev.mwlr.gnotchi.tippigeraet`, nicht synchronisiert, nur Eingabe,
  nie Anzeige. Keine Weiterleitungen (Schlüssel bleibt beim Gerät), Zeitlimit 2 s, eine Anfrage zur Zeit.
- **Netz:** nur das lokale Netz; `NSLocalNetworkUsageDescription` und `NSAllowsLocalNetworking` in der Info.plist,
  keine neuen Entitlements. `.local` nur über IPv4 aufgelöst (sonst ~5 s Wartezeit auf IPv6, gemessen 22.11.).
- **STRIDE:**
  - *S:* Ein vorgetäuschtes `tippi.local` kann ohne Schlüssel weder Meldungen annehmen noch Tasten auslösen.
  - *T:* Signatur über Zeit und Inhalt in beide Richtungen; feste Befehlsliste.
  - *R:* Protokoll nur bei geändertem Ergebnis (Statuscode) und je ausgeführter Taste, nie Titel.
  - *I:* **Titel, Interpret, App gehen unverschlüsselt durchs Heimnetz** (bewusst, TLS auf dem Gerät zu teuer).
    Im README und in der Hilfe genannt.
  - *D:* Ein Gerät, das nicht antwortet, kostet eine Namensauflösung je Sekunde; Gnotchi wartet höchstens 2 s.
  - *E:* Höchstens Wiedergabe und Lautstärke, sonst nichts.
- **Restrisiko:** Wer den Schlüssel aus dem Gerät liest (physischer Zugriff), kann die Wiedergabe und Lautstärke am
  Mac steuern, solange Gnotchi meldet.

### G61 – Schnelleingabe: Eingabezeile in der Notch, gespeichert über Kalli (neu, 2026-11-19, 0.40.0)
- **Anlass:** Michael, 19.11., nach Cupola (trycupola.com): „Können wir das bei uns einbauen?“ Sieben Entscheidungen
  per `/grill-me`, jede einzeln bestätigt; Spezifikation mit Testtabelle: `specs/2026-11-19-gnotchi-schnelleingabe.md`.
  Kalli-Seite: Kalli `docs/SECURE-DESIGN.md` K2.
- **Kein Kalender- und Erinnerungszugriff für Gnotchi:** Für Erinnerungen gibt es keinen Nur-Schreiben-Zugriff;
  Gnotchi müsste sonst alle Erinnerungen lesen dürfen. Gnotchi erkennt und zeigt, **Kalli schreibt**. Keine neuen
  Entitlements, keine neuen Usage-Texte.
- **Datenfluss:** echter Tastendruck (Carbon-Kürzel, G1) oder Ring-Taste → Zeile (`KeyPanel`, nimmt Tastatur, ohne
  die Arbeits-App zu deaktivieren) → `QuickEntryParser` (rein, ohne EventKit/UI, im Arbeitsspeicher) → nur auf ↵
  `{"v":2,"create":{id,kind,title,start,end,allDay,urgent}}` an Kalli über `kalli.sock` (G26) → Kallis
  `{"v":2,"result":{id,ok,error?}}`. ⌘Z in den 1,5 s danach → `{"v":2,"undo":{"id"}}`.
- **Weg unverändert geprüft:** `PeerSocketServer` prüft Kalli vor dem ersten Byte (Audit-Token →
  `SecCodeCheckValidity`, Developer ID, Team LTKJ6Z2VYB, `com.kalli.app`), Rahmen 4 Byte + JSON ≤ 4 KB. Der Server
  läuft jetzt auch, wenn nur die Schnelleingabe an ist (`kalliEvents || quickEntry`); Termine zeigt die Insel weiter
  nur mit „Termine aus Kalli anzeigen“. Ohne Zusammenfassen (`coalesce: false`), sonst gingen Antworten verloren.
- **Antworten streng zugeordnet:** jede Anfrage mit eigener UUID; `parseResult` nimmt nur `v:2` mit bekannter `id`
  und Bool `ok`, Fehlertext von Kalli gekürzt und ohne Steuerzeichen. Zeitlimit 4 s → „Kalli antwortet nicht …
  in Apple Kalender prüfen“ (der Eintrag kann trotzdem angekommen sein, deshalb kein „nicht gespeichert“).
  Trennung beendet alle offenen Anfragen sichtbar. Kalli nicht verbunden → sofort Fehler, nichts geht raus.
- **Eingabe begrenzt:** höchstens 300 Zeichen; ohne Titel kein Senden. Die Zeile bleibt bei jedem Fehler offen und
  bearbeitbar; ein falscher Erfolg ist nicht möglich, weil „Gespeichert“ nur nach Kallis `ok` erscheint.
- **Nicht sichtbar, nicht gespeichert:** `sharingType = .none` (wie G58), Inhalt der Zeile wird beim Schließen
  verworfen (`contentView = nil`), nichts auf Platte, nichts im Verlauf der Zwischenablage.
- **Protokoll:** nur Längen, Art, Ergebnis, Tastencode, Schließgrund, nie Text, Titel oder Zeitpunkt (G8).
- **STRIDE:**
  - *S:* Nur ein Developer-ID-signiertes Kalli bekommt Einträge; Auslöser ist nur Michaels Tastendruck oder Klick.
  - *T:* Kalli prüft jedes Feld selbst (K2); Gnotchi schickt genau, was die Vorschau zeigt.
  - *R:* Protokoll wie oben, auf beiden Seiten.
  - *I:* Titel geht nur an Kalli, nie ins Protokoll, nie in Bildschirmfreigaben.
  - *D:* Kalli begrenzt auf 20 Anlagen je Minute und 32 wartende Anfragen; Gnotchi hat je Zeile höchstens eine
    Anfrage offen.
  - *E:* kein neuer Weg nach außen; Restrisiko wie G26 (Code in Gnotchi kann Kalli Einträge anlegen lassen, aber nur
    seine eigenen frischen löschen).
- **Restrisiken:** (1) Kalli speichert, die Antwort kommt nach 4 s → Michael sieht „antwortet nicht“, obwohl der
  Eintrag da ist (Hinweistext sagt das). (2) Uhrzeiten wörtlich im 24-h-Format („halb drei“ = 02:30) ist Michaels
  Entscheidung; das gelbe „Prüfen“ fängt 0–6 Uhr ohne Tageszeit ab. (3) Das Kürzel gilt systemweit.
- **Prüfung (19.11.):** `/code-audit` auf beide Diffs; Gnotchi-Fund behoben: das Selbst-Schließen einer älteren Zeile
  konnte eine neu geöffnete zumachen (`openToken`). Sichttest am echten System mit Developer-ID-Kopien beider Apps
  (Skill `app-sichttest`): Termin anlegen → ⌘Z → weg, Tab → Erinnerung → ⌘Z, Härteprobe 3/3, Kalli beendet →
  „nicht verbunden“. Dabei drei Fehler gefunden und behoben: ⌘Z-Erfolg wurde durch `??` zu „Kalli läuft nicht“,
  Fokus kam manchmal zu spät (Zeichen gingen verloren), der Tastenmonitor verglich die Fensternummer. gitleaks und
  Swift-Advisories sauber. Kein `rafter run` (Zweitmeinung erst vor dem Release).

### G65 – Terminalfenster (neu, 2026-11-24, 0.44.0, Spec `specs/2026-11-24-gnotchi-terminal.md`)
- **Datenfluss:** Knopf „Terminal“ unter „Funktionen“ (nur bei Schalter „Terminal-Fenster anbieten“, ab Werk **aus**) → `TerminalLauncher.open` prüft die Signatur des eingebetteten `Contents/Helpers/Gnotchi Terminal.app` (Developer ID, Team, Kennung `dev.mwlr.gnotchi.terminal`) → `NSWorkspace.openApplication` → das Hilfsprogramm startet die Login-Shell in einer PTY. **Danach redet Gnotchi nie wieder mit ihm** (kein Socket, keine Nachricht): nichts zu prüfen, nichts zu fälschen.
- **Warum ein eigenes Programm:** Die Shell hat Nutzerrechte. Als Kindprozess von Gnotchi erbte sie dessen Freigaben (Kamera, Apple Events, App- und Schlüsselbund-Gruppe), wie bei Seam E17 für den Perl-Adapter befürchtet. Gemessen 24.11. (Debug-Build, Mac mini, `tools/responsible-pid.swift`): Der verantwortliche Prozess der Shell ist **das Hilfsprogramm**, nicht Gnotchi. Das Hilfsprogramm hat **keine Entitlements**; `scripts/release.sh` bricht ab, wenn es welche trägt.
- **Shell:** aus der Benutzerdatenbank (`getpwuid`), nur wenn in `/etc/shells` und ausführbar, sonst `/bin/zsh`; nie aus `$SHELL`. Login-Shell (`argv[0]` = `-zsh`), Home als Arbeitsordner. Umgebung = die des Hilfsprogramms (kommt von launchd, nie von Gnotchi) ohne `XPC_*`, `DYLD_*`, `__CF*`, `Malloc*`, `NSZombie*`; `TERM`, `COLORTERM`, `TERM_PROGRAM`, `SHELL`, `HOME` fest; `LANG` nur aus bekannter Form (Test `TerminalTests`).
- **Zwischenablage:** SwiftTerms Standard lässt ein Programm im Terminal die Zwischenablage **lesen und schreiben** (OSC 52). `GuardedTerminalView` überschreibt beides: gelesen wird nichts, geschrieben wird nichts. Kitty-Zwischenablage meldet sich ohne Fähigkeiten. ⌘C/⌘V des Nutzers bleiben.
- **Links:** SwiftTerms eigene Prüfung (aus Ghostty übernommen, MIT): erlaubt, nachfragen oder blockiert, nie ungeprüft an Launch Services. Nur ⌘-Klick. Fenstertitel aus dem Programm: Steuerzeichen entfernt, auf 120 Zeichen gekürzt.
- **Schließen:** Fenster zu schickt der Shell SIGHUP (nie SIGKILL). Läuft im Vordergrund etwas anderes als die Shell (`tcgetpgrp` ≠ Shell-PID), fragt das Fenster vorher; Beenden des Programms fragt ebenso. Ein Messfehler blockiert das Schließen nie.
- **Emulator:** SwiftTerm v1.99.3 (MIT) als **Quelltext** in `Vendor/SwiftTerm`, **kein Paket**: Die Regel „genau eine Paket-Abhängigkeit (Sparkle)“ bleibt. Kompiliert nur im Hilfsprogramm, nie in Gnotchi. Das Build-Plugin des Pakets läuft nicht (kein fremder Code beim Bauen); seine zwei erzeugten Dateien sind eingespielt (`VENDOR.md`). Quelltext unverändert; Modulname `SwiftTerm` und Ganzmodul-Übersetzung stehen in `project.yml`. Update-Verfahren: `VENDOR.md`.
- **Bewusst nicht:** keine Aufnahme-Sperre (G58 gilt der Insel; ein Terminalfenster erscheint in Bildschirmfreigaben wie Terminal.app), keine Sitzungswiederherstellung, kein Zugriff von Gnotchi auf Inhalte oder Eingaben des Terminals, nichts im Protokoll außer „Shell beendet, Code N“.
- **Restrisiko:** Wer Code im Terminal ausführt, hat Nutzerrechte; das ist der Zweck. Ordnerzugriffe (Dokumente, Schreibtisch, Downloads, Laufwerke) fragt macOS unter „Gnotchi Terminal“ ab, nicht unter Gnotchi. Ein Fehler im Emulator (77.000 Zeilen fremder Quelltext, liest Ausgabe beliebiger Programme) läge im Hilfsprogramm ohne Berechtigungen, nicht in Gnotchi.
- **Gemessen 24.11. (Debug, Mac mini):** Shell startet (`-zsh`, Elternprozess Hilfsprogramm), Fenster mit Prompt zu sehen, verantwortlicher Prozess = Hilfsprogramm, 986 Tests grün (13 neu). **Noch nicht gemessen** (Eingabe in das Fenster war aus der Sitzung nicht möglich, Terminals sind für Computersteuerung gesperrt): OSC 52 lesen/schreiben, Schließen mit laufendem Programm, kein verwaister `zsh`, ⌘N/⌘F/Schriftgröße, Signatur und Entitlements im Developer-ID-Build → Michaels Sichttest.
- **Ablegen (0.48.0):** `GuardedTerminalView` nimmt nur Datei-URLs an (kein freier Text). `TerminalRules.dropText` setzt vor Shell-Sonderzeichen einen Backslash; ein Pfad mit Steuerzeichen (Zeilenumbruch, Tab, ESC, C1, Zeilentrenner) wird verworfen, damit ein präparierter Dateiname keinen Befehl auslöst oder den Klammermodus beendet. Eingefügt wird über den Einsetzen-Weg (Klammermodus, wenn die Shell ihn anschaltet), ausgeführt wird nichts. Test `testEscapedPathRoundTripsThroughZsh`: zsh macht aus dem geschützten Text wieder genau den Pfad. `/code-audit` 28.11.: keine Funde.

### G66 – Türklingel-Livebild in der Insel (neu, 2026-11-27, 0.47.0)
- **Datenfluss:** Einstellung „Kamera-Bildadresse“ (`Preferences.doorbellCameraURL`, ab Werk leer = aus) → `NotifyLink` setzt bei jeder Mitteilung `DoorbellFeed.url = DoorbellCamera.validURL(…)` → zeigt eine Insel einen Hinweis mit Kennung `com.apple.Home`, ruft `DoorbellImage` `attach()`, beim Verschwinden `detach()`; mehrere Bildschirme teilen einen Abruf. Alle 0,5 s ein GET, nach Fehler alle 2 s.
- **Warum kein RTSP:** AVFoundation spricht kein RTSP, ffmpeg wäre eine zweite fremde Abhängigkeit (Regel „genau eine Paket-Abhängigkeit“). Gemessen 27.11.: Ein zweiter RTSP-Abrufer neben einem vorhandenen Dienst bekam Bilder, der Dienst stockte danach aber rund 8 s, beim ersten Versuch hing er ganz. Gnotchi holt deshalb Einzelbilder von einem Dienst, der die Kamera schon abholt.
- **Adresse:** nur `http`/`https`, mit Rechnername, höchstens 2048 Zeichen, **keine** Zugangsdaten in der Adresse (stünden im Klartext in den Einstellungen; die Einstellungen sagen das). Kein Teil einer Adresse steht im Code oder in Tests. Ziel ist, was der Nutzer selbst einträgt; ein lokaler Angreifer, der Gnotchis Einstellungen schreiben kann, hat ohnehin Nutzerrechte.
- **Abruf:** eigene `ephemeral`-Sitzung ohne Cache, Cookies und gespeicherte Zugangsdaten, Weiterleitungen werden abgelehnt (3xx endet als Fehler), Zeitlimit 3 s/5 s. Gelesen wird höchstens 4 MB (`Content-Length` und Zählung beim Lesen).
- **Bild:** nur Dateianfang JPEG oder PNG, Pixelmaße per `CGImageSource` **vor** dem Entpacken geprüft (≤ 4096 je Seite, gegen kleine Dateien mit riesigen Maßen). Nur im Arbeitsspeicher, nie auf die Platte, beim Fehler und beim Verschwinden des Hinweises sofort verworfen (ein altes Bild sähe aus wie live). Die Insel ist nach G58 nicht in Bildschirmfreigaben.
- **Protokoll und Anzeige:** im Protokoll nur der Statuscode bei Wechsel, nie Adresse oder Bild. Fehler sichtbar in der Insel („Kamerabild: Fehler 503“, „nicht erreichbar“, „zu groß“, „kein JPEG oder PNG“).
- **Netz:** `NSAllowsLocalNetworking` war schon gesetzt (G62); öffentliche `http`-Adressen sperrt ATS. Text von `NSLocalNetworkUsageDescription` nennt die Türkamera.
- **„Insel testen“:** erfundener Hinweis mit fester Kennung `gnotchi-test-tuerklingel`; `shown`, `release` und Klick gehen dafür **nicht** ans Hilfsprogramm. Öffnet keine App von selbst.
- **Schalter „App automatisch öffnen“** (ab Werk aus): öffnet nur die festen Kennungen Aqara Home (`com.lumiunited.pre.homekit`) oder Home, nie eine Kennung aus der Mitteilung.
- **Gemessen 27.11. (Mac mini):** 1012 Tests grün; Bildtest über den echten Abrufweg gegen den eigenen Heimnetz-Dienst (640 × 480, etwa 5 s hinter der Kamera); Michael in der Developer-ID-Testversion: „Insel testen klappt, Bild ist da“. `/code-audit`: Pixelgrenze ergänzt, sonst ohne Fund. **Nicht gemessen:** echtes Klingeln mit dieser Version.

### G67 – Sammlungen exportieren für den Umzug auf einen anderen Mac (neu, 2026-11-28, unveröffentlicht)
- Anlass: Am MacBook war der Gnotchi-Datenordner gelöscht, die Sammlungen gab es nur noch am Mac mini. Eine Kopie der
  Verlaufsdatei hilft nicht: Der Verlauf-Schlüssel liegt nur im Schlüsselbund des jeweiligen Macs (G38, nicht synchronisiert).
- Nur auf Klick in den Einstellungen. Vorher eine Abfrage mit Zahlen (Sammlungen, Einträge, weggelassene) und dem Hinweis
  „Klartext“. Ziel nur über `NSSavePanel` (Michaels Auswahl), nie ein fester Pfad.
- Inhalt: Nicht-Tresor-Sammlungen samt „Angeheftet“ (leer → weggelassen), je Eintrag nur der reine Text. **Nie** Tresor-
  Sammlungen oder -Einträge, **nie** erkannte Geheimnisse (G43; geprüft wird beim Export immer, auch wenn die Erkennung ausgeschaltet ist), keine Bilder/Dateien ohne Text, kein Verlauf.
  Grenzen wie G41 (≤ 10 000 Einträge, Text ≤ 1 MB), sonst kein Export.
- Format = Feldnamen des PastePal-Exports. Damit liest der vorhandene, strenge Import (G41) die Datei; es gibt keinen zweiten
  Parser. Der Import legt die Datei nach Erfolg in den Papierkorb und sagt, dass sie Klartext enthält.
- Datei zuerst leer mit `0600` angelegt, dann gefüllt: nie, auch nicht kurz, für andere lesbar. Werte nie im Protokoll, Meldung nur mit Zahlen.
- Restrisiko: Die Datei liegt bis zum Import im Klartext dort, wo Michael sie speichert (auch in Sicherungen). Hinweis im
  Dialog: per AirDrop oder USB-Stick weitergeben.
- Tests: `CollectionExportTests` (Rundlauf über den Import, Tresor/Geheimnis/Verlauf nicht in der Datei, Rechte 0600,
  leerer Export).

### G68 – Teleprompter (neu, 2026-12-01, 0.53.0)
- **Datenfluss:** Schalter „Teleprompter anbieten“ (`Preferences.teleprompter`, ab Werk **aus**) → `AppModel.applyNotchSetting` → `TeleprompterController.setEnabled`. Nur bei an meldet Gnotchi drei Kürzel per Carbon `RegisterEventHotKey` an (⌥⇧Leertaste, ⌥⇧↑, ⌥⇧↓), wie G37/G60: **keine** Freigabe, kein Event-Tap, Gnotchi sieht nur den Druck dieser drei Kombinationen, keine anderen Tasten. Aus = alle drei sofort abgemeldet, Lauf angehalten, Fenster zu. Läuft nicht im Testlauf und nicht in der Bild-Testkopie (`allowStart`).
- **Text:** nur, was der Nutzer selbst ins Fenster einfügt. Gespeichert unverschlüsselt in Gnotchis Einstellungen (`teleprompterText`, dazu Tempo, Schrift, zwei Schalter), damit er beim nächsten Öffnen wieder da ist. Nie im Protokoll, nie im Netz, nicht in der Zwischenablage. Restrisiko: Wer Gnotchis Einstellungen lesen kann, liest den Text; das hat ohnehin Nutzerrechte. Vertrauliches Skript → nach Gebrauch aus dem Feld löschen.
- **Fenster:** `NSPanel` auf Ebene `.floating`, in allen Spaces und neben Vollbild-Apps. Anders als die Insel (G58) **mit** Bildschirmfreigaben sichtbar: Es ist ein normales Arbeitsfenster, das der Nutzer selbst öffnet. Keine Aktivierung anderer Apps, kein Zugriff auf deren Fenster.
- **Ab 0.54.0:** Schriftfarbe gespeichert als `#RRGGBB` (`teleprompterTextColor`), beim Lesen streng geprüft (6 Hex-Zeichen, sonst Gelb), Werte auf 0…1 begrenzt. Ring-Taste `teleprompter` öffnet nur das eigene Fenster, keine neue Fläche.
- **Debug:** Fensterbild über den Debug-Befehlskanal (`snapshot teleprompter|teleprompter-durchsichtig`) mit erfundenem Text, nur in Debug-Builds (`#if DEBUG`).
- **Gemessen 01.12. (Mac mini):** 1049 Tests grün (7 neu: Laufposition, Tempo-Grenzen, Halt am Ende, Speichern). Echtes Fenster in der Bild-Testkopie aufgenommen (Weltraum-Look und durchsichtig). Alle drei Kürzel per Carbon frei (Messprogramm). **Nicht gemessen:** Auslösen der Kürzel aus einer anderen App in der veröffentlichten Version → Michaels Test.

### G69 – Klang (neu, 2026-12-16, 0.59.0)
- **Datenfluss:** Schalter „Klang verbessern“ (`Preferences.sound`, ab Werk **aus**) → `MixerModel.setSoundEnabled` → `AppTapEngine.setSound`. Ziel ist die App, deren Bundle-ID „Jetzt läuft“ meldet (`NowPlayingInfo.appBundleID`), gefunden über dieselben Audio-Zeilen wie der Mixer (G54/G55). **Kein neuer Datenweg:** derselbe private Prozess-Tap mit `mutedWhenTapped`, derselbe Wächter (kein Ton in 1,5 s → Abbau, sichtbarer Grund), derselbe Schutz bei Gerätewechsel (alles abbauen, danach neu aufbauen).
- **Echtzeit-Rückruf:** `SoundCell.process` nach `TapMixer.render`; vier Biquads, Stereobreite, Pegel, Spitzenbegrenzer (Decke −1 dBFS, danach hart auf ±1). Alle Puffer beim Aufbau reserviert, keine Speicherzuweisung, keine Sperre, kein Protokoll; Parameter nur atomar. Nicht endliche Werte werden 0.
- **Eingaben:** Regler und gespeicherte Werte (`soundSettings`, Wörterbuch) auf −1…1 bzw. 0…1 begrenzt, Unsinn wird 0. Farbe `soundColor` wie G68 streng als `#RRGGBB` geprüft. Kurve allein aus den Reglern berechnet: **kein Pegel, kein Spektrum, nichts vom Ton** verlässt den Rückruf.
- **Wechsel der Musik-App:** alte App verliert Klang und Tap (wenn sie ihn sonst nicht braucht), neue bekommt ihn. Ohne Quelle bleibt der Klang bei der letzten App. Aus = Tap endet sofort, die App spielt direkt.
- **Stream Deck:** `sound` in `DeckWire.features`, Wirkung = Klick auf die Taste (öffnet nur die Ansicht).
- **Gemessen 16.12. (Mac mini):** `SoundDSPTests` (14: Filter, Begrenzer, Speichern, Motor), `make test` 1072 grün. `/code-audit` 16.12.: zwei Funde behoben (laufender Klang sah alle 1,8 s nach und protokollierte jedes Mal; ruhendes Band behielt alten Filterzustand → Knacken), osv/Swift-Abgleich/gitleaks sauber (4 gitleaks-Treffer = Signaturdateien in `build/`). Hörtest 16.12. (Michael: „Klingt gut“) mit Spotify und YouTube in webwlr; dabei zwei Startfehler behoben (nach Spotify-Neustart blieb „aktiv“ ohne Tap stehen; Browser puffert → Wächter „kein Ton“ → Klang blieb gescheitert, jetzt bis zu 3 neue Versuche, solange Musik läuft, sonst sichtbar). Protokoll schreibt Klang-Zustand und Quelle ohne App-Namen. Rechenlast optimiert gemessen: 0,23 % eines Kerns für 60 s Stereo mit allen Reglern voll (Debug-Build ~26 %, nicht maßgeblich).

### G70 – AirPods-Akku (neu, 2026-12-16, 0.60.0)
- **Datenfluss:** Schalter „AirPods-Akku im Kopfhörer-Hinweis“ (`Preferences.headphoneBattery`, ab Werk **aus**) → `HeadphoneWatcher`. Wechselt der Ausgang auf Bluetooth-Kopfhörer (Core Audio, wie bisher), liest Gnotchi einmal den Bluetooth-Bericht von macOS; ebenso auf Klick der Ring-Taste `battery` bzw. der Stream-Deck-Funktion `battery`. Kein Abfragen im Takt.
- **Kindprozess:** fester Pfad `/usr/sbin/system_profiler` (SIP-geschützt), feste Argumente `SPBluetoothDataType -json`, feste Umgebung (`PATH`, `LANG`), keine Shell, kein Eingang, Fehlerausgabe verworfen, Abbruch nach 5 s, Ausgabe höchstens 2 MB (sonst Abbruch ohne Zombie). Ausnahme in der Lint-Regel `kindprozess_nur_im_adapter` wie G51.
- **Eingaben:** JSON nur über `JSONSerialization`; Gerät nur über den exakten Namen des Ausgabegeräts; Werte nur als Zahl 0…100, sonst weg. Nur Werte eines **verbundenen** Geräts werden gezeigt (Werte aus dem Zwischenspeicher können alt sein). Ein Hinweis wird nur ergänzt, solange er noch der eigene ist.
- **Daten:** nichts gespeichert außer Schalter und Farbe (`headphoneBatteryColor`, `#RRGGBB` streng geprüft wie G68). Protokoll nur Versuch, Zeit, Zustand und Prozentzahlen, nie Gerätenamen.
- **Freigaben:** keine neue; gemessen 16.12. ohne Bluetooth-Abfrage von macOS.
- **Nie stumm:** Auf Klick der Taste ohne lesbare Werte steht „Akku nicht verfügbar“ im Hinweis.
- **Gemessen 16.12. (Mac mini):** `HeadphoneBatteryTests` (6, davon einer gegen den echten Bericht), `make test` 1078 grün. Testversion: AirPods Pro verbunden → Werte nach 588 ms beim ersten Versuch (L 81, R 82, Etui 31, verbunden), von Michael mit dem iPhone abgeglichen.

### G71 – Geräte-Rangfolge (neu, 2026-12-21)
- **Datenfluss:** Schalter „Ausgabe automatisch wählen“ / „Mikrofon automatisch wählen“ (`DeviceAutoSwitch`, Schlüssel `deviceAutoOutput`/`deviceAutoInput`, ab Werk **aus**). Nur dann Core-Audio-Beobachter auf `kAudioHardwarePropertyDevices` und die beiden Standardgeräte. Entscheidung `DevicePriority.decide` (rein, getestet) einmal je Entprellung (1,5 s), Umschalten über dieselben Wege wie im Mixer (`OutputDevices.select`, `MixerAudio.setDefault`, beide gegen die frische Liste).
- **Keine neue Fähigkeit, keine Freigabe:** öffentliche Core-Audio-Eigenschaften wie G20/G54; kein Netz, kein Kindprozess.
- **Risiko „Mikrofon heimlich umgestellt“:** ab Werk aus; nie stumm (Hinweis mit Gerät und „Zurück“); Mikrofon nie, solange eine App es nutzt (`Privacy.mic`, strenger als nur Meeting-Apps); kein Umschalten beim Start und 5 s nach dem Aufwachen; ohne Anschließen/Trennen nie (eine Wahl von Hand bleibt).
- **Daten:** gespeichert nur Schalter, Farbe (`#RRGGBB` streng geprüft wie G68) und die Favoriten-UIDs (Mixer, G54); keine Gerätenamen. Protokoll nur „Ausgabe“/„Mikrofon“ und an/aus, nie Namen.
- **Ring-Taste und Stream Deck** `devices`: schaltet beide Schalter um, sonst nichts; Stream Deck über die feste Liste `DeckWire.features` (G59).
- **Ohne Mikrofon-Erkennung kein Mikrofon-Wechsel:** Läuft `PrivacyMonitor` nicht (Schalter „Mikrofon & Kamera anzeigen“ und Meeting-Leiser aus), stellt Gnotchi das Mikrofon nie um; die Einstellungen sagen das.
- **Gemessen 21.12. (Mac mini):** `DevicePriorityTests` (13) und `DeviceAutoSwitchTests` (12, Attrappe statt Core Audio: Entprellung, Aufwachen auch bei Anmeldung nach dem Fenster, Mikrofon in Gebrauch bzw. ohne Erkennung, ein Hinweis und ein „Zurück“ für Ausgabe und Mikrofon zusammen), Gegenprobe ohne Hauptregel 11 Fehler. `/code-audit` 21.12.: vier Funde behoben (Ausgabe-Hinweis vom Mikrofon-Hinweis überdeckt, Stream-Deck-Taste öffnete die Insel ohne Rückmeldung, Mikrofon-Wechsel ohne laufende Erkennung, Gerät nach dem Aufwachen als neu gezählt). **Nicht gemessen:** echte Geräte → Michaels Test (AirPods verbinden).

### G72 – Downloads aus loadwlr (neu, 2026-12-21)
- **Datenfluss:** loadwlr (ab 0.4.0) sendet über distnoted `dev.mwlr.loadwlr.fortschritt` je Auftrag `auftrag` (UUID), `anteil` (0…1) und `zustand` (`queued|running|done|failed|cancelled`). Gnotchi hört nur mit Schalter „Downloads aus loadwlr anzeigen“ (`downloadsLoadwlr`, ab Werk **aus**) zu (`LoadwlrLink`).
- **Wer sendet, ist nicht geprüft:** Verteilte Mitteilungen kann jeder lokale Prozess senden und mitlesen (wie G22). Folge einer gefälschten Meldung: nur eine falsche Anzeige. Deshalb Schema statt Vertrauen (`LoadwlrLink.parse`, rein, getestet): UUID mit 36 Zeichen, Anteil endliche Zahl in 0…1 ohne Wahrheitswert (außerhalb verworfen, nicht geklemmt), Zustand aus der festen Liste. Höchstens 20 Aufträge im Speicher, älteste fliegen raus, nichts wird gespeichert.
- **Keine Texte aus der Meldung:** Die Insel zeigt nur feste Texte („loadwlr“, „3 Downloads“, „Fertig“, „Fehlgeschlagen“, „loadwlr antwortet nicht“) und den Prozentwert. Der Klick öffnet nur die feste Bundle-ID `dev.mwlr.loadwlr` über `NSWorkspace`, nie eine Adresse aus der Meldung.
- **Mitleser:** loadwlr sendet weiter weder Titel noch Adresse noch Pfad; neu ist nur, dass auch Aufträge ohne webwlr melden (eigene UUID). Für Mitleser wertlos.
- **Hängen und Ende:** 60 s keine Meldung bei „läuft“ → „antwortet nicht“ (Neubewertung alle 10 s, nur bei Schalter an). Beendet sich loadwlr (`didTerminateApplication` mit fester Bundle-ID), verschwinden seine Aufträge.
- **Ring-Taste und Stream Deck** `downloads`: zeigt laufende Downloads groß, sonst öffnet sie loadwlr; Stream Deck über die feste Liste `DeckWire.features` (G59). Protokoll nur „loadwlr-Auftrag gemeldet“, „Downloads (loadwlr) an/aus“, keine Nummern.
- **Gemessen 21.12. (Mac mini):** `LoadwlrLinkTests` (14), Gegenprobe ohne Bereichsprüfung des Anteils rot (2 Fehler); loadwlr `ProgressInfoTests` (3, Inhalt der Meldung ohne Titel/Adresse/Pfad).

### G73 – Zubehör-Akku über den Logi-Bolt-Empfänger (neu, 2026-12-21)
- **Datenfluss:** Nur mit Schalter „Akku von Zubehör (Logi Bolt)“ (`accessoryBattery`, ab Werk **aus**) öffnet `LogiHIDPP` per `IOHIDManager` die Logitech-Herstellerseite (Vendor `0x046d`, Usage Page `0xFF00`, Berichte ≥ 20 Byte) des Empfängers. Beim Einschalten, alle 30 Minuten, 15 s nach dem Aufwachen und auf Tastendruck; nie im Sekundentakt.
- **Ausnahme von G1 (bewusst):** Die Lint-Regel `keine_bedienungshilfen` verbietet `IOHIDManager` im App-Code. Einzige Ausnahme ist `Gnotchi/Activities/LogiHIDPP.swift` (`.swiftlint.yml`). Gemessen 21.12. (eigene Testkopie, per `open` gestartet): `IOHIDManagerOpen`/`IOHIDDeviceOpen` = 0, Eingabeüberwachung vorher und nachher „nie gefragt“, kein Dialog. **Braucht der Weg je eine Freigabe, wird er verworfen.**
- **Nur feste Lesebefehle:** Gesendet werden ausschließlich HID++-2.0-Anfragen mit eigener Kennung `0x0A`: Wurzel „Funktion suchen“ (`0x1004` Unified Battery, `0x1000` Battery Status, `0x0005` Name/Art), dann Akku lesen, Name (Länge, Stücke), Art. Keine Schreib- oder Einstellbefehle, Plätze 1…6 fest.
- **Eingaben:** Auf dieser Seite kommen auch HID++-Meldungen anderer Programme an (z. B. von Logi Options+ umgeleitete Tasten). `LogiHIDPP.classify` (rein, getestet) nimmt nur die Antwort auf die eigene Anfrage (Platz, Index, Teil, Kennung); alles andere wird verworfen, nie gespeichert oder protokolliert. Kein `IOHIDDeviceRegisterInputValueCallback`, keine Tastatur- oder Mausseite.
- **Grenzen:** 1 s je Anfrage, 10 s je Lesung, nur im Hintergrund, nie zwei Lesungen gleichzeitig; Gerät und Manager werden immer geschlossen, Rückruf und Run-Loop abgemeldet.
- **Werte vom Gerät:** Prozent nur 0…100 (0 % nur bei kritischer Stufe, sonst „kann keine Prozent“), Name nur druckbar, höchstens 32 Zeichen, angezeigt per `Text(verbatim:)` im Hinweis. Schlüssel je Gerät ist Empfänger-Ort + Platz, nie der Name.
- **Speicher und Protokoll:** Gespeichert werden nur Schalter, Schwellen (aus fester Liste, sonst Werkswert) und Farbe. Werte und Warn-Episoden nur im Arbeitsspeicher. Protokoll nur „Zubehör-Akku an/aus“ und Zahl der Geräte, **nie Gerätenamen**.
- **Ring-Taste und Stream Deck** `accessories`: liest sofort, zeigt alle Geräte als Hinweis; Stream Deck über die feste Liste `DeckWire.features` (G59), ohne die Insel aufzuklappen.
- **Gemessen 21.12. (Mac mini):** `AccessoryBatteryTests` (20). Gegenprobe (Episode „≤“ statt „<“, Antwort ohne Kennungsprüfung) rot mit 6 Fehlern. `/code-audit` (Default): 3 Funde behoben (zweites Gerät unter der Schwelle wurde verschluckt, fremde HID++-1.0-Fehler brachen die eigene Anfrage ab, Lesen nach dem Aufwachen trotz Schalter aus); offen bleibt, dass ein späterer Hinweis den stehenden 10-%-Hinweis ersetzt (Gnotchis Hinweis-Modell).

### G59-Nachtrag – „Gnotchi-Funktion“ (0.55, 2026-12-01)
- **Neuer Befehl** `{"v":1,"cmd":"feature","feature":<id>,"act":<open|toggle|faster|slower>}` über denselben geprüften Socket (Absender-Signatur und Elternprozess Stream Deck wie G59). `feature` nur aus der festen Liste `DeckWire.features` (= Insel-Tasten ohne „Anheften“, Test hält sie gleich), `act` nur aus `FeatureAct`; alles außer `open` nur beim Teleprompter. Sonst `nil` → Verbindung zu.
- **Wirkung = Klick auf die Insel-Taste** (`ActivityModel.runDeckFeature` → `IslandController.openFeature` → `ringTap`/`ringAction`), keine neue Fähigkeit: Fenster öffnen (Einstellungen, Terminal, Teleprompter, Bildschirmfoto-App), Inhalte der Insel zeigen, Mikrofon stumm/laut. Nur, was die Insel gerade anbietet (Schalter aus → nichts, protokolliert). Spiegel startet die Kamera wie in der Insel sichtbar (G27); Terminal öffnet nur ein Fenster, führt nichts aus.
- **Einstellungsseite:** zwei feste Auswahllisten, Werte im Plugin erneut gegen die Listen geprüft; Texte nur per `textContent`.
- **Protokoll:** nur Kennung und Befehl, keine Inhalte.
- **Gemessen 01.12. (Mac mini):** Tests `DeckFeatureTests` (Rundlauf, Grenzen, nur verfügbare Funktionen, Listen gleich). `/code-audit` 01.12.: ein Fund (Mikrofon-Taste außerhalb von Meetings still wirkungslos) behoben, sonst ohne Fund. **Nicht gemessen:** echtes Stream Deck mit dieser Version → Michaels Test.

### G55-Nachtrag – Mixer setzt bei fremden Geräteänderungen nicht mehr zurück (0.55, 2026-12-01)
- Vorher: jede Änderung von `kAudioHardwarePropertyDevices` → alle Taps abgebaut. Jetzt: nur, wenn ein Gerät eines laufenden Taps (Abgriff oder Umleitziel) in der frischen Liste fehlt (`AppTapEngine.lostDevice`); Wechsel der Standard-Ausgabe weiter sofort. Schutz „nie stumm hängen“ bleibt: Fehlt das Gerät, wird abgebaut; liefert die Geräteabfrage nichts, gilt das als „fehlt“.

### Nachtrag 0.14 – Farbcode ohne Raute (0.56, 2026-12-02)
- `ColorCode.bareHex`: Fremdtext aus der Zwischenablage, weiter nach Trimmen ≤ 64 Zeichen; genau 6 Hex-Stellen mit mindestens einem Buchstaben A–F, jede Stelle per `isHexDigit` + `UInt8(radix: 16)` (breite Unicode-Ziffern → keine Farbe). Keine neue Fläche: kein Netz, keine Berechtigung, keine Datenhaltung; erkannte Geheimnisse bleiben verdeckt (Farbe nur für nicht verdeckte Einträge).
- **Gemessen 02.12. (Mac mini):** `ColorCodeTests.testBareHex`, `make test` 1057 grün. `/code-audit` 02.12.: ein Fund (8-stellige Commit-Kennungen wie `c41701f8` als Farbe) behoben, Werkzeuge sauber.

