import CoreAudio
import Foundation
import OSLog

/// Kopfhörer-Hinweis (0.2.0, Michael 20.10.): Wechselt der Ton auf Bluetooth-Kopfhörer oder von ihnen
/// zurück, zeigt die Insel 3 s Symbol, Gerätename und Zustand. Beobachtet nur das Standard-Ausgabegerät
/// (Core Audio, öffentlich, keine Bluetooth-Freigabe nötig). Protokoll ohne Gerätenamen.
/// Ab 0.4.0 zusätzlich die Kopfhörer-Aktivität: Solange der Ton über Bluetooth läuft, zeigt die Insel sie
/// dauerhaft. Derselbe, einmal angemeldete Beobachter (G19) – nie im eigenen Rückruf neu anmelden.
@MainActor
final class HeadphoneWatcher: NotchPart {

    private static let log = Logger(subsystem: "dev.mwlr.gnotchi", category: "ausgang")

    private let activity: ActivityModel
    private var last: OutputDevices.Device?
    private var listener: AudioObjectPropertyListenerBlock?
    /// Schalter „Kopfhörer-Hinweis“ und „Kopfhörer-Aktivität“, bei jedem Wechsel neu gelesen.
    private let noticeOn: @MainActor () -> Bool
    private let activityOn: @MainActor () -> Bool
    /// Schalter „AirPods-Akku im Hinweis“ (0.60, ab Werk aus).
    private let batteryOn: @MainActor () -> Bool
    private var batteryTask: Task<Void, Never>?

    init(activity: ActivityModel, noticeOn: @escaping @MainActor () -> Bool = { true },
         activityOn: @escaping @MainActor () -> Bool = { true },
         batteryOn: @escaping @MainActor () -> Bool = { false }) {
        self.activity = activity
        self.noticeOn = noticeOn
        self.activityOn = activityOn
        self.batteryOn = batteryOn
    }

    /// Aktivität zum aktuellen Gerät: nur Bluetooth, nur bei eingeschaltetem Schalter.
    nonisolated static func headphones(_ device: OutputDevices.Device?, enabled: Bool) -> Headphones? {
        guard enabled, let device, device.kind == .bluetooth else { return nil }
        return Headphones(name: device.name, symbol: OutputDevices.Kind.bluetooth.symbol)
    }

    /// Welcher Hinweis zu einem Wechsel gehört. Ohne bekanntes voriges Gerät (gleich nach dem Start) keiner:
    /// Kopfhörer, die schon verbunden sind, sind nichts Neues.
    nonisolated static func notice(old: OutputDevices.Device?, new: OutputDevices.Device?,
                                   setByUs: Bool) -> ActivityModel.Notice? {
        guard let old, let new, old.id != new.id, !setByUs else { return nil }
        if new.kind == .bluetooth {
            return ActivityModel.Notice(symbol: OutputDevices.Kind.bluetooth.symbol, title: new.name, subtitle: "Verbunden")
        }
        if old.kind == .bluetooth {
            return ActivityModel.Notice(symbol: new.kind.symbol, title: new.name, subtitle: "Kopfhörer getrennt")
        }
        return nil
    }

