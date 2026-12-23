import AppKit
import OSLog
import SwiftUI

/// Hält Einstellungen und Updater. Bewusst ohne Bedienungshilfen (docs/SECURE-DESIGN.md G1):
/// kein `AXIsProcessTrusted`, keine Freigabe-Anfrage, keine Event-Taps.
@MainActor
@Observable
final class AppModel {

    private static let log = Logger(subsystem: "dev.mwlr.gnotchi", category: "start")

    /// IDs der Fenster-Szenen; gebraucht von Menüleisten-Menü und Kontextmenü der Insel.
    enum WindowID {
        static let settings = "einstellungen"
        static let help = "hilfe"
    }

    let prefs: Preferences
    /// Updates (Sparkle). Im Testlauf nicht gestartet: kein Netz aus dem Test-Host.
    private(set) var updater: Updater?
    /// Musik (Adapter + AppleScript-Rückfall). Läuft ohne Bedienungshilfen-Freigabe.
    let nowPlaying: NowPlayingModel
    /// Was die Insel zeigt: Musik und die weiteren Aktivitäten.
    let activity: ActivityModel
    /// Geräte-Rangfolge (G71): automatische Wahl von Ausgabe und Mikrofon, ab Werk aus. Angelegt beim ersten
    /// `applyNotchSetting` (Start), meldet sich dann selbst bei der Insel an.
    @ObservationIgnored lazy var deviceAuto = DeviceAutoSwitch(activity: activity, allowStart: allowStart)
    /// Downloads aus loadwlr (G72), ab Werk aus; angelegt wie `deviceAuto`.
    @ObservationIgnored lazy var downloads = LoadwlrLink(activity: activity, allowStart: allowStart)
    /// Zubehör-Akku über den Logi-Bolt-Empfänger (G73), ab Werk aus; angelegt wie `deviceAuto`.
    @ObservationIgnored lazy var accessoryBattery = AccessoryBattery(activity: activity, allowStart: allowStart)
    /// Quellen der Insel, je mit eigenem Schalter; die erste ist die Musik (im Test Attrappen).
    @ObservationIgnored private let features: [NotchFeature]
    /// Indizes der laufenden Quellen.
    @ObservationIgnored private var runningFeatures: Set<Int> = []
    @ObservationIgnored private let makeIsland: (() -> NotchPart)?
    /// Erst beim ersten Einschalten angelegt: Bei „aus“ entsteht kein Panel, kein Beobachter.
    @ObservationIgnored private lazy var island: NotchPart = makeIsland?() ?? IslandController(
        activity: activity, expandDelay: { [prefs] in prefs.expandDelay },
        collapseDelay: { [prefs] in prefs.collapseDelay },
        openWindow: { [weak self] id in self?.showWindow(id) },
        openUpdate: { [weak self] app in self?.openUpdate(app) },
        openEvent: { KalliEventLink.openCalendar() },
        hiddenScreens: { [prefs] in Set(prefs.islandHiddenScreens) })
    /// `openWindow` aus einer SwiftUI-Szene (Menüleisten-Symbol, Menü). Das Insel-Panel liegt außerhalb
    /// jeder Szene und hat keins – es öffnet Fenster über `showWindow`.
    @ObservationIgnored private var windowOpener: ((String) -> Void)?
    /// false im Testlauf: Dann startet `applyNotchSetting` nichts (kein perl, keine Apple Events).
    @ObservationIgnored private let allowStart: Bool
    /// Ob die Insel läuft (mindestens eine Quelle an). Verhindert doppelte Starts und Stopps.
    private(set) var notchRunning = false
    /// Beobachter-Token der Beenden-Meldung. Lebt so lange wie die App; aufgehoben statt `_ =`,
    /// damit klar ist, dass die Anmeldung gewollt bestehen bleibt.
    @ObservationIgnored private var terminateObserver: NSObjectProtocol?
    /// SIGTERM/SIGINT/SIGHUP → geordnetes Beenden (TerminationSignals). Gehalten, sonst sofort wieder weg.
    @ObservationIgnored private var signalSources: [DispatchSourceSignal] = []
    /// Messpunkt Fokus bei Mitteilungen (0.16.0), nur Protokoll.
    @ObservationIgnored private var focusProbe: FocusProbe?
    /// Für „Termine aus Kalli anzeigen“: Läuft der Socket nur für die Schnelleingabe, zeigt er keine Termine (G61).
    private var kalliLink: KalliEventLink? { features.lazy.compactMap { $0.part as? KalliEventLink }.first }
    /// Meeting-Leiser (0.29.0, G53): Spotify/Musik leiser, solange eine Meeting-App das Mikrofon nutzt.
    @ObservationIgnored let ducker = MeetingDucker()
    /// Teleprompter (01.12.): eigenes Fenster und drei Kürzel, unabhängig von der Insel.
    @ObservationIgnored let teleprompter = TeleprompterController()
    /// Mixer (0.30.0) samt Tap-Motor der Regler je App: lebt so lange wie die App, nicht wie das Popover.
    var mixer: MixerModel { activity.mixer }

