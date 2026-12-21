import XCTest
@testable import Gnotchi

/// Zubehör-Akku (G73): Schwellen und Episoden, HID++-Antworten, Übersicht, Hinweis „bleibt stehen“.
@MainActor
final class AccessoryBatteryTests: XCTestCase {

    private typealias Acc = AccessoryBattery
    private func r(_ percent: Int?, key: String = "bolt-1-6", name: String = "MX Master 4",
                   charging: Bool = false) -> Acc.Reading {
        Acc.Reading(key: key, name: name, kind: .mouse, percent: percent, charging: charging)
    }

    /// Mehrere Lesungen nacheinander; gibt die Prozente der Warnungen je Lesung zurück.
    private func run(_ values: [Int?], start: [String: Acc.Episode] = [:]) -> [[Int]] {
        var ep = start
        return values.map { v in
            let (alerts, next) = Acc.alerts(previous: ep, readings: [r(v)])
            ep = next
            return alerts.map(\.percent)
        }
    }

    // MARK: alerts (Spec „Tests“)

    func testWarnsOnceThenAgainAtCritical() {
        XCTAssertEqual(run([25, 19, 18, 9, 8]), [[], [19], [], [9], []])
    }

    func testCriticalFlag() {
        let (a, _) = Acc.alerts(previous: [:], readings: [r(9)])
        XCTAssertEqual(a.map(\.critical), [true])
        let (b, _) = Acc.alerts(previous: [:], readings: [r(19)])
        XCTAssertEqual(b.map(\.critical), [false])
    }

    func testChargingAbove30Rearms() {
        XCTAssertEqual(run([19, 35, 19]), [[19], [], [19]])
        // 25 % ist nicht „geladen“: keine neue Warnung.
        XCTAssertEqual(run([19, 25, 19]), [[19], [], []])
    }

    func testChargingFlagRearms() {
        var ep: [String: Acc.Episode] = [:]
        ep = Acc.alerts(previous: ep, readings: [r(15)]).1
        ep = Acc.alerts(previous: ep, readings: [r(16, charging: true)]).1
        XCTAssertTrue(ep.isEmpty)
    }

    func testSwitchOnBelowThresholdWarnsOnce() {
        XCTAssertEqual(run([15, 15]), [[15], []])
        // Gleich unter der unteren Schwelle: eine Warnung, nicht zwei.
        XCTAssertEqual(run([5, 5]), [[5], []])
    }

    func testMissingValueKeepsEpisode() {
        XCTAssertEqual(run([19, nil, 18]), [[19], [], []])
    }

    func testThresholdsAreInclusiveAndCustom() {
        XCTAssertEqual(run([21, 20, 10]), [[], [20], [10]])
        let t = Acc.Thresholds(warn: 30, critical: 15)
        XCTAssertEqual(t.rearm, 40)
        let (a, ep) = Acc.alerts(previous: [:], readings: [r(30)], thresholds: t)
        XCTAssertEqual(a.map(\.critical), [false])
        let (b, _) = Acc.alerts(previous: ep, readings: [r(35)], thresholds: t)
        XCTAssertTrue(b.isEmpty, "35 % liegt unter rearm 40: keine neue Episode")
    }

    func testKeyedByKeyNotName() {
        let a = r(19, key: "bolt-1-1", name: "Maus"), b = r(18, key: "bolt-1-2", name: "Maus")
        let (alerts, ep) = Acc.alerts(previous: [:], readings: [a, b])
        XCTAssertEqual(alerts.count, 2)
        XCTAssertEqual(Set(ep.keys), ["bolt-1-1", "bolt-1-2"])
    }

    // MARK: Übersicht

    func testOverviewSortsAndListsDevicesWithoutValue() {
        let list = [r(80, key: "a", name: "MX Keys"), r(nil, key: "b", name: "Presenter"), r(30, key: "c", name: "MX Master 4")]
        XCTAssertEqual(Acc.overview(list), ["MX Master 4 30 %", "MX Keys 80 %", "Presenter meldet keinen Akku"])
    }

    func testOverviewMarksCharging() {
        XCTAssertEqual(Acc.overview([r(40, charging: true)]), ["MX Master 4 40 % ⚡︎"])
    }

    // MARK: HID++

    func testMessageLayout() {
        let m = LogiHIDPP.message(slot: 6, index: 0, function: 0, params: [0x10, 0x04])
        XCTAssertEqual(m.count, 20)
        XCTAssertEqual(Array(m.prefix(6)), [0x11, 6, 0, 0x0A, 0x10, 0x04])
        XCTAssertEqual(LogiHIDPP.message(slot: 1, index: 5, function: 1)[3], 0x1A)
    }

