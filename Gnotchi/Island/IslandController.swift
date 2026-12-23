import OSLog
import AppKit
import SwiftUI

/// Ein Panel je Bildschirm. Ohne Fokus, über der Menüleiste und über normalen Fenstern.
/// Das Panel ist immer nur so groß wie der sichtbare Zustand (klein oder groß), damit die
/// Menüleiste daneben klickbar bleibt; im Zustand „unsichtbar“ ist es weg und lässt Klicks durch.
@MainActor
final class IslandController {

    /// Ein Fenster aus der Fensterliste: nur Ebene, Lage, ob es einer normalen App gehört, und die PID.
    struct WindowInfo: Equatable {
        let layer: Int
        let bounds: CGRect
        let isRegularApp: Bool
        var pid: pid_t = 0
    }

    /// Zweite Prüfung, bevor der Hinweis erscheint (kurz aufblitzende Fenster lösen nichts aus).
    private static let competitorConfirmDelay: Duration = .milliseconds(1500)

    /// 0.22.0: `big`/`bigState` = schwebende große Insel (IslandController+Detached); `panel` zeigt dann weiter klein.
    struct Entry {
        let panel: NSPanel
        let state: IslandState
        let big: IslandPanel
        let bigState: IslandState
    }

    // Intern statt privat (0.22.0): auch IslandController+Detached.swift greift zu.
    let activity: ActivityModel
    /// Bildschirme ohne Insel (UUID), bei jedem Aufbau neu gelesen.
    private let hiddenScreens: @MainActor () -> Set<String>
    /// Musik: Hinweis auf eine zweite Notch-App und „Insel gezeigt“ gehören zum Wiedergabe-Modell.
    private var model: NowPlayingModel { activity.media }
    var panels: [CGDirectDisplayID: Entry] = [:]
    var detached = DetachedRuntime()
    /// Getrennt nach Zentrum: Ein Token lässt sich nur dort abmelden, wo es angemeldet wurde.
    private var appObservers: [NSObjectProtocol] = []
    private var workspaceObservers: [NSObjectProtocol] = []
    /// Je Bildschirm: Sonst bräche das Aufgehen auf Bildschirm B das Zuklappen auf A ab.
    var collapseTasks: [CGDirectDisplayID: Task<Void, Never>] = [:]
    /// Je Bildschirm: Aufklappen erst nach der gewählten Verzögerung (Preferences.expandDelay).
    private var expandTasks: [CGDirectDisplayID: Task<Void, Never>] = [:]
    /// Je Bildschirm: Ist die Maus gerade über der Insel? Gilt nach Ablauf der Verzögerung.
    var pointerInside: [CGDirectDisplayID: Bool] = [:]
    /// Je Bildschirm: Aus dem Band aufgeklappt, Maus steht danach außerhalb der (schmaleren) Insel. Das erste „raus“
    /// kommt dann vom Verkleinern, nicht von der Maus – einmal länger warten (0.15.1, Bildschirmvideo 26.10.).
    private var shrankAwayFromPointer: Set<CGDirectDisplayID> = []
    /// Aufklapp-Verzögerung in Sekunden, bei jedem Überfahren neu gelesen (Einstellung wirkt sofort).
    private let expandDelay: @MainActor () -> TimeInterval
    /// 0.61.0: gewählte Pause vor dem Zuklappen (Preferences.collapseDelay), jedes Mal neu gelesen.
    let chosenCollapseDelay: @MainActor () -> TimeInterval
    /// Öffnet ein App-Fenster (Einstellungen, Hilfe) über AppModel – das Panel hat kein eigenes `openWindow`.
    let openWindow: @MainActor (String) -> Void
    /// Klick auf ein Update (0.4.0): AppModel öffnet die echte App bzw. Sparkle (G24).
    let openUpdate: @MainActor (FamilyApp) -> Void
    /// Klick auf den Termin (0.5.0): Apple Kalender öffnen.
    let openEvent: @MainActor () -> Void
    /// Bildschirme, auf denen gerade das Kontextmenü offen ist: Überfahren-Ereignisse dort ignorieren.
    var menuOpen: Set<CGDirectDisplayID> = []
    private var spaceRecheck: Task<Void, Never>?
    /// Läuft, solange ein gefundener Konkurrent auf die bestätigende zweite Prüfung wartet.
    private var competitorCheck: Task<Void, Never>?
    /// Kandidat, für den `competitorCheck` gerade die Bestätigung abwartet.
    private var pendingCompetitor: String?
    private var screenDebounce: Task<Void, Never>?
    private var running = false
    /// Zählt Starts: Eine Beobachtung aus einem früheren Lauf meldet sich nach stop()/start() nicht neu an.
    private var generation = 0

