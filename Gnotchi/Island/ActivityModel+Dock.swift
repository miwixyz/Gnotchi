import Foundation

/// Leiste unter der großen Insel (0.66.0): gewählter Reiter, Werkzeuge und Klicks.
extension ActivityModel {
    /// Bedienung der großen Insel aus den Einstellungen (AppModel.applyNotchSetting).
    func applyControls(_ prefs: Preferences) {
        ringEnabled = prefs.ring
        ringOn = prefs.ringButtons
        ringMicAlways = prefs.ringMicAlways
        dockEnabled = prefs.dock
        dockBlack = prefs.dockBlack
        if !prefs.dock { closeDockPage() }
    }

    func closeDockPage() { if dockPage != nil { dockPage = nil } }

    /// Kacheln der Werkzeugseite.
    var toolButtons: [RingButton] { Dock.tools(enabled: ringOn, available: ringAvailable) }

    /// Hervorgehobener Reiter. nil = eine andere Aktivität ist über die Symbolzeile gewählt (dort hervorgehoben).
    var dockSelected: DockTab? {
        switch bigContent {
        case .shelf, .dock(.shelf): .shelf
        case .clipboard, .dock(.clipboard): .clipboard
        case .dock(.tools), .timerPicker, .timer, .awake, .mirror, .mixer, .sound, .speedtest, .download: .tools
        case .weather: weatherActive ? .tools : .home
        case .media, .none, .dock(.idle): .home
        case .event, .alarm, .headphones, .claude, .update, .privacy: media.isVisible ? nil : .home
        }
    }

    /// Name des ersten Reiters: „Musik“, solange welche da ist, sonst das, was gerade ansteht.
    var dockHomeLabel: String { media.isVisible ? "Musik" : "Aktuell" }

    /// Läuft auf der Werkzeugseite etwas (Punkt am Reiter)?
    var toolsRunning: Bool { toolButtons.contains { ringRunning($0) } }

    func dockTap(_ tab: DockTab) {
        endMirror()   // alle anderen Seiten zu, Kamera aus
        switch tab {
        case .home: select(media.isVisible ? .media : chipItems.first ?? .media)
        case .shelf:
            dockPage = .shelf
            shelf?.prune()
        case .clipboard: dockPage = .clipboard
        case .tools: dockPage = .tools
        }
    }
}
