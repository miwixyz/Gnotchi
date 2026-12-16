import CoreAudio
import Foundation
import Synchronization

/// Klang (0.59.0, specs/2026-12-16-gnotchi-klang.md, SECURE-DESIGN G69): vier Klangregler mit Alltagsnamen und „Impact“.
/// Werte als Anteil: Klangregler −1 … +1, Impact 0 … 1. Ab Werk alles 0 (neutral).
struct SoundSettings: Equatable, Sendable {
    var bass: Float = 0
    var warmth: Float = 0
    var vocals: Float = 0
    var brightness: Float = 0
    var impact: Float = 0

    static let neutral = SoundSettings()
    static let key = "soundSettings"

    /// Jeder Wert begrenzt; Ungültiges (NaN, per `defaults write` Eingeschleustes) wird 0.
    func clamped() -> SoundSettings {
        func c(_ v: Float, _ lo: Float) -> Float { v.isFinite ? min(1, max(lo, v)) : 0 }
        return SoundSettings(bass: c(bass, -1), warmth: c(warmth, -1), vocals: c(vocals, -1), brightness: c(brightness, -1),
                             impact: c(impact, 0))
    }

    var isNeutral: Bool { self == .neutral }

    /// Gespeichert als Wörterbuch Name → Zahl.
    var stored: [String: Double] {
        ["bass": Double(bass), "warmth": Double(warmth), "vocals": Double(vocals), "brightness": Double(brightness),
         "impact": Double(impact)]
    }

    init(bass: Float = 0, warmth: Float = 0, vocals: Float = 0, brightness: Float = 0, impact: Float = 0) {
        self.bass = bass; self.warmth = warmth; self.vocals = vocals; self.brightness = brightness; self.impact = impact
    }

    /// Aus `defaults`; fehlt etwas oder ist es kein Wörterbuch, gilt neutral.
    init(stored: Any?) {
        let d = stored as? [String: Any] ?? [:]
        func v(_ k: String) -> Float { (d[k] as? NSNumber).map { Float(truncating: $0) } ?? 0 }
        self = SoundSettings(bass: v("bass"), warmth: v("warmth"), vocals: v("vocals"), brightness: v("brightness"),
                             impact: v("impact")).clamped()
    }
}

/// Rechenkern des Klangs: Filterwerte (RBJ-Audio-EQ-Kochbuch), Frequenzgang für die Kurve, Begrenzer. Reine Funktionen,
/// getestet (`SoundDSPTests`). Kein Pegel, kein Spektrum: Die Kurve kommt allein aus den Reglern.
enum SoundDSP {
    /// Normierte Biquad-Werte (a0 = 1).
    struct Coeffs: Equatable, Sendable {
        var b0: Float = 1, b1: Float = 0, b2: Float = 0, a1: Float = 0, a2: Float = 0
        static let identity = Coeffs()
    }

    static let bandCount = 4
    /// Decke des Begrenzers: −1 dBFS.
    static let ceiling: Float = 0.891_250_9
    /// Rückkehr des Begrenzers nach einer Spitze.
    static let release: Double = 0.08
    /// Impact: Seitensignal bis +30 %, Bass bis +3 dB, Pegel bis +6 dB.
    static let maxWidth: Float = 0.3
    static let impactBassDB: Float = 3
    static let impactDriveDB: Float = 6

    /// Band `i` (0 Bass, 1 Wärme, 2 Stimme, 3 Helligkeit) für die Einstellung. Ohne Speicherzuweisung (Echtzeit-Thread).
    static func band(_ i: Int, _ s: SoundSettings, sampleRate sr: Double) -> Coeffs {
        switch i {
        case 0: shelf(low: true, f: 110, db: Double(s.bass * 6 + s.impact * impactBassDB), sr: sr)
        case 1: peaking(f: 300, q: 0.8, db: Double(s.warmth * 4), sr: sr)
        case 2: peaking(f: 2500, q: 1.0, db: Double(s.vocals * 4), sr: sr)
        default: shelf(low: false, f: 8000, db: Double(s.brightness * 6), sr: sr)
        }
    }