    /// Wie lange die Maus weg sein muss, bevor die Insel zuklappt, und wie lange die Animation läuft.
    static let collapseDelay: Duration = .milliseconds(300)
    static let animationTail: Duration = .milliseconds(350)
    /// Bildschirm-Änderungen kommen oft in Salven (Anstecken, Auflösung, Menüleiste ein/aus) – sammeln.
    private static let screenDebounceDelay: Duration = .milliseconds(300)

    init(activity: ActivityModel, expandDelay: @escaping @MainActor () -> TimeInterval = { 0 },
         collapseDelay: @escaping @MainActor () -> TimeInterval = { 0.3 },
         openWindow: @escaping @MainActor (String) -> Void = { _ in },
         openUpdate: @escaping @MainActor (FamilyApp) -> Void = { _ in },
         openEvent: @escaping @MainActor () -> Void = {},
         hiddenScreens: @escaping @MainActor () -> Set<String> = { [] }) {
        self.activity = activity
        self.hiddenScreens = hiddenScreens
        self.expandDelay = expandDelay
        self.chosenCollapseDelay = collapseDelay
        self.openWindow = openWindow
        self.openUpdate = openUpdate
        self.openEvent = openEvent
    }

    func start() {
        guard !running else { return }
        running = true
        generation += 1
        rebuild()
        activity.startRotation()
        activity.openFeature = { [weak self] in self?.openFeature($0) }
        appObservers.append(NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.screenParametersChanged() }
        })
        let ws = NSWorkspace.shared.notificationCenter
        // Space-Wechsel, App gestartet oder beendet: jetzt prüfen und nach dem Einschwingen noch einmal.
        // Start/Ende, damit der Hinweis auf eine zweite Notch-App kommt bzw. verschwindet, wenn sie endet.
        for name in [NSWorkspace.activeSpaceDidChangeNotification, NSWorkspace.didLaunchApplicationNotification,
                     NSWorkspace.didTerminateApplicationNotification] {
            workspaceObservers.append(ws.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refreshAndRecheck() }
            })
        }
        workspaceObservers.append(ws.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        })
        observeModel(generation: generation)
    }

    func stop() {
        guard running else { return }
        running = false
        activity.openFeature = nil
        appObservers.forEach { NotificationCenter.default.removeObserver($0) }
        workspaceObservers.forEach { NSWorkspace.shared.notificationCenter.removeObserver($0) }
        appObservers.removeAll()
        workspaceObservers.removeAll()
        cancelTasks()
        activity.stopRotation()
        panels.values.forEach { $0.panel.orderOut(nil); $0.big.orderOut(nil) }
        panels.removeAll()
        model.setCompetingNotchApp(nil)
        model.setIslandShown(false)
    }

    /// Von außen (Einstellungen öffnen): Zustand und Hinweis neu prüfen.
    func recheck() {
        guard running else { return }
        refresh()
    }

    // MARK: Reine Rechnungen (getestet)

    /// AppKit (Ursprung unten links am Hauptbildschirm) → CGWindow-Koordinaten (Ursprung oben links).
    nonisolated static func cgWindowRect(fromAppKit r: CGRect, primaryHeight: CGFloat) -> CGRect {
        CGRect(x: r.minX, y: primaryHeight - r.maxY, width: r.width, height: r.height)
    }

    /// Vollbild-App auf diesem Bildschirm: ein Fenster auf Ebene 0 einer normalen App, volle Breite,
    /// unten bündig, oben am Rand – oder mit Notch höchstens `topInset + 2` pt darunter. Gemessen 18.10.
    /// (MacBook Air M5, macOS 27.0.1): Vollbild beginnt auf Notch-Bildschirmen UNTER Notch/Menüleiste
    /// (0, 33, 1470 × 923), nicht am Rand. Ohne Notch (`topInset` 0) gilt nur der ganze Rahmen.
    /// Bekannte Grenze: maximiert bei ausgeblendetem Dock hat auf Notch-Bildschirmen dieselbe Lage wie
    /// Vollbild → die Insel blendet dann aus (hingenommen). Maximiert mit Dock endet unten früher und zählt nicht.
    /// Nur normale Apps: Seams Abdunkel-Fenster liegt ebenfalls auf Ebene 0 und deckt den Bildschirm
    /// exakt ab (gemessen 18.10.) – ohne diese Bedingung verschwände die Insel bei jedem Abdunkeln.
    /// Koordinaten: CGWindow (Ursprung oben links), 1 pt Toleranz für Rundung.
    nonisolated static func coversScreen(windows: [WindowInfo], target: CGRect, topInset: CGFloat) -> Bool {
        windows.contains { w in
            let b = w.bounds
            let top = b.minY - target.minY
            let topOK = abs(top) <= 1 || (topInset > 0 && top >= 0 && top <= topInset + 2)
            return w.layer == 0 && w.isRegularApp && topOK
                && abs(b.minX - target.minX) <= 1 && abs(b.width - target.width) <= 1
                && abs(b.maxY - target.maxY) <= 1
        }
    }

    /// Fensterliste → Ebene, Lage, normale App. Liest aus jedem Eintrag NUR Prozessnummer, Ebene und Lage
    /// (SECURE-DESIGN G10) – nie Namen oder Titel. Mit der PID erkennt Gnotchi normale Apps; den Namen
    /// einer zweiten Notch-App holt es nur über NSRunningApplication(PID), nie aus der Fensterliste.
    /// Eigene Fenster zählen nie als normale App. `isRegular` wird je Prozess nur einmal gefragt.
    nonisolated static func windows(from list: [[String: Any]], ownPID: pid_t,
                                    isRegular: (pid_t) -> Bool) -> [WindowInfo] {
        var cache: [pid_t: Bool] = [:]
        return list.compactMap { w in
            guard let pid = w[kCGWindowOwnerPID as String] as? pid_t,
                  let layer = w[kCGWindowLayer as String] as? Int,
                  let dict = w[kCGWindowBounds as String] as? NSDictionary,
                  let bounds = CGRect(dictionaryRepresentation: dict as CFDictionary) else { return nil }
            let regular: Bool
            if pid == ownPID {
                regular = false
            } else if let known = cache[pid] {
                regular = known
            } else {
                regular = isRegular(pid)
                cache[pid] = regular
            }
            return WindowInfo(layer: layer, bounds: bounds, isRegularApp: regular, pid: pid)
        }
    }

    // MARK: Ablauf

    /// Beobachtet `isVisible`. `withObservationTracking` meldet nur die erste Änderung,
    /// danach wird neu angemeldet – aber nur, solange derselbe Lauf aktiv ist.
    private func observeModel(generation gen: Int) {
        withObservationTracking {
            _ = activity.isVisible
            _ = activity.showsOverFullscreen
            _ = activity.notice
            _ = activity.privacy
            _ = activity.recording
            _ = activity.hasLiveText
            _ = activity.quota != nil
            _ = model.info != nil
            _ = activity.headphones != nil
            _ = activity.allUpdates.count
            _ = activity.upcomingEvent != nil
            _ = activity.bigContent
            _ = (activity.showsChipRow, activity.dockEnabled)
            _ = activity.mirrorActive
            _ = activity.weatherActive
            _ = activity.timer != nil
            _ = activity.timerPickerActive
            _ = (activity.awakePageActive, activity.awake?.isActive)   // 0.21.0: eigene Höhe
            _ = activity.timerAlarm
            _ = activity.pinned
            _ = activity.playerOverlay
            _ = activity.showsTrackFlash
            _ = activity.currentNote?.id
            _ = activity.call?.id
            _ = activity.fileDragActive
            _ = activity.shelfItems.count
            _ = activity.shelfActive
            _ = activity.clipboardActive
            _ = activity.clipboard != nil
            _ = activity.hasIdleContent
            _ = activity.claudeActive
            _ = activity.showsShelfStrip
        } onChange: { [weak self] in
            // onChange kommt VOR dem Setzen des neuen Werts – deshalb erst im nächsten Durchlauf lesen.
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    guard let self, self.running, self.generation == gen else { return }
                    self.refresh()
                    self.observeModel(generation: gen)
                }
            }
        }
    }

    private func screenParametersChanged() {
        screenDebounce?.cancel()
        screenDebounce = Task { [weak self] in
            try? await Task.sleep(for: Self.screenDebounceDelay)
            guard !Task.isCancelled, let self, self.running else { return }
            let new = self.currentLayouts()
            if Self.layoutsChanged(old: self.panels.mapValues { $0.state.layout }, new: new) {
                self.rebuild(layouts: new)
            } else {
                self.refresh()
            }
        }
    }

    /// Bildschirme dazu/weg, Auflösung geändert: alle Panels neu, Maße frisch gemessen.
    func rebuild(layouts: [CGDirectDisplayID: IslandGeometry.Layout]? = nil) {
        let layouts = layouts ?? currentLayouts()
        cancelTasks()
        panels.values.forEach { $0.panel.orderOut(nil); $0.big.orderOut(nil) }
        panels.removeAll()
        for (id, layout) in layouts {
            let state = IslandState(layout: layout), bigState = IslandState(layout: DetachedIsland.base)
            panels[id] = Entry(panel: makePanel(state: state, displayID: id), state: state,
                               big: makeBigPanel(state: bigState, displayID: id), bigState: bigState)
        }
        refresh()
    }

    private func makePanel(state: IslandState, displayID: CGDirectDisplayID) -> NSPanel {
        let p = IslandPanel(contentRect: state.layout.compact, styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        // Über der Menüleiste; Gnotchi hat keinen eigenen Abdunkler wie Seam, normale Fenster reichen als Untergrenze.
        p.level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = false
        p.isMovable = false
        p.ignoresMouseEvents = true
        // Bei .nonactivatingPanel ab Werk schon false (gemessen 18.10.), bei anderen Panel-Stilen true – ausdrücklich
        // gesetzt, damit ein geänderter styleMask die Insel nicht beim App-Wechsel verschwinden lässt.
        p.hidesOnDeactivate = false
        let view = IslandView(state: state,
                              onHover: { [weak self] inside in self?.hover(inside, displayID: displayID) },
                              onOutputMenu: { [weak self] in self?.showOutputMenu(displayID: displayID) },
                              onOpenUpdate: { [weak self] app in self?.openUpdate(app) },
                              onOpenEvent: { [weak self] in self?.openEvent() },
                              onExpandFull: { [weak self] in self?.expandFromBand(displayID) })
            .environment(model)
            .environment(activity)
        let host = ClickableHostingView(rootView: view)
        host.onContextClick = { [weak self] event, view in self?.showContextMenu(event, in: view, displayID: displayID) }
        // Die Größe bestimmt der Controller (setFrame), nicht der SwiftUI-Inhalt.
        host.sizingOptions = []
        p.contentView = host
        return p
    }

    private func refreshAndRecheck() {
        refresh()
        spaceRecheck?.cancel()
        spaceRecheck = Task { [weak self] in
            var elapsed: Duration = .zero
            for delay in Self.recheckDelays {
                try? await Task.sleep(for: delay - elapsed)
                elapsed = delay
                guard !Task.isCancelled, let self, self.running else { return }
                self.refresh()
            }
        }
    }

    /// Sichtbarkeit je Bildschirm: Es gibt etwas zu zeigen, und auf diesem Bildschirm ist keine App im Vollbild
    /// (Ausnahme `ActivityModel.showsOverFullscreen`).
    /// Im selben Durchgang: zeichnet eine zweite Notch-App über unserer Fläche? (Nur bei sichtbarer Insel –
    /// sonst läuft keine Fensterliste, und ohne Insel gibt es auch keinen Konflikt.)
    private func refresh() {
        let visible = activity.isVisible
        let windows = visible ? Self.onScreenWindows() : []
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        updateCompetitor(visible ? competitor(in: windows) : nil)
        defer {
            model.setIslandShown(panels.values.contains { $0.state.mode != .hidden })
            // Mitteilung wirklich zu sehen → erst jetzt darf Apples Banner weg (0.6.0, G29 fail-open).
            if panels.values.contains(where: { $0.state.mode == .message }) { activity.noteDisplayed() }
            // Anruf zu sehen → Apples Anruf-Banner darf weg (0.9.0; im Gespräch nicht, siehe callDisplayed).
            if panels.values.contains(where: { $0.state.mode == .call }) { activity.callDisplayed() }
        }
        for (id, entry) in panels {
            let screen = NSScreen.screens.first { $0.displayID == id }
            let fullscreen = screen.map {
                Self.coversScreen(windows: windows,
                                  target: Self.cgWindowRect(fromAppKit: $0.frame, primaryHeight: primaryHeight),
                                  topInset: entry.state.layout.notch?.height ?? 0)
            } ?? false
            if !visible || (fullscreen && !activity.showsOverFullscreen) {
                entry.state.mode = .hidden
                entry.panel.ignoresMouseEvents = true
                entry.panel.orderOut(nil)
                hideBig(id)
                // Weggeblendet unter der Maus: SwiftUI meldet kein Verlassen mehr – sonst stünde der Takt für immer.
                if pointerInside[id] == true {
                    pointerInside[id] = false
                    activity.setRotationPaused(pointerInside.values.contains(true))
                }
                continue
            }
            let before = entry.state.mode
            entry.state.mode = Self.nextMode(current: entry.state.mode, notice: activity.notice != nil,
                                             recording: activity.recording != nil, liveText: activity.showsLiveText,
                                             trackFlash: activity.showsTrackFlash, alarm: activity.timerAlarm,
                                             call: activity.call != nil, message: activity.currentNote != nil,
                                             drag: activity.fileDragActive)
            if before == .shelfDrop && entry.state.mode != .shelfDrop { resetHover(id, entry.state) }
            // Hinweis und Live-Text sind nur Anzeige: Klicks gehen durch, Überfahren klappt nichts auf.
            // Ausnahme (0.18): Hinweis mit Knopf („Zurückholen“) – aufklappen tut Überfahren trotzdem nicht (`hover`).
            entry.panel.ignoresMouseEvents = (entry.state.mode == .notice && activity.notice?.action == nil)
                || entry.state.mode == .live
            if let f = frame(entry.state.mode, entry.state.layout) {
                entry.panel.setFrame(f, display: true)
            }
            entry.panel.orderFrontRegardless()
            syncBig(id)   // 0.22.0: groß schwebt im eigenen Panel; dort auch die Tastatur fürs Namensfeld (allowsKey)
            // Stecknadel gelöst, Maus schon weg: jetzt zuklappen wie beim Verlassen.
            if entry.state.mode == .expanded || entry.state.mode == .band, !activity.pinned, pointerInside[id] != true,
               detached.inside[id] != true, collapseTasks[id] == nil {
                hover(false, displayID: id)
            }
        }
    }

    /// Kein Konkurrent → Hinweis sofort weg. Neuer Konkurrent → erst nach bestätigender zweiter Prüfung;
    /// taucht währenddessen eine andere App auf, bekommt sie ihre eigene Bestätigung.
    private func updateCompetitor(_ candidate: String?) {
        guard let candidate else {
            competitorCheck?.cancel()
            competitorCheck = nil
            pendingCompetitor = nil
            model.setCompetingNotchApp(nil)
            return
        }
        guard Self.needsConfirmation(candidate: candidate, shown: model.competingNotchApp,
                                     pending: pendingCompetitor) else { return }
        competitorCheck?.cancel()
        pendingCompetitor = candidate
        competitorCheck = Task { [weak self] in
            try? await Task.sleep(for: Self.competitorConfirmDelay)
            guard !Task.isCancelled, let self, self.running else { return }
            self.competitorCheck = nil
            self.pendingCompetitor = nil
            let second = self.activity.isVisible ? self.competitor(in: Self.onScreenWindows()) : nil
            self.model.setCompetingNotchApp(Self.confirmedCompetitor(first: candidate, second: second))
        }
    }

    private func hover(_ inside: Bool, displayID: CGDirectDisplayID) {
        // Messpunkt (0.8.0): jedes Hinein/Hinaus mit Form – nur Debug-Stufe, nicht dauerhaft gespeichert.
        Self.hoverLog.debug("Überfahren \(inside ? "rein" : "raus", privacy: .public) – Form \(String(describing: self.panels[displayID]?.state.mode), privacy: .public)")
        guard !menuOpen.contains(displayID), let entry = panels[displayID], entry.state.mode != .hidden else { return }
        let shrank = shrankAwayFromPointer.remove(displayID) != nil && !inside
        pointerInside[displayID] = inside
        // Maus über einer Insel: Takt der Rotation steht (0.4.0).
        activity.setRotationPaused(pointerInside.values.contains(true))
        collapseTasks[displayID]?.cancel()
        collapseTasks[displayID] = nil
        // Maus vor Ablauf der Verzögerung wieder weg: nicht aufklappen.
        expandTasks[displayID]?.cancel()
        expandTasks[displayID] = nil
        if inside {
            // Während der Tippi-Aufnahme klappt nichts auf (Spezifikation 0.2.0).
            guard entry.state.mode == .compact || entry.state.mode == .wide, activity.recording == nil else { return }
            let delay = expandDelay()
            guard delay > 0 else { return expandIfStillInside(displayID) }
            expandTasks[displayID] = Task { [weak self] in
                try? await Task.sleep(for: .seconds(delay))
                guard !Task.isCancelled else { return }
                self?.expandIfStillInside(displayID)
            }
            return
        }
        // Angeheftet (Stecknadel): bleibt offen, auch wenn die Maus weggeht. Über der schwebenden Insel: noch drin.
        guard !activity.pinned, detached.inside[displayID] != true else { return }
        // Zuklappen mit Lücke, Anlauf und Klick daneben (0.22.0): IslandController+Detached.
        startCollapse(displayID, shrank: shrank)
    }

    /// Name, Bundle-ID, Bundle-Pfad und Art einer fremden App – nur über NSRunningApplication(PID) aus dem
    /// lokalen Bundle, nie aus der Fensterliste.
    private static func otherApp(_ pid: pid_t) -> OtherApp? {
        guard let a = NSRunningApplication(processIdentifier: pid) else { return nil }
        return OtherApp(name: a.localizedName, bundleID: a.bundleIdentifier, bundlePath: a.bundleURL?.path,
                        isAccessory: a.activationPolicy == .accessory)
    }

    /// Ebene, Lage und Eigentümer-Art aller sichtbaren Fenster. Ohne Bildschirmaufnahme-Freigabe liefert
    /// macOS keine Fenstertitel – Gnotchi liest aus der Fensterliste bewusst nur Prozessnummer, Ebene und
    /// Lage (keine Titel, keine App-Namen), braucht also keine Freigabe und erfährt nichts über Fensterinhalte.
    /// Den Namen einer zweiten Notch-App holt es nur über NSRunningApplication(PID) (`otherApp`).
    private static func onScreenWindows() -> [WindowInfo] {
        guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
                as? [[String: Any]] else { return [] }
        return windows(from: list, ownPID: ProcessInfo.processInfo.processIdentifier) { pid in
            NSRunningApplication(processIdentifier: pid)?.activationPolicy == .regular
        }
    }
}

