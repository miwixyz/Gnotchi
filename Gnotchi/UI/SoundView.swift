import SwiftUI

/// Klang (0.59.0, specs/2026-12-16-gnotchi-klang.md, G69): Kurve und fünf Regler groß in der Insel. Die Kurve kommt allein
/// aus den Reglern (kein Pegel, kein Spektrum). App-Namen vergibt das System → `verbatim`.
struct SoundView: View {
    let model: MixerModel
    let color: TeleprompterModel.TextColor

    private var tint: Color { Color(red: color.red, green: color.green, blue: color.blue) }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                statusLine
                SoundCurve(settings: model.sound, tint: tint)
                    .frame(height: 120)
                    .accessibilityLabel(Text(verbatim: "Klangkurve"))
                Button("Zurücksetzen") { model.setSound(.neutral) }
                    .buttonStyle(.borderless).font(.system(size: 12))
                    .foregroundStyle(FamilyTheme.textSecondary)
                    .disabled(model.sound.isNeutral)
            }
            .frame(width: 250)
            VStack(spacing: 6) {
                row("Bass", symbol: "speaker.wave.3.fill", value: \.bass, range: -1...1)
                row("Wärme", symbol: "flame", value: \.warmth, range: -1...1)
                row("Stimme", symbol: "person.wave.2", value: \.vocals, range: -1...1)
                row("Helligkeit", symbol: "sparkles", value: \.brightness, range: -1...1)
                Divider().opacity(0.4)
                row("Impact", symbol: "bolt.fill", value: \.impact, range: 0...1)
            }
        }
        .frame(maxHeight: IslandGeometry.soundHeight - 24, alignment: .top)
    }

    /// Worauf der Klang gerade wirkt – oder warum nicht (nie still).
    @ViewBuilder private var statusLine: some View {
        switch model.soundStatus {
        case .active(let name):
            Label { Text(verbatim: "Wirkt auf \(name)").lineLimit(1) } icon: { Image(systemName: "dial.medium.fill").foregroundStyle(tint) }
                .font(.system(size: 12, weight: .medium)).foregroundStyle(.white)
        case .off:
            hint("Klang ist aus. Einschalten unter Einstellungen → Audio → Klang.")
        case .noSource:
            hint("Keine Musik in der Insel. Der Klang wirkt auf die App, die gerade spielt.")
        case .waiting(let name):
            hint("\(name) spielt gerade nicht. Der Klang setzt ein, sobald Ton kommt.")
        case .notTappable(let name):
            hint("\(name) spielt auf mehreren Geräten gleichzeitig. Dann lässt sich der Klang nicht anwenden.", warn: true)
        case .failed(let name, let f):
            VStack(alignment: .leading, spacing: 4) {
                hint(Self.failureText(name, f), warn: true)
                Button("Erneut versuchen") { model.retrySound() }.buttonStyle(.borderless).font(.system(size: 12))
            }
        }
    }

    private func hint(_ text: String, warn: Bool = false) -> some View {
        Text(verbatim: text).font(.system(size: 11)).foregroundStyle(warn ? FamilyTheme.warning : FamilyTheme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    static func failureText(_ name: String, _ f: AppTapEngine.Failure) -> String {
        switch f {
        case .noSignal: "Bei \(name) kam kein Ton an, sie spielt unverändert. Fehlt die Freigabe: Systemeinstellungen → Datenschutz & Sicherheit → „Aufnahme von Bildschirm & Systemaudio“ → „+“ → Gnotchi."
        case .setup: "Klang für \(name) ließ sich nicht starten. Die App spielt unverändert."
        case .tooMany: "Zu viele Abgriffe gleichzeitig (höchstens \(AppTapEngine.maxTaps)). \(name) spielt unverändert."
        case .noTarget: "\(name) gibt gerade keinen Ton aus."
        case .reset: "Gerät gewechselt, der Klang wird neu angelegt."
        }
    }

    private func row(_ title: String, symbol: String, value: WritableKeyPath<SoundSettings, Float>,
                     range: ClosedRange<Double>) -> some View {
        let v = Double(model.sound[keyPath: value])
        return HStack(spacing: 8) {
            Image(systemName: symbol).font(.system(size: 11)).foregroundStyle(FamilyTheme.textSecondary).frame(width: 18)
            Text(verbatim: title).font(.system(size: 12)).foregroundStyle(.white).frame(width: 66, alignment: .leading)
            Slider(value: Binding(get: { v }, set: { new in
                var s = model.sound
                s[keyPath: value] = Float(Self.snap(new))
                model.setSound(s)
            }), in: range)
            .tint(tint)
            .accessibilityLabel(Text(verbatim: title))
            Text(verbatim: Self.percent(v, signed: range.lowerBound < 0)).font(.system(size: 11)).monospacedDigit()
                .foregroundStyle(FamilyTheme.textSecondary).frame(width: 42, alignment: .trailing)
        }
    }

    /// Nahe 0 rastet auf 0 ein: neutral ist leicht wiederzufinden.
    nonisolated static func snap(_ v: Double) -> Double { abs(v) < 0.04 ? 0 : v }

    nonisolated static func percent(_ v: Double, signed: Bool) -> String {
        let p = Int((v * 100).rounded())
        return signed && p > 0 ? "+\(p) %" : "\(p) %"
    }
}

/// Frequenzgang 20 Hz … 20 kHz, ±12 dB. Mittellinie = unverändert.
struct SoundCurve: View {
    let settings: SoundSettings
    let tint: Color
    nonisolated static let rangeDB = 12.0

    var body: some View {
        Canvas { ctx, size in
            let pts = SoundDSP.response(settings, points: 80)
            func y(_ db: Double) -> CGFloat {
                let clamped = max(-Self.rangeDB, min(Self.rangeDB, db))
                return size.height / 2 - CGFloat(clamped / Self.rangeDB) * (size.height / 2 - 4)
            }
            var grid = Path()
            for db in [-6.0, 0, 6] { grid.move(to: CGPoint(x: 0, y: y(db))); grid.addLine(to: CGPoint(x: size.width, y: y(db))) }
            ctx.stroke(grid, with: .color(.white.opacity(0.12)), lineWidth: 0.5)
            var line = Path(), fill = Path()
            for (i, p) in pts.enumerated() {
                let pt = CGPoint(x: size.width * CGFloat(i) / CGFloat(pts.count - 1), y: y(p.db))
                if i == 0 { line.move(to: pt); fill.move(to: CGPoint(x: 0, y: y(0))); fill.addLine(to: pt) } else {
                    line.addLine(to: pt); fill.addLine(to: pt)
                }
            }
            fill.addLine(to: CGPoint(x: size.width, y: y(0)))
            fill.closeSubpath()
            ctx.fill(fill, with: .color(tint.opacity(0.18)))
            ctx.stroke(line, with: .color(tint), lineWidth: 2)
        }
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(.white.opacity(0.05)))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(alignment: .bottom) {
            HStack { Text(verbatim: "Tiefen"); Spacer(); Text(verbatim: "Höhen") }
                .font(.system(size: 9)).foregroundStyle(FamilyTheme.textSecondary).padding(.horizontal, 6).padding(.bottom, 3)
        }
    }
}

extension MixerModel.SoundStatus {
    /// Für das Protokoll: Art ohne App-Namen (G8).
    var kind: String {
        switch self {
        case .off: "aus"
        case .noSource: "keine Musik"
        case .waiting: "wartet auf Ton"
        case .active: "aktiv"
        case .notTappable: "nicht abgreifbar"
        case .failed(_, let f): "gescheitert (\(f))"
        }
    }
}

extension MixerModel {
    /// Was der Klang gerade tut – für die Ansicht, nie still.
    enum SoundStatus: Equatable {
        case off
        /// Keine Musik in der Insel.
        case noSource
        /// Die Musik-App gibt gerade keinen Ton aus.
        case waiting(String)
        case active(String)
        /// App spielt auf mehreren Geräten oder hat keinen Audio-Prozess: kein Abgriff möglich.
        case notTappable(String)
        case failed(String, AppTapEngine.Failure)

        var isActive: Bool { if case .active = self { true } else { false } }
        var appName: String? {
            switch self {
            case .off, .noSource: nil
            case .waiting(let n), .active(let n), .notTappable(let n), .failed(let n, _): n
            }
        }
    }
}
