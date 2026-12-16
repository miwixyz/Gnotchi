import SwiftUI

/// Einstellungen als eigenes Fenster, gleiche Bausteine wie Seam (Verlauf, weiße Karten, Titel in
/// der Karte, Plus Jakarta Sans) statt Apples grauem Formular.
struct SettingsView: View {
    @Environment(AppModel.self) var model
    @Environment(Preferences.self) var prefs
    /// Autostart-Zustand: von macOS gelesen, nicht gespiegelt (siehe LoginItem). Seam-Code-Audit
    /// 09.10. (C3): vorher wurde ein Fehler verworfen und „Freigabe nötig“ als „aus“ gezeigt.
    @State var login = LoginItem.state
    @State var loginError: String?
    /// Ergebnis von „Plugin installieren“ (Stream Deck, G59).
    @State var deckInstallResult: Result<Void, DeckLink.InstallError>?
    /// Zuletzt gewählter Reiter (Michael 22.10.: Fenster war zu lang → Reiter oben wie Safari/Mail).
    @AppStorage("settingsTab") private var tab: Tab = .general

    enum Tab: String, CaseIterable, Identifiable {
        case general, playback, audio, activities, keys, notify, shelf, clipboard
        var id: Self { self }

        var title: String {
            switch self {
            case .general: "Allgemein"
            case .playback: "Wiedergabe"
            case .audio: "Audio"
            case .activities: "Aktivitäten"
            case .keys: "Tasten"
            case .notify: "Mitteilungen"
            case .shelf: "Ablage"
            case .clipboard: "Zwischenablage"
            }
        }

        var symbol: String {
            switch self {
            case .general: "gearshape"
            case .playback: "music.note"
            case .audio: "speaker.wave.2"
            case .activities: "square.stack.3d.up"
            case .keys: "circle.grid.2x2"
            case .notify: "bell.badge"
            case .shelf: "tray.full"
            case .clipboard: "doc.on.clipboard"
            }
        }
    }

    @State private var contentHeight: CGFloat = 400

    /// Sichtbarer Bildschirm minus Titelleiste (~30), Reiterleiste (~90) und Rand zum Dock/Menüleiste.
    static var maxContentHeight: CGFloat {
        let screen = NSScreen.main?.visibleFrame.height ?? 800
        return max(300, screen - 200)
    }

    var body: some View {
        VStack(spacing: 0) {
            tabBar
            // Höhe = Inhalt, aber höchstens der sichtbare Bildschirm (abzüglich Titelleiste und Reiter): sonst ragte
            // das Fenster bei langen Reitern (Aktivitäten) unten heraus und war nicht veränderbar (Michael 15.11.).
            ScrollView {
                VStack(alignment: .leading, spacing: FamilyTheme.Space.m) {
                    switch tab {
                    case .general: generalTab
                    case .playback: playbackTab
                    case .audio: audioTab
                    case .activities: activitiesTab
                    case .keys: keysTab
                    case .notify: notifyCard
                    case .shelf: shelfTab
                    case .clipboard: clipboardTab
                    }
                }
                .padding(FamilyTheme.Space.l)
                .frame(maxWidth: .infinity, alignment: .leading)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(height: max(1, min(contentHeight, Self.maxContentHeight)))
        }
        .frame(width: 600)   // 0.31.0: acht Reiter (0.11.0: sieben bei 540, vorher 440 bei sechs)
        .font(FamilyTheme.font(.body))
        .foregroundStyle(FamilyTheme.textPrimary)
        .tint(FamilyTheme.accent)
        .fixedSize(horizontal: false, vertical: true)
        .familyBackground()
        .onAppear {
            login = LoginItem.state
            model.recheckNotch()
        }
    }

    /// Reiterleiste oben (Symbol über Titel), wie die Einstellungen von Safari und Mail.
    /// Porter-Optik (13.11.2026): die Auswahl-Platte gleitet auf zwei Federn zum neuen Reiter,
    /// ein Hover-Schatten gleitet über die übrigen.
    private var tabBar: some View {
        SlidingPicker(Tab.allCases, selection: $tab, height: 48, cornerRadius: 9, track: false,
                      segmentPadding: 6) { t, _ in
            VStack(spacing: 3) {
                Image(systemName: t.symbol).font(.system(size: 17, weight: .medium)).frame(height: 20)
                Text(t.title).font(FamilyTheme.font(.caption, weight: .medium)).lineLimit(1).fixedSize()
            }
            // Breite nach Text statt fest 74 pt: „Zwischenablage“ war abgeschnitten (Fensterbild 28.10., G45).
            .frame(minWidth: 50, maxHeight: 48)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(t.title))
        }
        .padding(.top, FamilyTheme.Space.m)
        .frame(maxWidth: .infinity)
    }