// Menüs über der Insel – Erweiterung in derselben Datei (Zugriff auf private Zustände der Insel).
extension IslandController {
    fileprivate func expandIfStillInside(_ displayID: CGDirectDisplayID) {
        expandTasks[displayID] = nil
        guard let e = panels[displayID],
              Self.shouldExpand(stillInside: pointerInside[displayID] == true,
                                mouseDown: NSEvent.pressedMouseButtons != 0, mode: e.state.mode) else { return }
        // Erst das Panel groß, dann der Zustand: sonst schnitte das kleine Panel die Animation ab.
        // „Aufklappen als Band“ (0.5.0): seitlich statt nach unten.
        let target: IslandState.Mode = activity.bandStyle ? .band : .expanded
        if let f = frame(target, e.state.layout) { e.panel.setFrame(f, display: true) }
        e.state.mode = target
        if target == .expanded { noteOpened(displayID); syncBig(displayID) }
    }

    /// Zeit, um nach dem Aufklappen aus dem Band vom Bandflügel in die Insel zu fahren.
    static let collapseDelayAfterBandShrink: Duration = .milliseconds(1500)
    /// Die gewählte Pause, mindestens aber die Schonfrist nach dem Schrumpfen des Bands.
    static func collapseDelay(shrankAwayFromPointer: Bool, chosen: TimeInterval = 0.3) -> Duration {
        max(.milliseconds(Int((chosen * 1000).rounded())), shrankAwayFromPointer ? collapseDelayAfterBandShrink : collapseDelay)
    }

