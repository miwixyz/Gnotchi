import CoreAudio
import XCTest

/// Klang (0.59.0, G69): Filter, Begrenzer, gespeicherte Werte und der Tap-Motor – ohne Core Audio, mit eigenen Puffern.
@MainActor
final class SoundDSPTests: XCTestCase {

    private let sr = 48_000.0

    private func gainDB(_ s: SoundSettings, at f: Double) -> Double {
        (0..<SoundDSP.bandCount).reduce(0) { $0 + SoundDSP.magnitudeDB(SoundDSP.band($1, s, sampleRate: sr), f: f, sr: sr) }
    }

    // MARK: Filter

    func testNeutralIsTransparent() {
        for i in 0..<SoundDSP.bandCount { XCTAssertEqual(SoundDSP.band(i, .neutral, sampleRate: sr), .identity) }
        for f in [30.0, 300, 3000, 15_000] { XCTAssertEqual(gainDB(.neutral, at: f), 0, accuracy: 0.001) }
    }

    func testBassLiftsLowsAndLeavesHighs() {
        let s = SoundSettings(bass: 1)
        XCTAssertEqual(gainDB(s, at: 30), 6, accuracy: 0.5, "Bass +100 % ≈ +6 dB ganz unten")
        XCTAssertEqual(gainDB(s, at: 10_000), 0, accuracy: 0.2, "Höhen bleiben")
        XCTAssertEqual(gainDB(SoundSettings(bass: -1), at: 30), -6, accuracy: 0.5)
    }

    func testBrightnessLiftsHighsAndLeavesLows() {
        let s = SoundSettings(brightness: 1)
        XCTAssertEqual(gainDB(s, at: 18_000), 6, accuracy: 0.8)
        XCTAssertEqual(gainDB(s, at: 60), 0, accuracy: 0.2)
    }

    func testBellsPeakAtTheirCenter() {
        XCTAssertEqual(gainDB(SoundSettings(warmth: 1), at: 300), 4, accuracy: 0.1)
        XCTAssertEqual(gainDB(SoundSettings(vocals: -1), at: 2500), -4, accuracy: 0.1)
    }

    func testImpactAddsBass() {
        XCTAssertEqual(gainDB(SoundSettings(impact: 1), at: 30), Double(SoundDSP.impactBassDB), accuracy: 0.4)
    }

    func testResponseCoversAudibleRange() {
        let r = SoundDSP.response(.neutral, points: 10)
        XCTAssertEqual(r.count, 10)
        XCTAssertEqual(r.first!.freq, 20, accuracy: 0.01)
        XCTAssertEqual(r.last!.freq, 20_000, accuracy: 1)
    }

    // MARK: Gespeicherte Werte

    func testStoredValuesAreClampedAndRoundTrip() {
        let s = SoundSettings(bass: 0.5, warmth: -0.25, vocals: 0.1, brightness: -1, impact: 0.7)
        XCTAssertEqual(SoundSettings(stored: s.stored), s)
        let bad = SoundSettings(stored: ["bass": 9, "impact": -3, "vocals": Double.nan, "warmth": "laut"])
        XCTAssertEqual(bad, SoundSettings(bass: 1), "begrenzt, Unsinn wird 0")
        XCTAssertEqual(SoundSettings(stored: "kaputt"), .neutral)
        XCTAssertEqual(SoundSettings(stored: nil), .neutral)
    }

    // MARK: Begrenzer und Verarbeitung

    func testLimiterGainNeverLetsAPeakAboveCeiling() {
        var g: Float = 1
        for peak: Float in [0.5, 1.5, 3, 0.2, 0.95, 2] {
            g = SoundDSP.limiterGain(peak: peak, current: g, releaseCoef: 0.001)
            XCTAssertLessThanOrEqual(peak * g, SoundDSP.ceiling + 1e-6)
        }
    }

