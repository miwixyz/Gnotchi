# Gnotchi – Aktivität wählen und kombinieren, 2026-12-21

Anlass: Michael, 21.12., beim Abgleich mit den Release-Notes einer anderen Dynamic-Island-App (Version 3.4.0) → „Ja, beide als Spec“.
Das Vorbild liefert nur die Idee: Bei mehreren Aktivitäten wählt man eine aus oder zeigt einen Timer neben Musik, Agent
oder Download. Code und Aussehen werden nicht übernommen.

## Ausgangslage (gemessen am Code, 0.61.1)

- `ActivityModel+Rotation.swift`: Laufen mehrere Aktivitäten (`LiveActivity`: Termin, Timer, Medien, Kopfhörer, Claude,
  Updates), wechselt die kleine Insel alle 4 s. Mit der Maus darauf bleibt sie stehen (`setRotationPaused`).
- Die große Insel hat schon eine Leiste (`chipItems`). Ein Klick darauf zeigt die Aktivität groß (`select(_:)`) und gilt
  nur für die große Insel.
- Rotation ist abschaltbar („Rotation“ unter Live-Aktivitäten). Dann bleibt immer die erste Aktivität stehen, ohne dass man
  wählen kann, welche das ist.

Problem: Bei Tee-Timer und Musik springt die kleine Insel alle 4 s zwischen beiden hin und her. Man sieht nie beides zugleich
und kann nicht sagen „zeig nur das“.

## Ziel

1. **Wählen:** Eine laufende Aktivität lässt sich in der kleinen Insel festhalten. Die Rotation ruht dann, bis diese Aktivität
   endet.
2. **Kombinieren:** Der Timer steht klein **neben** einer zweiten Aktivität (Musik, Claude, Update), statt sich mit ihr
   abzuwechseln.

## Entscheidungen (Vorschlag, Michael bestätigt beim Bau)

1. **Wo man wählt:**
   - **Rechtsklick auf die kleine Insel.** Das Menü bekommt oben, nur bei ≥ 2 Aktivitäten, die Einträge
     „Nur <Aktivität> zeigen“ (je laufender Aktivität, mit Symbol), „Timer dazu zeigen“ (nur bei laufendem Timer)
     und „Wieder abwechseln“ (nur wenn etwas festgehalten ist). Rechtsklick gibt es schon („Einstellungen …“, „Hilfe …“).
     Kein neuer Mithörer, keine Freigabe.
   - **Leiste der großen Insel:** Rechtsklick auf ein Symbol bietet dieselben Einträge.
   - **Nicht beim Überfahren** wie im Vorbild: Das Überfahren öffnet in Gnotchi schon die große Insel („Aufklappen nach“).
     Eine zweite Bedeutung beim Überfahren würde sich damit beißen.
2. **Festhalten endet von selbst**, sobald die Aktivität endet (Timer abgelaufen, Musik 5 s pausiert und ausgeblendet,
   Claude fertig). Danach gilt wieder die Rotation. Nichts wird über einen Neustart hinaus gemerkt: Eine Wahl betrifft eine
   laufende Sache, keine Einstellung.
3. **Vorrang bleibt:** Tippi-Aufnahme, Anruf, kurze Hinweise (Kopfhörer, neuer Titel) und der ablaufende Timer (orange
   pulsierend) verdrängen wie heute auch eine festgehaltene Aktivität. Danach kehrt die Wahl zurück.
4. **Kombiniert** sieht so aus: links neben der Notch (bzw. links in der Pille) die Hauptaktivität wie heute, rechts statt
   des Pegels die **Restzeit des Timers** (`12:40`, Ziffern mit fester Breite, damit nichts springt). Mit Namen ist der
   Name nur in der großen Insel zu sehen, klein nur die Zeit. Ohne Notch wird die Pille um die Zeitbreite breiter, und das
   einmal beim Kombinieren, nicht jede Sekunde (Dauerregel „feste Kästen“).
   Nur der **Timer** lässt sich dazu kombinieren. Zwei beliebige Aktivitäten nebeneinander wären zu eng.
5. **Ab Werk:** keine Änderung des heutigen Verhaltens. Ohne Wahl rotiert die Insel wie bisher. Zusätzlich ein Schalter
   unter Live-Aktivitäten: **„Timer immer neben Musik zeigen“** (ab Werk aus). Ist er an, kombiniert Gnotchi von selbst,
   sobald Timer und Musik gleichzeitig laufen.
