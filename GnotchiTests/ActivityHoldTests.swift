import XCTest

/// Aktivität festhalten und Timer daneben (21.12., specs/2026-12-21-gnotchi-aktivitaet-waehlen-kombinieren.md).
@MainActor
final class ActivityHoldTests: XCTestCase {

    private let musicTimer: [LiveActivity] = [.timer, .media]

    // MARK: Festhalten

    func testHeldWinsWhileRunning() {
        XCTAssertEqual(ActivityModel.resolve(cursor: .timer, items: musicTimer, enabled: true, held: .media), .media)
    }

    func testHeldGoneFallsBackToRule() {
        XCTAssertEqual(ActivityModel.resolve(cursor: .timer, items: [.timer], enabled: true, held: .media), .timer)
        XCTAssertEqual(ActivityModel.resolve(cursor: .media, items: musicTimer, enabled: false, held: nil), .timer)
    }

    func testModelHoldsAndPrunes() {
        let m = ActivityModel(media: NowPlayingModel())
        m.startTimer(minutes: 5)
        m.applyHold(.hold(.timer))
        XCTAssertEqual(m.heldActivity, .timer)
        XCTAssertEqual(m.currentActivity, .timer)
        m.applyHold(.release)
        XCTAssertNil(m.heldActivity)
        m.applyHold(.hold(.timer))
        m.stopTimer()
        m.pruneHold()
        XCTAssertNil(m.heldActivity, "Festhalten endet mit der Aktivität")
    }

    // MARK: Kombinieren

    func testChoiceCombinesTimerWithMusic() {
        let r = ActivityModel.combined(items: musicTimer, choice: true, autoMedia: false, held: nil)
        XCTAssertEqual(r.items, [.media])
        XCTAssertTrue(r.sideTimer)
    }

    func testAutoOnlyWithMusic() {
        XCTAssertTrue(ActivityModel.combined(items: musicTimer, choice: nil, autoMedia: true, held: nil).sideTimer)
        let claude = ActivityModel.combined(items: [.timer, .claude], choice: nil, autoMedia: true, held: nil)
        XCTAssertFalse(claude.sideTimer, "Automatik nur bei Musik")
        XCTAssertEqual(claude.items, [.timer, .claude])
        XCTAssertTrue(ActivityModel.combined(items: [.timer, .claude], choice: true, autoMedia: false, held: nil).sideTimer)
    }

    func testChoiceOffBeatsAuto() {
        XCTAssertFalse(ActivityModel.combined(items: musicTimer, choice: false, autoMedia: true, held: nil).sideTimer)
    }

    func testNoPartnerNoCombine() {
        let r = ActivityModel.combined(items: [.timer, .headphones], choice: true, autoMedia: true, held: nil)
        XCTAssertFalse(r.sideTimer)
        XCTAssertEqual(r.items, [.timer, .headphones])
    }

    func testHeldTimerStandsAlone() {
        let r = ActivityModel.combined(items: musicTimer, choice: true, autoMedia: true, held: .timer)
        XCTAssertFalse(r.sideTimer)
        XCTAssertEqual(ActivityModel.resolve(cursor: nil, items: r.items, enabled: true, held: .timer), .timer)
    }

    func testCombinedRotationNeverShowsTimerAlone() {
        let r = ActivityModel.combined(items: [.timer, .media, .headphones], choice: true, autoMedia: false, held: nil)
        var cursor: LiveActivity?
        for _ in 0..<4 {
            cursor = ActivityModel.advance(cursor: cursor, items: r.items, paused: false, enabled: true)
            XCTAssertNotEqual(cursor, .timer)
        }
    }

    func testSideTimerOnlyBesideMusicOrClaude() {
        XCTAssertTrue(ActivityModel.takesSideTimer(.media))
        XCTAssertTrue(ActivityModel.takesSideTimer(.claude))
        XCTAssertFalse(ActivityModel.takesSideTimer(.headphones))
        XCTAssertFalse(ActivityModel.takesSideTimer(nil))
    }

    func testModelSideTimerEndsWithTimer() {
        let m = ActivityModel(media: NowPlayingModel())
        m.startTimer(minutes: 5)
        m.applyHold(.combineTimer(true))
        XCTAssertEqual(m.timerCombineChoice, true)
        m.stopTimer()
        m.pruneHold()
        XCTAssertNil(m.timerCombineChoice)
        XCTAssertFalse(m.showsSideTimer)
    }

    // MARK: Menü

    func testMenuNeedsTwoActivities() {
        XCTAssertEqual(ActivityModel.holdMenu(items: [.media], held: nil, sideTimer: false), [])
    }

    func testMenuEntries() {
        let entries = ActivityModel.holdMenu(items: musicTimer, held: .media, sideTimer: false)
        XCTAssertEqual(entries.map(\.title), ["Nur Timer zeigen", "Nur Musik zeigen", "Timer daneben zeigen",
                                              "Wieder abwechseln"])
        XCTAssertEqual(entries.filter(\.checked).map(\.title), ["Nur Musik zeigen"])
        XCTAssertEqual(entries[2].action, .combineTimer(true))
    }

    func testMenuCombineChecked() {
        let entries = ActivityModel.holdMenu(items: musicTimer, held: nil, sideTimer: true)
        let combine = entries.first { $0.title == "Timer daneben zeigen" }
        XCTAssertEqual(combine?.checked, true)
        XCTAssertEqual(combine?.action, .combineTimer(false))
        XCTAssertFalse(entries.contains { $0.action == .release })
    }

    func testMenuHeldTimerHasNoCombine() {
        let entries = ActivityModel.holdMenu(items: musicTimer, held: .timer, sideTimer: false)
        XCTAssertFalse(entries.contains { $0.title == "Timer daneben zeigen" })
    }

    func testMenuTitlesAreFixedTexts() {
        XCTAssertEqual(ActivityModel.holdTitle(.update(.kalli)), "Update Kalli")
        XCTAssertEqual(ActivityModel.holdTitle(.claude), "Claude Code")
    }
}
