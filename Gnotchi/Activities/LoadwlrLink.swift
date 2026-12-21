import AppKit
import Foundation
import Observation
import OSLog

/// Downloads in der Insel, Stufe 1: loadwlr (21.12., specs/2026-12-21-gnotchi-downloads.md, SECURE-DESIGN G72).
/// loadwlr meldet über distnoted `dev.mwlr.loadwlr.fortschritt` nur Auftragsnummer, Anteil und Zustand – jeder lokale
/// Prozess kann senden und mitlesen (wie G22): Schema statt Vertrauen, nur Zahlen und feste Texte in der Anzeige, kein Text
/// aus der Meldung. Der Klick öffnet nur die feste Bundle-ID. Aufträge leben nur im Arbeitsspeicher. Ab Werk aus.
@MainActor @Observable
final class LoadwlrLink {

    enum State: String, Sendable { case queued, running, done, failed, cancelled }

    struct Job: Equatable, Sendable {
        let id: UUID
        var fraction: Double
        var state: State
        var at: Date
    }

    /// Was die Insel zeigt: eine Zeile über alle Aufträge.
    enum Summary: Equatable, Sendable {
        /// Läuft: Zahl der Aufträge, kleinster Anteil (der langsamste bestimmt, wann alles fertig ist).
        case running(count: Int, fraction: Double)
        /// 60 s keine Meldung bei einem laufenden Auftrag.
        case stale
        case done
        case failed(count: Int)
    }

    nonisolated static let notificationName = Notification.Name("dev.mwlr.loadwlr.fortschritt")
    nonisolated static let bundleID = "dev.mwlr.loadwlr"
    nonisolated static let maxJobs = 20
    nonisolated static let staleAfter: TimeInterval = 60
    nonisolated static let doneShown: Duration = .seconds(3)
    nonisolated static let colorDefault = TeleprompterModel.TextColor(hex: "#8FD3FF")!
    private static let log = Logger(subsystem: "dev.mwlr.gnotchi", category: "downloads")

    private enum Key {
        static let enabled = "downloadsLoadwlr"
        static let color = "downloadsColor"
    }

    var enabled: Bool { didSet { defaults.set(enabled, forKey: Key.enabled); reconfigure() } }
    var color: TeleprompterModel.TextColor {
        didSet { defaults.set(color.hex, forKey: Key.color); activity?.downloadColor = color }
    }
    /// Aufträge dieser Sitzung, älteste zuerst, höchstens `maxJobs`.
    private(set) var jobs: [Job] = []
    /// Fertige Downloads seit dem Start (für die große Insel). Nur eine Zahl, nichts über einen Neustart hinaus.
    private(set) var finishedCount = 0

    @ObservationIgnored private weak var activity: ActivityModel?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let allowStart: Bool
    @ObservationIgnored private var observer: NSObjectProtocol?
    @ObservationIgnored private var terminateObserver: NSObjectProtocol?
    @ObservationIgnored private var tick: Task<Void, Never>?
    @ObservationIgnored private var removals: [UUID: Task<Void, Never>] = [:]

    init(activity: ActivityModel?, defaults: UserDefaults = .standard, allowStart: Bool) {
        self.activity = activity
        self.defaults = defaults
        self.allowStart = allowStart
        enabled = defaults.object(forKey: Key.enabled) as? Bool ?? false
        color = defaults.string(forKey: Key.color).flatMap(TeleprompterModel.TextColor.init(hex:)) ?? Self.colorDefault
        activity?.downloadColor = color
        activity?.openDownloads = { [weak self] in self?.open() }
        activity?.downloadsAvailable = enabled
        reconfigure()
    }

    // MARK: Reine Teile (getestet)

    /// Schema: `auftrag` gültige UUID, `anteil` endliche Zahl in 0…1 (kein Wahrheitswert; außerhalb verworfen, nicht
    /// geklemmt), `zustand` aus der festen Liste. Alles andere → nil.
    nonisolated static func parse(_ info: [AnyHashable: Any]?, now: Date = Date()) -> Job? {
        guard let info, let raw = info["auftrag"] as? String, raw.count == 36, let id = UUID(uuidString: raw),
              let n = info["anteil"] as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID(),
              n.doubleValue.isFinite, (0...1).contains(n.doubleValue),
              let s = info["zustand"] as? String, let state = State(rawValue: s) else { return nil }
        return Job(id: id, fraction: n.doubleValue, state: state, at: now)
    }

    /// Neue Meldung einordnen: abgebrochen → weg; sonst ersetzen bzw. hinten anfügen, älteste fliegen über `maxJobs` raus.
    nonisolated static func merged(_ jobs: [Job], _ new: Job) -> [Job] {
        var list = jobs.filter { $0.id != new.id }
        guard new.state != .cancelled else { return list }
        list.append(new)
        return Array(list.suffix(maxJobs))
    }

