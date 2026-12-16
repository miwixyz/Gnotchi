import Foundation

/// AirPods-Akku im Kopfhörer-Hinweis (0.60, Michael 16.12., Anregung Ganella): links, rechts, Etui.
/// Quelle ist der Bluetooth-Bericht von macOS (`/usr/sbin/system_profiler SPBluetoothDataType -json`), der
/// die Werte ohne Bluetooth-Freigabe liefert (gemessen 16.12.: 0,07 s). G70: fester Pfad, feste Argumente, keine
/// Shell, Zeit- und Ausgabegrenze, nur beim Verbinden (kein Abfragen im Takt), nichts wird gespeichert,
/// ins Protokoll nur Zahlen, nie Gerätenamen.
enum HeadphoneBattery {

    struct Levels: Equatable, Sendable {
        var left: Int?
        var right: Int?
        var caseLevel: Int?
        /// Ein Wert für Kopfhörer ohne getrennte Ohrstücke (Beats, Over-Ear).
        var main: Int?

        var isEmpty: Bool { left == nil && right == nil && caseLevel == nil && main == nil }

        /// „L 81 % · R 82 % · Etui 31 %“; nur, was gemeldet wurde.
        var text: String {
            var parts: [String] = []
            if let main { parts.append("\(main) %") }
            if let left { parts.append("L \(left) %") }
            if let right { parts.append("R \(right) %") }
            if let caseLevel { parts.append("Etui \(caseLevel) %") }
            return parts.joined(separator: " · ")
        }
    }

    struct Reading: Equatable, Sendable {
        let levels: Levels
        /// Gerät steht unter „verbunden“; sonst stammen die Werte aus dem Zwischenspeicher und können alt sein.
        let connected: Bool
    }

    nonisolated static let path = "/usr/sbin/system_profiler"
    nonisolated static let arguments = ["SPBluetoothDataType", "-json"]
    nonisolated static let timeoutSeconds = 5
    nonisolated static let maxOutput = 2 * 1024 * 1024

    // MARK: Reine Teile (getestet)

    /// „81 %“ (auch mit geschütztem Leerzeichen) → 81. Nur 0…100.
    nonisolated static func percent(_ any: Any?) -> Int? {
        guard let text = any as? String else { return nil }
        let digits = text.prefix { $0.isNumber }
        guard let value = Int(digits), (0...100).contains(value) else { return nil }
        return value
    }

    /// Sucht das Gerät mit genau diesem Namen; verbundene Geräte zuerst.
    nonisolated static func reading(for name: String, in data: Data) -> Reading? {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let controllers = root["SPBluetoothDataType"] as? [[String: Any]] else { return nil }
        for (key, connected) in [("device_connected", true), ("device_not_connected", false)] {
            for controller in controllers {
                for entry in controller[key] as? [[String: Any]] ?? [] {
                    guard let info = entry[name] as? [String: Any] else { continue }
                    let levels = Levels(left: percent(info["device_batteryLevelLeft"]),
                                        right: percent(info["device_batteryLevelRight"]),
                                        caseLevel: percent(info["device_batteryLevelCase"]),
                                        main: percent(info["device_batteryLevelMain"]))
                    return Reading(levels: levels, connected: connected)
                }
            }
        }
        return nil
    }

    /// Untertitel des Hinweises: „Verbunden · L 81 % · R 82 %“. Ohne frische Werte bleibt es bei „Verbunden“.
    nonisolated static func subtitle(_ reading: Reading?) -> String {
        guard let reading, reading.connected, !reading.levels.isEmpty else { return "Verbunden" }
        return "Verbunden · " + reading.levels.text
    }

    // MARK: Prozess

    /// Blockierend, auf einem Hintergrund-Thread. Fester Pfad, feste Argumente, keine Shell, kein Eingang.
    nonisolated static func readReport() -> Data? {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = arguments
        p.environment = ["PATH": "/usr/bin:/bin:/usr/sbin:/sbin", "LANG": "en_US.UTF-8"]
        let out = Pipe()
        p.standardOutput = out
        p.standardError = FileHandle.nullDevice
        p.standardInput = FileHandle.nullDevice
        do { try p.run() } catch { return nil }
        let killer = DispatchWorkItem { if p.isRunning { p.terminate() } }
        DispatchQueue.global().asyncAfter(deadline: .now() + .seconds(timeoutSeconds), execute: killer)
        var data = Data()
        let reader = out.fileHandleForReading
        while let chunk = try? reader.read(upToCount: 65_536), !chunk.isEmpty {
            data.append(chunk)
            if data.count > maxOutput {
                p.terminate()
                p.waitUntilExit()
                killer.cancel()
                return nil
            }
        }
        p.waitUntilExit()
        killer.cancel()
        return p.terminationStatus == 0 ? data : nil
    }
}
