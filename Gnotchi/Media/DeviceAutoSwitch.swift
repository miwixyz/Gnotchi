import AppKit
import CoreAudio
import Foundation
import Observation
import OSLog

/// Geräte-Rangfolge (21.12., specs/2026-12-21-gnotchi-geraeteprioritaet.md, G71): Beim Anschließen oder Trennen stellt
/// Gnotchi Ausgabe bzw. Mikrofon auf den höchsten angeschlossenen Mixer-Favoriten. Ab Werk aus. Nur Ereignisse, nie dauernd;
/// 1,5 s Entprellung (Bluetooth meldet sich in Stufen an), nicht beim Start und nicht nach dem Aufwachen, Mikrofon nie,
/// solange eine App es nutzt. Jeder Wechsel zeigt einen Hinweis mit „Zurück“. Gespeichert werden nur Schalter, Farbe und
/// die UIDs der Favoriten (die liegen beim Mixer), keine Gerätenamen; das Protokoll nennt nur die Art des Wechsels.
@MainActor @Observable
final class DeviceAutoSwitch {

    /// Stand der Geräte: angeschlossene UIDs und Standardgerät je Art.
    struct Snapshot: Equatable, Sendable {
        var outputs: Set<String> = []
        var inputs: Set<String> = []
        var defaultOutput: String?
        var defaultInput: String?
    }

    /// Ein automatischer Wechsel: Gerätename (nur für den Hinweis), Art, Gerät davor (für „Zurück“).
    private struct Switched {
        let name: String
        let input: Bool
        let previous: String?
    }

    private enum Key {
        static let output = "deviceAutoOutput"
        static let input = "deviceAutoInput"
        static let color = "deviceAutoColor"
    }

    nonisolated static let colorDefault = TeleprompterModel.TextColor(hex: "#A0A0A8")!
    private static let log = Logger(subsystem: "dev.mwlr.gnotchi", category: "geraeteautomatik")

    var autoOutput: Bool { didSet { defaults.set(autoOutput, forKey: Key.output); reconfigure() } }
    var autoInput: Bool { didSet { defaults.set(autoInput, forKey: Key.input); reconfigure() } }
    var color: TeleprompterModel.TextColor { didSet { defaults.set(color.hex, forKey: Key.color) } }
    var isOn: Bool { autoOutput || autoInput }
    /// Zahl der Entscheidungen (Messpunkt für Tests und Selbsttest).
    private(set) var settleCount = 0

    @ObservationIgnored private weak var activity: ActivityModel?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let allowStart: Bool
    @ObservationIgnored private let delay: Duration
    @ObservationIgnored private let read: () -> Snapshot
    @ObservationIgnored private let apply: (_ uid: String, _ input: Bool) -> String?
    @ObservationIgnored private var baseline = Snapshot()
    @ObservationIgnored private var pending: Task<Void, Never>?
    @ObservationIgnored private var wakeUntil = Date.distantPast
    /// Zeit des ersten Ereignisses der laufenden Entprellung: Begann sie im Aufwach-Fenster, zählt sie nicht.
    @ObservationIgnored private var batchStart: Date?
    /// Läuft die Mikrofon-Erkennung (`PrivacyMonitor`)? Ohne sie weiß Gnotchi nicht, ob eine App das Mikrofon nutzt, und
    /// stellt das Mikrofon deshalb nie automatisch um. Gesetzt von `AppModel.applyNotchSetting`.
    @ObservationIgnored var micWatchOn = true
    @ObservationIgnored private var listeners: [(AudioObjectPropertyAddress, AudioObjectPropertyListenerBlock)] = []
    @ObservationIgnored private var wakeObserver: NSObjectProtocol?
    /// Für „Zurück“: die Geräte vor dem letzten automatischen Wechsel (Ausgabe und/oder Mikrofon).
    @ObservationIgnored private var undo: [(uid: String, input: Bool)] = []