    /// Eine Zeile über alle Aufträge. Laufendes geht vor Fehlgeschlagenem, Fehlgeschlagenes vor Fertigem.
    nonisolated static func summary(_ jobs: [Job], now: Date) -> Summary? {
        let active = jobs.filter { $0.state == .queued || $0.state == .running }
        if !active.isEmpty {
            if active.contains(where: { $0.state == .running && now.timeIntervalSince($0.at) > staleAfter }) { return .stale }
            return .running(count: active.count, fraction: active.map(\.fraction).min() ?? 0)
        }
        let failed = jobs.filter { $0.state == .failed }.count
        if failed > 0 { return .failed(count: failed) }
        return jobs.contains { $0.state == .done } ? .done : nil
    }

    /// Feste Texte für die Insel: Titel und rechte Angabe.
    nonisolated static func texts(_ s: Summary) -> (title: String, value: String) {
        switch s {
        case .running(let count, let fraction):
            (count == 1 ? "loadwlr" : "\(count) Downloads", "\(Int((fraction * 100).rounded(.down))) %")
        case .stale: ("loadwlr antwortet nicht", "")
        case .done: ("Fertig", "")
        // Kurz, damit es in der Pille nicht abgeschnitten wird (Testbild 21.12.).
        case .failed(let count): (count == 1 ? "Fehlgeschlagen" : "\(count) fehlgeschlagen", "")
        }
    }

    // MARK: Betrieb

    func receive(_ job: Job?) {
        guard let job else { return }
        let before = jobs.first { $0.id == job.id }
        if before == nil { Self.log.notice("loadwlr-Auftrag gemeldet") }
        jobs = Self.merged(jobs, job)
        removals[job.id]?.cancel()
        removals[job.id] = nil
        if job.state == .done {
            if before?.state != .done { finishedCount += 1 }   // „fertig“ doppelt gemeldet zählt einmal
            removals[job.id] = Task { [weak self] in
                try? await Task.sleep(for: Self.doneShown)
                guard !Task.isCancelled, let self else { return }
                jobs.removeAll { $0.id == job.id && $0.state == .done }
                removals[job.id] = nil
                publish()
            }
        }
        publish()
    }

    /// Klick auf die Download-Aktivität: loadwlr nach vorn holen; gesehene Fehler verschwinden damit.
    func open() {
        jobs.removeAll { $0.state == .failed }
        publish()
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: Self.bundleID) else {
            Self.log.error("loadwlr nicht installiert, nichts geöffnet")
            // Nie stumm: sagen, warum nichts aufgeht.
            activity?.post(ActivityModel.Notice(symbol: "exclamationmark.triangle.fill", title: "loadwlr nicht gefunden",
                                                subtitle: "Ist loadwlr installiert?"))
            return
        }
        NSWorkspace.shared.openApplication(at: url, configuration: .init())
    }

    func publish(now: Date = Date()) {
        activity?.setDownloads(Self.summary(jobs, now: now), finished: finishedCount)
    }

    private func reconfigure() {
        activity?.downloadsAvailable = enabled
        guard allowStart else { return }
        if enabled, observer == nil { start() } else if !enabled, observer != nil { stop() }
    }

    private func start() {
        observer = DistributedNotificationCenter.default().addObserver(
            forName: Self.notificationName, object: nil, queue: .main
        ) { [weak self] note in
            let job = Self.parse(note.userInfo)
            Task { @MainActor in self?.receive(job) }
        }
        terminateObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didTerminateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            guard app?.bundleIdentifier == Self.bundleID else { return }
            Task { @MainActor in self?.clear() }
        }
        // Alle 10 s neu bewerten: sonst bliebe ein hängender Auftrag ewig bei „läuft“.
        tick = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(10))
                guard let self else { return }   // Empfänger weg: Schleife endet
                publish()
            }
        }
        Self.log.notice("Downloads (loadwlr) an")
    }

    private func stop() {
        if let observer { DistributedNotificationCenter.default().removeObserver(observer) }
        if let terminateObserver { NSWorkspace.shared.notificationCenter.removeObserver(terminateObserver) }
        observer = nil
        terminateObserver = nil
        tick?.cancel()
        tick = nil
        clear()
        Self.log.notice("Downloads (loadwlr) aus")
    }

    /// loadwlr beendet oder Schalter aus: alle Aufträge weg.
    func clear() {
        removals.values.forEach { $0.cancel() }
        removals = [:]
        jobs = []
        publish()
    }
}
