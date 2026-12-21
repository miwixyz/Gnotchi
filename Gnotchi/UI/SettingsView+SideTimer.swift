import SwiftUI

/// Timer neben der Musik (21.12., specs/2026-12-21-gnotchi-aktivitaet-waehlen-kombinieren.md): Schalter und Farbe.
/// Keine Taste im Ring: Die Wahl betrifft eine laufende Aktivität (begründete Ausnahme der Dauerregel 01.12.).
extension SettingsView {
    @ViewBuilder var sideTimerRows: some View {
        toggleRow("Timer neben der Musik zeigen", isOn: Binding(
            get: { prefs.timerBesideMusic },
            set: { prefs.timerBesideMusic = $0; model.applyNotchSetting() }))
        colorRow("Farbe der Timer-Zeit", color: Binding(get: { prefs.sideTimerColor },
                                                      set: { prefs.sideTimerColor = $0; model.applyNotchSetting() }))
        note("Rechtsklick auf die Insel: eine Aktivität festhalten oder den Timer daneben zeigen.",
             symbol: "info.circle", color: FamilyTheme.textSecondary)
        downloadsRows   // G72
    }
}
