import SwiftUI

/// AirPods-Akku im Kopfhörer-Hinweis (0.60, G70): Schalter, Taste in der großen Insel, Farbe der Werte.
extension SettingsView {
    @ViewBuilder var headphoneBatteryRows: some View {
        toggleRow("AirPods-Akku im Kopfhörer-Hinweis", isOn: Binding(
            get: { prefs.headphoneBattery },
            set: { on in
                prefs.headphoneBattery = on
                if on { prefs.setRingButton(.battery, on: true) }   // bestehende Installationen kennen die Taste noch nicht
                model.applyNotchSetting()
            }))
        if prefs.headphoneBattery {
            toggleRow("Taste in der großen Insel", isOn: Binding(
                get: { prefs.isRingButtonOn(.battery) },
                set: { prefs.setRingButton(.battery, on: $0); model.applyNotchSetting() }))
            colorRow("Farbe der Akkuwerte", color: Binding(get: { prefs.headphoneBatteryColor },
                                                          set: { prefs.headphoneBatteryColor = $0 }))
            if !prefs.headphoneNotice {
                note("Beim Verbinden erscheint der Akku nur mit eingeschaltetem Kopfhörer-Hinweis; die Taste geht immer.",
                     symbol: "info.circle", color: FamilyTheme.textSecondary)
            }
        }
        accessoryBatteryRows   // G73
    }
}
