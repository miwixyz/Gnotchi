# Gnotchi – Akku von Zubehör (Maus, Tastatur), 2026-12-21

Anlass: Michael, 21.12., Quellcode-Abgleich mit Vorssaint (`vorssaint/vorssaint-utils`, GPL-3.0,
`NotchAccessoryService`) → „Ja, beide Specs“. Übernommen wird nur die Idee: eine Warnung, wenn der Akku von Zubehör
schwach wird. Kein Code.

## Messung vorab (Mac mini, 21.12.)

Gemessen, bevor die Spec Annahmen macht:

- `system_profiler SPBluetoothDataType -json` (dieselbe Quelle wie der AirPods-Akku, G70): **verbunden ist nur die
  Tastatur „immurok IK-1“, und sie meldet keinen Akkuwert.** MX Master 4, MX Master 3S, MX Keys M, Magic Keyboard,
  K65 Plus stehen unter „nicht verbunden“. Bei den AirPods steht der Wert aus dem Zwischenspeicher.
- `ioreg -r -k BatteryPercent`: **kein einziges Gerät** liefert `BatteryPercent`.
- USB-HID: ein „USB Receiver“ und ein „2.4G Wireless Receiver“ stecken. Logi Options+ ist installiert. **Ich vermute**
  (nicht gemessen), dass die MX Master 4 am Mac mini über den Logi-Empfänger (Bolt) läuft. Dann meldet macOS ihren
  Akku nicht, und nur Logitechs eigenes Protokoll (HID++) kennt ihn.

**Folge:** Mit den öffentlichen Wegen, die Gnotchi schon nutzt, zeigt die Funktion am Mac mini heute **nichts an**.
Gebaut wird deshalb erst nach den Messschritten unten.

## Ziel

Wird der Akku von Maus, Tastatur oder Trackpad schwach, meldet sich die Insel einmal: „MX Master 4 · 15 %“. Dazu stehen
die Werte auf Wunsch in einer Übersicht.

## Messschritte vor dem Bau (neu geordnet nach Michaels Antwort 21.12.: „MX Master läuft über Bolt“)

Die MX Master 4 bleibt am Logi-Bolt-Empfänger. Den Akku per Bluetooth zu lesen, hilft für sie also nicht, und der
Bluetooth-Kurztest mit der Maus entfällt. Der entscheidende Weg ist der Empfänger:

1. **Bolt-Empfänger (Hauptweg):** Ein Messprogramm in einer Gnotchi-Testkopie (Regel D: in der App, nicht im Terminal)
   spricht über `IOHIDManager` nur die Logitech-Herstellerseite an und fragt mit HID++ „Unified Battery“ (bzw. „Battery
   Status“) den Stand der Maus ab. Zu messen ist:
   - Gibt es einen Wert, und stimmt er mit der Anzeige in Logi Options+ überein?
   - Wird dabei die Freigabe „Eingabeüberwachung“ verlangt? **Wenn ja, ist der Weg verworfen**, denn Gnotchi soll keine
     Tastatur-Freigabe haben.
   - Läuft die Abfrage ungestört neben Logi Options+, das denselben Empfänger nutzt (Maus bewegen und Tasten drücken
     während der Abfrage, Options+ meldet keinen Fehler)?
2. **Bluetooth (Nebenweg, für alle anderen Geräte):** Am MacBook messen, ob dort verbundenes Zubehör über
   `system_profiler`/`ioreg` einen Wert meldet. Am Mac mini ist das gemessen: Die immurok-Tastatur meldet nichts.
3. **Lohnt es sich?** Ich vermute (nicht geprüft), dass Logi Options+ selbst bei schwachem Akku eine Mitteilung zeigt.
   Ist das so, bringt Gnotchi für die MX Master nur die Anzeige in der Insel und am Stream Deck, keine neue Warnung.
   Vor dem Bau einmal in Options+ nachsehen.

Entscheidung danach: Schritt 1 grün → zuerst den Bolt-Weg bauen (Stufe 1). Bluetooth nur, wenn Schritt 2 Geräte mit
Wert findet. Schritt 1 rot → Funktion ruht, bis ein Gerät per Bluetooth einen Wert meldet.

## Messergebnis Schritt 1 (21.12., Mac mini)

Messprogramm als eigene App mit eigener Kennung (`dev.mwlr.boltprobe`, ad hoc signiert, per `open` gestartet, also
nicht mit den Freigaben des Terminals):

- **Wert da:** Der Bolt-Empfänger (PID `0xc548`) antwortet auf der Herstellerseite `0xFF00`. Platz 6 meldet den Namen
  „MX Master 4“ und über „Unified Battery“ (`0x1004`) **30 %**, Stufe „niedrig“ (`0x02`), lädt nicht. Plätze 1–5 melden
  „kein Gerät“ (HID++-Fehler `0x8F`/`0x04`).
- **Keine Freigabe nötig:** `IOHIDManagerOpen` und `IOHIDDeviceOpen` geben `0` zurück. Die Eingabeüberwachung steht
  vorher und nachher auf „nie gefragt“, macOS hat keinen Dialog gezeigt.
- **Options+ ungestört:** Der Logi-Dienst lief die ganze Zeit. Im Protokoll stehen zur Messzeit keine Fehler, nur
  ältere Bluetooth-Meldungen ohne Bezug.
- **Noch offen (nur Michael):** Zeigt Options+ ebenfalls etwa 30 %? Warnt Options+ selbst bei schwachem Akku?

Ergebnis: Schritt 1 grün. Zuerst wird der Bolt-Weg gebaut.

## Entscheidungen (Vorschlag, Michael bestätigt beim Bau)

