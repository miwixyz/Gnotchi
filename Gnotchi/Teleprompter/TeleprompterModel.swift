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
    }

    @ObservationIgnored private let defaults: UserDefaults

    var text: String { didSet { defaults.set(text, forKey: Key.text) } }
    var fontSize: Double { didSet { defaults.set(fontSize, forKey: Key.fontSize) } }
    /// Fenster halb durchsichtig: Hintergrund durchscheinend, Schrift bleibt voll deckend.
    var translucent: Bool { didSet { defaults.set(translucent, forKey: Key.translucent) } }
    /// Weltraum-Look: Text kippt nach hinten weg. Aus = flach wie ein klassischer Teleprompter.
    var tilted: Bool { didSet { defaults.set(tilted, forKey: Key.tilted) } }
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