6. **Dauerregel 01.12.:**
   - *Taste im Ring:* **keine**. Die Wahl betrifft eine laufende Aktivität, eine feste Taste hätte nichts Eigenes zu tun.
     Das wird hier ausdrücklich als Ausnahme genannt.
   - *Gestaltung:* **Farbe der Timer-Zeit** in der kombinierten Ansicht wählbar (Schnellwahl + freie Farbe), Standard
     wie die heutige Timer-Farbe der Menüleiste.
   - *Stream Deck:* Die Funktion „Timer“ bekommt eine Option „Neben Musik zeigen an/aus“. Das ist nur nötig, wenn Michael
     es will (offene Frage 2).

## Umgesetzt abweichend (21.12., beim Bau)

- **Pille bleibt 180 pt breit.** Der Titel der Musik kürzt sich, statt dass die Pille wächst. Das ist ruhiger (Dauerregel
  „feste Kästen“), und „25:00“ passt (Testbild `pill-compact-side-timer`).
- **Mikrofon/Kamera gehen vor:** Neben der Notch stehen dann nur die Punkte, ohne Notch Punkte und Zeit.
- Mit „Wiedergabe-Knöpfe in der kleinen Insel“ bleibt ohne Notch Pause/Wiedergabe vor der Zeit, neben der Notch steht nur
  die Zeit.
- Daneben stehen kann der Timer bei **Musik und Claude**. Bei Updates nicht: Deren rechter Rand ist belegt.

## Technik

- `ActivityModel+Rotation.swift`: neuer Zustand `heldActivity: LiveActivity?` und `combineTimer: Bool`. Reine Funktion
  (testbar) `resolve(cursor:items:enabled:held:)`: Ist `held` in `items`, wird es gezeigt, sonst gilt die bisherige Regel.
  `advance` steht still, solange `held` gültig ist. Endet die Aktivität (`held` nicht mehr in `items`), wird `held`
  geleert.
- Reine Funktion `compactPair(current:items:combine:autoCombine:) -> (main: LiveActivity?, side: LiveActivity?)`:
  `side == .timer` nur, wenn der Timer läuft und `main != .timer`. Dann nimmt die Rotation den Timer aus der Liste, damit
  er nicht doppelt erscheint.
- Kleine Insel (`IslandView`): rechte Seite zeigt bei `side == .timer` die Restzeit statt Pegel/Lautsprecher.
  `monospacedDigit()`, feste Breite aus der längsten möglichen Anzeige (`59:59`, ab 1 h `1:59:59`).
- Rechtsklick-Menü: Einträge aus `rotationItems` erzeugen. Titel nur aus festen Texten und App-Namen der Familie, nie
  Medien- oder Sitzungstitel (die könnten persönlich sein und landen in keinem Menü).
- Einstellungen: Schalter „Timer immer neben Musik zeigen“ und Farbwahl im Block Live-Aktivitäten, Hilfe-Text und README.

## Sicherheit / Datenschutz

Kein neuer Datenweg, keine Freigabe, kein Mithörer. Nur eine neue Anzeige vorhandener Zustände. Gespeichert wird nur der
Schalter und die Farbe (`UserDefaults`). Kein SECURE-DESIGN-Eintrag nötig. Das wird beim Bau mit `/code-audit` bestätigt.

## Tests

- `resolve`: festgehaltene Aktivität gewinnt. Endet sie, gilt die erste der Liste. Bei Rotation aus und ohne Wahl ist es
  wie bisher.
- `advance`: steht bei gültigem `held`, läuft nach dessen Ende weiter.
- `compactPair`: Timer + Musik ergibt (Musik, Timer). Bei nur dem Timer ergibt es (Timer, nil). Bei Timer + Claude und
  `autoCombine` ohne Wahl rotiert es (Automatik nur bei Musik). Bei kombiniertem Timer enthält die Rotationsliste keinen
  Timer.
- Vorrang: ablaufender Timer verdrängt eine festgehaltene Musik und gibt sie danach zurück.
- Sichttest (`/app-sichttest`): Pille ohne Notch am Mac mini. Die Breite ändert sich beim Kombinieren einmal, danach
  nicht mehr pro Sekunde (an zwei Bildschirmfotos im Abstand von 3 s messen).

## Geklärt (Michael, 21.12.: „alle wie empfohlen“)

1. Gewählt wird **nur per Rechtsklick** (kleine Insel und Leiste der großen Insel), keine Auswahl beim Verweilen.
2. **Keine Stream-Deck-Option** „Neben Musik zeigen“. Es reicht der Schalter in den Einstellungen. Nachrüsten, falls
   Michael sie vermisst.
