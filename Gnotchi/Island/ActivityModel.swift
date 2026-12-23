import Foundation
import Observation

/// Was die Insel zeigt: Musik und (ab 0.2.0) weitere Aktivitäten. Nur Zusammenfassung – die Quellen
/// laufen getrennt, `AppModel` startet und stoppt sie je Einstellung (specs/2026-10-20-gnotchi-0.2.0.md).
@MainActor
@Observable
final class ActivityModel {

    /// Kurzer Hinweis (Kopfhörer verbunden/getrennt). Gerätenamen vergibt der Nutzer frei → nur
    /// bereinigt übergeben (OutputDevices.cleanName) und als `Text(verbatim:)` zeigen.
    struct Notice: Equatable, Sendable {
        let symbol: String
        let title: String
        let subtitle: String
        /// Knopf im Hinweis (0.18). Nur mit Knopf ist der Hinweis anklickbar, sonst gehen Klicks durch.
        var action: NoticeAction? = nil
        /// Farbe des Untertitels (0.60, AirPods-Akku, wählbar); nil = grau wie bisher.
        var tint: TeleprompterModel.TextColor? = nil
        /// Bleibt stehen, bis man den Knopf drückt (Zubehör-Akku an der unteren Schwelle, G73).
        var sticky = false
    }

    /// Was der Knopf im Hinweis tut. Eine feste Liste statt Closure, damit `Notice` vergleichbar bleibt.
    enum NoticeAction: Equatable, Sendable {
        /// Rausgezogene Ablage-Einträge zurücklegen – für Ziele, die „kopiert“ melden und nichts anlegen.
        case restoreShelf
        /// Zuletzt entfernte Ablage-Einträge zurücklegen („Rückgängig“ nach Entfernen oder Leeren, 0.42).
        case undoShelf
        /// Geräte-Rangfolge (G71): automatischen Wechsel zurücknehmen.
        case revertDevice
        /// Gesehen: nur schließen (Zubehör-Akku, G73).
        case acknowledge

        var title: String {
            switch self {
            case .restoreShelf: "Zurückholen"
            case .undoShelf: "Rückgängig"
            case .revertDevice: "Zurück"
            case .acknowledge: "OK"
            }
        }
    }

    /// Mikrofon/Kamera gerade in Gebrauch (0.2.0). App-Namen aus dem lokalen Bundle, nie ins Protokoll.
    struct Privacy: Equatable, Sendable {
        var micApps: [String] = []
        var camera = false

        static let none = Privacy()

        var mic: Bool { !micApps.isEmpty }
        var isActive: Bool { mic || camera }

        /// Kurzform für die kleine Pille ohne Notch.
        var compactLabel: String? {
            switch (mic, camera) {
            case (true, true): "Mikrofon · Kamera"
            case (true, false): "Mikrofon"
            case (false, true): "Kamera"
            case (false, false): nil
            }
        }

        /// Welche Apps das Mikrofon nutzen, für die große Ansicht.
        var micLine: String? { mic ? micApps.joined(separator: ", ") : nil }
    }

    /// Tippi-Diktat (0.2.0): nimmt auf (seit) oder wandelt um.
    enum Recording: Equatable, Sendable {
        case recording(since: Date), transcribing
    }

    let media: NowPlayingModel
    private(set) var recording: Recording?
    /// Pegel getrennt vom Zustand: Nur die Ansicht liest ihn. Die Insel-Steuerung beobachtet `recording` –
    /// läge der Pegel darin, liefe ihr `refresh` (mit Fensterliste) 10×/s.
    private(set) var recordingLevel: Double = 0
    /// Tippis Live-Text (0.3.0, G21). Nur sichtbar, solange `recording` läuft; nie protokollieren.
    private(set) var liveText: String?
    /// Qotti-Kontingent (0.3.0, G22): nur Zahlen. Hält die Insel nicht offen, nur Zeile in der großen Insel.
    private(set) var quota: QottiLink.Snapshot?
    private(set) var notice: Notice?
    private(set) var privacy = Privacy.none
    @ObservationIgnored private var noticeTask: Task<Void, Never>?
    @ObservationIgnored private let noticeDuration: Duration

