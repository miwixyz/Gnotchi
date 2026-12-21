import Foundation
import IOKit
import IOKit.hid

/// Akku von Logitech-Geräten am Logi-Bolt-Empfänger über HID++ 2.0 (G73, specs/2026-12-21-gnotchi-zubehoer-akku.md).
/// Gemessen 21.12. am Mac mini: Der Empfänger antwortet auf der Herstellerseite `0xFF00` ohne Eingabeüberwachung, Logi
/// Options+ läuft daneben ungestört. Gesendet werden ausschließlich feste Lesebefehle (Funktion suchen, Akku, Name, Art),
/// gelesen werden nur die Antworten darauf, nie Eingaben. Jede Anfrage hat eine Zeitgrenze, das Gerät wird immer geschlossen.
enum LogiHIDPP {

    /// Art des Geräts laut HID++ (Funktion 0x0005, Teil 2); bestimmt nur das Symbol.
    enum Kind: Equatable, Sendable {
        case keyboard, mouse, trackpad, other

        nonisolated init(code: UInt8) {
            switch code {
            case 0, 2: self = .keyboard        // Tastatur, Ziffernblock
            case 3, 5: self = .mouse           // Maus, Trackball
            case 4: self = .trackpad
            default: self = .other
            }
        }
    }

    /// Ein Gerät an einem Platz des Empfängers. `percent == nil`: antwortet, meldet aber keinen Akku.
    struct Device: Equatable, Sendable {
        /// Fester Schlüssel aus Empfänger und Platz, nie der Name.
        let key: String
        let name: String
        let kind: Kind
        let percent: Int?
        let charging: Bool
    }

    /// Antwort auf eine Anfrage.
    enum Reply: Equatable, Sendable {
        /// Passende Antwort, Nutzdaten ab Byte 4.
        case ok([UInt8])
        /// HID++-Fehler (leerer Platz, Gerät schläft, Funktion fehlt).
        case error
        /// Gehört zu einer anderen Anfrage (z. B. von Logi Options+): weiter warten.
        case other
    }

    nonisolated static let vendorID = 0x046d
    nonisolated static let usagePage = 0xFF00
    nonisolated static let reportID: UInt8 = 0x11
    nonisolated static let reportLength = 20
    /// Eigene Kennung in jeder Anfrage, damit Antworten an Options+ nicht als unsere gelten.
    nonisolated static let softwareID: UInt8 = 0x0A
    nonisolated static let slots: ClosedRange<UInt8> = 1...6
    nonisolated static let requestTimeout: TimeInterval = 1.0
    /// Gesamtgrenze je Lesung über alle Empfänger und Plätze.
    nonisolated static let totalTimeout: TimeInterval = 10
    nonisolated static let maxNameLength = 32

    enum Feature {
        nonisolated static let root: UInt16 = 0x0000
        nonisolated static let name: UInt16 = 0x0005
        nonisolated static let batteryStatus: UInt16 = 0x1000
        nonisolated static let unifiedBattery: UInt16 = 0x1004
    }

    // MARK: Reine Teile (getestet)

    /// Lange HID++-Nachricht: `[0x11, Platz, Funktionsindex, (Teil << 4) | Kennung, Parameter …]`, 20 Byte.
    nonisolated static func message(slot: UInt8, index: UInt8, function: UInt8, params: [UInt8] = []) -> [UInt8] {
        var msg = [UInt8](repeating: 0, count: reportLength)
        msg[0] = reportID
        msg[1] = slot
        msg[2] = index
        msg[3] = (function << 4) | softwareID
        for (i, p) in params.prefix(reportLength - 4).enumerated() { msg[4 + i] = p }
        return msg
    }

    /// Ordnet einen eingehenden Bericht der Anfrage zu. Fehler kommen als `[0x11, Platz, 0xFF, Index, Teil, Code]`
    /// (HID++ 2.0) bzw. `[0x10/0x11, Platz, 0x8F, …]` (HID++ 1.0, leerer Platz).
    nonisolated static func classify(_ report: [UInt8], request: [UInt8]) -> Reply {
        guard report.count >= 4, request.count >= 4, report[1] == request[1] else { return .other }
        if report[2] == 0x8F || report[2] == 0xFF {
            // Fehler nennt Index und Teil|Kennung der Anfrage: nur unsere zählt, nicht die von Options+.
            return report.count >= 5 && report[3] == request[2] && report[4] == request[3] ? .error : .other
        }
        guard report[0] == reportID, report[2] == request[2], report[3] == request[3] else { return .other }
        return .ok(Array(report.dropFirst(4)))
    }