    /// Stream Deck (0.55, `IslandController+Deck`): laufendes Aufklappen per Maus abbrechen.
    func cancelExpand(_ id: CGDirectDisplayID) { expandTasks[id]?.cancel(); expandTasks[id] = nil }

    /// Klick auf das Band: zur vollen Insel (Leiste mit Timer, Spiegel, Stecknadel).
    func expandFromBand(_ displayID: CGDirectDisplayID) {
        guard let e = panels[displayID], e.state.mode == .band else { return }
        if let f = frame(.expanded, e.state.layout) {
            if !f.contains(NSEvent.mouseLocation) { shrankAwayFromPointer.insert(displayID) }
            e.panel.setFrame(f, display: true)
        }
        e.state.mode = .expanded
        noteOpened(displayID)
        syncBig(displayID)
    }

    /// Kontextmenü (Einstellungen, Hilfe). Klappt die Insel nicht auf: Eine laufende Aufklapp-Verzögerung
    /// wird abgebrochen, die Insel bleibt, wie sie ist. `popUpContextMenu` kehrt erst nach dem Schließen
    /// zurück; Überfahren-Meldungen währenddessen werden ignoriert und danach an der Mauslage nachgeholt.
    func showContextMenu(_ event: NSEvent, in view: NSView, displayID: CGDirectDisplayID) {
        let menu = NSMenu()
        // 21.12.: Aktivität festhalten, Timer daneben – nur Namen aus festen Texten (ActivityModel.holdTitle).
        let holds = activity.holdMenuEntries
        for entry in holds {
            let item = ClosureMenuItem(title: entry.title) { [weak self] in self?.activity.applyHold(entry.action) }
            item.state = entry.checked ? .on : .off
            menu.addItem(item)
        }
        if !holds.isEmpty { menu.addItem(.separator()) }
        for item in Self.contextMenuItems {
            menu.addItem(ClosureMenuItem(title: item.title) { [weak self] in self?.openWindow(item.windowID) })
        }
        if DetachedIsland.offset() != .zero {   // 0.22.0: verschobene große Insel zurück unter Notch/Pille
            menu.addItem(ClosureMenuItem(title: "Insel zurücksetzen") { [weak self] in self?.resetDetachedOffset() })
        }
        runMenu(displayID: displayID) { NSMenu.popUpContextMenu(menu, with: event, for: view) }
    }