    // MARK: Live-Aktivitäten (0.4.0) – Logik in ActivityModel+Rotation.swift

    /// Ton läuft über Bluetooth (Kopfhörer-Aktivität). Gerätename bereinigt (OutputDevices.cleanName).
    private(set) var headphones: Headphones?
    /// Gemeldete Updates der Familien-Apps (G23), in fester Reihenfolge.
    private(set) var familyUpdates: [FamilyUpdates.Entry] = []
    /// Gnotchis eigenes Update (Sparkle), nur bei eingeschaltetem „Updates der App-Familie“.
    private(set) var ownUpdate: FamilyUpdates.Entry?
    /// Nächster Termin aus Kalli (0.5.0, G26), nur ab 15 Minuten vor Beginn bis Beginn gesetzt.
    private(set) var upcomingEvent: KalliEvents.Event?
    /// Spiegel (0.5.0, G27): Schalter in den Einstellungen bzw. gerade groß gezeigt.
    var mirrorEnabled = false
    var mirrorActive = false
    /// Eigener Timer (0.5.0); Logik in CountdownTimer.swift. Nur dort setzen.
    var timer: CountdownTimer?
    /// Timer-Auswahl groß gezeigt (Klick auf das Timer-Symbol, solange keiner läuft).
    var timerPickerActive = false
    /// Wach bleiben (0.21.0): Logik + Einstellungen; groß gezeigt?
    var awake: StayAwake?
    var awakePageActive = false
    @ObservationIgnored var timerTask: Task<Void, Never>?
    /// Abgelaufener Timer: Insel pulsiert, bis man klickt (Michael 21.10.: „Töne zu kurz, man überhört es“).
    var timerAlarm = false
    /// Name des abgelaufenen Timers für die Alarm-Karte (nil = ohne Namen).
    var alarmName: String?
    /// Restzeit-Text neben dem Menüleisten-Symbol (nil = kein Timer). Wird nur bei echter Änderung gesetzt:
    /// Eine `TimelineView` im `MenuBarExtra`-Label lief 06.11. in eine Endlosschleife (Hauptthread 99 %).
    var menuBarClock: String?
    @ObservationIgnored var menuBarClockTask: Task<Void, Never>?
    /// Schalter „Timer-Ablauf bis Klick anzeigen“; aus = kurzer Hinweis + ein Ton wie zuvor.
    var timerAlarmEnabled = true
    @ObservationIgnored var alarmSoundTask: Task<Void, Never>?
    /// Angeheftet (Stecknadel, Michael 21.10.): große Insel bleibt offen, Hintergrund durchscheinendes Glas.
    var pinned = false
    /// Einstellung „Wiedergabe immer groß“: Player bleibt die große Ansicht, andere Aktivitäten als Glas-Schicht.
    var playerFirst = false
    /// Einstellung „Wiedergabe-Knöpfe in der kleinen Insel“: Pause/Wiedergabe und Weiter dauerhaft (statt Pegel).
    var compactControls = false
    /// Tasten-Ring (0.28.0): Werkzeuge als runde Tasten um die große Insel (aus = alte Leiste, Preferences.ring).
    var ringEnabled = true
    /// Leiste mit Werkzeugseite statt Ring (0.66.0, Preferences.dock) und ihr schwarzer Verlauf.
    var dockEnabled = false
    var dockBlack = true
    /// Offene Seite der Leiste; nil = Musik bzw. die gewählte Aktivität.
    var dockPage: DockPage?
    /// Vom Nutzer eingeschaltete Ring-Tasten (Preferences.ringButtons).
    var ringOn: Set<RingButton> = RingButton.defaults
    /// Mikrofon-Taste immer zeigen (sonst nur, solange eine App das Mikrofon nutzt oder es stumm ist).
    var ringMicAlways = false
    /// Mikrofon stumm (0.28.0, G52).
    var mic = MicMute()
    /// Batterie in der Ruhe-Insel (0.28.0): Schalter und Beobachter.
    var batteryIdle = false
    /// Apps, die in diesem Lauf das Mikrofon genutzt haben (nur Namen, nur Arbeitsspeicher): Auswahl der Meeting-Apps.
    @ObservationIgnored var micAppsSeen: Set<String> = []
    /// Meeting-Leiser (0.29.0): meldet, welche Apps das Mikrofon nutzen.
    @ObservationIgnored var onPrivacyChange: (([String]) -> Void)?
    var battery = BatteryMonitor()
    /// 0.16.0: ohne Hardware-Notch und ohne Live-Aktivität Menüleisten-Optik statt Schwarz (Preferences.quietIsland).
    var quietIsland = true
    /// 0.61.0: Deckkraft der dunklen Schicht über der ruhigen Glas-Insel (Preferences.quietTint).
    var quietTint = 0.0
    /// Ungelesen-Zähler in der kleinen Insel (0.9.0, Michael 22.10.: ein-/ausschaltbar). Band und groß zeigen die Zahlen
    /// unabhängig davon.
    var compactUnread = true
    /// Einstellung „Aufklappen als Band“ (0.5.0): seitlich breit statt nach unten.
    var bandStyle = false
    /// Bei „Wiedergabe immer groß“: in der Leiste gewählte Aktivität, die über dem Player liegt.
    var overlayActivity: LiveActivity?
    /// Welche Aktivität die kleine Insel gerade zeigt; nil oder nicht mehr aktiv = die erste.
    var rotationCursor: LiveActivity?
    /// Maus über einer Insel: Takt steht.
    var rotationPaused = false
    /// Einstellung „Rotation“: aus = immer die erste Aktivität.
    var rotationEnabled = true
    /// Nach einem Trackwechsel 3 s die breitere Form mit Titel · Interpret.
    var trackFlash = false
    /// Per Rechtsklick festgehaltene Aktivität der kleinen Insel (ActivityModel+Hold); endet mit ihr.
    var heldActivity: LiveActivity?
    /// Rechtsklick „Timer daneben zeigen“: nil = keine Wahl (dann gilt `timerBesideMusic`); endet mit dem Timer.
    var timerCombineChoice: Bool?
    /// Einstellung „Timer neben der Musik zeigen“ (ab Werk aus).
    var timerBesideMusic = false
    /// Farbe der Timer-Zeit neben der Hauptaktivität.
    var sideTimerColor = Preferences.sideTimerColorDefault
    /// Geräte-Rangfolge (G71): Ring-Taste „Geräte-Automatik“ und „Zurück“ im Hinweis; gesetzt von `DeviceAutoSwitch`.
    var deviceAutoOn = false
    @ObservationIgnored var deviceAutoToggle: (() -> Void)?
    @ObservationIgnored var deviceRevert: (() -> Void)?
    /// Downloads (G72): Zeile aus `LoadwlrLink`, Zahl der fertigen seit dem Start, Farbe, Klick öffnet loadwlr.
    private(set) var downloadSummary: LoadwlrLink.Summary?
    private(set) var downloadFinished = 0
    var downloadColor = LoadwlrLink.colorDefault
    var downloadsAvailable = false
    @ObservationIgnored var openDownloads: (() -> Void)?
    /// Taste im Ring unter der Maus: die Insel schreibt ihren Namen selbst daneben. Hinweistexte (`.help`) zeigt macOS
    /// im Inselfenster nie, auch nicht mit `allowsToolTipsWhenApplicationIsInactive` (Michael getestet 21.12.).
    var ringHover: RingButton?
    @ObservationIgnored var rotationTask: Task<Void, Never>?
    @ObservationIgnored var flashTask: Task<Void, Never>?
    @ObservationIgnored let rotationInterval: Duration
    @ObservationIgnored let flashDuration: Duration

