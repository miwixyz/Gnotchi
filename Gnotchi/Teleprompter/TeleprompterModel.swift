import Foundation
import Observation

/// Teleprompter (Michael 01.12.): Text läuft von unten nach oben, Tempo und Schriftgröße per Regler, ⌥⇧Leertaste
/// startet/pausiert, ⌥⇧↑/↓ ändern das Tempo. Reine Logik ohne Fenster, damit die Tests sie prüfen können.
///
/// Die Laufposition wird nicht pro Bild aufaddiert, sondern aus Startwert + Tempo × verstrichene Zeit berechnet
/// (`offset(at:)`). So hängt sie nicht an der Bildrate, und eine Tempoänderung setzt nur den Anker neu.
@MainActor
@Observable
final class TeleprompterModel {
    /// Tempo in Punkten pro Sekunde.
    static let speedRange: ClosedRange<Double> = 10...240
    static let speedStep = 10.0
    static let fontRange: ClosedRange<Double> = 24...120

    enum Key {
        static let text = "teleprompterText"
        static let speed = "teleprompterSpeed"
        static let fontSize = "teleprompterFontSize"
        static let translucent = "teleprompterTranslucent"
        static let tilted = "teleprompterTilted"
        static let textColor = "teleprompterTextColor"
    }

    /// Schriftfarbe als #RRGGBB. Gespeichert als Text; Ungültiges fällt auf das Gelb zurück.
    struct TextColor: Equatable, Sendable {
        let red: Double, green: Double, blue: Double

        /// Gelb des Weltraum-Abspanns (ab Werk).
        static let crawlYellow = TextColor(hex: "#FFE81F")!

        /// Schnellwahl im Fenster: Gelb, Weiß, Hellblau, Grün, Orange, Rosa.
        static let presets: [(name: String, color: TextColor)] = [
            ("Gelb", crawlYellow), ("Weiß", TextColor(hex: "#FFFFFF")!), ("Hellblau", TextColor(hex: "#7FD4FF")!),
            ("Grün", TextColor(hex: "#7CFC9A")!), ("Orange", TextColor(hex: "#FFA640")!), ("Rosa", TextColor(hex: "#FF8FD0")!),
        ]

        init(red: Double, green: Double, blue: Double) {
            func clamp(_ v: Double) -> Double { v.isFinite ? min(max(v, 0), 1) : 0 }
            self.red = clamp(red); self.green = clamp(green); self.blue = clamp(blue)
        }

        init?(hex: String) {
            var s = hex.trimmingCharacters(in: .whitespaces)
            if s.hasPrefix("#") { s.removeFirst() }
            guard s.count == 6, s.allSatisfy(\.isHexDigit), let v = UInt32(s, radix: 16) else { return nil }
            self.init(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255,
                      blue: Double(v & 0xFF) / 255)
        }

        var hex: String {
            String(format: "#%02X%02X%02X", Int((red * 255).rounded()), Int((green * 255).rounded()),
                   Int((blue * 255).rounded()))
        }
    }

    @ObservationIgnored private let defaults: UserDefaults

    var text: String { didSet { defaults.set(text, forKey: Key.text) } }
    var fontSize: Double { didSet { defaults.set(fontSize, forKey: Key.fontSize) } }
    /// Fenster halb durchsichtig: Hintergrund durchscheinend, Schrift bleibt voll deckend.
    var translucent: Bool { didSet { defaults.set(translucent, forKey: Key.translucent) } }
    /// Weltraum-Look: Text kippt nach hinten weg. Aus = flach wie ein klassischer Teleprompter.
    var tilted: Bool { didSet { defaults.set(tilted, forKey: Key.tilted) } }
    var textColor: TextColor { didSet { defaults.set(textColor.hex, forKey: Key.textColor) } }
    private(set) var speed: Double

    private(set) var isRunning = false
    /// Wie weit der Text an der Lese-Linie vorbeigelaufen ist (Punkte), Stand beim letzten Anker.
    private var baseOffset: Double = 0
    private var anchor: Date?
    /// Höhe des gesetzten Textes; meldet die Ansicht. Ist der Text ganz durch, hält der Lauf an.
    var contentHeight: Double = 0

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        text = defaults.string(forKey: Key.text) ?? ""
        speed = Self.clampSpeed(defaults.object(forKey: Key.speed) as? Double ?? 60)
        fontSize = min(max(defaults.object(forKey: Key.fontSize) as? Double ?? 56, Self.fontRange.lowerBound),
                       Self.fontRange.upperBound)
        translucent = defaults.object(forKey: Key.translucent) as? Bool ?? false
        tilted = defaults.object(forKey: Key.tilted) as? Bool ?? true
        textColor = (defaults.string(forKey: Key.textColor)).flatMap(TextColor.init(hex:)) ?? .crawlYellow
    }

    var hasText: Bool { !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    func offset(at now: Date) -> Double {
        var value = baseOffset
        if isRunning, let anchor { value += speed * max(0, now.timeIntervalSince(anchor)) }
        return contentHeight > 0 ? min(value, contentHeight) : value
    }

    func isAtEnd(at now: Date) -> Bool { contentHeight > 0 && offset(at: now) >= contentHeight }

    func toggle(now: Date = Date()) {
        if isRunning { pause(now: now) } else { start(now: now) }
    }

    func start(now: Date = Date()) {
        guard !isRunning, hasText else { return }
        if isAtEnd(at: now) { baseOffset = 0 }   // Am Ende: Start beginnt von vorn
        anchor = now
        isRunning = true
    }

    func pause(now: Date = Date()) {
        guard isRunning else { return }
        baseOffset = offset(at: now)
        anchor = nil
        isRunning = false
    }

    func rewind(now: Date = Date()) {
        baseOffset = 0
        if isRunning { anchor = now }
    }

    func setSpeed(_ value: Double, now: Date = Date()) {
        if isRunning { baseOffset = offset(at: now); anchor = now }
        speed = Self.clampSpeed(value)
        defaults.set(speed, forKey: Key.speed)
    }

    func faster(now: Date = Date()) { setSpeed(speed + Self.speedStep, now: now) }
    func slower(now: Date = Date()) { setSpeed(speed - Self.speedStep, now: now) }

    static func clampSpeed(_ value: Double) -> Double {
        min(max(value, speedRange.lowerBound), speedRange.upperBound)
    }
}
