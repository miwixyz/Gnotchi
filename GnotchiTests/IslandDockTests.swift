import XCTest

/// Leiste und Werkzeugseite der großen Insel (0.66.0).
@MainActor
final class IslandDockTests: XCTestCase {
    private func model() -> ActivityModel {
        let a = ActivityModel(media: NowPlayingModel())
        a.dockEnabled = true
        return a
    }

    func testBarIsCenteredBelowIsland() {
        let r = Dock.rect(island: CGSize(width: 600, height: 220))
        XCTAssertEqual(r.midX, 300)
        XCTAssertEqual(r.minY, 220 + Dock.gap)
        XCTAssertLessThan(r.width, 600)
    }

    /// Fenster und Form aus einer Rechnung (Falle 0.21.0): Die Leiste liegt ganz im äußeren Rechteck.
    func testLayoutHoldsBarInsideOuterSize() throws {
        let l = IslandController.ringLayout(model())
        let dock = try XCTUnwrap(l.dock)
        XCTAssertTrue(l.buttons.isEmpty)
        XCTAssertTrue(CGRect(origin: .zero, size: l.outerSize).contains(dock))
    }

    func testZonesCoverBarAndGapOnScreen() {
        let l = IslandController.ringLayout(model())
        let island = CGRect(x: 100, y: 400, width: 600, height: l.island.height)
        let z = l.zones(island: island)
        XCTAssertEqual(z.count, 1)
        XCTAssertTrue(DetachedIsland.contains(CGPoint(x: 400, y: 395), z), "Lücke zählt mit")
        XCTAssertTrue(DetachedIsland.contains(CGPoint(x: 400, y: 400 - Dock.gap - Dock.size.height + 1), z), "Unterkante der Leiste")
        XCTAssertFalse(DetachedIsland.contains(CGPoint(x: 110, y: 370), z), "neben der Leiste")
    }

    func testAllTabsHaveTheSameHeight() {
        let pages: [ActivityModel.BigContent] = [.media, .shelf, .clipboard, .dock(.tools), .dock(.shelf), .dock(.idle), .event, .timer]
        XCTAssertEqual(Set(pages.map { Dock.height($0, chipRow: false) }), [Dock.islandHeight])
        XCTAssertGreaterThan(Dock.height(.mixer, chipRow: false), Dock.islandHeight)
        XCTAssertEqual(Dock.height(.media, chipRow: true), Dock.islandHeight + IslandGeometry.privacyLineHeight)
    }

    func testToolsLeaveOutTabsAndHeaderButtons() {
        let t = Dock.tools(enabled: Set(RingButton.allCases), available: Set(RingButton.allCases))
        XCTAssertEqual(t.count, RingButton.allCases.count - 4)
        XCTAssertTrue(Set(t).isDisjoint(with: [.shelf, .clipboard, .pin, .settings]))
        XCTAssertFalse(Dock.tools(enabled: [], available: [.timer]).contains(.timer), "abgewählt")
    }

    func testAllTilesFitThreeRows() {
        let space: CGFloat = 160
        for n in 1...16 {
            let rows = CGFloat((n + Dock.columns - 1) / Dock.columns)
            let h = Dock.tileHeight(count: n, available: space)
            XCTAssertLessThanOrEqual(rows * h + (rows - 1) * Dock.tileSpacing, space + 0.01, "\(n) Kacheln")
            XCTAssertGreaterThanOrEqual(h, 44, "\(n) Kacheln: Symbol und Name passen")
        }
    }

    /// Kein Reiter tut still nichts: ohne Inhalt eine Leerseite.
    func testEmptyTabsShowAPage() {
        let a = model()
        a.dockTap(.shelf)
        XCTAssertEqual(a.bigContent, .dock(.shelf))
        XCTAssertEqual(a.dockSelected, .shelf)
        a.dockTap(.clipboard)
        XCTAssertEqual(a.bigContent, .dock(.clipboard))
        a.dockTap(.home)
        XCTAssertEqual(a.bigContent, .dock(.idle))
        XCTAssertEqual(a.dockSelected, .home)
    }

    func testToolOpensFromPageAndTabLeadsBack() {
        let a = model()
        a.dockTap(.tools)
        XCTAssertEqual(a.bigContent, .dock(.tools))
        for (b, big) in [(RingButton.mixer, ActivityModel.BigContent.mixer), (.timer, .timerPicker)] {
            a.ringTap(b)
            XCTAssertEqual(a.bigContent, big)
            XCTAssertEqual(a.dockSelected, .tools)
            a.dockTap(.tools)
            XCTAssertEqual(a.bigContent, .dock(.tools))
        }
        a.ringTap(.mixer)
        a.dockTap(.home)
        XCTAssertFalse(a.mixerActive)
        a.dockTap(.tools)
        a.endMirror()   // Insel klappt zu
        XCTAssertNil(a.dockPage)
    }

    func testDockReplacesRingAndSwitchesBack() {
        let a = model()
        XCTAssertTrue(a.ringButtons.isEmpty)
        XCTAssertTrue(a.ringShown, "keine festen Symbole in der Leiste oben")
        a.dockEnabled = false
        XCTAssertFalse(a.ringButtons.isEmpty)
        XCTAssertNil(IslandController.ringLayout(a).dock)
    }

    func testPillHeightOnlyChangesWithoutNotch() {
        let flat = IslandGeometry.ScreenMetrics(frame: CGRect(x: 0, y: 0, width: 3440, height: 1440), safeTop: 0,
                                                auxLeftWidth: nil, auxRightWidth: nil, menuBarHeight: 30)
        let l = IslandGeometry.layout(for: flat, pillHeight: Dock.pillHeight)
        XCTAssertEqual(l.compact, CGRect(x: 1630, y: 1408, width: 180, height: 32))
        XCTAssertEqual(l.wide.height, 32)
        XCTAssertEqual(IslandGeometry.layout(for: flat).compact.height, 24)
        let notch = IslandGeometry.ScreenMetrics(frame: CGRect(x: 0, y: 0, width: 1512, height: 982), safeTop: 32,
                                                 auxLeftWidth: 656, auxRightWidth: 656)
        XCTAssertEqual(IslandGeometry.layout(for: notch, pillHeight: 32), IslandGeometry.layout(for: notch))
    }

    func testPreferenceDefaults() {
        let name = "dev.mwlr.gnotchi.tests.dock"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        defer { d.removePersistentDomain(forName: name) }
        XCTAssertTrue(Preferences(defaults: d).dock)
        d.set(false, forKey: Preferences.Key.ring)
        XCTAssertFalse(Preferences(defaults: d).dock, "wer den Ring abgeschaltet hatte, behält die kleinen Symbole")
        let p = Preferences(defaults: d)
        p.dock = true
        p.dockBlack = false
        XCTAssertTrue(Preferences(defaults: d).dock)
        XCTAssertFalse(Preferences(defaults: d).dockBlack)
    }
}
