import XCTest
@testable import Gnotchi

/// Downloads aus loadwlr (G72): Schema prüfen, Aufträge einordnen, Zeile bilden.
final class LoadwlrLinkTests: XCTestCase {

    private let now = Date(timeIntervalSince1970: 1_000_000)
    private func info(_ id: String = UUID().uuidString, _ fraction: Any = 0.5, _ state: Any = "running") -> [AnyHashable: Any] {
        ["auftrag": id, "anteil": fraction, "zustand": state]
    }
    private func job(_ fraction: Double = 0.5, _ state: LoadwlrLink.State = .running, at: Date? = nil) -> LoadwlrLink.Job {
        LoadwlrLink.Job(id: UUID(), fraction: fraction, state: state, at: at ?? now)
    }

    // MARK: parse

    func testValidMessageParses() {
        let id = UUID()
        let j = LoadwlrLink.parse(info(id.uuidString, 0.42, "running"), now: now)
        XCTAssertEqual(j, LoadwlrLink.Job(id: id, fraction: 0.42, state: .running, at: now))
    }

    func testRejectsBadID() {
        XCTAssertNil(LoadwlrLink.parse(info("kein-auftrag"), now: now))
        XCTAssertNil(LoadwlrLink.parse(info(UUID().uuidString.replacingOccurrences(of: "-", with: "")), now: now))
    }

    func testRejectsBadFraction() {
        for bad: Any in [Double.nan, Double.infinity, -0.1, 1.01, "0.5", true] {
            XCTAssertNil(LoadwlrLink.parse(info(UUID().uuidString, bad), now: now), "\(bad)")
        }
        XCTAssertNotNil(LoadwlrLink.parse(info(UUID().uuidString, 0), now: now))
        XCTAssertNotNil(LoadwlrLink.parse(info(UUID().uuidString, 1), now: now))
    }

    func testRejectsUnknownState() {
        XCTAssertNil(LoadwlrLink.parse(info(UUID().uuidString, 0.5, "paused"), now: now))
        XCTAssertNil(LoadwlrLink.parse(info(UUID().uuidString, 0.5, 3), now: now))
        XCTAssertNil(LoadwlrLink.parse(nil, now: now))
    }

    // MARK: merged

    func testMergeReplacesSameJob() {
        let a = job(0.2)
        var b = a
        b.fraction = 0.6
        XCTAssertEqual(LoadwlrLink.merged([a], b), [b])
    }

    func testCancelledDisappears() {
        let a = job(0.2)
        var c = a
        c.state = .cancelled
        XCTAssertEqual(LoadwlrLink.merged([a], c), [])
    }

    func testOldestDropsAfterTwenty() {
        let list = (0..<20).map { _ in job() }
        let extra = job()
        let merged = LoadwlrLink.merged(list, extra)
        XCTAssertEqual(merged.count, 20)
        XCTAssertFalse(merged.contains(list[0]))
        XCTAssertEqual(merged.last, extra)
    }

    // MARK: summary

    func testSingleRunning() {
        XCTAssertEqual(LoadwlrLink.summary([job(0.37)], now: now), .running(count: 1, fraction: 0.37))
        XCTAssertEqual(LoadwlrLink.texts(.running(count: 1, fraction: 0.37)).title, "loadwlr")
        XCTAssertEqual(LoadwlrLink.texts(.running(count: 1, fraction: 0.379)).value, "37 %")
    }

    func testSeveralShowCountAndSmallestFraction() {
        let s = LoadwlrLink.summary([job(0.9), job(0.1, .queued), job(0.5)], now: now)
        XCTAssertEqual(s, .running(count: 3, fraction: 0.1))
        XCTAssertEqual(LoadwlrLink.texts(s!).title, "3 Downloads")
    }

    func testStaleAfterSixtySeconds() {
        let old = job(0.4, at: now.addingTimeInterval(-61))
        XCTAssertEqual(LoadwlrLink.summary([old], now: now), .stale)
        XCTAssertEqual(LoadwlrLink.summary([job(0.4, at: now.addingTimeInterval(-59))], now: now),
                       .running(count: 1, fraction: 0.4))
        // Wartende Aufträge melden nichts, sie hängen nicht.
        XCTAssertEqual(LoadwlrLink.summary([job(0, .queued, at: now.addingTimeInterval(-600))], now: now),
                       .running(count: 1, fraction: 0))
    }

    func testFailedBeatsDoneRunningBeatsFailed() {
        XCTAssertEqual(LoadwlrLink.summary([job(1, .done), job(0.3, .failed)], now: now), .failed(count: 1))
        XCTAssertEqual(LoadwlrLink.summary([job(0.3, .failed), job(0.5)], now: now), .running(count: 1, fraction: 0.5))
        XCTAssertEqual(LoadwlrLink.summary([job(1, .done)], now: now), .done)
        XCTAssertNil(LoadwlrLink.summary([], now: now))
    }

    // MARK: Betrieb

    @MainActor func testDoneVanishesFailedStays() async throws {
        let defaults = UserDefaults(suiteName: "LoadwlrLinkTests-\(UUID())")!
        let activity = ActivityModel(media: NowPlayingModel())
        let link = LoadwlrLink(activity: activity, defaults: defaults, allowStart: false)
        let a = job(0.2, at: Date())   // Betrieb rechnet mit der echten Uhr
        link.receive(a)
        XCTAssertEqual(activity.downloadSummary, .running(count: 1, fraction: 0.2))
        var failed = job(0.5, at: Date())
        failed.state = .failed
        link.receive(failed)
        var done = a
        done.state = .done
        done.fraction = 1
        link.receive(done)
        XCTAssertEqual(activity.downloadSummary, .failed(count: 1))
        XCTAssertEqual(activity.downloadFinished, 1)
        link.clear()
        XCTAssertNil(activity.downloadSummary)
    }

    @MainActor func testOffByDefault() {
        let defaults = UserDefaults(suiteName: "LoadwlrLinkTests-\(UUID())")!
        let activity = ActivityModel(media: NowPlayingModel())
        let link = LoadwlrLink(activity: activity, defaults: defaults, allowStart: false)
        XCTAssertFalse(link.enabled)
        XCTAssertFalse(activity.downloadsAvailable)
    }

    @MainActor func testBigIslandShowsDownload() {
        let a = ActivityModel(media: NowPlayingModel())
        a.setDownloads(.running(count: 1, fraction: 0.4), finished: 0)
        XCTAssertEqual(a.rotationItems, [.download])
        XCTAssertEqual(a.bigContent, .download)
    }

    @MainActor func testDoneTwiceCountsOnce() {
        let defaults = UserDefaults(suiteName: "LoadwlrLinkTests-\(UUID())")!
        let activity = ActivityModel(media: NowPlayingModel())
        let link = LoadwlrLink(activity: activity, defaults: defaults, allowStart: false)
        var done = job(1, .done, at: Date())
        link.receive(done)
        done.at = Date()
        link.receive(done)
        XCTAssertEqual(link.finishedCount, 1)
        link.clear()
    }
}