    func start() {
        guard listener == nil else { return }
        last = OutputDevices.current().flatMap(OutputDevices.device)
        let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
            MainActor.assumeIsolated { self?.defaultChanged() }
        }
        var addr = AudioRoute.address(kAudioHardwarePropertyDefaultOutputDevice)
        let status = AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &addr, .main, block)
        guard status == noErr else {
            Self.log.error("Kopfhörer-Hinweis: Beobachter nicht angemeldet (OSStatus \(status, privacy: .public))")
            return
        }
        listener = block
        activity.showBattery = { [weak self] in self?.showBatteryNow() }
        activity.setHeadphones(Self.headphones(last, enabled: activityOn()))
        updateBatteryAvailability()
    }

    /// Schalter geändert (AppModel.applyNotchSetting): Aktivität sofort anpassen, ohne neu anzumelden.
    func recheck() {
        guard listener != nil else { return }
        activity.setHeadphones(Self.headphones(last, enabled: activityOn()))
        updateBatteryAvailability()
    }

    /// Taste „AirPods-Akku“ nur, solange Bluetooth-Kopfhörer der Ausgang sind und der Schalter an ist.
    private func updateBatteryAvailability() {
        activity.batteryAvailable = batteryOn() && last?.kind == .bluetooth
    }

    /// Taste gedrückt: Akku jetzt lesen. Scheitert das, sagt der Hinweis es (nie stumm).
    private func showBatteryNow() {
        guard let device = last, device.kind == .bluetooth else { return }
        let notice = ActivityModel.Notice(symbol: OutputDevices.Kind.bluetooth.symbol, title: device.name,
                                          subtitle: "Akku wird gelesen …")
        activity.post(notice)
        addBattery(to: notice, device: device.name, delays: [.zero, .milliseconds(1500)],
                   failure: "Akku nicht verfügbar")
    }

    func stop() {
        if let listener {
            var addr = AudioRoute.address(kAudioHardwarePropertyDefaultOutputDevice)
            AudioObjectRemovePropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &addr, .main, listener)
        }
        listener = nil
        last = nil
        batteryTask?.cancel()
        batteryTask = nil
        activity.showBattery = nil
        activity.batteryAvailable = false
        activity.clearNotice()
        activity.setHeadphones(nil)
    }

    private func defaultChanged() {
        let new = OutputDevices.current().flatMap(OutputDevices.device)
        let byUs = OutputDevices.selectedByUs(new?.id, now: Date(), last: OutputDevices.lastSelection)
        if noticeOn(), let n = Self.notice(old: last, new: new, setByUs: byUs) {
            activity.post(n)
            if batteryOn(), let new, new.kind == .bluetooth { addBattery(to: n, device: new.name) }
        }
        last = new
        activity.setHeadphones(Self.headphones(new, enabled: activityOn()))
        updateBatteryAvailability()
    }

    /// Wartezeiten bis zum Lesen: macOS kennt den Akku oft erst kurz nach dem Verbinden.
    nonisolated static let batteryDelays: [Duration] = [.milliseconds(300), .milliseconds(1500), .milliseconds(2500)]

    /// Liest den Akku nach dem Verbinden, bis frische Werte da sind (höchstens drei Versuche), und ergänzt den
    /// Hinweis, solange er noch steht. Ins Protokoll nur Versuch, Zustand und Zahlen (Messpunkt), nie den Namen.
    private func addBattery(to notice: ActivityModel.Notice, device name: String,
                            delays: [Duration] = HeadphoneWatcher.batteryDelays, failure: String? = nil) {
        batteryTask?.cancel()
        batteryTask = Task { [weak self] in
            let started = Date()
            for (index, delay) in delays.enumerated() {
                try? await Task.sleep(for: delay)
                guard !Task.isCancelled else { return }
                let data = await Task.detached(priority: .utility) { HeadphoneBattery.readReport() }.value
                let reading = data.flatMap { HeadphoneBattery.reading(for: name, in: $0) }
                let ms = Int(Date().timeIntervalSince(started) * 1000)
                let l = reading?.levels.left ?? -1, r = reading?.levels.right ?? -1
                let c = reading?.levels.caseLevel ?? -1, m = reading?.levels.main ?? -1
                Self.log.info("""
                    Akku Versuch \(index + 1, privacy: .public) nach \(ms, privacy: .public) ms: \
                    Bericht \(data != nil, privacy: .public), Gerät \(reading != nil, privacy: .public), \
                    verbunden \(reading?.connected ?? false, privacy: .public), \
                    L \(l, privacy: .public) R \(r, privacy: .public) Etui \(c, privacy: .public) \
                    Haupt \(m, privacy: .public)
                    """)
                guard let self, !Task.isCancelled else { return }
                guard let reading, reading.connected, !reading.levels.isEmpty else { continue }
                // Nur den eigenen Hinweis ergänzen, keinen anderen überschreiben, der inzwischen kam.
                if self.activity.notice == notice {
                    let subtitle = failure == nil ? HeadphoneBattery.subtitle(reading) : reading.levels.text
                    self.activity.post(ActivityModel.Notice(symbol: notice.symbol, title: notice.title,
                                                            subtitle: subtitle, tint: self.activity.batteryColor))
                }
                return
            }
            if let failure, let self, self.activity.notice == notice {
                self.activity.post(ActivityModel.Notice(symbol: notice.symbol, title: notice.title, subtitle: failure))
            }
        }
    }
}
