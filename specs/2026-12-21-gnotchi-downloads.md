# Gnotchi – Downloads in der Insel, 2026-12-21

Anlass: Michael, 21.12., Quellcode-Abgleich mit Vorssaint (`vorssaint/vorssaint-utils`, GPL-3.0) → „Ja, beide Specs“.
Übernommen wird nur die Idee (Fortschritt laufender Downloads in der Insel, kurz „fertig“). Kein Code: GPL-3.0.

## Ausgangslage (gemessen am Code, 21.12.)

- **Gnotchi** hat keine Download-Anzeige. Gezeigt werden nur das eigene Sparkle-Update und Updates der Familie.
- **loadwlr** verschickt schon eine Fortschrittsmeldung über `DistributedNotificationCenter`:
  `dev.mwlr.loadwlr.fortschritt` mit `auftrag` (UUID), `anteil` (0…1), `zustand`
  (`queued|running|done|failed|cancelled`). Gedrosselt auf ≥ 0,25 s bzw. ≥ 2 % (`Downloader.report`). **Aber nur für
  Aufträge von webwlr** (`guard … job.handoff`). Downloads, die in loadwlr selbst gestartet wurden, melden nichts.
  Titel und Adresse werden bewusst nie gesendet, weil die Meldung an alle Apps des Macs geht.
- Muster für Familienmeldungen in Gnotchi: `QottiLink`, `TippiLink`, `FamilyUpdates`. Es gelten Schema statt Vertrauen,
  Anzeige nur aus festen Texten und geprüften Zahlen, Bundle-IDs fest im Code (SECURE-DESIGN G22/G23).

## Ziel

Während ein Download läuft, zeigt die kleine Insel den Fortschritt. Ist er fertig, steht 3 s „Fertig“ und ein Klick
führt zur Datei. Zuerst für loadwlr (Stufe 1), danach für Browser-Downloads (Stufe 2).

## Entscheidungen (Vorschlag, Michael bestätigt beim Bau)

### Stufe 1 – loadwlr

1. **loadwlr meldet jeden Auftrag**, nicht nur die von webwlr. Ohne `handoff` dient die eigene Job-ID als `auftrag`.
   webwlr bleibt unberührt, weil es nur seine eigenen Auftragsnummern kennt und fremde ignoriert. (Änderung in loadwlr,
   eigenes kleines Release.)
2. **Keine neuen Inhalte in der Meldung.** Titel, Adresse und Dateipfad bleiben draußen. Gnotchi zeigt „loadwlr“ (fester
   Name aus der Positivliste) und den Anteil. Laufen mehrere Aufträge, steht dort „3 Downloads“ und der kleinste Anteil.
3. **Klick** auf die Download-Aktivität öffnet loadwlr (feste Bundle-ID `dev.mwlr.loadwlr`), zuerst einfach nach vorn
   holen. Direkt zum Auftrag springen geht später über `loadwlr://auftrag/<UUID>`, wenn loadwlr das anbietet (Schema gibt
   es schon für `eingang`).
4. **Fertig:** Bei `done` 3 s grünes Häkchen und „Fertig“. Bei `failed` bleibt „Fehlgeschlagen“ stehen, bis man klickt
   (Dauerregel „scheitert nie stumm“). `cancelled` verschwindet still, weil Michael selbst abgebrochen hat.
5. **Hängt ein Auftrag** (60 s keine Meldung bei `running`), zeigt die Insel „loadwlr antwortet nicht“ statt eines ewigen
   Balkens. Beendet sich loadwlr (`NSWorkspace.didTerminateApplication`), verschwinden seine Aufträge sofort.

### Stufe 2 – Browser-Downloads (Safari, webwlr, Chrome, Edge, Helium)

6. **Quelle:** Fortschritt, den Apps für eine Datei veröffentlichen (`Progress.addSubscriber(forFileURL:)` auf dem
   Download-Ordner). Ob webwlr (WebKit) und die Chromium-Browser so veröffentlichen, ist **nicht gemessen**. Der erste
   Schritt von Stufe 2 ist ein Messprogramm in der App selbst (Regel D: nicht im Terminal), sonst bleibt es bei Safari.
7. **Rückfall ohne veröffentlichten Fortschritt:** Teil-Dateien (`.download`, `.crdownload`) im Download-Ordner als
   „läuft“ ohne Prozentangabe zeigen, mit unbestimmtem Balken.
8. **Fertige Datei in die Ablage:** Schalter „Fertige Downloads in die Ablage“ (ab Werk aus), nach dem Muster
   „Bildschirmfotos in die Ablage“ (Verweis, verschwindet nach der eingestellten Zeit, die Datei bleibt liegen).
9. Braucht macOS' Freigabe für den **Download-Ordner**. Sie wird erst beim Einschalten von Stufe 2 erfragt, nie beim Start.

### Für beide

10. **Ab Werk aus**, Schalter „Downloads anzeigen“ unter Live-Aktivitäten, mit Unterpunkten „loadwlr“ und „Browser“.
11. **Neue Aktivität** `LiveActivity.download`. Sie rotiert wie die anderen und ist laut Spec
    `2026-12-21-gnotchi-aktivitaet-waehlen-kombinieren.md` festhaltbar. Der **Timer kann daneben stehen** (dort Punkt 4:
    Hauptaktivität links, Timer rechts).
