import Foundation

/// Was ein Eintrag im Rechtsklick-Menü der Insel tut (ActivityModel+Hold).
enum HoldAction: Equatable {
    /// Nur diese Aktivität zeigen, bis sie endet.
    case hold(LiveActivity)
    /// Timer neben der Hauptaktivität zeigen (true) oder wieder mitwechseln lassen (false).
    case combineTimer(Bool)
    /// Festhalten aufheben, wieder abwechseln.
    case release
}

/// Aktivität festhalten und Timer daneben zeigen (Michael 21.12., specs/2026-12-21-gnotchi-aktivitaet-waehlen-kombinieren.md).
/// Gilt nur für die kleine Insel; die große Insel und ihre Leiste bleiben, wie sie sind. Nichts davon wird über einen
/// Neustart hinaus gemerkt: Die Wahl betrifft eine laufende Sache, keine Einstellung.
extension ActivityModel {

    /// Eintrag im Rechtsklick-Menü der Insel.
    struct HoldMenuEntry: Equatable {
        let title: String
        let checked: Bool
        let action: HoldAction
    }

    // MARK: Reine Teile (getestet)

    /// Name einer Aktivität für das Menü: nur feste Texte und Namen der Familie, nie Titel aus Musik oder Sitzungen.
    nonisolated static func holdTitle(_ item: LiveActivity) -> String {
        switch item {
        case .event: "Termin"
        case .timer: "Timer"
        case .media: "Musik"
        case .headphones: "Kopfhörer"
        case .claude: "Claude Code"
        case .download: "Downloads"
        case .update(let app): "Update \(app.name)"
        }
    }

    /// Festgehaltene Aktivität gewinnt, solange sie läuft; sonst die bisherige Regel.
    nonisolated static func resolve(cursor: LiveActivity?, items: [LiveActivity], enabled: Bool,
                                    held: LiveActivity?) -> LiveActivity? {
        if let held, items.contains(held) { return held }
        return resolve(cursor: cursor, items: items, enabled: enabled)
    }

    /// Neben diesen Aktivitäten kann der Timer stehen (ihr rechter Rand ist frei genug).
    nonisolated static func takesSideTimer(_ item: LiveActivity?) -> Bool {
        item == .media || item == .claude || item == .download
    }

    /// Rotation der kleinen Insel mit kombiniertem Timer: Steht er daneben, wechselt er nicht mehr mit.
    /// `choice` ist die Wahl per Rechtsklick (nil = keine), `autoMedia` die Einstellung „Timer neben der Musik zeigen“.
    /// Ein festgehaltener Timer steht für sich allein.
    nonisolated static func combined(items: [LiveActivity], choice: Bool?, autoMedia: Bool,
                                     held: LiveActivity?) -> (items: [LiveActivity], sideTimer: Bool) {
        guard items.contains(.timer), held != .timer, items.contains(where: takesSideTimer) else { return (items, false) }
        guard choice ?? (autoMedia && items.contains(.media)) else { return (items, false) }
        return (items.filter { $0 != .timer }, true)
    }

    /// Menüeinträge über „Einstellungen …“: erst ab zwei Aktivitäten, „Wieder abwechseln“ nur bei einer Wahl.
    nonisolated static func holdMenu(items: [LiveActivity], held: LiveActivity?, sideTimer: Bool) -> [HoldMenuEntry] {
        var entries: [HoldMenuEntry] = []
        let heldValid = held.map(items.contains) ?? false
        if items.count > 1 {
            entries += items.map { HoldMenuEntry(title: "Nur \(holdTitle($0)) zeigen", checked: heldValid && held == $0,
                                                 action: .hold($0)) }
        }
        if items.contains(.timer), held != .timer, items.contains(where: takesSideTimer) {
            entries.append(HoldMenuEntry(title: "Timer daneben zeigen", checked: sideTimer, action: .combineTimer(!sideTimer)))
        }
        if heldValid {
            entries.append(HoldMenuEntry(title: "Wieder abwechseln", checked: false, action: .release))
        }
        return entries
    }

    // MARK: Zustand

    /// Rotation der kleinen Insel nach Festhalten und Kombinieren.
    var compactRotation: (items: [LiveActivity], sideTimer: Bool) {
        Self.combined(items: rotationItems, choice: timerCombineChoice, autoMedia: timerBesideMusic, held: heldActivity)
    }

    /// Timer klein rechts neben der gerade gezeigten Aktivität.
    var showsSideTimer: Bool {
        timer != nil && compactRotation.sideTimer && Self.takesSideTimer(currentActivity)
    }

    var holdMenuEntries: [HoldMenuEntry] {
        Self.holdMenu(items: rotationItems, held: heldActivity, sideTimer: compactRotation.sideTimer)
    }

    func applyHold(_ action: HoldAction) {
        switch action {
        case .hold(let item):
            heldActivity = item
            rotationCursor = item
        case .combineTimer(let on):
            timerCombineChoice = on
        case .release:
            heldActivity = nil
        }
    }

    /// Wahl endet mit ihrer Aktivität (aus `tick`): festgehaltene Sache vorbei, Timer abgelaufen oder gestoppt.
    func pruneHold() {
        if let held = heldActivity, !rotationItems.contains(held) { heldActivity = nil }
        if timer == nil, timerCombineChoice != nil { timerCombineChoice = nil }
    }
}
