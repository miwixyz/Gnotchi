import SwiftUI

/// Tasten-Ring (0.28.0): runde Glas-Tasten links, rechts und unten um die schwebende große Insel. Plätze und Randzugabe
/// rechnet `Ring` (getestet); hier nur das Zeichnen. Die Tasten sind Glas wie die Insel (Systemstil), keine
/// Nachbildung fremder Gestaltung.
extension IslandView {

    @ViewBuilder func ringLayer(_ ring: RingLayout) -> some View {
        let rects = Ring.rects(buttons: ring.buttons, island: ring.island)
        ForEach(ring.buttons, id: \.self) { b in
            if let r = rects[b] {
                RingButtonView(button: b, symbol: ringSymbol(b), selected: activity.ringSelected(b),
                               running: activity.ringRunning(b), count: b == .shelf ? activity.shelfItems.count : nil,
                               multicolor: b == .weather, dot: b == .mic ? .red : .orange,
                               onHover: { ringHover(b, inside: $0) }, action: { ringPress(b) })
                .offset(x: ring.margins.side + r.minX, y: r.minY)
                // Klappt die Insel unter der Maus zu, kommt kein onHover(false): Name nicht beim nächsten Öffnen stehen lassen.
                .onDisappear { if activity.ringHover == b { activity.ringHover = nil } }
            }
        }
        if let b = activity.ringHover, let r = rects[b] { ringHoverLabel(b, at: r, ring: ring) }
    }

    private func ringPress(_ b: RingButton) {
        activity.ringTap(b)
        if b == .settings || b == .screenshot || b == .quickEntry || b == .terminal || b == .teleprompter { onRingAction(b) }
    }

    /// Mauslage an die Insel weitergeben (hält sie offen) und merken, welche Taste darunter ist.
    private func ringHover(_ b: RingButton, inside: Bool) {
        onHover(inside)
        if inside { activity.ringHover = b } else if activity.ringHover == b { activity.ringHover = nil }
    }

    /// Name der Taste unter der Maus, innen an der Inselkante neben der Taste (im Panel, nie abgeschnitten). Ersetzt den
    /// System-Hinweistext, den macOS im Inselfenster nicht zeigt.
    private func ringHoverLabel(_ b: RingButton, at r: CGRect, ring: RingLayout) -> some View {
        let maxWidth: CGFloat = 160
        let label = Text(verbatim: b.label)
            .font(.system(size: 11, weight: .semibold)).foregroundStyle(.white)
            .lineLimit(1).truncationMode(.tail)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(Capsule().fill(.black.opacity(0.78)))
            .allowsHitTesting(false)
        let left = ring.margins.side + 6, right = ring.margins.side + ring.island.width - 6
        return Group {
            switch b.side {
            case .left:
                label.frame(width: maxWidth, alignment: .leading).position(x: left + maxWidth / 2, y: r.midY)
            case .right:
                label.frame(width: maxWidth, alignment: .trailing).position(x: right - maxWidth / 2, y: r.midY)
            case .bottomLeading, .bottomTrailing:
                let x = min(max(ring.margins.side + r.midX, left + maxWidth / 2), right - maxWidth / 2)
                label.frame(width: maxWidth).position(x: x, y: ring.island.height - 14)
            }
        }
        .accessibilityHidden(true)
    }

    private func ringSymbol(_ b: RingButton) -> String {
        switch b {
        case .timer: "timer"
        case .awake: activity.awake?.isActive == true ? "cup.and.saucer.fill" : "cup.and.saucer"
        case .mirror: "web.camera.fill"
        case .weather: activity.weather.map { Weather.symbol($0.code, day: $0.isDay) } ?? "cloud.sun"
        case .shelf: "tray.full.fill"
        case .clipboard: "doc.on.clipboard"
        case .quickEntry: "plus"
        case .mixer: "slider.horizontal.3"
        case .sound: "dial.medium"
        case .pin: activity.pinned ? "pin.fill" : "pin"
        case .mic: activity.mic.isMuted ? "mic.slash.fill" : "mic.fill"
        case .screenshot: "camera.viewfinder"
        case .speedtest: "speedometer"
        case .terminal: "terminal"
        case .teleprompter: "scroll"
        case .battery: "airpodspro"
        case .devices: "arrow.left.arrow.right.circle"
        case .downloads: "arrow.down.circle"
        case .accessories: "computermouse"
        case .settings: "gearshape"
        }
    }
}

/// Eine Taste: Glas-Kreis 40 pt. Gewählt = hellere Füllung, läuft = Punkt oben rechts, Ablage mit Zahl.
struct RingButtonView: View {
    let button: RingButton
    let symbol: String
    let selected: Bool
    let running: Bool
    var count: Int?
    var multicolor = false
    /// Farbe des Punkts „läuft“: orange, beim stummen Mikrofon rot.
    var dot: Color = .orange
    /// Mauslage an die Insel melden, damit der Weg Insel → Taste sie nicht zuklappt.
    let onHover: (Bool) -> Void
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .symbolRenderingMode(multicolor ? .multicolor : .monochrome)
                .foregroundStyle(selected ? Color.white : Color.white.opacity(0.88))
                .frame(width: Ring.button, height: Ring.button)
                .background(Circle().fill(.white.opacity(selected ? 0.24 : 0)))
                .glassEffect(.regular.tint(.black.opacity(DetachedIsland.glassTint)), in: Circle())
                .shadow(color: .black.opacity(0.22), radius: 8, y: 4)
                .overlay(alignment: .topTrailing) {
                    if running {
                        Circle().fill(dot).frame(width: 8, height: 8).offset(x: -4, y: 4)
                    }
                }
                .overlay(alignment: .bottomTrailing) {
                    if let count, count > 0 {
                        Text(verbatim: "\(min(count, 99))")
                            .font(.system(size: 10, weight: .bold)).foregroundStyle(.white)
                            .padding(.horizontal, 4).padding(.vertical, 2)
                            .background(Capsule().fill(.black.opacity(0.55)))
                            .offset(x: 2, y: 2)
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover(perform: onHover)
        .accessibilityLabel(Text(verbatim: button.label))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