    /// Wetter (0.7.0, G31): letzte Vorhersage für den gewählten Ort; nur Arbeitsspeicher. Groß gezeigt = `weatherActive`.
    private(set) var weather: Weather.Forecast?
    var weatherActive = false

    /// Dateiablage (0.8.0, G32): angezeigte Einträge (nur Name + Lesezeichen), gerade wird irgendwo eine Datei gezogen,
    /// Ablage groß gezeigt. Aktionen über `shelf` (ShelfLink).
    var shelfItems: [ShelfStore.Item] = []
    var fileDragActive = false
    var shelfActive = false
    @ObservationIgnored weak var shelf: ShelfLink?
    /// Zwischenablage (0.11.0, G37): läuft = Symbol in der Leiste; groß gezeigt = `clipboardActive`.
    var clipboard: ClipboardLink?
    /// Schnelleingabe öffnen (G61); `nil` = aus (dann keine Ring-Taste).
    var openQuickEntry: (() -> Void)?
    /// Terminal-Taste im Ring (G65): an, solange „Terminal-Fenster anbieten“ an ist.
    var terminalAvailable = false
    /// Teleprompter-Fenster öffnen; gesetzt nur bei Schalter „Teleprompter anbieten“ (Taste im Ring).
    @ObservationIgnored var openTeleprompter: (() -> Void)?
    /// Beobachtet, damit der Ring die Taste ein- und ausblendet (der Abschluss selbst ist nicht beobachtbar).
    var teleprompterAvailable = false
    /// Stream Deck (0.55): Insel aufklappen und die Taste ausführen; gesetzt, solange die Insel läuft.
    @ObservationIgnored var openFeature: ((RingButton) -> Void)?
    /// Stream Deck (0.55): Teleprompter steuern (Start/Pause, Tempo); gesetzt nur bei „Teleprompter anbieten“.
    @ObservationIgnored var teleprompterCommand: ((DeckWire.FeatureAct) -> Void)?
    var clipboardActive = false
    /// Geschwindigkeitstest (0.28.0, G51): Ergebnis groß gezeigt, Zustand in `speed`.
    var speedtestActive = false
    var speed = SpeedTest()
    /// Mixer (0.30.0) groß in der Insel: derselbe Mixer wie im Popover, eine Instanz für die ganze App (Regler je App überdauern beides).
    let mixer = MixerModel()
    var mixerActive = false { didSet { mixer.setVisible("insel", mixerActive) } }
    /// Klang (0.59.0, G69) groß in der Insel; die Taste gibt es nur mit Schalter „Klang verbessern“.
    var soundActive = false { didSet { if soundActive, !oldValue { Task { await mixer.applySound() } } } }
    var soundAvailable = false
    /// Farbe der Klangkurve (Einstellungen).
    var soundColor = Preferences.soundColorDefault
    /// AirPods-Akku (0.60, G70): Taste verfügbar, solange Bluetooth-Kopfhörer der Ausgang sind und der Schalter an ist.
    var batteryAvailable = false
    /// Farbe der Akkuwerte im Hinweis.
    var batteryColor = Preferences.batteryColorDefault
    /// Taste „AirPods-Akku“: Akku jetzt lesen und als Hinweis zeigen (setzt der Kopfhörer-Wächter).
    @ObservationIgnored var showBattery: (() -> Void)?
    /// Zubehör-Akku (G73): Taste verfügbar mit Schalter; Klick liest und zeigt die Übersicht (setzt `AccessoryBattery`).
    var accessoriesAvailable = false
    @ObservationIgnored var showAccessories: (() -> Void)?

