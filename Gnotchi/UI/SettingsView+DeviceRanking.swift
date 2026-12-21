import SwiftUI

/// Geräte-Rangfolge (21.12., specs/2026-12-21-gnotchi-geraeteprioritaet.md, G71): Einstellungen → Audio. Die Mixer-Favoriten
/// sind die Rangfolge: Platz 1 gewinnt. Ziehen mit Einfügelinie, Pfeile für Tastatur und Bedienungshilfen, Minus entfernt.
extension SettingsView {
    @ViewBuilder var deviceRankingCard: some View {
        card("Geräte-Rangfolge") {
            toggleRow("Ausgabe automatisch wählen", isOn: Binding(
                get: { model.deviceAuto.autoOutput }, set: { model.deviceAuto.autoOutput = $0 }))
            toggleRow("Mikrofon automatisch wählen", isOn: Binding(
                get: { model.deviceAuto.autoInput }, set: { model.deviceAuto.autoInput = $0 }))
            toggleRow("Taste „Geräte-Automatik“ in der großen Insel", isOn: Binding(
                get: { prefs.isRingButtonOn(.devices) },
                set: { prefs.setRingButton(.devices, on: $0); model.applyNotchSetting() }))
            if model.deviceAuto.autoInput, !(prefs.micCamera || prefs.meetingDuck) {
                // swiftlint:disable:next line_length
                note("Das Mikrofon wechselt gerade nie automatisch: Dafür muss Gnotchi sehen, ob eine App es nutzt. Schalte unter Aktivitäten „Mikrofon & Kamera anzeigen“ ein.",
                     symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
            }
            colorRow("Farbe des Hinweises", color: Binding(get: { model.deviceAuto.color },
                                                         set: { model.deviceAuto.color = $0 }))
            // swiftlint:disable:next line_length
            note("Wird ein Gerät angeschlossen oder getrennt, stellt Gnotchi auf das höchste angeschlossene Gerät der Liste um und zeigt kurz einen Hinweis mit „Zurück“. Wählst du selbst ein Gerät, bleibt es bis zum nächsten Anschließen oder Trennen. Das Mikrofon wechselt nie, solange eine App es nutzt. Apps mit eigener Geräteauswahl (Teams, Zoom) behalten ihr Gerät.",
                 symbol: "info.circle", color: FamilyTheme.textSecondary)
            DeviceRankingList(title: "Ausgabe", list: .output)
            DeviceRankingList(title: "Mikrofon", list: .input)
            note("Geräte kommen über „Favoriten …“ im Auswahlfeld des Mixers in die Liste, höchstens 6 je Liste.",
                 symbol: "star", color: FamilyTheme.textSecondary)
        }
    }
}

/// Eine Liste der Rangfolge. Gerätenamen nur von angeschlossenen Geräten (gespeichert sind nur UIDs); die Liste wird
/// alle 2 s frisch gelesen, solange die Einstellungen offen sind.
private struct DeviceRankingList: View {
    @Environment(AppModel.self) private var model
    let title: String
    let list: MixerFavorites.List
    @State private var devices: [OutputDevices.Device] = []
    /// Sicherung: zuletzt entfernte Einträge (gespeichert, überlebt Neustarts), neuester hinten.
    @State private var removed: [MixerFavorites.Removed] = []
    @State private var undoFull = false

    private var uids: [String] { list == .output ? model.mixer.outputFavorites : model.mixer.inputFavorites }