    /// Legt ein Test ein AppModel an, startet es weder Sparkle noch den Medien-Adapter (er startete perl,
    /// der Rückfall schickte Apple Events) und räumt nicht in ~/.claude/settings.json auf: Die Tests prüfen
    /// reine Logik. Seit den Tests ohne Host-App (2026-10-29) kompiliert das Testziel die App-Quellen selbst
    /// mit dem Kennzeichen `GNOTCHI_TESTS` (project.yml) – das hängt nicht an Apples Umgebungsvariable.
    /// Die Variable bleibt als zweite Absicherung; im xctest-Agenten ist sie gesetzt, aber leer (`!= nil`).
    nonisolated static var isRunningTests: Bool {
        #if GNOTCHI_TESTS
        return true
        #else
        return ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        #endif
    }

    /// Alle Parameter außer den Standardwerten nur für Tests: eigene Einstellungen (der Test-Host
    /// teilt sich sonst die echten), Attrappen für Quelle und Insel, Start trotz Testlauf erlauben.
    init(prefs: Preferences = Preferences(),
         allowStart: Bool = !AppModel.isRunningTests,
         source: NotchPart? = nil,
         extraFeatures: [NotchFeature]? = nil,
         makeIsland: (() -> NotchPart)? = nil) {
        self.prefs = prefs
        self.allowStart = allowStart
        let nowPlaying = NowPlayingModel()
        self.nowPlaying = nowPlaying
        let activity = ActivityModel(media: nowPlaying)
        self.activity = activity
        let (kalli, awake) = extraFeatures == nil && source == nil ? (KalliEventLink(activity: activity), Self.makeAwake(activity)) : (nil, nil)
        // Mit Attrappen-Quelle (Test) ohne echte Zusatzquellen, sonst liefen Core-Audio-Beobachter im Test-Host.
        let extras = extraFeatures ?? (source == nil ? [
            // Ein Beobachter für Hinweis und Aktivität (G19: einmal angemeldet).
            NotchFeature(part: HeadphoneWatcher(activity: activity, noticeOn: { [prefs] in prefs.headphoneNotice },
                                                // swiftlint:disable:next line_length
                                                activityOn: { [prefs] in prefs.headphoneActivity }, batteryOn: { [prefs] in prefs.headphoneBattery })) {
                $0.headphoneNotice || $0.headphoneActivity || $0.headphoneBattery
            },
            // swiftlint:disable:next line_length
            NotchFeature(part: PrivacyMonitor(activity: activity)) { $0.micCamera || $0.meetingDuck },   // der Meeting-Leiser braucht die Mikrofon-Erkennung
            NotchFeature(part: TippiLink(activity: activity)) { $0.tippiRecording },
            NotchFeature(part: LiveTextLink(activity: activity)) { $0.tippiRecording },
            NotchFeature(part: QottiLink(activity: activity)) { $0.qottiQuota },
            NotchFeature(part: FamilyUpdateLink(activity: activity)) { $0.familyUpdates },
            // 0.6.0 (G28–G30): startet das Hilfsprogramm mit der Bedienungshilfen-Freigabe, nicht Gnotchi selbst.
            // 0.21.0 (G47): auch nur für die Mausbewegung von „Wach bleiben“ – dann liest es nichts (`notes: false`).
            NotchFeature(part: NotifyLink(activity: activity, prefs: prefs)) { [awake] in $0.notifications || awake?.needsHelper == true },
            // 0.7.0 (G31): einziger Netzzugriff außer Updates, nur bei eingeschaltetem Wetter.
            NotchFeature(part: WeatherLink(activity: activity, prefs: prefs)) { $0.weather },
            // 0.8.0 (G32): Ziehen erkennen ohne Freigabe, Verweise statt Kopien.
            NotchFeature(part: ShelfLink(activity: activity, prefs: prefs)) { $0.shelf },
            // 0.10.0 (G36): Bildschirmfotos per Spotlight-Abfrage, NACH der Ablage gestartet (braucht activity.shelf).
            NotchFeature(part: ScreenshotWatcher(activity: activity)) { $0.shelf && $0.shelfScreenshots },
            // 0.9.0 Code & KI (G34/G35): Hooks in ~/.claude/settings.json nur bei eingeschaltetem Schalter.
            NotchFeature(part: ClaudeLink(activity: activity, prefs: prefs)) { $0.claudeCode },
            // 0.35.0 Stream Deck (G59): Befehle nur vom eigenen Plugin, gestartet von Elgatos Stream Deck. Ab Werk aus.
            NotchFeature(part: DeckLink(activity: activity, prefs: prefs)) { $0.streamDeck },
            // 0.11.0 Zwischenablage (G37–G41): ab Werk aus, liest nur bei Änderung. Einfügen nur übers Hilfsprogramm (G42).
            NotchFeature(part: ClipboardLink(activity: activity, prefs: prefs)) { $0.clipboard },
            // G60: Kürzel „Als reinen Text einfügen“, ab Werk aus, unabhängig vom Verlauf. Einfügen über G42.
            NotchFeature(part: PlainPasteLink(activity: activity, prefs: prefs)) { $0.plainPaste },
            // 0.15.0: Musik auf dem Schreibtisch – nur mit Musik in der Notch (gleiche Daten), ab Werk aus.
            NotchFeature(part: DesktopMusicLink(media: nowPlaying, prefs: prefs)) { $0.notchMedia && $0.desktopMusic },
            // 0.20.0 (G46): Sperrbildschirm über private SkyLight-Ebene, ab Werk aus, nur mit Musik in der Notch.
            NotchFeature(part: LockScreenMusicLink(media: nowPlaying, prefs: prefs)) { $0.notchMedia && $0.lockScreenMusic },
        ] + Self.optionalFeatures(kalli: kalli, awake: awake, activity: activity, prefs: prefs) : [])
        nowPlaying.isExcluded = { [prefs] id in prefs.isMediaExcluded(id) }
        activity.onPrivacyChange = { [ducker] apps in ducker.micAppsChanged(apps) }
        features = [NotchFeature(part: source ?? nowPlaying) { $0.notchMedia }] + extras
        self.makeIsland = makeIsland
        awake?.onNudgeChange = { [weak self] in self?.applyNotchSetting() }
        FamilyTheme.app = .gnotchi
        if !FamilyTheme.registerFonts(bundle: AppResources.bundle) {
            // Seam-Code-Audit 09.10., C12: sonst fällt SwiftUI still auf die Systemschrift zurück.
            Self.log.error("Schrift Plus Jakarta Sans nicht registriert, Systemschrift im Einsatz")
        }
        guard !Self.isRunningTests, !Self.startedAsBildCopy(self) else { return }
        updater = Updater()
        updater?.onPendingChange = { [weak self] _ in self?.syncOwnUpdate() }
        Self.log.notice("Start")
        WidgetRestart.afterUpdate()   // 0.26.1: alter Widget-Prozess nach Update zeigte nur den Platzhalter
        #if DEBUG
        ClipboardKeysProbe.runIfRequested()
        #endif
        if !prefs.claudeCode { ClaudeLink.removeLeftoverHooks() }
        focusProbe = FocusProbe { [activity] in activity.currentNote != nil || activity.call != nil }
        focusProbe?.start()
        // Einen Takt später, nicht im init: AppModel entsteht INNERHALB von SwiftUIs Aktualisierung der App (@State-
        // Startwert). Startet die Insel hier, zeichnet sich ihr NSHostingView mitten darin → Absturz „precondition
        // failure: setting value during update“ (24.10. im Debugger gemessen, traf auch das veröffentlichte 0.10.0).
        DispatchQueue.main.async { [weak self] in self?.applyNotchSetting(); self?.watchSoundSource() }
        installQuitHandling()
    }