    func testClassify() {
        let req = LogiHIDPP.message(slot: 6, index: 8, function: 1)
        var ok = [UInt8](repeating: 0, count: 20)
        ok[0] = 0x11; ok[1] = 6; ok[2] = 8; ok[3] = 0x1A; ok[4] = 30; ok[5] = 2
        guard case .ok(let payload) = LogiHIDPP.classify(ok, request: req) else { return XCTFail("ok erwartet") }
        XCTAssertEqual(Array(payload.prefix(2)), [30, 2])
        // Andere Kennung (z. B. Options+) und anderer Platz: nicht unsere Antwort.
        var foreign = ok; foreign[3] = 0x11
        XCTAssertEqual(LogiHIDPP.classify(foreign, request: req), .other)
        var otherSlot = ok; otherSlot[1] = 2
        XCTAssertEqual(LogiHIDPP.classify(otherSlot, request: req), .other)
        // Leerer Platz (gemessen: 0x8F) und HID++-2.0-Fehler zu dieser Anfrage.
        XCTAssertEqual(LogiHIDPP.classify([0x10, 6, 0x8F, 0x08, 0x1A, 0x04, 0], request: req), .error)
        XCTAssertEqual(LogiHIDPP.classify([0x11, 6, 0xFF, 0x08, 0x1A, 0x05], request: req), .error)
        XCTAssertEqual(LogiHIDPP.classify([0x11, 6, 0xFF, 0x09, 0x1A, 0x05], request: req), .other)
        XCTAssertEqual(LogiHIDPP.classify([0x10, 6, 0x8F, 0x08, 0x11, 0x04, 0], request: req), .other, "Fehler an Options+")
        XCTAssertEqual(LogiHIDPP.classify([], request: req), .other)
    }

    func testFeatureIndex() {
        XCTAssertEqual(LogiHIDPP.featureIndex([8, 0, 0]), 8)
        XCTAssertNil(LogiHIDPP.featureIndex([0, 0]))
        XCTAssertNil(LogiHIDPP.featureIndex([]))
    }

    func testUnifiedBattery() {
        // Gemessen 21.12.: 30 %, Stufe 0x02 (niedrig), lädt nicht.
        XCTAssertEqual(LogiHIDPP.unifiedBattery([30, 0x02, 0, 0])?.percent, 30)
        XCTAssertEqual(LogiHIDPP.unifiedBattery([30, 0x02, 0, 0])?.charging, false)
        XCTAssertEqual(LogiHIDPP.unifiedBattery([55, 0x04, 1, 1])?.charging, true)
        XCTAssertNil(LogiHIDPP.unifiedBattery([101, 0x08, 0]), "außerhalb 0…100 verworfen")
        XCTAssertNil(LogiHIDPP.unifiedBattery([0, 0x04, 0]), "0 % ohne kritische Stufe = kann keine Prozent")
        XCTAssertEqual(LogiHIDPP.unifiedBattery([0, 0x01, 0])?.percent, 0)
        XCTAssertNil(LogiHIDPP.unifiedBattery([30]))
    }

    func testBatteryStatus() {
        XCTAssertEqual(LogiHIDPP.batteryStatus([50, 20, 0])?.percent, 50)
        XCTAssertEqual(LogiHIDPP.batteryStatus([50, 20, 1])?.charging, true)
        XCTAssertNil(LogiHIDPP.batteryStatus([0, 0, 0]))
        XCTAssertNil(LogiHIDPP.batteryStatus([200, 0, 0]))
    }

    func testNameIsCleaned() {
        XCTAssertEqual(LogiHIDPP.name(Array("MX Master 4".utf8), fallback: "x"), "MX Master 4")
        XCTAssertEqual(LogiHIDPP.name(Array("MX\u{7}Keys\n".utf8) + [0, 65], fallback: "x"), "MXKeys")
        XCTAssertEqual(LogiHIDPP.name([0xFF, 0xFE], fallback: "Gerät 6"), "Gerät 6")
        XCTAssertEqual(LogiHIDPP.name(Array(String(repeating: "a", count: 50).utf8), fallback: "x").count, 32)
    }

    func testKindAndSymbol() {
        XCTAssertEqual(LogiHIDPP.Kind(code: 0), .keyboard)
        XCTAssertEqual(LogiHIDPP.Kind(code: 3), .mouse)
        XCTAssertEqual(LogiHIDPP.Kind(code: 4), .trackpad)
        XCTAssertEqual(LogiHIDPP.Kind(code: 9), .other)
        XCTAssertEqual(Acc.symbol(.mouse), "computermouse")
    }

    // MARK: Hinweis und Taste

    func testStickyNoticeStaysUntilAcknowledged() async throws {
        let a = ActivityModel(media: NowPlayingModel(), noticeDuration: .milliseconds(20))
        a.post(ActivityModel.Notice(symbol: "s", title: "t", subtitle: "u", action: .acknowledge, sticky: true))
        try await Task.sleep(for: .milliseconds(120))
        XCTAssertNotNil(a.notice)
        a.performNoticeAction()
        XCTAssertNil(a.notice)
    }

    func testRingButtonFollowsSwitch() {
        let defaults = UserDefaults(suiteName: "AccessoryBatteryTests-\(UUID())")!
        let a = ActivityModel(media: NowPlayingModel())
        let acc = AccessoryBattery(activity: a, defaults: defaults, allowStart: false)
        XCTAssertFalse(acc.enabled, "ab Werk aus")
        XCTAssertFalse(a.accessoriesAvailable)
        acc.enabled = true
        XCTAssertTrue(a.accessoriesAvailable)
        XCTAssertEqual(acc.thresholds, Acc.defaultThresholds)
    }

    func testBadStoredThresholdsFallBack() {
        let defaults = UserDefaults(suiteName: "AccessoryBatteryTests-\(UUID())")!
        defaults.set(10, forKey: "accessoryBatteryWarn")
        defaults.set(15, forKey: "accessoryBatteryCritical")
        let acc = AccessoryBattery(activity: nil, defaults: defaults, allowStart: false)
        XCTAssertEqual(acc.thresholds, Acc.defaultThresholds)
    }
}
