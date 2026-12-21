import AppKit
import Foundation
import Observation
import OSLog

/// Akku von Zubehör (Maus, Tastatur) – Stufe 1: Logi-Bolt-Empfänger (21.12., specs/2026-12-21-gnotchi-zubehoer-akku.md,
/// SECURE-DESIGN G73). Liest beim Einschalten, alle 30 Minuten, nach dem Aufwachen und auf Tastendruck. Warnt je Gerät und
/// Schwelle einmal pro Entladung; erst über `rearm` (geladen) wird neu gewarnt. Gespeichert werden nur Schalter, Schwellen
/// und Farbe. Werte und Episoden liegen im Arbeitsspeicher, Gerätenamen nur in der Anzeige, nie im Protokoll. Ab Werk aus.
@MainActor @Observable
final class AccessoryBattery {

    /// Eine Lesung, gleich aus welcher Quelle. Schlüssel ist Empfänger und Platz, nie der Name.
    struct Reading: Equatable, Sendable {
        let key: String
        let name: String
        let kind: LogiHIDPP.Kind
        let percent: Int?
        var charging = false
    }

    /// Bisher je Gerät gewarnte Schwelle (die niedrigste dieser Entladung).
    struct Episode: Equatable, Sendable {
        var warned: Int
    }

    struct Alert: Equatable, Sendable {
        let key: String
        let name: String
        let kind: LogiHIDPP.Kind
        let percent: Int
        /// Untere Schwelle erreicht: Hinweis bleibt stehen, bis man klickt.
        let critical: Bool
    }

    struct Thresholds: Equatable, Sendable {
        var warn: Int
        var critical: Int
        /// Über diesem Wert gilt das Gerät als geladen: neue Entladung, neue Warnungen.
        var rearm: Int { max(30, warn + 10) }
    }

    nonisolated static let defaultThresholds = Thresholds(warn: 20, critical: 10)
    nonisolated static let warnChoices = [15, 20, 25, 30]
    nonisolated static let criticalChoices = [5, 10, 15]
    nonisolated static let colorDefault = TeleprompterModel.TextColor(hex: "#FFC85C")!
    nonisolated static let interval: Duration = .seconds(30 * 60)
    /// Nach dem Aufwachen kurz warten: Empfänger und Geräte melden sich erst wieder an.
    nonisolated static let wakeDelay: Duration = .seconds(15)
    private static let log = Logger(subsystem: "dev.mwlr.gnotchi", category: "accessory-battery")

    // MARK: Reine Teile (getestet)

    /// Schwellen und Episoden. Ein Gerät ohne Wert behält seine Episode; über `rearm` beginnt eine neue.
    nonisolated static func alerts(previous: [String: Episode], readings: [Reading],
                                   thresholds: Thresholds = defaultThresholds) -> ([Alert], [String: Episode]) {
        var episodes = previous
        var alerts: [Alert] = []
        for r in readings {
            guard let p = r.percent else { continue }
            if p > thresholds.rearm || r.charging {
                episodes[r.key] = nil
                continue
            }
            let level: Int? = p <= thresholds.critical ? thresholds.critical : (p <= thresholds.warn ? thresholds.warn : nil)
            guard let level, level < (episodes[r.key]?.warned ?? Int.max) else { continue }
            episodes[r.key] = Episode(warned: level)
            alerts.append(Alert(key: r.key, name: r.name, kind: r.kind, percent: p, critical: level == thresholds.critical))
        }
        return (alerts, episodes)
    }

    /// Übersicht: Geräte mit Wert aufsteigend (das schwächste zuerst), dann die ohne Wert mit „meldet keinen Akku“.
    nonisolated static func overview(_ readings: [Reading]) -> [String] {
        let withValue = readings.filter { $0.percent != nil }.sorted { ($0.percent ?? 0, $0.name) < ($1.percent ?? 0, $1.name) }
        let without = readings.filter { $0.percent == nil }.sorted { $0.name < $1.name }
        return withValue.map { "\($0.name) \($0.percent ?? 0) %\($0.charging ? " ⚡︎" : "")" }
            + without.map { "\($0.name) meldet keinen Akku" }
    }

    nonisolated static func symbol(_ kind: LogiHIDPP.Kind) -> String {
        switch kind {
        case .keyboard: "keyboard"
        case .mouse: "computermouse"
        case .trackpad: "rectangle.and.hand.point.up.left"
        case .other: "battery.25percent"
        }
    }

    nonisolated static func readings(_ devices: [LogiHIDPP.Device]) -> [Reading] {
        devices.map { Reading(key: $0.key, name: $0.name, kind: $0.kind, percent: $0.percent, charging: $0.charging) }
    }

    // MARK: Betrieb

    private enum Key {
        static let enabled = "accessoryBattery"
        static let color = "accessoryBatteryColor"
        static let warn = "accessoryBatteryWarn"
        static let critical = "accessoryBatteryCritical"
    }

    var enabled: Bool { didSet { defaults.set(enabled, forKey: Key.enabled); reconfigure() } }
    var color: TeleprompterModel.TextColor { didSet { defaults.set(color.hex, forKey: Key.color) } }
    var thresholds: Thresholds {
        didSet {
            defaults.set(thresholds.warn, forKey: Key.warn)
            defaults.set(thresholds.critical, forKey: Key.critical)
        }
    }
    /// Letzte Lesung; nil = noch keine oder kein Empfänger.
    private(set) var latest: [Reading]?