12. **Dauerregel 01.12.:**
    - *Taste im Ring:* „Downloads“, die die laufenden und die letzten 5 fertigen Downloads dieser Sitzung zeigt.
      Gemerkt wird nichts über einen Neustart hinaus.
    - *Stream Deck:* Funktion „Downloads“ mit Fortschritt als Füllstand auf der Taste.
    - *Gestaltung:* Farbe des Fortschritts wählbar, Standard Hellblau wie die anderen Aktivitäten.

## Technik

- `Gnotchi/Activities/LoadwlrLink.swift` (nach dem Muster von `QottiLink`): Beobachter auf `dev.mwlr.loadwlr.fortschritt`.
  Reine Prüffunktion `parse(_ userInfo:) -> LoadwlrProgress?`: `auftrag` muss eine gültige UUID sein, `anteil` eine endliche
  Zahl in 0…1 (sonst verworfen, nicht geklemmt), `zustand` aus der festen Liste. Höchstens 20 Aufträge gleichzeitig
  gemerkt, älteste fliegen raus. Aufträge leben nur im Arbeitsspeicher.
- `ActivityModel`: Download-Zustand, `rotationItems(…download:)`. Anzeige in `IslandView+Activities`, Ziffern mit fester
  Breite.
- Stufe 2: `Gnotchi/Activities/DownloadWatch.swift`, Abonnement auf den Download-Ordner, nur solange der Schalter an ist.
  Dateinamen nur in der Anzeige, nie im Protokoll.
- loadwlr: `report` ohne den `handoff`-Zwang, `auftrag` = `handoff ?? id`. Ein Test in loadwlr: Auftrag ohne webwlr meldet.

## Sicherheit / Datenschutz (SECURE-DESIGN G72, neu; G71 ist für die Geräte-Rangfolge vorgesehen)

- Verteilte Mitteilungen kann **jeder lokale Prozess** senden und mitlesen. Ein fremder Prozess kann also falsche
  loadwlr-Fortschritte vortäuschen. Folge: nur eine falsche Anzeige, nichts wird ausgeführt. Der Klick öffnet nur die feste
  Bundle-ID. Deshalb: Schema prüfen, nur Zahlen anzeigen, kein Text aus der Meldung.
- loadwlr sendet weiter weder Titel noch Adresse noch Pfad. Neu ist nur, dass auch eigene Aufträge gemeldet werden (UUID,
  Anteil, Zustand). Das ist für Mitleser wertlos.
- Stufe 2 liest den Download-Ordner, aber nur Namen und Fortschritt, keinen Inhalt. Die Freigabe gibt es erst beim
  Einschalten.
- Beim Bau prüft `/code-audit` beide Repos.

## Tests

- `parse`: gültige Meldung ergibt einen Wert. Keine UUID, `anteil` NaN/negativ/>1 und unbekannter Zustand werden verworfen.
- Mehrere Aufträge: Anzeige „3 Downloads“, kleinster Anteil. Ab 21 Aufträgen fliegt der älteste raus.
- `failed` bleibt bis zum Klick, `cancelled` verschwindet, 60 s ohne Meldung → „antwortet nicht“.
- loadwlr-Test: eigener Auftrag ohne webwlr meldet. webwlr-Auftrag meldet weiter die webwlr-UUID.
- Echtes Gerät: in loadwlr ein YouTube-Video laden → Insel zeigt Fortschritt und dann „Fertig“. Klick holt loadwlr.
  Daneben einen Timer starten und kombinieren.

## Geklärt (Michael, 21.12.: „alle wie empfohlen“)

1. Zuerst **nur „Klick öffnet loadwlr“**. Die fertige Datei direkt aus der Insel ziehen ist eine spätere Stufe und
   bräuchte den Pfad über einen geschützten Weg (Auftragsdatei), nie über die offene Mitteilung.
2. **Erst Stufe 1 (loadwlr) bauen.** Stufe 2 (Browser) bleibt in dieser Spec stehen, wird aber erst nach der Messung aus
   Punkt 6 geplant.

## Umgesetzt (Stufe 1, 21.12.)

- loadwlr: `Downloader.progressInfo` meldet jeden Auftrag (`handoff ?? id`), Test `ProgressInfoTests` (3).
- Gnotchi: `Activities/LoadwlrLink.swift` (Schema, Einordnen, Zeile, Betrieb), Aktivität `.download`, kleine Anzeige
  `DownloadCompact` mit Ring und Prozent (Timer daneben möglich), große Anzeige über `ActivityCard`, Taste und
  Stream-Deck-Funktion „Downloads“, Farbe wählbar (Standard `#8FD3FF`), Einstellungen unter Aktivitäten.
- **Abweichend:** „Fertig“ steht 3 s, wie geplant, aber ohne eigene Liste der letzten 5 fertigen Downloads. Die große Insel
  zeigt nur die Zahl „Seit dem Start fertig: n“, weil Gnotchi ohne Titel nichts Unterscheidbares hätte.
- **Abweichend:** Fehlertext in der Pille kurz „Fehlgeschlagen“ (Testbild: „Download fehlgeschlagen“ wurde abgeschnitten).
- Die große Insel ist in den Testbildern nicht prüfbar (der Testaufbau zeichnet die abgekoppelte große Insel generell
  leer, auch bestehende Ansichten); sie wird in der Testversion geprüft.
- Stufe 2 (Browser) bleibt offen, Messung aus Punkt 6 zuerst.