    /// Stereo interleaved, Sinus 1 kHz bei 0,9 → mit vollem Impact (+6 dB) muss der Begrenzer unter −1 dBFS halten.
    func testProcessKeepsLoudSignalUnderCeiling() {
        let frames = 4800
        let list = AudioBufferList.allocate(maximumBuffers: 1)
        defer { free(list.unsafeMutablePointer) }
        let p = UnsafeMutablePointer<Float>.allocate(capacity: frames * 2)
        defer { p.deallocate() }
        for f in 0..<frames {
            let v = Float(0.9 * sin(2 * Double.pi * 1000 * Double(f) / sr))
            p[f * 2] = v; p[f * 2 + 1] = v
        }
        list[0] = AudioBuffer(mNumberChannels: 2, mDataByteSize: UInt32(frames * 2 * MemoryLayout<Float>.size), mData: p)
        let cell = SoundCell(sampleRate: sr)
        cell.set(SoundSettings(bass: 1, brightness: 1, impact: 1), enabled: true)
        cell.process(list.unsafeMutablePointer)
        var peak: Float = 0
        for i in 0..<(frames * 2) { peak = max(peak, abs(p[i])); XCTAssertTrue(p[i].isFinite) }
        XCTAssertLessThanOrEqual(peak, SoundDSP.ceiling + 1e-5)
        XCTAssertGreaterThan(peak, 0.5, "nicht stumm")
    }

    func testDisabledCellLeavesSamplesUntouched() {
        let list = AudioBufferList.allocate(maximumBuffers: 1)
        defer { free(list.unsafeMutablePointer) }
        let p = UnsafeMutablePointer<Float>.allocate(capacity: 4)
        defer { p.deallocate() }
        for i in 0..<4 { p[i] = 0.99 }
        list[0] = AudioBuffer(mNumberChannels: 2, mDataByteSize: UInt32(4 * MemoryLayout<Float>.size), mData: p)
        let cell = SoundCell(sampleRate: sr)
        cell.set(SoundSettings(impact: 1), enabled: false)
        cell.process(list.unsafeMutablePointer)
        for i in 0..<4 { XCTAssertEqual(p[i], 0.99) }
    }

    // MARK: Tap-Motor

    func testEngineKeepsTapForSoundAppAtHundredPercent() {
        let engine = AppTapEngine()
        let t = AppTapEngine.Target(appID: "spotify", processes: [1], deviceUID: "UID")
        XCTAssertFalse(engine.keepsTap(1, t))
        engine.setSound(.neutral, for: t)   // Aufbau scheitert ohne echtes Gerät – sichtbar, nicht still
        XCTAssertEqual(engine.soundApp, "spotify")
        XCTAssertTrue(engine.keepsTap(1, t), "Klang-App braucht den Tap auch bei 100 %")
        if case .setup = engine.failures["spotify"] { } else { XCTFail("Fehler muss sichtbar sein") }
        engine.setSound(.neutral, for: nil)
        XCTAssertNil(engine.soundApp)
        XCTAssertFalse(engine.keepsTap(1, t))
    }

    func testSoundStatusOffUntilEnabled() {
        let mixer = MixerModel(defaults: UserDefaults(suiteName: "klang-\(UUID().uuidString)")!)
        XCTAssertEqual(mixer.soundStatus, .off)
        mixer.setSoundSource("com.spotify.client", playing: true)
        XCTAssertEqual(mixer.soundStatus, .off, "ohne Schalter passiert nichts")
        XCTAssertEqual(mixer.soundSource, "com.spotify.client")
    }

    func testSoundSettingsArePersisted() {
        let defaults = UserDefaults(suiteName: "klang-\(UUID().uuidString)")!
        let mixer = MixerModel(defaults: defaults)
        mixer.setSound(SoundSettings(bass: 0.4, impact: 0.5))
        XCTAssertEqual(MixerModel(defaults: defaults).sound, SoundSettings(bass: 0.4, impact: 0.5))
    }

    func testSnapAndPercentLabels() {
        XCTAssertEqual(SoundView.snap(0.03), 0)
        XCTAssertEqual(SoundView.snap(-0.2), -0.2)
        XCTAssertEqual(SoundView.percent(0.4, signed: true), "+40 %")
        XCTAssertEqual(SoundView.percent(-0.4, signed: true), "-40 %")
        XCTAssertEqual(SoundView.percent(0.5, signed: false), "50 %")
    }
}
