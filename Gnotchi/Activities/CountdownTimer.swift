import AppKit
import Foundation
import OSLog

/// Eigener Timer (0.5.0, Fahrplan „Timer + Kalender“, Michael 21.10.). Nur lokal: keine Berechtigung, kein Netz,
/// keine Verbindung nach außen. Ein Timer zur Zeit.
struct CountdownTimer: Equatable, Sendable {

    /// Auswahl im Menü und in der großen Insel (Minuten).
    nonisolated static let choices = [5, 10, 15, 25]
    /// Ton-Wiederholung beim Alarm: alle 2,5 s, höchstens 1 Minute (danach pulsiert nur noch die Insel).
    nonisolated static let alarmRepeat: Duration = .milliseconds(2500)
    nonisolated static let alarmSoundLimit = 24

    /// Eigene Zeit (Michael 21.10.): 1 bis 180 Minuten, zuletzt gewählte bleibt (UserDefaults).
    nonisolated static let customRange = 1...180
    nonisolated static let customKey = "timerCustomMinutes"

    nonisolated static func clampCustom(_ m: Int) -> Int {
        min(max(m, customRange.lowerBound), customRange.upperBound)
    }

    /// − / +: unter 10 Minuten in 1er-, darüber in 5er-Schritten.
    nonisolated static func stepCustom(_ m: Int, up: Bool) -> Int {
        let step = (up ? m >= 10 : m > 10) ? 5 : 1
        return clampCustom(up ? m + step : m - step)
    }

    /// Töne bei Ablauf (Michael 21.10.: Tonauswahl): die Systemtöne aus /System/Library/Sounds, gemessen 21.10.
    /// unter macOS 27. Gespielt wird nur ein Name aus dieser Liste, nie ein Pfad aus den Einstellungen.
    nonisolated static let sounds = ["Basso", "Blow", "Bottle", "Frog", "Funk", "Glass", "Hero", "Morse", "Ping", "Pop",
                                     "Purr", "Sosumi", "Submarine", "Tink"]
    nonisolated static let defaultSound = "Glass"
    /// Leerer Name = kein Ton.
    nonisolated static let silent = ""
    /// Ton der App-Familie (26.11.): „Blubb“ mit fallender Tonhöhe, 0,22 s, als `gnotchi.caf` im Bündel.
    /// Zusätzliche Auswahl, die Werkseinstellung bleibt `defaultSound`.
    nonisolated static let familySound = "Gnotchi"
    nonisolated static let familySoundFile = "gnotchi"

    /// Gespeicherter Wert → gültiger Ton (unbekannt → Werkseinstellung).
    nonisolated static func validSound(_ value: Any?) -> String {
        guard let s = value as? String else { return defaultSound }
        return s == silent || s == familySound || sounds.contains(s) ? s : defaultSound
    }

    /// Ton zum Namen: Systemton über den Namen; der Familien-Ton beim ersten Mal aus dem Bündel geladen und unter
    /// seinem Namen angemeldet (`setName`), danach findet ihn `NSSound(named:)` wie einen Systemton. Fehlt etwas,
    /// steht es im Protokoll (Kategorie „timer“) – nie stumm.
    nonisolated static func sound(named sound: String) -> NSSound? {
        if let s = NSSound(named: NSSound.Name(sound)) { return s }
        guard sound == familySound else {
            soundLog.notice("Ton \(sound, privacy: .public) nicht gefunden")
            return nil
        }
        guard let url = AppResources.bundle.url(forResource: familySoundFile, withExtension: "caf") else {
            soundLog.notice("Ton \(familySoundFile, privacy: .public).caf fehlt im Bündel")
            return nil
        }
        guard let s = NSSound(contentsOf: url, byReference: true) else {
            soundLog.notice("Ton \(familySoundFile, privacy: .public).caf nicht lesbar")
            return nil
        }
        s.setName(NSSound.Name(sound))
        return s
    }