    // MARK: Mitteilungen und Anrufe (0.6.0, G29/G30) – Logik in ActivityModel+Notify.swift. Nie protokollieren.

    /// Warteschlange, vorn die angezeigte Mitteilung.
    var notes: [NotifyWire.Note] = []
    /// Eingehender Anruf.
    var call: NotifyWire.Note?
    /// Anruf-Knöpfe erst kurz nach dem Erscheinen klickbar (kein versehentliches Annehmen beim Überfahren).
    var callArmed = false
    /// Freigabe des Hilfsprogramms: nil = nicht verbunden.
    var notifyTrust: Bool?
    /// Kennung der vordersten Mitteilung, sobald sie in einer Insel zu sehen war (dann läuft ihre Zeit).
    @ObservationIgnored var noteShownID: String?
    @ObservationIgnored var noteTask: Task<Void, Never>?
    @ObservationIgnored var callArmTask: Task<Void, Never>?
    /// Mit Rot abgelehnter Anruf (0.9.0): weitere Meldungen dieses Banners (Mailbox, leer) nicht mehr zeigen, bis es weg ist.
    @ObservationIgnored var callDismissedID: String?
    /// Anruf schon als angezeigt gemeldet (`shown`) – einmal je Anruf.
    @ObservationIgnored var callShownID: String?
    /// Ungelesen-Zahlen aus dem Dock (0.9.0, G33): nur Kennung + Zahl, nur Arbeitsspeicher.
    var unread: [NotifyWire.Badge] = []
    /// Claude-Code-Sitzungen (0.9.0 Code & KI, G34): neueste zuerst, nur Arbeitsspeicher. Logik in ActivityModel+Claude.
    var claudeSessions: [ClaudeSession] = []
    /// Einrichtung der Hooks: nil = in Ordnung, sonst Hinweis für die Einstellungen (G35).
    var claudeSetupNote: String?
    /// Stream Deck (G59): Version des verbundenen Plugins, wenn sie älter ist als das Plugin in diesem Gnotchi; sonst nil.
    /// Die Einstellungen zeigen dann „Plugin aktualisieren“. Nur hier, nie als neue Nachricht ans Plugin (ältere Plugins
    /// trennen bei unbekannten Nachrichten).
    var deckPluginOutdated: String?
    /// Befehl ans Hilfsprogramm (NotifyLink setzt ihn).
    @ObservationIgnored var notifyCommand: (NotifyWire.Command) -> Void = { _ in }
    /// App per Kennung öffnen (Klingel-Hinweis → Aqara bzw. Home). Austauschbar für Tests.
    @ObservationIgnored var openApp: (String) -> Void = { UnreadMini.open($0) }
    /// Einstellung „Türklingel: App automatisch öffnen“ (NotifyLink setzt sie vor jeder Mitteilung). Ab Werk aus.
    @ObservationIgnored var doorbellAutoOpen = false
    /// Ist eine App mit dieser Kennung installiert? Austauschbar für Tests.
    @ObservationIgnored var appInstalled: (String) -> Bool = { UnreadMini.installed($0) }
    /// Türklingel-Livebild (27.11.): Einzelbilder von der eingetragenen Adresse, nur solange der Hinweis zu sehen ist.
    @ObservationIgnored let doorbellFeed = DoorbellFeed()
    /// Klingel-Hinweis mit Kamerabild bleibt länger stehen als andere Mitteilungen (Maus darüber: unbegrenzt).
    @ObservationIgnored var doorbellNoteDuration: Duration = .seconds(30)
    @ObservationIgnored let noteDuration: Duration
    @ObservationIgnored let callArmDelay: Duration