    /// Menü über der Insel: Klappt sie nicht auf oder zu, solange es offen ist. Beide Menüarten kehren erst nach dem
    /// Schließen zurück; Überfahren-Meldungen währenddessen werden ignoriert und danach an der Mauslage nachgeholt.
    func runMenu(displayID: CGDirectDisplayID, show: () -> Void) {
        guard let entry = panels[displayID], entry.state.mode != .hidden else { return }
        expandTasks[displayID]?.cancel()
        expandTasks[displayID] = nil
        collapseTasks[displayID]?.cancel()
        collapseTasks[displayID] = nil
        menuOpen.insert(displayID)
        show()
        menuOpen.remove(displayID)
        let inside = entry.panel.frame.contains(NSEvent.mouseLocation)
        pointerInside[displayID] = inside
        let overBig = entry.big.isVisible && entry.big.frame.contains(NSEvent.mouseLocation)
        if !inside && !overBig { hover(false, displayID: displayID) }
    }
}

/// `acceptsFirstMouse` ist ab Werk false; vorsorglich gesetzt, damit die Tasten auf den ersten Klick
/// reagieren, obwohl das Panel nie Key wird (Tippi-Muster). Rechtsklick und Ctrl-Klick gehen an
/// `onContextClick` (Kontextmenü), nicht an SwiftUI – ein Ctrl-Klick auf eine Taste löst sie nicht aus.
final class ClickableHostingView<Content: View>: NSHostingView<Content> {
    var onContextClick: ((NSEvent, NSView) -> Void)?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func rightMouseDown(with event: NSEvent) {
        guard let onContextClick else { return super.rightMouseDown(with: event) }
        onContextClick(event, self)
    }