    /// Antwort der Wurzel (Funktion suchen): Index in Byte 0, 0 = gibt es nicht.
    nonisolated static func featureIndex(_ payload: [UInt8]) -> UInt8? {
        guard let index = payload.first, index != 0 else { return nil }
        return index
    }

    /// Unified Battery (0x1004), Teil 1: Prozent, Stufe, Ladezustand. Prozent 0 bei nicht kritischer Stufe heißt
    /// „kann keine Prozent“ → nil statt einer falschen Warnung bei 0 %.
    nonisolated static func unifiedBattery(_ payload: [UInt8]) -> (percent: Int, charging: Bool)? {
        guard payload.count >= 3 else { return nil }
        let percent = Int(payload[0]), level = payload[1], status = payload[2]
        guard (0...100).contains(percent), percent > 0 || level & 0x01 != 0 else { return nil }
        return (percent, status == 1 || status == 2)
    }

    /// Battery Status (0x1000), Teil 0: Prozent, nächste Stufe, Ladezustand (1…3 = lädt bzw. voll am Kabel).
    nonisolated static func batteryStatus(_ payload: [UInt8]) -> (percent: Int, charging: Bool)? {
        guard payload.count >= 3, (1...100).contains(Int(payload[0])) else { return nil }
        return (Int(payload[0]), (1...3).contains(payload[2]))
    }

    /// Gerätename aus den Bytes des Geräts: nur druckbare Zeichen, gekürzt, nie leer.
    nonisolated static func name(_ bytes: [UInt8], fallback: String) -> String {
        guard let text = String(bytes: bytes.prefix { $0 != 0 }, encoding: .utf8) else { return fallback }
        let clean = String(text.unicodeScalars.filter { !CharacterSet.controlCharacters.contains($0) && $0 != "\u{FFFD}" })
            .trimmingCharacters(in: .whitespaces)
        return clean.isEmpty ? fallback : String(clean.prefix(maxNameLength))
    }

    // MARK: Gerät

    /// Liest alle Empfänger und Plätze. Blockierend (eigene Run-Loop des aufrufenden Threads), nur im Hintergrund.
    /// `nil`: kein Empfänger gefunden oder nicht zu öffnen.
    nonisolated static func readAll() -> [Device]? {
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        let match: [String: Any] = [kIOHIDVendorIDKey: vendorID, kIOHIDPrimaryUsagePageKey: usagePage]
        IOHIDManagerSetDeviceMatching(manager, match as CFDictionary)
        guard IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess else { return nil }
        defer { IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone)) }
        let all = (IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice>) ?? []
        // Nur Schnittstellen mit langen Berichten (Bolt: 20 Byte); feste Reihenfolge für stabile Schlüssel.
        let receivers = all.filter { (property($0, kIOHIDMaxOutputReportSizeKey) as? Int ?? 0) >= reportLength }
            .sorted { (property($0, kIOHIDLocationIDKey) as? Int ?? 0) < (property($1, kIOHIDLocationIDKey) as? Int ?? 0) }
        guard !receivers.isEmpty else { return nil }
        let deadline = Date().addingTimeInterval(totalTimeout)
        var devices: [Device] = []
        var opened = false
        for receiver in receivers {
            guard let link = Link(receiver) else { continue }
            opened = true
            let location = property(receiver, kIOHIDLocationIDKey) as? Int ?? 0
            for slot in slots where Date() < deadline {
                if let d = link.device(slot: slot, key: String(format: "bolt-%08x-%d", location, slot)) { devices.append(d) }
            }
            link.close()
        }
        return opened ? devices : nil
    }

    nonisolated static func property(_ device: IOHIDDevice, _ key: String) -> Any? {
        IOHIDDeviceGetProperty(device, key as CFString)
    }
}

