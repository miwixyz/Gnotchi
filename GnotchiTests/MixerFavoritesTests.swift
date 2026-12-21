import XCTest

/// Favoriten-Geräte im Mixer (0.31.0): Reihenfolge, fehlende Geräte, Obergrenze, Speichern.
@MainActor
final class MixerFavoritesTests: XCTestCase {
    private func dev(_ id: UInt32, _ name: String, uid: String?) -> OutputDevices.Device {
        OutputDevices.Device(id: id, name: name, transport: 0, uid: uid)
    }

    private func freshDefaults() throws -> UserDefaults {
        throwawayDefaults("gnotchi-favtest")
    }

    func testShownKeepsFavoriteOrderNotDeviceOrder() {
        let devices = [dev(1, "A", uid: "a"), dev(2, "B", uid: "b"), dev(3, "C", uid: "c")]
        XCTAssertEqual(MixerFavorites.shown(["c", "a"], in: devices).map(\.id), [3, 1])
    }

    func testShownSkipsDisconnectedAndUnknownUIDs() {
        let devices = [dev(1, "A", uid: "a"), dev(2, "B", uid: nil)]
        XCTAssertEqual(MixerFavorites.shown(["x", "a", "b"], in: devices).map(\.id), [1])
        XCTAssertTrue(MixerFavorites.shown([], in: devices).isEmpty)
    }

    func testToggleAddsAtEndAndRemoves() {
        XCTAssertEqual(MixerFavorites.toggled(["a"], uid: "b"), ["a", "b"])
        XCTAssertEqual(MixerFavorites.toggled(["a", "b"], uid: "a"), ["b"])
    }

    func testToggleStopsAtLimitButStillRemoves() {
        let full = (1...MixerFavorites.maxPerList).map { "u\($0)" }
        XCTAssertEqual(MixerFavorites.toggled(full, uid: "neu"), full)
        XCTAssertEqual(MixerFavorites.toggled(full, uid: "u1").count, MixerFavorites.maxPerList - 1)
    }

    func testLoadDropsEmptyDuplicatesAndCapsLength() throws {
        let d = try freshDefaults()
        d.set(["a", "", "a", "b"] + (1...10).map { "x\($0)" }, forKey: MixerFavorites.List.output.rawValue)
        let loaded = MixerFavorites.load(.output, from: d)
        XCTAssertEqual(Array(loaded.prefix(2)), ["a", "b"])
        XCTAssertEqual(loaded.count, MixerFavorites.maxPerList)
        XCTAssertTrue(MixerFavorites.load(.input, from: d).isEmpty)
    }

    func testModelPersistsToggleAndKeepsListsSeparate() throws {
        let d = try freshDefaults()
        let model = MixerModel(interval: .seconds(3600), defaults: d)
        let out = dev(1, "CalDigit", uid: "cal")
        model.toggleFavorite(out, .output)
        XCTAssertTrue(model.isFavorite(out, .output))
        XCTAssertFalse(model.isFavorite(out, .input))
        let again = MixerModel(interval: .seconds(3600), defaults: d)
        XCTAssertTrue(again.isFavorite(out, .output), "Favorit überlebt einen Neustart")
        again.toggleFavorite(out, .output)
        XCTAssertEqual(MixerFavorites.load(.output, from: d), [])
    }

    func testDeviceWithoutUIDCannotBecomeFavorite() throws {
        let model = MixerModel(interval: .seconds(3600), defaults: try freshDefaults())
        let d = dev(5, "Ohne UID", uid: nil)
        model.toggleFavorite(d, .output)
        XCTAssertFalse(model.isFavorite(d, .output))
        XCTAssertTrue(model.outputFavorites.isEmpty)
    }

    // MARK: Sicherung gegen versehentliches Entfernen (21.12.)

    func testRemovingAllThenUndoBringsBackOrderAndPlaces() throws {
        let d = try freshDefaults()
        let model = MixerModel(interval: .seconds(3600), defaults: d)
        model.setFavorites(["a", "b", "c"], .output)
        model.setFavorites(["a", "c"], .output)   // b weg (Platz 1)
        model.setFavorites(["c"], .output)        // a weg (Platz 0)
        model.setFavorites([], .output)           // c weg (Platz 0)
        XCTAssertEqual(MixerFavorites.removed(.output, from: d).map(\.uid), ["b", "a", "c"])
        for _ in 0..<3 {
            guard let back = MixerFavorites.undo(model.outputFavorites, .output, defaults: d) else { return XCTFail("leer") }
            model.setFavorites(back, .output)
        }
        XCTAssertEqual(model.outputFavorites, ["a", "b", "c"])
        XCTAssertTrue(MixerFavorites.removed(.output, from: d).isEmpty)
        XCTAssertNil(MixerFavorites.undo(model.outputFavorites, .output, defaults: d), "nichts mehr zu holen")
    }

    func testRemovalViaMixerToggleIsRecordedAndSurvivesRestart() throws {
        let d = try freshDefaults()
        let model = MixerModel(interval: .seconds(3600), defaults: d)
        let airpods = dev(1, "AirPods", uid: "air")
        model.toggleFavorite(airpods, .input)
        model.toggleFavorite(airpods, .input)
        let reopened = MixerModel(interval: .seconds(3600), defaults: d)
        XCTAssertEqual(MixerFavorites.undo(reopened.inputFavorites, .input, defaults: d), ["air"])
    }

    func testReorderIsNotARemoval() {
        XCTAssertTrue(MixerFavorites.removals(previous: ["a", "b"], new: ["b", "a"]).isEmpty)
    }

    func testReaddedDeviceLeavesTheLog() {
        let old = [MixerFavorites.Removed(uid: "a", index: 0)]
        XCTAssertEqual(MixerFavorites.log(old, current: ["a"], gone: []), [])
    }

    func testUndoRefusesWhenListFullAndKeepsEntry() throws {
        let d = try freshDefaults()
        MixerFavorites.saveRemoved([MixerFavorites.Removed(uid: "x", index: 0)], .output, to: d)
        let full = ["1", "2", "3", "4", "5", "6"]
        XCTAssertNil(MixerFavorites.undo(full, .output, defaults: d))
        XCTAssertEqual(MixerFavorites.removed(.output, from: d).map(\.uid), ["x"], "bleibt für später")
    }

    func testLogKeepsOnlyNewestAndSkipsGarbage() throws {
        let d = try freshDefaults()
        d.set(["kaputt", "|leer", "2|ok"], forKey: MixerFavorites.removedKey(.output))
        XCTAssertEqual(MixerFavorites.removed(.output, from: d), [MixerFavorites.Removed(uid: "ok", index: 2)])
        let many = (0..<20).map { MixerFavorites.Removed(uid: "u\($0)", index: 0) }
        XCTAssertEqual(MixerFavorites.log([], current: [], gone: many).count, MixerFavorites.maxRemoved)
        XCTAssertEqual(MixerFavorites.log([], current: [], gone: many).last?.uid, "u19")
    }

    func testRestoredClampsOldPlace() {
        XCTAssertEqual(MixerFavorites.restored(["a"], MixerFavorites.Removed(uid: "z", index: 5)), ["a", "z"])
    }
}
