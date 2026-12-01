import AppKit
import SwiftUI

/// Teleprompter-Fenster: oben Text und Regler, darunter der Lauftext im Weltraum-Look (Sternenhimmel, gelbe Schrift,
/// nach hinten gekippt). Die dünne Linie in der Mitte zeigt, wo man gerade liest; sie liegt flach über dem Lauftext.
struct TeleprompterView: View {
    @Bindable var model: TeleprompterModel
    @State private var editing = true

    var body: some View {
        VStack(spacing: 0) {
            controls
            if editing { editor }
            crawl
        }
        .background(Color.black.opacity(model.translucent ? 0.45 : 1))
        .preferredColorScheme(.dark)
    }

    // MARK: Bedienleiste

    private var controls: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                Button { model.toggle() } label: {
                    Label(model.isRunning ? "Pause" : "Start", systemImage: model.isRunning ? "pause.fill" : "play.fill")
                        .frame(minWidth: 70)
                }
                .disabled(!model.hasText)
                Button { model.rewind() } label: { Label("Zum Anfang", systemImage: "backward.end.fill") }
                Spacer()
                Toggle("Schräg", isOn: $model.tilted).toggleStyle(.switch).controlSize(.small)
                Toggle("Durchsichtig", isOn: $model.translucent).toggleStyle(.switch).controlSize(.small)
                Button { withAnimation(.easeInOut(duration: 0.2)) { editing.toggle() } } label: {
                    Label(editing ? "Text ausblenden" : "Text bearbeiten",
                          systemImage: editing ? "chevron.up" : "square.and.pencil")
                }
            }
            HStack(spacing: 18) {
                colorRow
                Spacer(minLength: 0)
            }
            HStack(spacing: 18) {
                slider("Tempo", value: Binding(get: { model.speed }, set: { model.setSpeed($0) }),
                       range: TeleprompterModel.speedRange, symbol: "hare")
                slider("Schrift", value: $model.fontSize, range: TeleprompterModel.fontRange, symbol: "textformat.size")
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 30)   // Platz für die Fensterknöpfe (durchgehender Inhalt unter der Titelleiste)
        .padding(.bottom, 10)
    }

    static func color(_ c: TeleprompterModel.TextColor) -> Color { Color(red: c.red, green: c.green, blue: c.blue) }

    /// Schriftfarbe: Schnellwahl als runde Felder, dazu die freie Farbauswahl von macOS.
    private var colorRow: some View {
        HStack(spacing: 8) {
            Image(systemName: "paintpalette").foregroundStyle(.secondary).frame(width: 18)
            Text("Farbe").foregroundStyle(.secondary)
            ForEach(TeleprompterModel.TextColor.presets, id: \.name) { preset in
                Button { model.textColor = preset.color } label: {
                    Circle()
                        .fill(Self.color(preset.color))
                        .frame(width: 18, height: 18)
                        .overlay(Circle().strokeBorder(Color.white.opacity(model.textColor == preset.color ? 0.95 : 0.2),
                                                       lineWidth: model.textColor == preset.color ? 2 : 1))
                }
                .buttonStyle(.plain)
                .help(preset.name)
                .accessibilityLabel(preset.name)
            }
            ColorPicker("Eigene Farbe", selection: Binding(
                get: { Self.color(model.textColor) },
                set: { picked in
                    guard let rgb = NSColor(picked).usingColorSpace(.sRGB) else { return }
                    model.textColor = .init(red: rgb.redComponent, green: rgb.greenComponent, blue: rgb.blueComponent)
                }), supportsOpacity: false)
                .labelsHidden()
                .help("Eigene Farbe")
        }
        .font(.system(size: 12))
    }

    private func slider(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, symbol: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol).foregroundStyle(.secondary).frame(width: 18)
            Text(title).foregroundStyle(.secondary)
            Slider(value: value, in: range)
            Text(verbatim: "\(Int(value.wrappedValue))").monospacedDigit().foregroundStyle(.secondary)
                .frame(width: 32, alignment: .trailing)
        }
        .font(.system(size: 12))
    }

    private var editor: some View {
        TextEditor(text: $model.text)
            .font(.system(size: 14))
            .scrollContentBackground(.hidden)
            .padding(8)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))
            .overlay(alignment: .topLeading) {
                if model.text.isEmpty {
                    Text("Text hier einfügen …").foregroundStyle(.tertiary).padding(.horizontal, 13).padding(.top, 8)
                        .allowsHitTesting(false)
                }
            }
            .frame(height: 130)
            .padding(.horizontal, 14)
            .padding(.bottom, 10)
    }

    // MARK: Lauftext

    private var crawl: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                StarField().opacity(model.translucent ? 0.5 : 1)
                TimelineView(.animation(paused: !model.isRunning)) { context in
                    let offset = model.offset(at: context.date)
                    let atEnd = model.isAtEnd(at: context.date)
                    Text(model.text)
                        .font(.system(size: model.fontSize, weight: .bold))
                        .multilineTextAlignment(.center)
                        .lineSpacing(model.fontSize * 0.15)
                        .foregroundStyle(Self.color(model.textColor))
                        .shadow(color: .black.opacity(0.6), radius: 2)
                        .frame(width: size.width * (model.tilted ? 0.62 : 0.8))
                        .fixedSize(horizontal: false, vertical: true)
                        .onGeometryChange(for: Double.self) { Double($0.size.height) } action: { model.contentHeight = $0 }
                        // Oberkante des Textes startet an der Lese-Linie und läuft nach oben weg.
                        .offset(y: size.height / 2 - offset)
                        .frame(width: size.width, height: size.height, alignment: .top)
                        .onChange(of: atEnd) { _, reached in if reached { model.pause() } }
                }
                .rotation3DEffect(.degrees(model.tilted ? 42 : 0), axis: (x: 1, y: 0, z: 0),
                                  anchor: .center, perspective: 1.2)
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0),
                                             .init(color: .black, location: 0.22),
                                             .init(color: .black, location: 1)],
                                     startPoint: .top, endPoint: .bottom))
                // Lese-Linie: dünn, flach, genau in der Mitte.
                Rectangle()
                    .fill(Color.white.opacity(0.35))
                    .frame(height: 1)
                    .position(x: size.width / 2, y: size.height / 2)
                    .allowsHitTesting(false)
                if !model.hasText {
                    Text("Oben Text einfügen, dann Start oder ⌥⇧Leertaste.")
                        .font(.system(size: 15)).foregroundStyle(.secondary)
                }
            }
            .clipped()
        }
    }
}

/// Fester Sternenhimmel: gleiche Sterne bei jedem Zeichnen (eigener Zufallsgenerator mit festem Startwert).
private struct StarField: View {
    var body: some View {
        Canvas { ctx, size in
            var seed: UInt64 = 0x5EED_1977
            func next() -> Double {
                seed = seed &* 6364136223846793005 &+ 1442695040888963407
                return Double(seed >> 11) / Double(1 << 53)
            }
            let count = Int(size.width * size.height / 2600)
            for _ in 0..<count {
                let x = next() * size.width, y = next() * size.height
                let r = 0.4 + next() * 1.1
                ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)),
                         with: .color(.white.opacity(0.25 + next() * 0.6)))
            }
        }
        .allowsHitTesting(false)
    }
}