    /// `noticeDuration`, `rotationInterval`, `flashDuration` nur für Tests anders als 3 s / 4 s / 3 s (Michael 20./21.10.).
    init(media: NowPlayingModel, noticeDuration: Duration = .seconds(3), rotationInterval: Duration = .seconds(4),
         flashDuration: Duration = .seconds(3), noteDuration: Duration = .seconds(6),
         callArmDelay: Duration = .milliseconds(500)) {
        self.media = media
        self.noteDuration = noteDuration
        self.callArmDelay = callArmDelay
        self.noticeDuration = noticeDuration
        self.rotationInterval = rotationInterval
        self.flashDuration = flashDuration
        media.onTrackChange = { [weak self] in self?.flashTrack() }
    }

    /// Insel sichtbar, sobald irgendetwas zu zeigen ist.
    var isVisible: Bool {
        media.isVisible || notice != nil || privacy.isActive || recording != nil || headphones != nil || !allUpdates.isEmpty
            || upcomingEvent != nil || timer != nil || timerAlarm || !notes.isEmpty || call != nil || fileDragActive
            || claudeActive
            || hasIdleContent
    }

    /// Ruhe-Insel (0.8.0, Michael 22.10.: „mit Inhalt“): Wetter an oder etwas in der Ablage → Insel bleibt da.
    /// 0.9.0: auch Ungelesen-Zahlen halten die Ruhe-Insel.
    /// 0.28.0: auch die Batterie (Schalter an, Mac mit eingebauter Batterie).
    var hasIdleContent: Bool { weather != nil || !shelfItems.isEmpty || compactUnreadTotal > 0 || showsBattery }

    /// Batterie in der Ruhe-Insel zeigen: Schalter an und eine eingebaute Batterie gelesen.
    var showsBattery: Bool { batteryIdle && battery.status != nil }

