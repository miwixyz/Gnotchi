import XCTest

/// 0.60 AirPods-Akku im Kopfhörer-Hinweis (G68): Werte aus dem Bluetooth-Bericht, nur frische (verbunden).
final class HeadphoneBatteryTests: XCTestCase {

    /// Aufbau wie `system_profiler SPBluetoothDataType -json` am Mac mini (16.12.), Namen erfunden.
    private func report(connected: [String: [String: String]], notConnected: [String: [String: String]] = [:]) -> Data {
        let wrap = { (devices: [String: [String: String]]) in devices.map { [$0.key: $0.value] } }
        let root: [String: Any] = ["SPBluetoothDataType": [[
            "controller_properties": ["controller_state": "attrib_on"],
            "device_connected": wrap(connected),
            "device_not_connected": wrap(notConnected),
        ]]]
        return (try? JSONSerialization.data(withJSONObject: root)) ?? Data()
    }

    func testPercentAcceptsNarrowSpaces() {
        XCTAssertEqual(HeadphoneBattery.percent("81\u{00A0}%"), 81)
        XCTAssertEqual(HeadphoneBattery.percent("100 %"), 100)
        XCTAssertEqual(HeadphoneBattery.percent("7%"), 7)
        XCTAssertNil(HeadphoneBattery.percent("130 %"))
        XCTAssertNil(HeadphoneBattery.percent("viel"))
        XCTAssertNil(HeadphoneBattery.percent(81))
    }

    func testConnectedAirPods() throws {
        let data = report(connected: ["Test-AirPods": ["device_batteryLevelLeft": "81\u{00A0}%",
                                                      "device_batteryLevelRight": "82\u{00A0}%",
                                                      "device_batteryLevelCase": "31\u{00A0}%",
                                                      "device_minorType": "Headphones"]],
                          notConnected: ["Tastatur": ["device_minorType": "Keyboard"]])
        let reading = try XCTUnwrap(HeadphoneBattery.reading(for: "Test-AirPods", in: data))
        XCTAssertTrue(reading.connected)
        XCTAssertEqual(reading.levels, .init(left: 81, right: 82, caseLevel: 31, main: nil))
        XCTAssertEqual(HeadphoneBattery.subtitle(reading), "Verbunden · L 81 % · R 82 % · Etui 31 %")
    }

    /// Nur Werte aus dem Zwischenspeicher (nicht verbunden): Hinweis bleibt bei „Verbunden“, keine alten Zahlen.
    func testStaleValuesAreNotShown() throws {
        let data = report(connected: [:], notConnected: ["Test-AirPods": ["device_batteryLevelLeft": "40 %"]])
        let reading = try XCTUnwrap(HeadphoneBattery.reading(for: "Test-AirPods", in: data))
        XCTAssertFalse(reading.connected)
        XCTAssertEqual(HeadphoneBattery.subtitle(reading), "Verbunden")
    }

    func testSingleBatteryHeadphones() throws {
        let data = report(connected: ["Test-Beats": ["device_batteryLevelMain": "64 %"]])
        let reading = try XCTUnwrap(HeadphoneBattery.reading(for: "Test-Beats", in: data))
        XCTAssertEqual(HeadphoneBattery.subtitle(reading), "Verbunden · 64 %")
    }

    func testUnknownDeviceOrBrokenReport() {
        XCTAssertNil(HeadphoneBattery.reading(for: "Fremd", in: report(connected: ["Test-AirPods": [:]])))
        XCTAssertNil(HeadphoneBattery.reading(for: "Test-AirPods", in: Data("kein json".utf8)))
        XCTAssertEqual(HeadphoneBattery.subtitle(nil), "Verbunden")
        XCTAssertEqual(HeadphoneBattery.subtitle(.init(levels: .init(), connected: true)), "Verbunden")
    }

    /// Die echte Quelle: fester Pfad, liefert ein lesbares JSON (Werte je nach Gerät).
    func testRealReportParses() throws {
        let data = try XCTUnwrap(HeadphoneBattery.readReport(), "system_profiler lieferte nichts")
        let root = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        XCTAssertNotNil(root?["SPBluetoothDataType"])
    }
}
