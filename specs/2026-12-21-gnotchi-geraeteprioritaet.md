# Gnotchi – Geräte-Rangfolge (automatisch umschalten), 2026-12-21

Anlass: Michael, 21.12., beim Abgleich mit den Release-Notes einer anderen Dynamic-Island-App (Version 3.4.0) → „Ja, beide als Spec“.
Das Vorbild liefert nur die Idee: Ausgabe und Mikrofon schalten auf das höchstrangige angeschlossene Gerät. Code und
Aussehen werden nicht übernommen.

## Ausgangslage (gemessen am Code, 0.61.1)

- `MixerFavorites.swift`: Je Liste (Ausgabe, Mikrofon) gibt es bis zu 6 Favoriten, gemerkt an der festen Geräte-UID, in der
  Reihenfolge des Festlegens. Gesetzt werden sie über „Favoriten …“ im Auswahlfeld. Sie erscheinen als Tasten unter dem
  Auswahlfeld (`MixerView`), und ein Klick schaltet um (`MixerModel.selectDevice(uid:input:)`).
- Umschalten: Ausgabe über `OutputDevices.select`, Mikrofon über `MixerAudio.setDefault(.input, …)`.
  `OutputDevices.lastSelection`/`selectedByUs` unterscheidet schon eigene von fremden Wechseln (für den Kopfhörer-Hinweis).
- Ein Mithörer auf `kAudioHardwarePropertyDevices` existiert schon (`PrivacyMonitor.devicesChanged`).
- Es gibt keine Automatik: Wird ein Gerät angesteckt, entscheidet macOS. Bei Bluetooth-Kopfhörern ist das meist der
  Kopfhörer, bei USB-Interfaces oder Monitor-Lautsprechern oft nicht.

## Ziel

Wird ein Gerät angeschlossen oder getrennt, stellt Gnotchi Ausgabe bzw. Mikrofon des Macs auf das **höchstrangige
angeschlossene Favoriten-Gerät**. Die Rangfolge legt Michael einmal fest.

## Entscheidungen (Vorschlag, Michael bestätigt beim Bau)

1. **Die Favoriten sind die Rangfolge.** Es gibt keine zweite Liste: Die vorhandenen Favoriten bekommen eine Reihenfolge,
   und Platz 1 hat den höchsten Rang. Michael muss nichts Neues lernen, und die Tasten unter dem Auswahlfeld erscheinen in
   derselben Reihenfolge.
2. **Sortieren per Ziehen** (Dauerregel 06.12.): Unter Einstellungen → Audio zeigt der Block „Geräte-Rangfolge“ je Liste
   die Favoriten als Zeilen mit Griff und Einfügelinie, auch nicht angeschlossene (grau, „nicht da“). Pfeile hoch/runter
   gibt es nur als Ergänzung (Tastatur, Bedienungshilfen). Entfernen geht per Minus in der Zeile (Dauerregel „Anlegen heißt
   auch Bearbeiten und Löschen“).
3. **Schalter je Liste:** „Ausgabe automatisch wählen“ und „Mikrofon automatisch wählen“, beide **ab Werk aus**.
4. **Wann umgeschaltet wird — nur bei Ereignissen, nie dauernd:**
   - Ein Gerät kommt hinzu, das in der Rangfolge **über** dem aktuellen Gerät steht → umschalten.
   - Das aktuelle Gerät verschwindet → auf das höchste noch angeschlossene Favoriten-Gerät. Ist keins da, entscheidet macOS.
   - Wählt Michael selbst ein Gerät (Mixer, Systemeinstellungen, Kontrollzentrum), gilt das. Gnotchi stellt es **nicht**
     zurück, bis zum nächsten Anschließen oder Trennen. So kämpft die Automatik nie gegen eine Hand.
   - Beim Start von Gnotchi und nach dem Aufwachen wird **nicht** umgestellt. Nach dem Aufwachen melden sich Geräte neu
     an, und das sähe aus wie „angeschlossen“. Erst ein Gerät, das danach neu erscheint, zählt.
5. **Abwarten:** Bluetooth-Geräte melden sich in Stufen an (erst ohne, dann mit Ausgabe). Gnotchi wartet 1,5 s nach dem
   letzten Geräteereignis und entscheidet dann einmal.
6. **Rückmeldung:** Jeder automatische Wechsel zeigt 3 s den vorhandenen Kopfhörer-Hinweis-Stil mit „Ausgabe: <Gerät>“
   bzw. „Mikrofon: <Gerät>“ und einen Knopf **„Zurück“**, der das vorherige Gerät wieder einstellt. Nie stumm umschalten.
7. **Mikrofon und Bluetooth-Kopfhörer:** Wird das Mikrofon eines Bluetooth-Kopfhörers (AirPods) Standard-Mikrofon, schaltet
   macOS den Kopfhörer in den Sprechmodus, und die Musik klingt deutlich schlechter. Im Rangfolge-Block steht deshalb neben
   einem Bluetooth-Mikrofon ein Hinweis: „Musik klingt über diesen Kopfhörer schlechter, solange sein Mikrofon gewählt
   ist.“ Michael entscheidet, ob er es trotzdem nach oben zieht.
