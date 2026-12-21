import SwiftUI

/// Akku von Zubehör (G73, specs/2026-12-21-gnotchi-zubehoer-akku.md): Stufe 1 = Logi-Bolt-Empfänger. Ab Werk aus.
extension SettingsView {
    @ViewBuilder var accessoryBatteryRows: some View {
        let acc = model.accessoryBattery
        toggleRow("Akku von Zubehör (Logi Bolt)", isOn: Binding(
            get: { acc.enabled }, set: { acc.enabled = $0; model.applyNotchSetting() }))
        if acc.enabled {
            toggleRow("Taste „Zubehör-Akku“ in der großen Insel", isOn: Binding(
                get: { prefs.isRingButtonOn(.accessories) },
                set: { prefs.setRingButton(.accessories, on: $0); model.applyNotchSetting() }))
            row("Warnen ab") {
                Picker("Warnen ab", selection: Binding(
                    get: { acc.thresholds.warn },
                    set: { acc.thresholds = .init(warn: $0, critical: min(acc.thresholds.critical, $0 - 5)) })) {
                    ForEach(AccessoryBattery.warnChoices, id: \.self) { Text(verbatim: "\($0) %").tag($0) }
                }
                .labelsHidden()
                .fixedSize()
            }
            row("Bleibt stehen ab") {
                Picker("Bleibt stehen ab", selection: Binding(
                    get: { acc.thresholds.critical },
                    set: { acc.thresholds = .init(warn: max(acc.thresholds.warn, $0 + 5), critical: $0) })) {
                    ForEach(AccessoryBattery.criticalChoices, id: \.self) { Text(verbatim: "\($0) %").tag($0) }
                }
                .labelsHidden()
                .fixedSize()
            }
            colorRow("Farbe der Akkuwerte", color: Binding(get: { acc.color }, set: { acc.color = $0 }))
        }
        // swiftlint:disable:next line_length
        note("Liest den Akku von Maus und Tastatur am Logi-Bolt-Empfänger: beim Einschalten, alle 30 Minuten und nach dem Aufwachen. Wird er schwach, meldet sich die Insel einmal; an der unteren Schwelle bleibt der Hinweis stehen, bis du „OK“ drückst. Geräte per Bluetooth zeigt Gnotchi noch nicht. Braucht keine Freigabe.",
             symbol: "computermouse", color: FamilyTheme.textSecondary)
    }
}