    /// Klang (0.59.0): Musik-App der Insel an den Mixer melden, bei jeder Änderung von „Jetzt läuft“.
    private func watchSoundSource() {
        mixer.setSoundSource(nowPlaying.info?.appBundleID, playing: nowPlaying.info?.isPlaying == true)
        withObservationTracking { _ = nowPlaying.info } onChange: { [weak self] in
            DispatchQueue.main.async { MainActor.assumeIsolated { self?.watchSoundSource() } }
        }
    }

    /// Beim Beenden den perl-Kindprozess und den Rückfall sauber stoppen, nicht verwaisen lassen.
    private func installQuitHandling() {
        terminateObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.stopNotch() }
        }
        // SIGTERM von außen löst willTerminate sonst nicht aus → Adapter verwaist (Task 22.10.).
        signalSources = TerminationSignals.install { _ in NSApp.terminate(nil) }
    }

    /// Bild-Testkopie (G45, nur Debug-Build): nur Fenster + Befehlskanal. Kein Updater, keine Insel, kein Adapter und vor
    /// allem kein Aufräumen in ~/.claude/settings.json – ihre leeren Einstellungen hätten die Hooks des echten Gnotchi entfernt.
    private static func startedAsBildCopy(_ model: AppModel) -> Bool {
        #if DEBUG
        if AppDirectory.isBildCopy {
            DebugBridge.start(model: model)
            return true
        }
        #endif
        return false
    }

    /// Schalter der Insel-Quellen („Musik in der Notch“ …): jede Quelle läuft, solange ihr Schalter an ist;
    /// die Insel, solange irgendeine an ist. Erst die Quellen, dann die Insel starten.
    /// Beim Start und bei jeder Änderung eines Schalters aufgerufen; im Testlauf wirkungslos.
    func applyNotchSetting() {
        deviceAuto.micWatchOn = prefs.micCamera || prefs.meetingDuck   // Mikrofon-Erkennung läuft (G71)
        _ = downloads
        _ = accessoryBattery
        activity.setRotationEnabled(prefs.liveRotation)
        activity.setMirrorEnabled(prefs.mirror)
        activity.timerAlarmEnabled = prefs.timerAlarm
        activity.playerFirst = prefs.playerFirst
        activity.soundAvailable = prefs.sound
        activity.soundColor = prefs.soundColor
        activity.batteryColor = prefs.headphoneBatteryColor
        activity.timerBesideMusic = prefs.timerBesideMusic
        activity.sideTimerColor = prefs.sideTimerColor
        activity.compactControls = prefs.compactControls
        activity.applyControls(prefs)
        activity.terminalAvailable = prefs.terminal
        activity.teleprompterAvailable = prefs.teleprompter
        activity.openTeleprompter = prefs.teleprompter ? { [weak teleprompter] in teleprompter?.show() } : nil
        activity.teleprompterCommand = prefs.teleprompter ? { [weak teleprompter] in teleprompter?.perform($0) } : nil
        activity.batteryIdle = prefs.batteryIdle
        activity.quietIsland = prefs.quietIsland
        activity.quietTint = prefs.quietTint.opacity
        activity.compactUnread = prefs.compactUnread
        activity.bandStyle = prefs.bandStyle
        if !prefs.playerFirst { activity.overlayActivity = nil }
        kalliLink?.showsEvents = prefs.kalliEvents
        syncOwnUpdate()
        guard allowStart else { return }
        teleprompter.setEnabled(prefs.teleprompter)
        activity.mic.setActive((prefs.ring || prefs.dock) && prefs.isRingButtonOn(.mic))   // Beobachter nur, solange die Taste gebraucht wird
        activity.battery.setActive(prefs.batteryIdle)
        ducker.configure(enabled: prefs.meetingDuck, percent: prefs.meetingDuckPercent, apps: Set(prefs.meetingApps))
        mixer.setAppVolumeEnabled(prefs.appVolume)
        mixer.setSoundEnabled(prefs.sound)
        AutomationStatus.shared.refresh()   // Zwischenspeicher füllen, bevor ein Hauptthread-Aufruf ihn braucht (nie blockierend)
        let wanted = Set(features.indices.filter { features[$0].isOn(prefs) })
        guard !wanted.isEmpty else { return stopNotch() }
        for i in runningFeatures.subtracting(wanted).sorted() {
            features[i].part.stop()
            runningFeatures.remove(i)
        }
        for i in wanted.subtracting(runningFeatures).sorted() {
            features[i].part.start()
            runningFeatures.insert(i)
        }
        // Laufende Quellen lesen geänderte Schalter neu (Kopfhörer: Hinweis und Aktivität teilen sich einen Beobachter).
        for i in runningFeatures.sorted() { features[i].part.recheck() }
        guard !notchRunning else { return island.relayoutIfNeeded() }
        island.start()
        notchRunning = true
    }

    /// Medienfilter geändert: laufende Wiedergabe sofort neu bewerten.
    func applyMediaFilter() {
        nowPlaying.refilter()
    }

    /// Gnotchis eigenes Update (Sparkle) als Aktivität, nur bei „Updates der App-Familie“.
    private func syncOwnUpdate() {
        let version = prefs.familyUpdates ? updater?.pendingVersion : nil
        activity.setOwnUpdate(FamilyUpdates.ownEntry(version, now: Date()))
    }

    /// Klick auf ein Update in der Insel. Gnotchi selbst: Sparkles Fenster. Familien-App: nur die echte,
    /// signaturgeprüfte App öffnen (G24); scheitert das, ein Hinweis statt eines Starts.
    func openUpdate(_ app: FamilyApp) {
        guard app != .gnotchi else {
            NSApp.activate()
            updater?.checkForUpdates()
            return
        }
        FamilyLauncher.open(app) { [weak self] ok in
            guard !ok else { return }
            self?.activity.post(ActivityModel.Notice(symbol: "exclamationmark.triangle.fill", title: app.name,
                                                     subtitle: "App nicht gefunden"))
        }
    }

    func registerWindowOpener(_ open: @escaping (String) -> Void) {
        windowOpener = open
    }

    /// Fenster öffnen und nach vorn holen. Menüleisten-App ohne Dock-Symbol: aktivieren und das Fenster
    /// ausdrücklich zum Schlüsselfenster machen, sonst liegt es oben, bleibt aber inaktiv (Seam, gemessen 09.10.).
    func showWindow(_ id: String) {
        guard let windowOpener else {
            Self.log.error("Fenster \(id, privacy: .public) nicht geöffnet: noch keine Szene hat openWindow gemeldet")
            return
        }
        windowOpener(id)
        guard !Self.isRunningTests else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            NSApp.activate()
            NSApp.windows.first { $0.identifier?.rawValue.hasPrefix(id) == true }?.makeKeyAndOrderFront(nil)
        }
    }

    /// Auswahl der Bildschirme geändert: nur wirksam, solange die Insel läuft (das Panel wird nie vorab angelegt).
    func applyIslandScreens() {
        if notchRunning { island.screensChanged() }
    }

    /// Einstellungen geöffnet: Insel und Hinweis auf eine zweite Notch-App neu prüfen (nur wenn sie läuft –
    /// sonst entstünde hier erst die Insel).
    func recheckNotch() {
        guard notchRunning else { return }
        island.recheck()
    }

    /// Insel zuerst abbauen, dann die Quellen: So reagiert keine Insel mehr auf das Leeren des Titels.
    private func stopNotch() {
        if notchRunning {
            island.stop()
            notchRunning = false
        }
        for i in runningFeatures.sorted() { features[i].part.stop() }
        runningFeatures.removeAll()
        mixer.releaseAll()   // Taps zerstören: jede App spielt wieder direkt (G55)
        ducker.shutdown()   // beim Beenden: gesenkte Lautstärke wiederherstellen (G53)
        activity.battery.setActive(false)
        activity.mic.setActive(false)   // beim Beenden: hat Gnotchi das Mikrofon stummgeschaltet, wird es wieder laut (G52)
    }
}

