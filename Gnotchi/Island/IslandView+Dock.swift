import SwiftUI

/// Leiste und Werkzeugseite der großen Insel (0.66.0). Plätze rechnet `Dock` (getestet). Namen stehen immer dabei, weil das
/// Inselfenster keine System-Hinweistexte zeigt.
extension IslandView {

    @ViewBuilder func dockLayer(_ ring: RingLayout) -> some View {
        if let r = ring.dock {
            HStack(spacing: 0) {
                ForEach(DockTab.allCases, id: \.self) { tab in
                    DockTabView(symbol: dockSymbol(tab), label: dockLabel(tab), selected: activity.dockSelected == tab,
                                count: tab == .shelf ? activity.shelfItems.count : 0,
                                running: tab == .tools && activity.toolsRunning) {
                        onDockTap()
                        activity.dockTap(tab)
                    }
                }
            }
            .padding(Dock.inset)
            .frame(width: r.width, height: r.height)
            .background { if activity.dockBlack { Capsule().fill(.black.opacity(0.55)) } }
            .glassEffect(.regular.tint(.black.opacity(DetachedIsland.glassTint)), in: Capsule())
            .shadow(color: .black.opacity(0.22), radius: 8, y: 4)
            .contentShape(Capsule())
            .onHover(perform: onHover)
            .offset(x: r.minX, y: r.minY)
        }
    }

    private func dockLabel(_ tab: DockTab) -> String {
        switch tab {
        case .home: activity.dockHomeLabel
        case .shelf: "Ablage"
        case .clipboard: "Zwischenablage"
        case .tools: "Werkzeuge"
        }
    }

    private func dockSymbol(_ tab: DockTab) -> String {
        switch tab {
        case .home: activity.media.isVisible ? "music.note" : "house.fill"
        case .shelf: "tray.full.fill"
        case .clipboard: "doc.on.clipboard"
        case .tools: "square.grid.2x2.fill"
        }
    }

    /// Schwarz oben, nach unten in das Glas der Insel auslaufend.
    @ViewBuilder var dockBackdrop: some View {
        if activity.dockEnabled && activity.dockBlack {
            LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black.opacity(0.88), location: 0.5),
                                   .init(color: .black.opacity(0.4), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder func dockPage(_ page: DockPage) -> some View {
        switch page {
        case .tools: toolsPage
        case .shelf:
            DockEmpty(symbol: "tray", title: "Die Ablage ist leer", text: "Zieh Dateien auf die Insel, dann liegen sie hier.")
        case .clipboard:
            DockEmpty(symbol: "doc.on.clipboard", title: "Die Zwischenablage ist aus",
                      text: "Du schaltest sie in den Einstellungen im Reiter „Zwischenablage“ ein.",
                      action: "Einstellungen", onTap: { onRingAction(.settings) })
        case .idle:
            DockEmpty(symbol: "music.note", title: "Gerade läuft nichts", text: "Musik, Termine und Timer erscheinen hier.")
        }
    }

    private var toolsPage: some View {
        let tools = activity.toolButtons
        return VStack(spacing: 8) {
            HStack(spacing: 4) {
                Text(verbatim: "Werkzeuge").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                Spacer()
                headerButton(.pin)
                headerButton(.settings)
            }
            .frame(height: 28)
            GeometryReader { geo in
                let h = Dock.tileHeight(count: tools.count, available: geo.size.height)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dock.tileSpacing), count: Dock.columns),
                          spacing: Dock.tileSpacing) {
                    ForEach(tools, id: \.self) { b in
                        ToolTile(button: b, symbol: ringSymbol(b), running: activity.ringRunning(b), multicolor: b == .weather,
                                 dot: b == .mic ? .red : .orange, height: h) { ringPress(b) }
                    }
                }
            }
        }
        .padding(EdgeInsets(top: 10, leading: 16, bottom: 14, trailing: 16))
        .transition(.opacity)
    }

    private func headerButton(_ b: RingButton) -> some View {
        Button { ringPress(b) } label: {
            HStack(spacing: 5) {
                Image(systemName: ringSymbol(b)).font(.system(size: 12, weight: .semibold))
                Text(verbatim: b == .pin && activity.pinned ? "Lösen" : b.label).font(.system(size: 11, weight: .medium))
            }
            .foregroundStyle(.white.opacity(0.9))
            .padding(.horizontal, 10).frame(height: 26)
            .background(Capsule().fill(.white.opacity(b == .pin && activity.pinned ? 0.24 : 0.1)))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct DockTabView: View {
    let symbol: String
    let label: String
    let selected: Bool
    let count: Int
    let running: Bool
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 16, weight: .semibold)).frame(height: 19)
                    .overlay(alignment: .topTrailing) {
                        if count > 0 {
                            Text(verbatim: "\(min(count, 99))").font(.system(size: 9, weight: .bold)).foregroundStyle(.black)
                                .padding(.horizontal, 4).frame(minWidth: 14, minHeight: 13)
                                .background(Capsule().fill(.white)).fixedSize().offset(x: 13, y: -3)
                        } else if running {
                            Circle().fill(.orange).frame(width: 6, height: 6).offset(x: 7, y: -1)
                        }
                    }
                Text(verbatim: label).font(.system(size: 10, weight: .medium)).lineLimit(1)
            }
            .foregroundStyle(.white.opacity(selected ? 1 : 0.72))
            .frame(width: Dock.tab.width, height: Dock.tab.height)
            .background(Capsule().fill(.white.opacity(selected ? 0.2 : (hovering ? 0.09 : 0))))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .accessibilityLabel(Text(verbatim: count > 0 ? "\(label), \(count)" : label))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct ToolTile: View {
    let button: RingButton
    let symbol: String
    let running: Bool
    let multicolor: Bool
    let dot: Color
    let height: CGFloat
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        Button(action: action) {
            VStack(spacing: height < 60 ? 3 : 7) {
                Image(systemName: symbol).font(.system(size: height < 60 ? 16 : 20, weight: .medium))
                    .symbolRenderingMode(multicolor ? .multicolor : .monochrome)
                    .frame(height: height < 60 ? 19 : 24)
                Text(verbatim: button.tileLabel).font(.system(size: 10.5, weight: .medium)).lineLimit(1).minimumScaleFactor(0.85)
                    .padding(.horizontal, 3)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity).frame(height: height)
            .background(shape.fill(.white.opacity(hovering ? 0.17 : 0.09)))
            .overlay(alignment: .topTrailing) {
                if running { Circle().fill(dot).frame(width: 7, height: 7).padding(7) }
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .accessibilityLabel(Text(verbatim: button.label))
    }
}

extension RingButton {
    /// Kurzer Name für die 88 pt breite Kachel.
    var tileLabel: String {
        switch self {
        case .speedtest: "Netztest"
        case .devices: "Automatik"
        case .screenshot: "Bildschirmfoto"
        case .mic: "Mikro stumm"
        default: label
        }
    }
}

private struct DockEmpty: View {
    let symbol: String
    let title: String
    let text: String
    var action: String?
    var onTap: () -> Void = {}

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: symbol).font(.system(size: 26, weight: .medium)).foregroundStyle(.secondary).padding(.bottom, 2)
            Text(verbatim: title).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
            Text(verbatim: text).font(.system(size: 12)).foregroundStyle(.secondary)
            if let action {
                Button(action: onTap) {
                    Text(verbatim: action).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(Capsule().fill(.white.opacity(0.18))).contentShape(Capsule())
                }
                .buttonStyle(.plain).padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .transition(.opacity)
    }
}