    /// `read`/`apply` nur für Tests (Attrappe statt Core Audio). `apply` setzt das Gerät und gibt seinen Namen zurück.
    init(activity: ActivityModel?, defaults: UserDefaults = .standard, allowStart: Bool,
         delay: Duration = .milliseconds(1500), read: (() -> Snapshot)? = nil,
         apply: ((String, Bool) -> String?)? = nil) {
        self.activity = activity
        self.defaults = defaults
        self.allowStart = allowStart
        self.delay = delay
        self.read = read ?? Self.liveSnapshot
        self.apply = apply ?? Self.liveApply
        autoOutput = defaults.object(forKey: Key.output) as? Bool ?? false
        autoInput = defaults.object(forKey: Key.input) as? Bool ?? false
        color = defaults.string(forKey: Key.color).flatMap(TeleprompterModel.TextColor.init(hex:)) ?? Self.colorDefault
        activity?.deviceAutoToggle = { [weak self] in self?.toggleBoth() }
        activity?.deviceRevert = { [weak self] in self?.revert() }
        activity?.deviceAutoOn = isOn
        reconfigure()
    }

    /// Ring-Taste und Stream Deck: ist eine an → beide aus, sonst beide an.
    func toggleBoth() {
        let on = !isOn
        autoOutput = on
        autoInput = on
        activity?.post(.init(symbol: "arrow.left.arrow.right.circle", title: on ? "Geräte-Automatik an" : "Geräte-Automatik aus",
                             subtitle: on ? "Ausgabe und Mikrofon nach Rangfolge" : "Geräte bleiben, wie sie sind", tint: color))
    }

    // MARK: Ereignisse

    /// Geräteliste geändert: nach der Entprellung einmal entscheiden.
    func devicesChanged(now: Date = Date()) {
        if pending == nil { batchStart = now }
        pending?.cancel()
        pending = Task { [weak self, delay] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            self?.settle()
        }
    }

    /// Standardgerät geändert. Ohne Gerätewechsel ist das eine Wahl von Hand (oder unsere eigene): Sie wird der neue ruhige
    /// Stand. Läuft gerade ein Gerätewechsel, bleibt der alte Stand, damit `decide` sieht, was macOS daraus gemacht hat.
    func defaultChanged() {
        guard pending == nil else { return }
        let now = read()
        guard now.outputs == baseline.outputs, now.inputs == baseline.inputs else { return }
        baseline = now
    }

    /// Aktuellen Stand als ruhigen Stand übernehmen (Start, Tests).
    func rebase() { baseline = read() }

    func didWake(now: Date = Date()) {
        wakeUntil = now.addingTimeInterval(5)
    }

    /// Eine Entscheidung je Entprellung. Im Aufwach-Fenster nur den Stand übernehmen.
    func settle(now: Date = Date()) {
        pending = nil
        settleCount += 1
        let start = batchStart ?? now
        batchStart = nil
        let fresh = read()
        defer { baseline = read() }
        guard start >= wakeUntil, now >= wakeUntil else { return }
        let ranks = (output: MixerFavorites.load(.output, from: defaults), input: MixerFavorites.load(.input, from: defaults))
        var done: [Switched] = []
        if autoOutput, let t = DevicePriority.decide(ranking: ranks.output, event(fresh, input: false)), let name = apply(t, false) {
            done.append(.init(name: name, input: false, previous: fresh.defaultOutput))
        }
        let micFree = micWatchOn && !(activity?.privacy.mic ?? false)
        if autoInput, micFree, let t = DevicePriority.decide(ranking: ranks.input, event(fresh, input: true)),
           let name = apply(t, true) {
            done.append(.init(name: name, input: true, previous: fresh.defaultInput))
        }
        report(done)
    }

    private func event(_ fresh: Snapshot, input: Bool) -> DevicePriority.Event {
        let now = input ? fresh.inputs : fresh.outputs
        let before = input ? baseline.inputs : baseline.outputs
        return .init(connected: now, previous: input ? baseline.defaultInput : baseline.defaultOutput,
                     current: input ? fresh.defaultInput : fresh.defaultOutput,
                     appeared: now.subtracting(before), vanished: before.subtracting(now))
    }