/// Offene Verbindung zu einem Empfänger. Lebt nur während einer Lesung auf einem Hintergrund-Thread.
private final class Link {
    private let device: IOHIDDevice
    private let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: 64)
    private let runLoop: CFRunLoop = CFRunLoopGetCurrent()
    fileprivate var lastReport: [UInt8] = []

    init?(_ device: IOHIDDevice) {
        self.device = device
        guard IOHIDDeviceOpen(device, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess else {
            buffer.deallocate()
            return nil
        }
        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDDeviceRegisterInputReportCallback(device, buffer, 64, { context, _, _, _, reportID, report, length in
            guard let context else { return }
            let link = Unmanaged<Link>.fromOpaque(context).takeUnretainedValue()
            let bytes = Array(UnsafeBufferPointer(start: report, count: min(length, 64)))
            // Mit Berichtsnummer liefert macOS sie als erstes Byte mit; sonst voranstellen.
            link.lastReport = reportID != 0 && bytes.first == UInt8(reportID) ? bytes : [UInt8(reportID)] + bytes
        }, context)
        IOHIDDeviceScheduleWithRunLoop(device, runLoop, CFRunLoopMode.defaultMode.rawValue)
    }

    func close() {
        IOHIDDeviceRegisterInputReportCallback(device, buffer, 64, nil, nil)
        IOHIDDeviceUnscheduleFromRunLoop(device, runLoop, CFRunLoopMode.defaultMode.rawValue)
        IOHIDDeviceClose(device, IOOptionBits(kIOHIDOptionsTypeNone))
        buffer.deallocate()
    }

    /// Eine feste Anfrage senden und auf die passende Antwort warten (höchstens `requestTimeout`).
    func request(_ slot: UInt8, index: UInt8, function: UInt8, params: [UInt8] = []) -> [UInt8]? {
        let msg = LogiHIDPP.message(slot: slot, index: index, function: function, params: params)
        lastReport = []
        guard IOHIDDeviceSetReport(device, kIOHIDReportTypeOutput, CFIndex(LogiHIDPP.reportID), msg, msg.count)
                == kIOReturnSuccess else { return nil }
        let end = Date().addingTimeInterval(LogiHIDPP.requestTimeout)
        while Date() < end {
            CFRunLoopRunInMode(.defaultMode, 0.05, true)
            switch LogiHIDPP.classify(lastReport, request: msg) {
            case .ok(let payload): return payload
            case .error: return nil
            case .other: continue
            }
        }
        return nil
    }

    /// Index einer Funktion über die Wurzel (Index 0, Teil 0).
    func index(_ slot: UInt8, _ feature: UInt16) -> UInt8? {
        request(slot, index: 0, function: 0, params: [UInt8(feature >> 8), UInt8(feature & 0xFF)])
            .flatMap(LogiHIDPP.featureIndex)
    }

    /// Ein Platz: nil = leer oder antwortet nicht.
    func device(slot: UInt8, key: String) -> LogiHIDPP.Device? {
        let unified = index(slot, LogiHIDPP.Feature.unifiedBattery)
        let status = unified == nil ? index(slot, LogiHIDPP.Feature.batteryStatus) : nil
        let nameIndex = index(slot, LogiHIDPP.Feature.name)
        guard unified != nil || status != nil || nameIndex != nil else { return nil }
        var battery: (percent: Int, charging: Bool)?
        if let unified { battery = request(slot, index: unified, function: 1).flatMap(LogiHIDPP.unifiedBattery) }
        if let status { battery = request(slot, index: status, function: 0).flatMap(LogiHIDPP.batteryStatus) }
        let (name, kind) = nameIndex.map { nameAndKind(slot, $0) } ?? ("Gerät \(slot)", .other)
        return LogiHIDPP.Device(key: key, name: name, kind: kind, percent: battery?.percent, charging: battery?.charging ?? false)
    }

    /// Name (Teil 0 Länge, Teil 1 Stücke ab Stelle) und Art (Teil 2).
    private func nameAndKind(_ slot: UInt8, _ index: UInt8) -> (String, LogiHIDPP.Kind) {
        let fallback = "Gerät \(slot)"
        let kind = request(slot, index: index, function: 2)?.first.map(LogiHIDPP.Kind.init(code:)) ?? .other
        guard let length = request(slot, index: index, function: 0)?.first.map(Int.init), length > 0 else { return (fallback, kind) }
        let wanted = min(length, LogiHIDPP.maxNameLength)
        var bytes: [UInt8] = []
        while bytes.count < wanted, let part = request(slot, index: index, function: 1, params: [UInt8(bytes.count)]), !part.isEmpty {
            bytes += part.prefix(wanted - bytes.count)
        }
        return (LogiHIDPP.name(bytes, fallback: fallback), kind)
    }
}