    /// Abspielen abseits des Hauptthreads (gemessen 28.10. im Nachbau: erstes `play()` 160–275 ms, danach 11–31 ms –
    /// auf dem Hauptthread hätte die pulsierende Insel gestockt). In der Warteschlange läuft keine Ereignisschleife:
    /// Der Ton erfährt nie, dass er fertig ist, gilt weiter als „spielt“ – jede Wiederholung bliebe stumm, und er
    /// würde nie freigegeben (gemessen 28.10.). Deshalb nach seiner Länge selbst stoppen.
    nonisolated private static let soundQueue = DispatchQueue(label: "dev.mwlr.gnotchi.ton", qos: .userInitiated)
    nonisolated private static let soundLog = Logger(subsystem: "dev.mwlr.gnotchi", category: "timer")

    nonisolated static func play(_ sound: String) {
        guard sound == familySound || sounds.contains(sound) else { return }
        soundQueue.async {
            let start = ContinuousClock.now
            guard let s = Self.sound(named: sound) else { return }
            let started = s.play()
            let ms = (ContinuousClock.now - start) / .milliseconds(1)
            soundLog.notice("Ton \(started ? "gestartet" : "NICHT gestartet", privacy: .public) in \(Int(ms), privacy: .public) ms")
            soundQueue.asyncAfter(deadline: .now() + s.duration + 0.1) { NSSound(named: NSSound.Name(sound))?.stop() }
        }
    }

    /// Eingabe aus dem Menü-Fenster: nur ganze Minuten im Bereich, sonst nil.
    nonisolated static func parseCustom(_ text: String) -> Int? {
        guard let m = Int(text.trimmingCharacters(in: .whitespaces)), customRange.contains(m) else { return nil }
        return m
    }

    /// Optionaler Name (Michael 06.11.), z. B. „Tee“. Nil = ohne Namen.
    nonisolated static let nameLimit = 30

    /// Eingabe → Name: Zeilenumbrüche und Steuerzeichen raus, getrimmt, höchstens `nameLimit` Zeichen; leer → nil.
    nonisolated static func cleanName(_ text: String?) -> String? {
        guard let text else { return nil }
        let flat = String(text.unicodeScalars.map { CharacterSet.controlCharacters.contains($0) ? " " : Character($0) })
        let trimmed = flat.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? nil : String(trimmed.prefix(nameLimit))
    }

    let duration: TimeInterval
    let name: String?
    /// Läuft: Ende. Pausiert: nil.
    private(set) var endsAt: Date?
    /// Pausiert: verbleibende Zeit. Läuft: nil.
    private(set) var pausedRemaining: TimeInterval?

    init(minutes: Int, name: String? = nil, now: Date) {
        duration = TimeInterval(minutes * 60)
        self.name = Self.cleanName(name)
        endsAt = now.addingTimeInterval(duration)
    }

    var isPaused: Bool { pausedRemaining != nil }

    func remaining(now: Date) -> TimeInterval {
        if let pausedRemaining { return pausedRemaining }
        return max(0, (endsAt ?? now).timeIntervalSince(now))
    }

    mutating func pause(now: Date) {
        guard !isPaused else { return }
        pausedRemaining = remaining(now: now)
        endsAt = nil
    }

    mutating func resume(now: Date) {
        guard let left = pausedRemaining else { return }
        endsAt = now.addingTimeInterval(left)
        pausedRemaining = nil
    }

    /// Kurzform für den 40-pt-Flügel neben der Notch (Testbild 21.10.: „25:00“ lief unter die Notch):
    /// „25′“, in der letzten Minute „45s“.
    nonisolated static func shortClock(_ t: TimeInterval) -> String {
        t >= 60 ? "\(Int((t / 60).rounded(.up)))′" : "\(max(0, Int(t.rounded(.up))))s"
    }

    /// „12:34“ bzw. „1:02:03“ – aufgerundet auf volle Sekunden, damit „0:00“ erst beim Ablauf steht.
    nonisolated static func clock(_ t: TimeInterval) -> String {
        let s = Int(t.rounded(.up))
        let h = s / 3600, m = (s % 3600) / 60, sec = s % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, sec) : String(format: "%d:%02d", m, sec)
    }
}

extension ActivityModel {

    private static var timerLog: Logger { Logger(subsystem: "dev.mwlr.gnotchi", category: "timer") }