    override func mouseDown(with event: NSEvent) {
        if IslandController.isContextClick(type: event.type, modifiers: event.modifierFlags), let onContextClick {
            return onContextClick(event, self)
        }
        super.mouseDown(with: event)
    }
}

extension NSScreen {
    var displayID: CGDirectDisplayID? {
        deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
    }
}

extension IslandController {
    /// Konkurrent in dieser Fensterliste (Notch bzw. Pille jedes Bildschirms).
    fileprivate func competitor(in windows: [WindowInfo]) -> String? {
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        let targets: [NotchTarget] = panels.compactMap { id, entry in
            guard let screen = NSScreen.screens.first(where: { $0.displayID == id }) else { return nil }
            return NotchTarget(
                notch: Self.cgWindowRect(fromAppKit: entry.state.layout.notch ?? entry.state.layout.compact,
                                         primaryHeight: primaryHeight),
                screen: Self.cgWindowRect(fromAppKit: screen.frame, primaryHeight: primaryHeight))
        }
        return Self.competingNotchApp(windows: windows, ownPID: ProcessInfo.processInfo.processIdentifier,
                                      targets: targets, app: Self.otherApp)
    }

    /// Panelgröße für den aktuellen Inhalt (0.5.0 ausgelagert: Klassenrumpf ≤ 350 Zeilen).
    fileprivate func frame(_ mode: IslandState.Mode, _ layout: IslandGeometry.Layout) -> CGRect? {
        if mode == .message {
            return Self.messageFrame(layout: layout, note: activity.currentNote,
                                     camera: activity.showsDoorbellCamera(activity.currentNote))
        }
        // 0.22.0: Groß schwebt im eigenen Panel (`detachedSize`, IslandController+Detached) – dieses bleibt klein.
        return Self.panelFrame(mode: mode == .expanded ? .compact : mode, layout: layout)
    }
}

