import SwiftUI

/// Downloads in der Insel (G72, specs/2026-12-21-gnotchi-downloads.md): Stufe 1 = loadwlr. Ab Werk aus.
extension SettingsView {
    @ViewBuilder var downloadsRows: some View {
        toggleRow("Downloads aus loadwlr anzeigen", isOn: Binding(
            get: { model.downloads.enabled }, set: { model.downloads.enabled = $0 }))
        if model.downloads.enabled {
            toggleRow("Taste „Downloads“ in der großen Insel", isOn: Binding(
                get: { prefs.isRingButtonOn(.downloads) },
                set: { prefs.setRingButton(.downloads, on: $0); model.applyNotchSetting() }))
            colorRow("Farbe des Fortschritts", color: Binding(get: { model.downloads.color },
                                                            set: { model.downloads.color = $0 }))
        }
        // swiftlint:disable:next line_length
        note("Während loadwlr lädt, zeigt die Insel den Fortschritt, danach kurz „Fertig“. Ein Fehler bleibt stehen, bis du ihn anklickst; ein Klick holt loadwlr nach vorn. loadwlr meldet nur Nummer, Anteil und Zustand, nie Titel oder Adresse. Braucht loadwlr ab 0.4.0.",
             symbol: "arrow.down.circle", color: FamilyTheme.textSecondary)
    }
}