    @ObservationIgnored private weak var activity: ActivityModel?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let allowStart: Bool
    @ObservationIgnored private var episodes: [String: Episode] = [:]
    @ObservationIgnored private var loop: Task<Void, Never>?
    @ObservationIgnored private var wakeObserver: NSObjectProtocol?
    @ObservationIgnored private var reading = false

    init(activity: ActivityModel?, defaults: UserDefaults = .standard, allowStart: Bool) {
        self.activity = activity
        self.defaults = defaults
        self.allowStart = allowStart
        enabled = defaults.object(forKey: Key.enabled) as? Bool ?? false
        color = defaults.string(forKey: Key.color).flatMap(TeleprompterModel.TextColor.init(hex:)) ?? Self.colorDefault
        let warn = defaults.object(forKey: Key.warn) as? Int ?? Self.defaultThresholds.warn
        let critical = defaults.object(forKey: Key.critical) as? Int ?? Self.defaultThresholds.critical
        thresholds = Self.warnChoices.contains(warn) && Self.criticalChoices.contains(critical) && critical < warn
            ? Thresholds(warn: warn, critical: critical) : Self.defaultThresholds
        activity?.showAccessories = { [weak self] in self?.showOverview() }
        reconfigure()
    }

    private func reconfigure() {
        activity?.accessoriesAvailable = enabled
        guard allowStart else { return }
        if enabled, loop == nil { start() } else if !enabled, loop != nil { stop() }
    }

    private func start() {
        loop = Task { [weak self] in
            while !Task.isCancelled {
                await self?.refresh(announce: false)
                try? await Task.sleep(for: Self.interval)
            }
        }
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                try? await Task.sleep(for: Self.wakeDelay)
                await self?.refresh(announce: false)
            }
        }
        Self.log.notice("Zubehör-Akku an")
    }

    private func stop() {
        loop?.cancel()
        loop = nil
        if let wakeObserver { NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver) }
        wakeObserver = nil
        episodes = [:]
        latest = nil
        Self.log.notice("Zubehör-Akku aus")
    }

    /// Lesen im Hintergrund, dann Schwellen prüfen. Ins Protokoll nur Zahlen, nie Namen.
    func refresh(announce: Bool) async {
        guard enabled else { return }
        guard !reading else {
            if announce { postOverview(latest) }   // läuft schon: letzten Stand zeigen statt stumm
            return
        }
        reading = true
        defer { reading = false }
        let devices = await Task.detached(priority: .utility) { LogiHIDPP.readAll() }.value
        guard enabled else { return }
        let list = devices.map(Self.readings)
        latest = list
        let withValue = list?.filter { $0.percent != nil }.count ?? -1
        Self.log.info("Zubehör-Akku gelesen: Geräte \(list?.count ?? -1, privacy: .public), mit Wert \(withValue, privacy: .public)")
        let (alerts, next) = Self.alerts(previous: episodes, readings: list ?? [], thresholds: thresholds)
        episodes = next
        if let first = alerts.min(by: { $0.percent < $1.percent }) {
            post(first, others: alerts.filter { $0.key != first.key })
        } else if announce {
            postOverview(list)
        }
    }

    /// Mehrere Geräte auf einmal: das schwächste im Titel, die anderen im Untertitel, keins verschluckt.
    private func post(_ a: Alert, others: [Alert]) {
        let base = a.critical ? "Akku fast leer, bitte laden" : "Akku wird schwach"
        let more = others.map { "\($0.name) \($0.percent) %" }
        activity?.post(ActivityModel.Notice(symbol: Self.symbol(a.kind), title: "\(a.name) · \(a.percent) %",
                                            subtitle: ([base] + more).joined(separator: " · "),
                                            action: .acknowledge, tint: color, sticky: (others + [a]).contains(where: \.critical)))
    }

    /// Taste „Zubehör-Akku“ (Ring, Stream Deck): jetzt lesen und alle Geräte zeigen. Scheitert das, sagt der Hinweis es.
    func showOverview() {
        activity?.post(ActivityModel.Notice(symbol: "battery.50percent", title: "Zubehör-Akku", subtitle: "Wird gelesen …"))
        Task { await refresh(announce: true) }
    }

    private func postOverview(_ list: [Reading]?) {
        let lines = list.map(Self.overview) ?? []
        let subtitle = list == nil ? "Kein Logi-Bolt-Empfänger gefunden"
            : (lines.isEmpty ? "Kein Gerät am Empfänger meldet sich" : lines.dropFirst().joined(separator: " · "))
        let first = list?.filter { $0.percent != nil }.min { ($0.percent ?? 0) < ($1.percent ?? 0) }
        activity?.post(ActivityModel.Notice(symbol: first.map { Self.symbol($0.kind) } ?? "battery.50percent",
                                            title: lines.first ?? "Zubehör-Akku", subtitle: subtitle.isEmpty ? "Zubehör-Akku" : subtitle,
                                            action: .acknowledge, tint: color))
    }
}