extension IslandController {
    /// Alle laufenden Aufgaben abbrechen (stop). In einer Erweiterung, damit der Klassenrumpf unter 350 Zeilen bleibt.
    fileprivate func cancelTasks() {
        collapseTasks.values.forEach { $0.cancel() }
        collapseTasks.removeAll()
        expandTasks.values.forEach { $0.cancel() }
        expandTasks.removeAll()
        pointerInside.removeAll()
        detached.hideTasks.values.forEach { $0.cancel() }
        detached = DetachedRuntime()
        activity.setRotationPaused(false)
        spaceRecheck?.cancel()
        spaceRecheck = nil
        competitorCheck?.cancel()
        competitorCheck = nil
        pendingCompetitor = nil
        screenDebounce?.cancel()
        screenDebounce = nil
    }
}

extension IslandController {
    static let hoverLog = Logger(subsystem: "dev.mwlr.gnotchi", category: "insel")

    /// Nach dem Ziehen (0.8.0): Maus gilt als draußen, Ansicht neu aufbauen (siehe `IslandState.hoverEpoch`).
    fileprivate func resetHover(_ id: CGDirectDisplayID, _ state: IslandState) {
        pointerInside[id] = false
        activity.setRotationPaused(pointerInside.values.contains(true))
        state.hoverEpoch += 1
        Self.hoverLog.notice("Überfahren nach dem Ablegen zurückgesetzt")
    }
}