extension AppModel {
    /// 0.21.0 Wach bleiben (G47): Mausbewegung über das Hilfsprogramm (`notifyCommand`), nur im Echtbetrieb.
    static func makeAwake(_ activity: ActivityModel) -> StayAwake {
        let awake = StayAwake()
        activity.awake = awake
        awake.send = { [weak activity] in activity?.notifyCommand($0) }
        return awake
    }

    /// Teile, die es nur im Echtbetrieb gibt: Kalli-Termine, Wach bleiben (immer an, schaltet sich selbst).
    /// Kalli-Socket auch für die Schnelleingabe (G61): läuft, wenn eins von beidem an ist; die Schnelleingabe selbst
    /// danach, damit sie den laufenden Socket vorfindet.
    static func optionalFeatures(kalli: KalliEventLink?, awake: StayAwake?, activity: ActivityModel,
                                 prefs: Preferences) -> [NotchFeature] {
        (kalli.map { [NotchFeature(part: $0) { $0.kalliEvents || $0.quickEntry }] } ?? [])
            + (kalli.map { [NotchFeature(part: QuickEntryLink(activity: activity, prefs: prefs, kalli: $0)) { $0.quickEntry }] } ?? [])
            + (awake.map { [NotchFeature(part: $0) { _ in true }] } ?? [])
            // 0.41.0 (G62): „Läuft gerade“ an Tippis Schreibtischgerät im Heimnetz, signiert, ab Werk aus.
            + [NotchFeature(part: TippiDeviceLink(media: activity.media)) { $0.tippiDevice }]
    }
}

