import XCTest

/// Geräte-Automatik (G71) mit Attrappe statt Core Audio: Entprellung, Aufwachen, Mikrofon in Gebrauch, „Zurück“.
@MainActor
final class DeviceAutoSwitchTests: XCTestCase {

    private var defaults: UserDefaults!
    private var state = DeviceAutoSwitch.Snapshot()
    private var applied: [(String, Bool)] = []

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: "DeviceAutoSwitchTests")
        defaults.removePersistentDomain(forName: "DeviceAutoSwitchTests")
        MixerFavorites.save(["airpods", "builtin"], .output, to: defaults)
        MixerFavorites.save(["usbmic", "builtin-mic"], .input, to: defaults)
        state = .init(outputs: ["builtin"], inputs: ["builtin-mic"], defaultOutput: "builtin", defaultInput: "builtin-mic")
        applied = []
    }

    private func make(activity: ActivityModel? = nil, delay: Duration = .milliseconds(50)) -> DeviceAutoSwitch {
        let s = DeviceAutoSwitch(activity: activity, defaults: defaults, allowStart: false, delay: delay,
                                 read: { [unowned self] in state },
                                 apply: { [unowned self] uid, input in
                                     applied.append((uid, input))
                                     if input { state.defaultInput = uid } else { state.defaultOutput = uid }
                                     return "Gerät"
                                 })
        s.autoOutput = true
        s.autoInput = true
        s.rebase()   // ruhigen Stand übernehmen (ohne Start kein Beobachter)
        return s
    }

    func testOffByDefault() {
        let s = DeviceAutoSwitch(activity: nil, defaults: defaults, allowStart: false, read: { .init() }, apply: { _, _ in nil })
        XCTAssertFalse(s.isOn)
    }

    func testAirPodsConnectSwitchesOutputWithNotice() {
        let activity = ActivityModel(media: NowPlayingModel())
        let s = make(activity: activity)
        state.outputs.insert("airpods")
        s.settle()
        XCTAssertEqual(applied.map(\.0), ["airpods"])
        XCTAssertEqual(activity.notice?.title, "Ausgabe: Gerät")
        XCTAssertEqual(activity.notice?.action, .revertDevice)
    }

    func testRevertRestoresPrevious() {
        let activity = ActivityModel(media: NowPlayingModel())
        let s = make(activity: activity)
        state.outputs.insert("airpods")
        s.settle()
        activity.performNoticeAction()
        XCTAssertEqual(applied.map(\.0), ["airpods", "builtin"])
        XCTAssertEqual(state.defaultOutput, "builtin")
        // Danach gilt „builtin“ als Wahl von Hand: ohne neues Gerät keine Rückkehr zu AirPods.
        s.settle()
        XCTAssertEqual(applied.count, 2)
    }

    func testThreeEventsOneDecision() async throws {
        let s = make(delay: .milliseconds(200))
        state.outputs.insert("airpods")
        s.devicesChanged()
        try await Task.sleep(for: .milliseconds(50))
        s.devicesChanged()
        try await Task.sleep(for: .milliseconds(50))
        s.devicesChanged()
        try await Task.sleep(for: .milliseconds(450))
        XCTAssertEqual(s.settleCount, 1)
        XCTAssertEqual(applied.map(\.0), ["airpods"])
    }

    func testWakeWindowOnlyTakesState() {
        let s = make()
        s.didWake(now: Date())
        state.outputs.insert("airpods")
        s.settle(now: Date().addingTimeInterval(1))
        XCTAssertTrue(applied.isEmpty, "nach dem Aufwachen nicht umstellen")
        s.settle(now: Date().addingTimeInterval(10))
        XCTAssertTrue(applied.isEmpty, "AirPods sind schon Teil des ruhigen Stands")
    }

    func testMicNotSwitchedWhileInUseOutputIs() {
        let activity = ActivityModel(media: NowPlayingModel())
        activity.setPrivacy(.init(micApps: ["Konferenz-App"], camera: false))
        let s = make(activity: activity)
        state.outputs.insert("airpods")
        state.inputs.insert("usbmic")
        s.settle()
        XCTAssertEqual(applied.map(\.0), ["airpods"], "Mikrofon bleibt, Ausgabe wechselt")
    }

    func testMicSwitchesWhenFree() {
        let s = make()
        state.inputs.insert("usbmic")
        s.settle()
        XCTAssertEqual(applied.map(\.0), ["usbmic"])
        XCTAssertEqual(applied.first?.1, true)
    }

    func testHeadsetSwitchesBothWithOneNoticeAndOneRevert() {
        let activity = ActivityModel(media: NowPlayingModel())
        let s = make(activity: activity)
        state.outputs.insert("airpods")
        state.inputs.insert("usbmic")
        s.settle()
        XCTAssertEqual(applied.map(\.0), ["airpods", "usbmic"])
        XCTAssertEqual(activity.notice?.title, "Ausgabe und Mikrofon: Gerät", "ein Hinweis nennt beide Wechsel")
        activity.performNoticeAction()
        XCTAssertEqual(state.defaultOutput, "builtin")
        XCTAssertEqual(state.defaultInput, "builtin-mic")
    }

    func testMicNeverWithoutMicWatch() {
        let s = make()
        s.micWatchOn = false
        state.inputs.insert("usbmic")
        s.settle()
        XCTAssertTrue(applied.isEmpty, "ohne Mikrofon-Erkennung nie das Mikrofon umstellen")
    }

    func testBatchStartedInWakeWindowDoesNotCount() {
        let s = make()
        let t0 = Date()
        s.didWake(now: t0)
        s.devicesChanged(now: t0.addingTimeInterval(4))
        state.outputs.insert("airpods")
        s.settle(now: t0.addingTimeInterval(6))
        XCTAssertTrue(applied.isEmpty, "Anmeldung nach dem Aufwachen ist kein neues Gerät")
    }

    func testOutputOffLeavesOutput() {
        let s = make()
        s.autoOutput = false
        state.outputs.insert("airpods")
        s.settle()
        XCTAssertTrue(applied.isEmpty)
    }

    func testToggleBothAndRing() {
        let activity = ActivityModel(media: NowPlayingModel())
        let s = make(activity: activity)
        XCTAssertTrue(activity.deviceAutoOn)
        activity.ringTap(.devices)
        XCTAssertFalse(s.autoOutput || s.autoInput)
        XCTAssertFalse(activity.deviceAutoOn)
        XCTAssertEqual(activity.notice?.title, "Geräte-Automatik aus", "Umschalten nie stumm")
        activity.ringTap(.devices)
        XCTAssertTrue(s.autoOutput && s.autoInput)
        XCTAssertTrue(activity.ringAvailable.contains(.devices))
    }
}