    static func peaking(f: Double, q: Double, db: Double, sr: Double) -> Coeffs {
        guard abs(db) > 0.001, sr > 0 else { return .identity }
        let a = pow(10, db / 40), w = 2 * Double.pi * min(f, 0.45 * sr) / sr
        let cosw = cos(w), alpha = sin(w) / (2 * q)
        let a0 = 1 + alpha / a
        return norm(b0: 1 + alpha * a, b1: -2 * cosw, b2: 1 - alpha * a, a0: a0, a1: -2 * cosw, a2: 1 - alpha / a)
    }

    /// Kuhschwanz mit Steilheit S = 1.
    static func shelf(low: Bool, f: Double, db: Double, sr: Double) -> Coeffs {
        guard abs(db) > 0.001, sr > 0 else { return .identity }
        let a = pow(10, db / 40), w = 2 * Double.pi * min(f, 0.45 * sr) / sr
        let cosw = cos(w), alpha = sin(w) / 2 * 2.0.squareRoot(), sq = 2 * a.squareRoot() * alpha
        if low {
            return norm(b0: a * ((a + 1) - (a - 1) * cosw + sq), b1: 2 * a * ((a - 1) - (a + 1) * cosw),
                        b2: a * ((a + 1) - (a - 1) * cosw - sq), a0: (a + 1) + (a - 1) * cosw + sq,
                        a1: -2 * ((a - 1) + (a + 1) * cosw), a2: (a + 1) + (a - 1) * cosw - sq)
        }
        return norm(b0: a * ((a + 1) + (a - 1) * cosw + sq), b1: -2 * a * ((a - 1) + (a + 1) * cosw),
                    b2: a * ((a + 1) + (a - 1) * cosw - sq), a0: (a + 1) - (a - 1) * cosw + sq,
                    a1: 2 * ((a - 1) - (a + 1) * cosw), a2: (a + 1) - (a - 1) * cosw - sq)
    }

    // swiftlint:disable:next function_parameter_count
    private static func norm(b0: Double, b1: Double, b2: Double, a0: Double, a1: Double, a2: Double) -> Coeffs {
        Coeffs(b0: Float(b0 / a0), b1: Float(b1 / a0), b2: Float(b2 / a0), a1: Float(a1 / a0), a2: Float(a2 / a0))
    }

    /// Betrag des Frequenzgangs eines Bands bei `f` in dB.
    static func magnitudeDB(_ c: Coeffs, f: Double, sr: Double) -> Double {
        let w = 2 * Double.pi * f / sr
        let (c1, s1, c2, s2) = (cos(w), sin(w), cos(2 * w), sin(2 * w))
        let nr = Double(c.b0) + Double(c.b1) * c1 + Double(c.b2) * c2, ni = -(Double(c.b1) * s1 + Double(c.b2) * s2)
        let dr = 1 + Double(c.a1) * c1 + Double(c.a2) * c2, di = -(Double(c.a1) * s1 + Double(c.a2) * s2)
        let mag = ((nr * nr + ni * ni) / max(1e-12, dr * dr + di * di)).squareRoot()
        return 20 * log10(max(1e-9, mag))
    }

    /// Kurve für die Ansicht: Gesamtgang der vier Bänder von 20 Hz bis 20 kHz, logarithmisch verteilt.
    static func response(_ s: SoundSettings, points: Int = 64, sampleRate sr: Double = 48_000) -> [(freq: Double, db: Double)] {
        let bands = (0..<bandCount).map { band($0, s, sampleRate: sr) }
        let n = max(2, points)
        return (0..<n).map { i in
            let f = 20 * pow(1000, Double(i) / Double(n - 1))
            return (f, bands.reduce(0) { $0 + magnitudeDB($1, f: f, sr: sr) })
        }
    }

    /// Gain eines Begrenzerschritts: sofort herunter, wenn die Spitze die Decke überschreiten würde, sonst gleitend zurück.
    @inline(__always)
    static func limiterGain(peak: Float, current g: Float, releaseCoef: Float) -> Float {
        let want: Float = peak > ceiling ? ceiling / peak : 1
        return want < g ? want : g + (want - g) * releaseCoef
    }
}

