import XCTest

/// Teleprompter (01.12.): Laufposition aus Anker + Tempo, Tempo-Grenzen, Halt am Ende, Speichern.
@MainActor
final class TeleprompterModelTests: XCTestCase {
    private var suite: String!
    private var defaults: UserDefaults!

    override func setUp() {
        suite = "dev.mwlr.gnotchi.tests.teleprompter.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
    }

    private func model(text: String = "Hallo Welt") -> TeleprompterModel {
        let m = TeleprompterModel(defaults: defaults)
        m.text = text
        m.setSpeed(50)
        return m
    }

    func testRunsWithSpeedAndHoldsOnPause() {
        let m = model()
        let t0 = Date(timeIntervalSince1970: 1000)
        m.start(now: t0)
        XCTAssertEqual(m.offset(at: t0.addingTimeInterval(2)), 100, accuracy: 0.001)
        m.pause(now: t0.addingTimeInterval(2))
        XCTAssertEqual(m.offset(at: t0.addingTimeInterval(60)), 100, accuracy: 0.001)
    }

    func testSpeedChangeWhileRunningKeepsPosition() {
        let m = model()
        let t0 = Date(timeIntervalSince1970: 1000)
        m.start(now: t0)
        m.setSpeed(100, now: t0.addingTimeInterval(1))   // 50 bis hier
        XCTAssertEqual(m.offset(at: t0.addingTimeInterval(1)), 50, accuracy: 0.001)
        XCTAssertEqual(m.offset(at: t0.addingTimeInterval(2)), 150, accuracy: 0.001)
    }

    func testFasterSlowerStepAndClamp() {
        let m = model()
        m.faster()
        XCTAssertEqual(m.speed, 60)
        m.setSpeed(10_000)
        XCTAssertEqual(m.speed, TeleprompterModel.speedRange.upperBound)
        m.setSpeed(0)
        m.slower()
        XCTAssertEqual(m.speed, TeleprompterModel.speedRange.lowerBound)
    }

    func testStopsAtEndAndRestartsFromTop() {
        let m = model()
        m.contentHeight = 80
        let t0 = Date(timeIntervalSince1970: 1000)
        m.start(now: t0)
        XCTAssertEqual(m.offset(at: t0.addingTimeInterval(10)), 80)   // nicht über das Ende hinaus
        XCTAssertTrue(m.isAtEnd(at: t0.addingTimeInterval(10)))
        m.pause(now: t0.addingTimeInterval(10))
        m.start(now: t0.addingTimeInterval(11))
        XCTAssertEqual(m.offset(at: t0.addingTimeInterval(11)), 0)
    }

    func testNoStartWithoutText() {
        let m = model(text: "  \n ")
        m.toggle()
        XCTAssertFalse(m.isRunning)
    }

    func testRewindWhileRunning() {
        let m = model()
        let t0 = Date(timeIntervalSince1970: 1000)
        m.start(now: t0)
        m.rewind(now: t0.addingTimeInterval(5))
        XCTAssertEqual(m.offset(at: t0.addingTimeInterval(6)), 50, accuracy: 0.001)
    }

    func testSettingsSurviveRestart() {
        let m = model(text: "Mein Text")
        m.setSpeed(120)
        m.fontSize = 80
        m.translucent = true
        m.tilted = false
        let again = TeleprompterModel(defaults: defaults)
        XCTAssertEqual(again.text, "Mein Text")
        XCTAssertEqual(again.speed, 120)
        XCTAssertEqual(again.fontSize, 80)
        XCTAssertTrue(again.translucent)
        XCTAssertFalse(again.tilted)
    }
}