    /// Ein Hinweis für alle Wechsel einer Entscheidung (sonst überdeckte der Mikrofon-Hinweis den der Ausgabe).
    private func report(_ done: [Switched]) {
        guard !done.isEmpty else { return }
        for d in done { Self.log.notice("Automatisch umgeschaltet: \(d.input ? "Mikrofon" : "Ausgabe", privacy: .public)") }
        undo = done.compactMap { d in d.previous.map { ($0, d.input) } }
        let title = done.count == 2 && done[0].name == done[1].name
            ? "Ausgabe und Mikrofon: \(done[0].name)"
            : done.map { "\($0.input ? "Mikrofon" : "Ausgabe"): \($0.name)" }.joined(separator: " · ")
        activity?.post(.init(symbol: done.allSatisfy(\.input) ? "mic" : "speaker.wave.2", title: title,
                             subtitle: "Automatisch gewählt", action: undo.isEmpty ? nil : .revertDevice, tint: color))
    }

    /// „Zurück“ im Hinweis: das vorherige Gerät wieder einstellen, falls es noch da ist. Gilt als Wahl von Hand.
    func revert() {
        let list = undo
        undo = []
        for u in list { _ = apply(u.uid, u.input) }
        baseline = read()
    }

    // MARK: Ein/aus

    private func reconfigure() {
        activity?.deviceAutoOn = isOn
        guard allowStart else { return }
        if isOn, listeners.isEmpty { start() } else if !isOn, !listeners.isEmpty { stop() }
    }

    private func start() {
        rebase()
        listen(kAudioHardwarePropertyDevices) { $0.devicesChanged() }
        listen(kAudioHardwarePropertyDefaultOutputDevice) { $0.defaultChanged() }
        listen(kAudioHardwarePropertyDefaultInputDevice) { $0.defaultChanged() }
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.didWake() }
        }
        Self.log.notice("Geräte-Automatik an")
    }

    private func stop() {
        pending?.cancel()
        pending = nil
        for (addr, block) in listeners {
            var a = addr
            AudioObjectRemovePropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &a, .main, block)
        }
        listeners = []
        if let wakeObserver { NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver) }
        wakeObserver = nil
        Self.log.notice("Geräte-Automatik aus")
    }

    private func listen(_ selector: AudioObjectPropertySelector, _ action: @escaping @MainActor (DeviceAutoSwitch) -> Void) {
        var addr = AudioRoute.address(selector)
        let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
            MainActor.assumeIsolated { if let self { action(self) } }
        }
        let status = AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &addr, .main, block)
        guard status == noErr else {
            return Self.log.error("Beobachter Core Audio nicht angemeldet (OSStatus \(status, privacy: .public))")
        }
        listeners.append((addr, block))
    }

    // MARK: Core Audio

    private static func liveSnapshot() -> Snapshot {
        Snapshot(outputs: Set(OutputDevices.list().compactMap(\.uid)), inputs: Set(MixerAudio.inputDevices().compactMap(\.uid)),
                 defaultOutput: MixerAudio.defaultDevice(.output).flatMap(MixerAudio.deviceUID),
                 defaultInput: MixerAudio.defaultDevice(.input).flatMap(MixerAudio.deviceUID))
    }

    /// Setzt das Gerät mit dieser UID, wenn es (noch) angeschlossen ist; Rückgabe ist sein Name für den Hinweis.
    private static func liveApply(_ uid: String, _ input: Bool) -> String? {
        let list = input ? MixerAudio.inputDevices() : OutputDevices.list()
        guard let d = list.first(where: { $0.uid == uid }) else { return nil }
        let ok = input ? MixerAudio.setDefault(.input, d.id) : OutputDevices.select(d.id)
        return ok ? d.name : nil
    }
}
