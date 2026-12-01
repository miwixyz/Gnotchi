import XCTest

/// Stream Deck „Gnotchi-Funktion“ (0.55): Befehl prüfen und ausführen. Hält außerdem die Dauerregel vom 01.12. fest: Jede
/// Insel-Taste gibt es auch am Stream Deck (Liste, Einstellungsseite, Tastenbild).
@MainActor
final class DeckFeatureTests: XCTestCase {

    private static let pluginDir = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("GnotchiDeck/dev.mwlr.gnotchi.deck.sdPlugin")

    private func parse(_ obj: [String: Any]) -> DeckWire.Command? {
        (try? JSONSerialization.data(withJSONObject: obj)).flatMap(DeckWire.parse)
    }

    func testEveryIslandButtonIsOnTheDeck() throws {
        let ring = Set(RingButton.allCases.filter { $0 != .pin }.map(\.rawValue))
        XCTAssertEqual(Set(DeckWire.features.map(\.id)), ring, "neue Insel-Taste auch in DeckWire.features eintragen")
        let html = try String(contentsOf: Self.pluginDir.appendingPathComponent("pi/index.html"), encoding: .utf8)
        for f in DeckWire.features {
            XCTAssertTrue(html.contains("<option value=\"\(f.id)\">\(f.name)</option>"), "Einstellungsseite: \(f.id) fehlt")
            for suffix in ["", "@2x"] {
                let img = Self.pluginDir.appendingPathComponent("imgs/key-f-\(f.id)\(suffix).png")
                XCTAssertTrue(FileManager.default.fileExists(atPath: img.path), "Tastenbild fehlt: \(img.lastPathComponent)")
            }
        }
    }

    func testFeatureCommandRoundTripAndLimits() {
        for c in [DeckWire.Command.feature(id: "timer", act: .open), .feature(id: "teleprompter", act: .faster)] {
            XCTAssertEqual(parse(DeckWire.encode(c)), c)
        }
        XCTAssertNil(parse(["v": 1, "cmd": "feature", "feature": "timer", "act": "faster"]), "Tempo nur beim Teleprompter")
        XCTAssertNil(parse(["v": 1, "cmd": "feature", "feature": "pin", "act": "open"]), "Anheften ist keine Deck-Funktion")
        XCTAssertNil(parse(["v": 1, "cmd": "feature", "feature": "rm -rf", "act": "open"]))
        XCTAssertNil(parse(["v": 1, "cmd": "feature", "feature": "timer"]), "ohne Befehl")
        XCTAssertNil(parse(["v": 1, "cmd": "feature", "feature": "timer", "act": "delete"]))
        XCTAssertNil(parse(["v": 2, "cmd": "feature", "feature": "timer", "act": "open"]), "falsche Version")
    }

    func testRunDeckFeatureOpensOnlyAvailableButtons() {
        let activity = ActivityModel(media: NowPlayingModel())
        var opened: [RingButton] = []
        var told: [DeckWire.FeatureAct] = []
        activity.openFeature = { opened.append($0) }
        activity.runDeckFeature("timer", .open)
        activity.runDeckFeature("weather", .open)   // ohne Vorhersage nicht verfügbar
        activity.runDeckFeature("settings", .open)
        activity.runDeckFeature("teleprompter", .toggle)   // Teleprompter aus: niemand nimmt den Befehl an
        activity.teleprompterCommand = { told.append($0) }
        activity.runDeckFeature("teleprompter", .faster)
        XCTAssertEqual(opened, [.timer, .settings])
        XCTAssertEqual(told, [.faster])
    }
}