/// Klang eines Abgriffs: Parameter kommen atomar vom Hauptthread, Filterzustand lebt nur im Echtzeit-Thread. Alle Puffer
/// werden beim Anlegen reserviert; `process` weist keinen Speicher zu und sperrt nicht.
final class SoundCell: @unchecked Sendable {
    static let maxChannels = 16

    private let enabledFlag = Atomic<Bool>(false)
    private let generation = Atomic<UInt32>(0)
    private let pBass = Atomic<UInt32>(Float(0).bitPattern)
    private let pWarmth = Atomic<UInt32>(Float(0).bitPattern)
    private let pVocals = Atomic<UInt32>(Float(0).bitPattern)
    private let pBright = Atomic<UInt32>(Float(0).bitPattern)
    private let pImpact = Atomic<UInt32>(Float(0).bitPattern)

    // Nur im Echtzeit-Thread:
    private let sampleRate: Double
    private let coeffs: UnsafeMutablePointer<SoundDSP.Coeffs>
    /// Je Kanal und Band zwei Zustandswerte (transponierte Direktform II).
    private let state: UnsafeMutablePointer<Float>
    private let chanPtr: UnsafeMutablePointer<UnsafeMutablePointer<Float>?>
    private let chanStride: UnsafeMutablePointer<Int>
    private var seen: UInt32 = .max
    private var wasEnabled = false
    private var width: Float = 1
    private var drive: Float = 1
    private var limGain: Float = 1
    private let releaseCoef: Float

    init(sampleRate: Double) {
        let sr = sampleRate.isFinite && sampleRate >= 8000 ? sampleRate : 48_000
        self.sampleRate = sr
        releaseCoef = Float(1 - exp(-1 / (SoundDSP.release * sr)))
        coeffs = .allocate(capacity: SoundDSP.bandCount)
        coeffs.initialize(repeating: .identity, count: SoundDSP.bandCount)
        let n = Self.maxChannels * SoundDSP.bandCount * 2
        state = .allocate(capacity: n)
        state.initialize(repeating: 0, count: n)
        chanPtr = .allocate(capacity: Self.maxChannels)
        chanPtr.initialize(repeating: nil, count: Self.maxChannels)
        chanStride = .allocate(capacity: Self.maxChannels)
        chanStride.initialize(repeating: 1, count: Self.maxChannels)
    }

    deinit {
        coeffs.deallocate(); state.deallocate(); chanPtr.deallocate(); chanStride.deallocate()
    }

    /// Vom Hauptthread: neue Werte und An/Aus.
    func set(_ s: SoundSettings, enabled: Bool) {
        let c = s.clamped()
        pBass.store(c.bass.bitPattern, ordering: .relaxed)
        pWarmth.store(c.warmth.bitPattern, ordering: .relaxed)
        pVocals.store(c.vocals.bitPattern, ordering: .relaxed)
        pBright.store(c.brightness.bitPattern, ordering: .relaxed)
        pImpact.store(c.impact.bitPattern, ordering: .relaxed)
        enabledFlag.store(enabled, ordering: .relaxed)
        generation.add(1, ordering: .releasing)
    }

    var isEnabled: Bool { enabledFlag.load(ordering: .relaxed) }

    /// Echtzeit-Thread: Klang auf den fertigen Ausgabepuffer anwenden (nach der Verstärkung des Mixers).
    func process(_ output: UnsafeMutablePointer<AudioBufferList>) {
        guard enabledFlag.load(ordering: .relaxed) else {
            if wasEnabled { reset() }
            return
        }
        wasEnabled = true
        let gen = generation.load(ordering: .acquiring)
        if gen != seen { seen = gen; recompute() }
        let (channels, frames) = gather(output)
        guard channels > 0, frames > 0 else { return }
        for ch in 0..<channels { filter(channel: ch, frames: frames) }
        dynamics(channels: channels, frames: frames)
    }