    func setHeadphones(_ h: Headphones?) {
        if headphones != h { headphones = h }
    }

    func setFamilyUpdates(_ list: [FamilyUpdates.Entry]) {
        if familyUpdates != list { familyUpdates = list }
    }

    func setWeather(_ f: Weather.Forecast?) {
        if weather != f { weather = f }
        if f == nil, weatherActive { weatherActive = false }
    }

    func setUpcomingEvent(_ e: KalliEvents.Event?) {
        if upcomingEvent != e { upcomingEvent = e }
    }

    func setOwnUpdate(_ e: FamilyUpdates.Entry?) {
        if ownUpdate?.version != e?.version { ownUpdate = e }
    }

    /// Über Apps im Vollbild nur, was sonst nirgends zu sehen wäre: die Tippi-Aufnahme (Tippi blendet seine
    /// eigene Pille aus, wenn Gnotchi anzeigt). Musik hält sich an die Vollbild-Regel.
    /// 0.6.0: auch ein eingehender Anruf (wie Apples Banner); Mitteilungen nicht.
    var showsOverFullscreen: Bool { recording != nil || timerAlarm || call != nil || fileDragActive }

    func setRecording(_ r: Recording?) {
        if recording != r { recording = r }
        if r == nil, recordingLevel != 0 { recordingLevel = 0 }
        if r == nil, liveText != nil { setLiveText(nil) }
    }

    /// Text ohne laufende Aufnahme wird verworfen: Tippi meldet über distnoted, ob diktiert wird; der
    /// Text allein hält die Insel nicht offen (Tippis Vorschau-Takt hat keine Obergrenze).
    func setLiveText(_ text: String?) {
        let value = (recording == nil || text?.isEmpty == true) ? nil : text
        if liveText != value { liveText = value }
        if hasLiveText != (value != nil) { hasLiveText = value != nil }
    }

    /// Nur „ob“ – die Insel-Steuerung beobachtet das statt des Texts, sonst liefe ihr `refresh`
    /// (mit Fensterliste) bei jedem neuen Wort.
    private(set) var hasLiveText = false

    /// Insel zeigt den Live-Text aufgeklappt (zwei Zeilen, Michael 20.10.).
    var showsLiveText: Bool { recording != nil && hasLiveText }

    func setRecordingLevel(_ level: Double) {
        recordingLevel = level
    }

    /// Hinweis zeigen; ein neuer ersetzt den alten und startet die Dauer neu.
    func post(_ n: Notice) {
        notice = n
        noticeTask?.cancel()
        guard !n.sticky else { noticeTask = nil; return }
        // Mit Knopf doppelt so lange – man muss erst hinsehen, dann zielen.
        let duration = n.action == nil ? noticeDuration : noticeDuration * 2
        noticeTask = Task { [weak self] in
            try? await Task.sleep(for: duration)
            guard !Task.isCancelled else { return }
            self?.notice = nil
        }
    }

    /// Knopf im Hinweis gedrückt: ausführen, Hinweis schließen.
    func performNoticeAction() {
        guard let action = notice?.action else { return }
        noticeTask?.cancel()
        notice = nil
        switch action {
        case .restoreShelf: shelf?.restoreLastDrag()
        case .undoShelf: shelf?.undoRemove()
        case .revertDevice: deviceRevert?()
        case .acknowledge: break
        }
    }

    func setQuota(_ q: QottiLink.Snapshot?) {
        if quota != q { quota = q }
    }

    var quotaLine: String? { QottiLink.line(quota) }

    func setPrivacy(_ p: Privacy) {
        if privacy != p {
            privacy = p
            for name in p.micApps where micAppsSeen.count < 32 { micAppsSeen.insert(name) }
            onPrivacyChange?(p.micApps)
        }
    }

    func clearNotice() {
        noticeTask?.cancel()
        noticeTask = nil
        notice = nil
    }

    /// Downloads (G72): neue Zeile von `LoadwlrLink`.
    func setDownloads(_ s: LoadwlrLink.Summary?, finished: Int) {
        if downloadSummary != s { downloadSummary = s }
        if downloadFinished != finished { downloadFinished = finished }
    }
}
