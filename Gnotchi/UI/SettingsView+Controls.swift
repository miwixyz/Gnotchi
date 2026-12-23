import SwiftUI

/// Wie man die große Insel bedient. Gespeichert als zwei Schalter (`dock`, `ring`), damit ältere Einstellungen weiter gelten.
enum IslandControls: Hashable { case dock, ring, chips }

extension SettingsView {
    private var controls: Binding<IslandControls> {
        Binding(get: { prefs.dock ? .dock : (prefs.ring ? .ring : .chips) },
                set: { new in
                    prefs.dock = new == .dock
                    if new != .dock { prefs.ring = new == .ring }
                    model.applyNotchSetting()
                })
    }

    /// Schalter je Werkzeug; mit Leiste ohne Ablage und Zwischenablage (eigene Reiter).
    private var listedButtons: [RingButton] {
        RingButton.allCases.filter {
            !$0.alwaysOn && $0 != .terminal && !(prefs.dock && ($0 == .shelf || $0 == .clipboard))
        }
    }

    @ViewBuilder var controlsCard: some View {
        @Bindable var prefs = prefs
        // Werkzeuge der großen Insel: Leiste (0.66.0), Tasten-Ring (0.28.0) oder die alte Symbolleiste. Ein Schalter je Werkzeug.
        card("Bedienung der großen Insel") {
            row("Bedienung") {
                Picker("Bedienung", selection: controls) {
                    Text("Leiste mit Werkzeugseite").tag(IslandControls.dock)
                    Text("Tasten rundherum").tag(IslandControls.ring)
                    Text("Kleine Symbole").tag(IslandControls.chips)
                }
                .labelsHidden()
                .fixedSize()
            }
            if prefs.dock {
                toggleRow("Oben schwarz, unten Glas", isOn: $prefs.dockBlack)
                    .onChange(of: prefs.dockBlack) { model.applyNotchSetting() }
                note("Ablage und Zwischenablage haben eigene Reiter. Die Schalter unten bestimmen die Kacheln unter „Werkzeuge“.",
                     symbol: "info.circle", color: FamilyTheme.textSecondary)
            }
            if prefs.dock || prefs.ring {
                ForEach(listedButtons, id: \.self) { b in
                    toggleRow(b.label, isOn: Binding(
                        get: { prefs.isRingButtonOn(b) },
                        set: { on in
                            prefs.setRingButton(b, on: on)
                            // Mirror und Ablage sind harmlos und gehören zur Taste; Wetter (Netz) und Zwischenablage
                            // (liest mit) schaltest du bewusst in ihrem Reiter ein.
                            if on, b == .mirror { prefs.mirror = true }
                            if on, b == .shelf { prefs.shelf = true }
                            if on, b == .teleprompter { prefs.teleprompter = true }
                            model.applyNotchSetting()
                        }))
                }
                if prefs.isRingButtonOn(.mic) {
                    toggleRow("Mikrofon-Taste immer zeigen", isOn: $prefs.ringMicAlways)
                        .onChange(of: prefs.ringMicAlways) { model.applyNotchSetting() }
                    note("Ohne den Schalter erscheint die Taste nur, solange eine App das Mikrofon nutzt, und bleibt, solange es stumm ist.",
                         symbol: "info.circle", color: FamilyTheme.textSecondary)
                }
                if prefs.isRingButtonOn(.weather) && !prefs.weather {
                    note("Wetter ist aus: Die Taste erscheint, sobald du es weiter unten bei „Wetter“ einschaltest.",
                         symbol: "info.circle", color: FamilyTheme.textSecondary)
                }
                if prefs.isRingButtonOn(.sound) && !prefs.sound {
                    note("Klang ist aus: Die Taste erscheint, sobald du ihn im Reiter „Audio“ unter „Klang“ einschaltest.",
                         symbol: "info.circle", color: FamilyTheme.textSecondary)
                }
                if !prefs.dock && prefs.isRingButtonOn(.clipboard) && !prefs.clipboard {
                    note("Zwischenablage ist aus: Die Taste erscheint, sobald du sie im Reiter „Zwischenablage“ einschaltest.",
                         symbol: "info.circle", color: FamilyTheme.textSecondary)
                }
                note("Anheften und Einstellungen sind immer da.",
                     symbol: "info.circle", color: FamilyTheme.textSecondary)
            }
        }
    }
}