    /// Kanäle einsammeln (interleaved oder je Puffer einer), ohne Speicherzuweisung.
    private func gather(_ output: UnsafeMutablePointer<AudioBufferList>) -> (channels: Int, frames: Int) {
        var channels = 0, frames = Int.max
        for b in UnsafeMutableAudioBufferListPointer(output) {
            let n = Int(b.mNumberChannels)
            guard n > 0, let p = b.mData?.assumingMemoryBound(to: Float.self) else { continue }
            frames = min(frames, Int(b.mDataByteSize) / (MemoryLayout<Float>.size * n))
            for c in 0..<n where channels < Self.maxChannels {
                chanPtr[channels] = p + c
                chanStride[channels] = n
                channels += 1
            }
        }
        return (channels, frames == Int.max ? 0 : frames)
    }

    /// Die vier Bänder auf einen Kanal (transponierte Direktform II).
    private func filter(channel ch: Int, frames: Int) {
        guard let p = chanPtr[ch] else { return }
        let st = chanStride[ch], z = state + ch * SoundDSP.bandCount * 2
        for band in 0..<SoundDSP.bandCount {
            let k = coeffs[band]
            if k == .identity { continue }
            var z1 = z[band * 2], z2 = z[band * 2 + 1]
            for f in 0..<frames {
                let x = p[f * st]
                let y = k.b0 * x + z1
                z1 = k.b1 * x - k.a1 * y + z2
                z2 = k.b2 * x - k.a2 * y
                p[f * st] = y
            }
            z[band * 2] = z1.isFinite ? z1 : 0
            z[band * 2 + 1] = z2.isFinite ? z2 : 0
        }
    }

    /// Breite (nur Stereo), Pegel, Begrenzer – je Frame über alle Kanäle gekoppelt, damit das Stereobild steht.
    private func dynamics(channels: Int, frames: Int) {
        let stereo = channels >= 2 && width != 1
        for f in 0..<frames {
            if stereo, let l = chanPtr[0], let r = chanPtr[1] {
                let li = f * chanStride[0], ri = f * chanStride[1]
                let m = (l[li] + r[ri]) * 0.5, s = (l[li] - r[ri]) * 0.5 * width
                l[li] = m + s
                r[ri] = m - s
            }
            var peak: Float = 0
            for ch in 0..<channels {
                guard let p = chanPtr[ch] else { continue }
                let i = f * chanStride[ch], v = p[i] * drive
                p[i] = v.isFinite ? v : 0
                peak = max(peak, abs(p[i]))
            }
            limGain = SoundDSP.limiterGain(peak: peak, current: limGain, releaseCoef: releaseCoef)
            for ch in 0..<channels {
                guard let p = chanPtr[ch] else { continue }
                let i = f * chanStride[ch]
                p[i] = min(1, max(-1, p[i] * limGain))
            }
        }
    }

    private func recompute() {
        let s = SoundSettings(bass: Float(bitPattern: pBass.load(ordering: .relaxed)),
                              warmth: Float(bitPattern: pWarmth.load(ordering: .relaxed)),
                              vocals: Float(bitPattern: pVocals.load(ordering: .relaxed)),
                              brightness: Float(bitPattern: pBright.load(ordering: .relaxed)),
                              impact: Float(bitPattern: pImpact.load(ordering: .relaxed)))
        for i in 0..<SoundDSP.bandCount {
            coeffs[i] = SoundDSP.band(i, s, sampleRate: sampleRate)
            // Band ruht (Regler auf 0): alten Zustand löschen, sonst knackt es beim nächsten Einschalten.
            if coeffs[i] == .identity {
                for ch in 0..<Self.maxChannels { (state + (ch * SoundDSP.bandCount + i) * 2).update(repeating: 0, count: 2) }
            }
        }
        width = 1 + s.impact * SoundDSP.maxWidth
        drive = pow(10, s.impact * SoundDSP.impactDriveDB / 20)
    }

    private func reset() {
        wasEnabled = false
        limGain = 1
        state.update(repeating: 0, count: Self.maxChannels * SoundDSP.bandCount * 2)
    }
}
