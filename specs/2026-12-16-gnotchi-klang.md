# Gnotchi – Klang (Stufe 1), 2026-12-16

Anlass: Michael, 16.12.: „können wir so etwas bei uns einbauen? https://tunereflex.com/“ → Stufe 1 „Ja, Stufe 1 bauen“.
Vorbild liefert nur die Idee (Klangregler mit Alltagsnamen, ein Regler für „mehr Druck“, Limiter); kein Code, keine Kurven übernommen.

## Ziel

Die Musik, die gerade in der Insel läuft, klingt per Regler besser: vier Klangregler mit Alltagsnamen und ein Regler
„Impact“. Alles läuft im Arbeitsspeicher auf dem Mac, nichts geht ins Netz.

## Entscheidungen

1. **Wirkt auf die Musik-App der Insel** (Quelle von „Jetzt läuft“: Spotify, Musik, Browser mit YouTube …), nicht auf den
   ganzen Mac. Grund: Gnotchi hat dafür schon den Abgriff je App (Mixer Stufe 2, `AppTapEngine`). Ein Abgriff des ganzen
   Macs würde sich mit den Mixer-Reglern doppeln (App doppelt hörbar). Wechselt die Quelle, wandert der Klang mit; ohne
   Quelle bleibt er bei der letzten App.
2. **Regler:** Bass (Kuhschwanz 110 Hz, ±6 dB), Wärme (Glocke 300 Hz, ±4 dB), Stimme (Glocke 2,5 kHz, ±4 dB),
   Helligkeit (Kuhschwanz 8 kHz, ±6 dB), je −100 … +100 %, ab Werk 0. **Impact** 0 … 100 %, ab Werk 0: Stereo breiter
   (Seitensignal bis +30 %), Bass bis +3 dB, Pegel bis +6 dB. Danach **immer** ein Begrenzer mit Decke −1 dBFS
   (Spitzenbegrenzer ohne Vorausschau, Rückkehr 80 ms), damit Anhebungen nie übersteuern.
3. **Eine Einstellung für alles**, nicht je Genre (das wäre Stufe 2 mit Genre-Erkennung, offen wegen Datenschutz).
4. **Schalter „Klang verbessern“** im Reiter Audio, ab Werk **aus**. Braucht dieselbe Freigabe „Audio-Aufnahme“ wie
   „Lautstärke je App“, aber unabhängig von diesem Schalter.
5. **Dauerregel 01.12.:** eigene Taste „Klang“ im Ring (rechte Seite, nach Mixer), in „Tasten“ und im Klang-Block
   einzeln abwählbar; **Farbe der Kurve wählbar** (Schnellwahl + freie Farbe), Standard Hellblau.
6. **Große Ansicht in der Insel:** oben „Wirkt auf <App>“ mit Ein/Aus, darunter der Frequenzgang als Kurve (aus den
   echten Filterwerten berechnet, kein Pegel, kein Spektrum), die fünf Regler, „Zurücksetzen“.
7. **Nie stumm scheitern:** Fehlt die Freigabe, spielt die App auf mehreren Geräten, gibt es keine Quelle oder zu viele
   Abgriffe, steht der Grund in der Ansicht, mit „Erneut versuchen“, wo das hilft.

## Technik

- `SoundDSP.swift`: Einstellungen, Filterkoeffizienten (RBJ-Kochbuch), Frequenzgang, Begrenzer, `SoundCell`
  (atomare Parameter vom Hauptthread, Filterzustand nur im Echtzeit-Thread, alles beim Aufbau vorab angelegt).
- `AppTapEngine`: Ein Abgriff lebt, solange Regler ≠ 100 % **oder** umgeleitet **oder** die App die Klang-App ist.
  Der Klang läuft im selben Rückruf nach der Verstärkung. Gerätewechsel baut weiter alles ab (Schutz vor stummen Apps);
  der Mixer baut den Klang danach neu auf.
- `MixerModel`: Klang-Zustand, Quelle, Aufbau über dieselben Zeilen wie der Mixer.

## Sicherheit / Datenschutz (SECURE-DESIGN G69)

Kein neuer Datenweg. Ton bleibt im Arbeitsspeicher; gezeichnet wird nur die aus den Reglern berechnete Kurve. Der
Echtzeit-Rückruf weist keinen Speicher zu und sperrt nicht. Eingaben (Regler, gespeicherte Werte) werden begrenzt.

## Tests

Filter: Nullstellung = durchlässig, Bass +100 % hebt 60 Hz um ~6 dB, 10 kHz unberührt; Begrenzer überschreitet −1 dBFS
nie; Gespeichertes wird begrenzt; Motor hält den Abgriff für die Klang-App bei 100 %.