    var body: some View {
        VStack(alignment: .leading, spacing: FamilyTheme.Space.xs) {
            Text(title).font(FamilyTheme.font(.subheadline)).foregroundStyle(FamilyTheme.textSecondary)
            if uids.isEmpty {
                Text("Noch keine Favoriten.").font(FamilyTheme.font(.callout)).foregroundStyle(FamilyTheme.textSecondary)
            } else {
                List {
                    ForEach(Array(uids.enumerated()), id: \.element) { index, uid in
                        rankRow(index: index, uid: uid)
                    }
                    .onMove { from, to in
                        guard let f = from.first else { return }
                        model.mixer.setFavorites(DevicePriority.moved(uids, from: f, to: to), list)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .scrollDisabled(true)
                .frame(height: CGFloat(uids.count) * 34 + 4)
            }
            if let last = removed.last { undoRow(last) }
        }
        .padding(.top, FamilyTheme.Space.s)
        .task {
            while !Task.isCancelled {
                devices = list == .output ? OutputDevices.list() : MixerAudio.inputDevices()
                reloadRemoved()
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    private func reloadRemoved() {
        removed = MixerFavorites.removed(list, from: model.mixer.defaults).filter { !uids.contains($0.uid) }
    }

    /// „„AirPods Pro“ entfernt · Rückgängig“; bei mehreren holt jeder Klick den nächsten zurück.
    private func undoRow(_ last: MixerFavorites.Removed) -> some View {
        let name = devices.first { $0.uid == last.uid }?.name
        return VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: FamilyTheme.Space.s) {
            Image(systemName: "arrow.uturn.backward").foregroundStyle(FamilyTheme.textSecondary).accessibilityHidden(true)
            Text(verbatim: name.map { "„\($0)“ entfernt" } ?? "Nicht angeschlossenes Gerät entfernt")
                .lineLimit(1).truncationMode(.middle)
            if removed.count > 1 {
                Text(verbatim: "(noch \(removed.count - 1) davor)").foregroundStyle(FamilyTheme.textSecondary)
            }
            Spacer(minLength: FamilyTheme.Space.s)
            Button("Rückgängig") {
                if let restored = MixerFavorites.undo(uids, list, defaults: model.mixer.defaults) {
                    model.mixer.setFavorites(restored, list)
                    undoFull = false
                } else {
                    undoFull = uids.count >= MixerFavorites.maxPerList
                }
                reloadRemoved()
            }
            .buttonStyle(.borderless)
            }
            if undoFull {
                Text("Liste ist voll (höchstens \(MixerFavorites.maxPerList)). Erst ein Gerät entfernen.")
                    .font(FamilyTheme.font(.caption)).foregroundStyle(FamilyTheme.warning)
            }
        }
        .font(FamilyTheme.font(.callout))
    }

    private func rankRow(index: Int, uid: String) -> some View {
        let device = devices.first { $0.uid == uid }
        return HStack(spacing: FamilyTheme.Space.s) {
            Image(systemName: "line.3.horizontal").foregroundStyle(FamilyTheme.textSecondary).accessibilityHidden(true)
            Text(verbatim: "\(index + 1).").monospacedDigit().foregroundStyle(FamilyTheme.textSecondary)
            VStack(alignment: .leading, spacing: 1) {
                Text(verbatim: device?.name ?? "Nicht angeschlossen")
                    .foregroundStyle(device == nil ? FamilyTheme.textSecondary : FamilyTheme.textPrimary)
                    .lineLimit(1).truncationMode(.tail)
                if list == .input, device?.kind == .bluetooth {
                    Text("Musik klingt über diesen Kopfhörer schlechter, solange sein Mikrofon gewählt ist.")
                        .font(FamilyTheme.font(.caption)).foregroundStyle(FamilyTheme.warning)
                }
            }
            Spacer(minLength: FamilyTheme.Space.s)
            // Am Rand ausgeblendet statt gesperrt (Platz bleibt, nichts springt).
            arrow("chevron.up", "Nach oben", shown: index > 0) { step(index, up: true) }
            arrow("chevron.down", "Nach unten", shown: index < uids.count - 1) { step(index, up: false) }
            Button { model.mixer.setFavorites(uids.filter { $0 != uid }, list); reloadRemoved() } label: { Image(systemName: "minus.circle") }
                .buttonStyle(.borderless).accessibilityLabel("Aus der Liste entfernen")
        }
        .frame(minHeight: 30)
        .listRowBackground(Color.clear)
    }

    private func arrow(_ symbol: String, _ label: String, shown: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: symbol) }
            .buttonStyle(.borderless).accessibilityLabel(label)
            .opacity(shown ? 1 : 0).allowsHitTesting(shown).accessibilityHidden(!shown)
    }

    private func step(_ index: Int, up: Bool) {
        model.mixer.setFavorites(DevicePriority.stepped(uids, index: index, up: up), list)
    }
}