8. **Apps mit eigener Geräteauswahl** (Teams, Zoom) behalten ihr Gerät, wie heute. Das steht im Hilfe-Text. Während eine
   Meeting-App das Mikrofon nutzt (Erkennung gibt es schon beim Meeting-Leiser), schaltet Gnotchi das **Mikrofon nicht**
   automatisch um. Die Ausgabe wird umgeschaltet: Wer mitten im Anruf AirPods einsteckt, will sie hören.
9. **Dauerregel 01.12.:**
   - *Taste im Ring:* **„Geräte-Automatik“**, ab Werk aus. Ein Klick schaltet beide Automatiken an/aus. Die Taste leuchtet,
     solange mindestens eine an ist. Das ist nützlich, um sie für einen Vortrag kurz anzuhalten. Abwählbar unter Tasten und
     im Block selbst.
   - *Stream Deck:* dieselbe Funktion als Taste (Liste „Gnotchi-Funktion“).
   - *Gestaltung:* Farbe des Hinweises beim automatischen Wechsel wählbar, Standard wie der Kopfhörer-Hinweis.

## Technik

- `MixerFavorites`: neu `moved(_:from:to:)` (rein, getestet). `toggled` bleibt (neue Favoriten unten = niedrigster Rang).
- Neu `DevicePriority.swift` (reine Logik, getestet):
  `decide(ranking: [String], connected: [Device], current: String?, appeared: Set<String>, vanished: Set<String>,
  manualSince: Date?, wakeUntil: Date?) -> String?`. Rückgabe ist die UID, auf die umgeschaltet wird, oder nil.
- Auslöser: vorhandener Mithörer auf `kAudioHardwarePropertyDevices` und auf das Standardgerät. Gnotchi merkt sich die
  zuletzt bekannte UID-Menge und erkennt so hinzugekommene/verschwundene Geräte, mit 1,5 s Entprellung
  (`Task.sleep`, Abbruch beim nächsten Ereignis).
- Eigene Wechsel laufen über `OutputDevices.select` bzw. `MixerAudio.setDefault` und werden wie heute als „von uns“
  markiert. Ein Wechsel, der nicht von uns kommt, setzt `manualSince`.
- Aufwachen: `NSWorkspace.didWakeNotification` → `wakeUntil = jetzt + 5 s`. In dieser Zeit wird nur die UID-Menge
  übernommen, ohne Entscheidung.
- Einstellungen → Audio: Block „Geräte-Rangfolge“ (sortierbare Liste, zwei Schalter, Farbe). Ring-Taste, Stream-Deck-Aktion,
  Hilfe, README, CHANGELOG.

## Sicherheit / Datenschutz (SECURE-DESIGN G71, neu)

Kein neuer Datenweg, keine neue Freigabe: Es wird nur Standard-Core-Audio gelesen und gesetzt, wie heute im Mixer.
Gespeichert werden nur Geräte-UIDs und Schalter (`UserDefaults`), keine Namen. Risiko: Gnotchi schaltet das Mikrofon um,
ohne dass Michael es merkt (z. B. auf ein Gerät im Raum). Das verhindern der Hinweis mit „Zurück“ (Punkt 6), die Sperre
während Meetings (Punkt 8) und der ab Werk ausgeschaltete Schalter. Beim Bau prüft `/code-audit` das.

## Tests

- `decide`:
  - Höherrangiges Gerät erscheint → umschalten. Niedrigeres erscheint → nichts. Aktuelles verschwindet → nächstes
    angeschlossenes Favoriten-Gerät, ohne Favoriten → nil.
  - Nach manuellem Wechsel ändert ein Ereignis ohne neues Gerät nichts. Ein neues höherrangiges Gerät danach schaltet um.
  - Innerhalb des Aufwach-Fensters → nil.
  - Mikrofon bei laufendem Meeting → nil, Ausgabe weiter.
- `moved`: Grenzen (oben/unten, gleicher Platz), unbekannte Indizes ändern nichts.
- Entprellung: drei Ereignisse in 1 s ergeben genau eine Entscheidung.
- Echtes Gerät (Michael, MacBook): AirPods bei laufender Musik verbinden, Rangfolge AirPods > eingebaut → Wechsel mit
  Hinweis. „Zurück“ funktioniert. Danach in Systemeinstellungen von Hand umstellen → Gnotchi stellt nicht zurück.

## Geklärt (Michael, 21.12.: „alle wie empfohlen“)

1. **6 Plätze je Liste** bleiben (wie heute bei den Favoriten). Welche Geräte im Wechsel sind, hat Michael nicht einzeln
   genannt. Beim Echttest prüfen, ob die Plätze reichen.
2. Die Meeting-Sperre gilt **nur für das Mikrofon**. Die Ausgabe schaltet auch im Anruf um (AirPods einstecken → hören).