    /// Startet einen Timer (ersetzt einen laufenden) und zeigt ihn groß, falls die Insel offen ist.
    func startTimer(minutes: Int, name: String? = nil) {
        dismissTimerAlarm()
        timer = CountdownTimer(minutes: minutes, name: name, now: Date())
        timerPickerActive = false
        mirrorActive = false
        rotationCursor = .timer
        Self.timerLog.notice("Timer \(minutes, privacy: .public) Min gestartet")
        scheduleTimerEnd()
    }

    func pauseTimer() {
        timer?.pause(now: Date())
        scheduleTimerEnd()
    }

    func resumeTimer() {
        timer?.resume(now: Date())
        scheduleTimerEnd()
    }

    func stopTimer() {
        timer = nil
        timerTask?.cancel()
        timerTask = nil
        scheduleMenuBarClock()
    }

    /// Klick auf das Timer-Symbol in der Leiste, solange keiner läuft: Auswahl groß zeigen.
    func showTimerPicker() {
        dockPage = nil
        timerPickerActive = true
        awakePageActive = false
        mirrorActive = false
        weatherActive = false
        shelfActive = false
        clipboardActive = false
        speedtestActive = false
        mixerActive = false
        soundActive = false
    }

    /// „12:34“, pausiert „‖ 12:34“.
    nonisolated static func menuBarText(_ t: CountdownTimer, now: Date) -> String {
        (t.isPaused ? "‖ " : "") + CountdownTimer.clock(t.remaining(now: now))
    }

    /// Setzt `menuBarClock` nur bei Änderung (jedes Setzen zeichnet das Menüleisten-Symbol neu).
    func refreshMenuBarClock(now: Date = Date()) {
        let text = timer.map { Self.menuBarText($0, now: now) }
        if menuBarClock != text { menuBarClock = text }
    }

    /// Takt fürs Menüleisten-Symbol: läuft nur, solange ein Timer läuft (nicht pausiert), weckt zur vollen Sekunde.
    private func scheduleMenuBarClock() {
        menuBarClockTask?.cancel()
        menuBarClockTask = nil
        refreshMenuBarClock()
        guard let t = timer, !t.isPaused else { return }
        menuBarClockTask = Task { [weak self] in
            while !Task.isCancelled {
                let left = self?.timer?.remaining(now: Date()) ?? 0
                let frac = left - left.rounded(.down)
                try? await Task.sleep(for: .seconds(frac > 0.001 ? frac : 1))
                guard !Task.isCancelled, let self else { return }
                self.refreshMenuBarClock()
                if self.timer == nil { return }
            }
        }
    }

    private func scheduleTimerEnd() {
        scheduleMenuBarClock()
        timerTask?.cancel()
        timerTask = nil
        guard let t = timer, !t.isPaused else { return }
        let wait = t.remaining(now: Date())
        timerTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(wait))
            guard !Task.isCancelled else { return }
            self?.timerFinished()
        }
    }

    /// Intern statt privat: Tests lösen den Ablauf aus, ohne zu warten.
    func timerFinished() {
        guard let t = timer else { return }
        timer = nil
        timerTask = nil
        scheduleMenuBarClock()
        Self.timerLog.notice("Timer abgelaufen")
        alarmName = t.name
        let sound = CountdownTimer.validSound(UserDefaults.standard.object(forKey: Preferences.Key.timerSound))
        guard timerAlarmEnabled else {
            post(Notice(symbol: "timer", title: t.name ?? "Timer abgelaufen",
                        subtitle: t.name == nil ? "\(Int(t.duration / 60)) Minuten sind um"
                                                : "Timer abgelaufen · \(Int(t.duration / 60)) Min"))
            return CountdownTimer.play(sound)
        }
        timerAlarm = true
        alarmSoundTask?.cancel()
        alarmSoundTask = Task { [weak self] in
            for _ in 0..<CountdownTimer.alarmSoundLimit {
                guard !Task.isCancelled, self?.timerAlarm == true else { return }
                CountdownTimer.play(sound)
                try? await Task.sleep(for: CountdownTimer.alarmRepeat)
            }
        }
    }

    /// Klick auf die pulsierende Insel: Alarm aus.
    func dismissTimerAlarm() {
        alarmSoundTask?.cancel()
        alarmSoundTask = nil
        if timerAlarm {
            timerAlarm = false
            Self.timerLog.notice("Timer-Alarm bestätigt")
        }
    }
}