    /// „Sofort“, „0,3 s“, „0,6 s“, „1 s“ – deutsches Komma, ganze Sekunden ohne Nachkommastelle.
    /// Auswahl einer Verzögerung als Segmente („Sofort“, „0,3 s“ …).
    func delayPicker(_ title: String, _ selection: Binding<TimeInterval>, _ choices: [TimeInterval]) -> some View {
        Picker(title, selection: selection) {
            ForEach(choices, id: \.self) { d in Text(verbatim: Self.delayLabel(d)).tag(d) }
        }
        .labelsHidden()
        .pickerStyle(.segmented)
        .fixedSize()
    }

    nonisolated static func delayLabel(_ seconds: TimeInterval) -> String {
        guard seconds > 0 else { return "Sofort" }
        let text = seconds == seconds.rounded() ? String(Int(seconds)) : String(format: "%.1f", seconds)
        return text.replacingOccurrences(of: ".", with: ",") + " s"
    }

    // MARK: - Bausteine (aus Seams SettingsView, 18.10.)

    func card<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(FamilyTheme.font(.headline))
                .foregroundStyle(FamilyTheme.textPrimary)
                .padding(.bottom, FamilyTheme.Space.xs)
            content()
        }
        .padding(FamilyTheme.Space.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .familyCard(radius: FamilyTheme.Radius.tile)
    }

    func row<Control: View>(_ title: String?, @ViewBuilder control: () -> Control) -> some View {
        HStack(spacing: FamilyTheme.Space.m) {
            if let title {
                Text(title).foregroundStyle(FamilyTheme.textPrimary)
                Spacer(minLength: FamilyTheme.Space.m)
            }
            control()
        }
        .frame(minHeight: 34)
    }

    func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
        row(title) {
            Toggle(title, isOn: isOn)
                .labelsHidden()
                .toggleStyle(FamilySwitchStyle())
        }
    }

    /// Schalter mit fremdem Text (App-Name): `Text(verbatim:)`, nie Übersetzungsschlüssel oder Markdown.
    func toggleRow(verbatim title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: FamilyTheme.Space.m) {
            Text(verbatim: title).foregroundStyle(FamilyTheme.textPrimary).lineLimit(1).truncationMode(.tail)
            Spacer(minLength: FamilyTheme.Space.m)
            Toggle(isOn: isOn) { Text(verbatim: title) }
                .labelsHidden()
                .toggleStyle(FamilySwitchStyle())
        }
        .frame(minHeight: 34)
    }

    /// `Text(verbatim:)`: Hinweise können App-Namen enthalten (Automation verweigert) – nie als
    /// Markdown oder Übersetzungsschlüssel lesen.
    func note(_ text: String, symbol: String, color: Color) -> some View {
        Label { Text(verbatim: text) } icon: { Image(systemName: symbol) }
            .font(FamilyTheme.font(.callout))
            .foregroundStyle(color)
            .padding(.vertical, FamilyTheme.Space.xs)
    }

    var divider: some View {
        Rectangle().fill(FamilyTheme.cardStroke).frame(height: 0.8)
    }
}

/// Knopf in einer Karte (aus Seam): Kartenrand-Ton, Radius 9, beim Überfahren Akzent.
struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        CardButtonLabel(configuration: configuration)
    }
}

private struct CardButtonLabel: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled
    @State private var hovered = false

    var body: some View {
        let active = hovered && isEnabled
        configuration.label
            .font(FamilyTheme.font(.callout, weight: .medium))
            .foregroundStyle(active ? FamilyTheme.accent : FamilyTheme.textPrimary)
            .padding(.horizontal, FamilyTheme.Space.m)
            .frame(minHeight: 28)
            .background {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(active ? FamilyTheme.accent.opacity(0.14) : FamilyTheme.cardStroke.opacity(0.45))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(active ? FamilyTheme.accent.opacity(0.6) : .clear, lineWidth: 1)
            }
            .opacity(isEnabled ? (configuration.isPressed ? 0.6 : 1) : 0.4)
            .contentShape(Rectangle())
            .onHover { hovered = $0 }
    }
}

/// Eigener Schalter: Apples `.switch` wird grau, sobald das Fenster nicht aktiv ist
/// (gemessen 09.10. im Vorschau-Render und in Michaels Screenshot, Seam) — das Gnotchi-Fenster
/// hat nur eigene Bedienelemente und sieht immer gleich aus. Für VoiceOver bleibt es ein Toggle.
struct FamilySwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        FamilySwitch(configuration: configuration)
    }
}

private struct FamilySwitch: View {
    let configuration: ToggleStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let on = configuration.isOn
        Capsule()
            .fill(on ? FamilyTheme.accent : FamilyTheme.textSecondary.opacity(0.28))
            .frame(width: 34, height: 20)
            .overlay(alignment: on ? .trailing : .leading) {
                Circle()
                    .fill(.white)
                    .shadow(color: .black.opacity(0.2), radius: 1.5, y: 1)
                    .padding(2)
            }
            .animation(.snappy(duration: 0.18), value: on)
            .opacity(isEnabled ? 1 : 0.4)
            .contentShape(Capsule())
            .onTapGesture { if isEnabled { configuration.isOn.toggle() } }
            .accessibilityRepresentation {
                Toggle(isOn: configuration.$isOn) { configuration.label }
            }
    }
}