/// Teil der Notch-Kette mit Start/Stopp. Nur, damit der Test die Reihenfolge an Attrappen prüfen kann.
@MainActor
protocol NotchPart: AnyObject {
    func start()
    func stop()
    func recheck()
    func screensChanged()
    func relayoutIfNeeded()
}

extension NotchPart {
    func recheck() {}
    func screensChanged() {}
    func relayoutIfNeeded() {}
}

/// Quelle der Insel mit ihrem Schalter in den Einstellungen.
struct NotchFeature {
    let part: NotchPart
    let isOn: @MainActor (Preferences) -> Bool

    init(part: NotchPart, isOn: @escaping @MainActor (Preferences) -> Bool) {
        self.part = part
        self.isOn = isOn
    }
}

extension NowPlayingModel: NotchPart {}
extension IslandController: NotchPart {}

/// Fenster (Einstellungen, Hilfe) kommen in den Space, in dem man gerade ist. Ohne das holt
/// macOS beim zweiten Öffnen den Space nach vorn, in dem das Fenster zuerst aufging
/// (Seam, Michael 09.10.: „Die Einstellungen müssen im selben Space angezeigt werden!“).
struct MoveToActiveSpace: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { Hook() }
    func updateNSView(_ nsView: NSView, context: Context) {}

    private final class Hook: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            window?.collectionBehavior.insert(.moveToActiveSpace)
        }
    }
}
