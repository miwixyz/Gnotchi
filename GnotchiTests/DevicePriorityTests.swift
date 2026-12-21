import XCTest

/// Geräte-Rangfolge (21.12., specs/2026-12-21-gnotchi-geraeteprioritaet.md, G71).
final class DevicePriorityTests: XCTestCase {

    private let ranking = ["airpods", "usb", "builtin"]

    private func event(connected: Set<String>, previous: String?, current: String?,
                       appeared: Set<String> = [], vanished: Set<String> = []) -> DevicePriority.Event {
        .init(connected: connected, previous: previous, current: current, appeared: appeared, vanished: vanished)
    }

    func testHigherDeviceAppearsSwitches() {
        let e = event(connected: ["airpods", "builtin"], previous: "builtin", current: "builtin", appeared: ["airpods"])
        XCTAssertEqual(DevicePriority.decide(ranking: ranking, e), "airpods")
    }

    func testHigherDeviceAlreadyChosenByMacOSDoesNothing() {
        let e = event(connected: ["airpods", "builtin"], previous: "builtin", current: "airpods", appeared: ["airpods"])
        XCTAssertNil(DevicePriority.decide(ranking: ranking, e))
    }

    func testLowerDeviceAppearsDoesNothing() {
        let e = event(connected: ["airpods", "usb"], previous: "airpods", current: "airpods", appeared: ["usb"])
        XCTAssertNil(DevicePriority.decide(ranking: ranking, e))
    }

    func testUnrankedDeviceAppearsDoesNothing() {
        let e = event(connected: ["builtin", "hdmi"], previous: "builtin", current: "builtin", appeared: ["hdmi"])
        XCTAssertNil(DevicePriority.decide(ranking: ranking, e))
    }

    func testMacOSJumpsToLowerNewDeviceGoesBack() {
        // Monitor mit Lautsprecher angesteckt, macOS wählt ihn selbst – die Rangfolge sagt: bleib beim vorherigen.
        let e = event(connected: ["builtin", "hdmi"], previous: "builtin", current: "hdmi", appeared: ["hdmi"])
        XCTAssertEqual(DevicePriority.decide(ranking: ranking, e), "builtin")
    }

    func testCurrentVanishesTakesNextFavorite() {
        let e = event(connected: ["usb", "builtin"], previous: "airpods", current: "builtin", vanished: ["airpods"])
        XCTAssertEqual(DevicePriority.decide(ranking: ranking, e), "usb")
    }

    func testCurrentVanishesWithoutFavoritesLeavesMacOS() {
        let e = event(connected: ["hdmi"], previous: "airpods", current: "hdmi", vanished: ["airpods"])
        XCTAssertNil(DevicePriority.decide(ranking: ranking, e))
    }

    func testOtherDeviceVanishesKeepsManualChoice() {
        // Von Hand auf „builtin“ gestellt, obwohl USB höher steht; ein fremdes Gerät geht – nichts ändern.
        let e = event(connected: ["usb", "builtin"], previous: "builtin", current: "builtin", vanished: ["hdmi"])
        XCTAssertNil(DevicePriority.decide(ranking: ranking, e))
    }

    func testNoDeviceChangeNeverSwitches() {
        let e = event(connected: ["airpods", "builtin"], previous: "airpods", current: "builtin")
        XCTAssertNil(DevicePriority.decide(ranking: ranking, e), "Wahl von Hand bleibt stehen")
    }

    func testManualChoiceThenHigherDeviceSwitches() {
        let e = event(connected: ["airpods", "usb", "builtin"], previous: "builtin", current: "builtin", appeared: ["usb"])
        XCTAssertEqual(DevicePriority.decide(ranking: ranking, e), "usb")
    }

    func testEmptyRankingNeverSwitches() {
        let e = event(connected: ["airpods", "builtin"], previous: "builtin", current: "builtin", appeared: ["airpods"])
        XCTAssertNil(DevicePriority.decide(ranking: [], e))
    }

    func testMoved() {
        let l = ["a", "b", "c"]
        XCTAssertEqual(DevicePriority.moved(l, from: 2, to: 0), ["c", "a", "b"])
        XCTAssertEqual(DevicePriority.moved(l, from: 0, to: 3), ["b", "c", "a"])
        XCTAssertEqual(DevicePriority.moved(l, from: 1, to: 1), l)
        XCTAssertEqual(DevicePriority.moved(l, from: 1, to: 2), l, "vor sich selbst einfügen ändert nichts")
        XCTAssertEqual(DevicePriority.moved(l, from: 5, to: 0), l)
        XCTAssertEqual(DevicePriority.moved(l, from: 0, to: 9), l)
    }

    func testStepped() {
        let l = ["a", "b", "c"]
        XCTAssertEqual(DevicePriority.stepped(l, index: 1, up: true), ["b", "a", "c"])
        XCTAssertEqual(DevicePriority.stepped(l, index: 1, up: false), ["a", "c", "b"])
        XCTAssertEqual(DevicePriority.stepped(l, index: 0, up: true), l)
        XCTAssertEqual(DevicePriority.stepped(l, index: 2, up: false), l)
    }
}