/// Bildschirmauswahl (0.46), eigener Block, damit die Klasse unter der Längengrenze bleibt.
extension IslandController {
    /// Auswahl der Bildschirme geändert (Einstellungen): nur neu aufbauen, wenn sich die Menge wirklich ändert.
    func screensChanged() {
        guard running else { return }
        let new = currentLayouts()
        if Set(new.keys) != Set(panels.keys) { rebuild(layouts: new) }
    }

    /// Welche Bildschirme eine Insel bekommen. Wäre danach keiner übrig (der letzte gewählte ist abgesteckt),
    /// gilt die Auswahl nicht – sonst verschwände die Insel ohne Erklärung.
    nonisolated static func shownScreens(_ screens: [(id: CGDirectDisplayID, uuid: String)], hidden: Set<String>)
        -> Set<CGDirectDisplayID> {
        let shown = screens.filter { !hidden.contains($0.uuid) }
        return Set((shown.isEmpty ? screens : shown).map(\.id))
    }

    func currentLayouts() -> [CGDirectDisplayID: IslandGeometry.Layout] {
        let screens = NSScreen.screens.compactMap { s in s.displayID.map { (id: $0, uuid: DesktopMusicLink.uuid(of: s)) } }
        let shown = Self.shownScreens(screens, hidden: hiddenScreens())
        var result: [CGDirectDisplayID: IslandGeometry.Layout] = [:]
        for screen in NSScreen.screens {
            guard let id = screen.displayID, shown.contains(id) else { continue }
            result[id] = IslandGeometry.layout(for: IslandGeometry.metrics(of: screen),
                                               pillHeight: activity.dockEnabled ? Dock.pillHeight : IslandGeometry.pillSize.height)
        }
        return result
    }
}