1. **Wann gelesen wird:** beim Verbinden eines Geräts, danach alle **30 Minuten** und nach dem Aufwachen. Nie im
   Sekundentakt: Akkuwerte ändern sich langsam, und `system_profiler` startet jedes Mal einen Prozess.
2. **Warnschwellen:** 20 % und 10 %, je Gerät und Schwelle **einmal** pro Entladung. Erst wenn der Wert wieder über
   30 % steigt (geladen), wird neu gewarnt. Geräte, die beim Einschalten der Funktion schon unter 20 % stehen, werden
   gleich einmal gemeldet, nicht verschwiegen (anders als im Vorbild, das dann still bleibt).
3. **Anzeige:** Hinweis im Kopfhörer-Hinweis-Stil, 5 s, Gerätename und Prozent, Symbol je Art (Maus, Tastatur, Trackpad).
   Bei 10 % bleibt der Hinweis stehen, bis man klickt.
4. **Übersicht:** Die Taste im Ring zeigt alle Zubehör-Geräte mit Wert, sortiert nach Ladestand. Geräte ohne Wert stehen
   da mit „meldet keinen Akku“ statt zu fehlen (scheitert nicht stumm). So sieht man auch, warum die MX Master fehlt.
5. **AirPods bleiben, wo sie sind** (Kopfhörer-Hinweis, G70). Diese Funktion ist für Eingabegeräte.
6. **Ab Werk aus.** Schalter „Akku von Zubehör“ unter Aktivitäten.
7. **Dauerregel 01.12.:**
   - *Taste im Ring:* „Zubehör-Akku“ (Übersicht, Punkt 4).
   - *Stream Deck:* dieselbe Funktion. Die Taste zeigt das schwächste Gerät mit Wert.
   - *Gestaltung:* Farbe der Werte wählbar wie beim AirPods-Akku. Warnschwellen wählbar (20/10 % ab Werk).

## Technik

- `HeadphoneBattery.swift` wird zu einem gemeinsamen Leser für den Bluetooth-Bericht, `AccessoryBattery.swift` nutzt
  ihn. Fester Pfad und Argumente, keine Shell, Zeit- und Ausgabegrenze (wie G70).
- Zusätzlich `IORegistry` lesend (`BatteryPercent`, `Product`), ohne Freigabe, falls Messung 1 dort Werte zeigt.
- Reine Funktion (getestet) `alerts(previous: [String: Episode], readings: [Reading]) -> ([Alert], [String: Episode])`
  für Schwellen und Episoden. Schlüssel ist die Geräte-Adresse bzw. Registry-ID, nie der Name.
- Bolt-Weg (nur nach grünem Messschritt 1): `LogiHIDPP.swift`, nur die zwei Lese-Befehle, eigene Zeitgrenze, sauber
  schließen.

## Sicherheit / Datenschutz (SECURE-DESIGN G73, neu)

Nur lesen, keine neue Freigabe (Bedingung für den Bolt-Weg, Messschritt 1). Gespeichert wird nur der Schalter und die Schwellen. Akkuwerte und Episoden
liegen im Arbeitsspeicher, Gerätenamen nur in der Anzeige, nie im Protokoll. Der Bolt-Weg öffnet ein Eingabegerät: Es werden
ausschließlich die festen HID++-Lesebefehle gesendet, nie Eingaben gelesen. Braucht das eine Freigabe, wird der Weg
verworfen (siehe Messschritt 1). `/code-audit` beim Bau.

## Tests

- `alerts`: 25 → 19 % warnt einmal, 19 → 18 % nicht erneut, 18 → 9 % warnt (10 %-Stufe), Laden auf 35 % setzt zurück.
  Einschalten bei 15 % warnt einmal.
- Parser: Bluetooth-Bericht mit und ohne Akkuwert, Prozent mit geschütztem Leerzeichen (`80 %`, gemessen), Werte
  außerhalb 0…100 verworfen.
- Übersicht: Gerät ohne Wert erscheint mit „meldet keinen Akku“.

## Geklärt (Michael, 21.12.)

1. **MX Master 4 läuft über Bolt.** Deshalb ist der Bolt-Weg der Hauptweg (Messschritt 1). Welche Tastatur an welchem
   Mac läuft, ist nicht genannt. Am Mac mini ist die immurok IK-1 per Bluetooth gemessen.
2. Den Bluetooth-Kurztest mit der Maus hat Michael zugesagt („alle wie empfohlen“). Er ist nach der Bolt-Antwort aber
   nicht mehr nötig.

## Bau Stufe 1 (21.12., Bolt-Weg)

- Gebaut: `LogiHIDPP.swift` (feste Lesebefehle), `AccessoryBattery.swift` (`alerts`, `overview`, Betrieb), Einstellungen
  unter Aktivitäten (ab Werk aus, Warnschwelle 15/20/25/30 %, „bleibt stehen“ 5/10/15 %, Farbe), Ring- und
  Stream-Deck-Taste `accessories` „Zubehör-Akku“, G73.
- Hinweis: 20 %-Stufe mit „OK“-Knopf (6 s), 10 %-Stufe bleibt bis „OK“. Laden (Gerät meldet „lädt“) beginnt wie > 30 %
  eine neue Entladung.
- Abweichungen von „Entscheidungen“: Gelesen wird beim Einschalten statt „beim Verbinden eines Geräts“ (kein
  Geräte-Beobachter). Die Stream-Deck-Taste zeigt das schwächste Gerät nicht als Wert auf der Taste, sondern löst wie
  der Ring die Übersicht als Hinweis aus (Tastenbilder sind fest). Bluetooth-Geräte: noch nicht (Messung Schritt 2).
- G1-Lint-Regel `keine_bedienungshilfen`: Ausnahme nur für `LogiHIDPP.swift`.
