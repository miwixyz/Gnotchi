import AppKit

/// Stream Deck (0.55): Insel-Tasten ohne Maus auslösen (Aktion „Gnotchi-Funktion“).
extension IslandController {
    /// So lange bleibt die per Stream Deck geöffnete Insel stehen, bevor sie ohne Maus wieder zuklappt (sonst 1,5 s).
    static let deckGrace: Duration = .seconds(6)

    /// Stream Deck (0.55): Insel-Taste ohne Maus auslösen. Fenster-Tasten (Einstellungen, Terminal …) wie im Ring; Inhalte
    /// (Timer, Wetter …) klappen die große Insel am Bildschirm mit dem Mauszeiger auf und zeigen dort die Funktion. Ohne Maus
    /// in der Insel klappt sie nach `deckGrace` wieder zu, angeheftet bleibt sie.
    func openFeature(_ b: RingButton) {
        let mouse = NSEvent.mouseLocation
        let underMouse = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) }?.displayID
        let id = underMouse.flatMap { panels[$0] != nil ? $0 : nil } ?? panels.keys.sorted().first
        guard let id, let e = panels[id] else { return }
        switch b {
        case .settings, .screenshot, .quickEntry, .terminal, .teleprompter:
            ringAction(b, displayID: id)
            return
        case .mic, .devices, .accessories:
            activity.ringTap(b)   // stummschalten, Geräte-Automatik, Zubehör-Akku (Hinweis) brauchen keine Insel
            return
        case .downloads where activity.downloadSummary == nil:
            activity.ringTap(b)   // kein Download: nur loadwlr öffnen, Insel bleibt zu (G72)
            return
        default:
            break
        }
        cancelExpand(id)
        collapseTasks[id]?.cancel()
        collapseTasks[id] = nil
        if e.state.mode != .expanded {
            // Wie `frame(.expanded, …)`: Groß schwebt im eigenen Panel, dieses bleibt klein (0.22.0).
            if let f = Self.panelFrame(mode: .compact, layout: e.state.layout) { e.panel.setFrame(f, display: true) }
            e.state.mode = .expanded
            noteOpened(id)
        }
        detached.openedAt[id] = .now + (Self.deckGrace - DetachedIsland.grace)   // längere Frist, siehe `deckGrace`
        activity.ringTap(b)
        syncBig(id)
        if !activity.pinned { startCollapse(id, shrank: false) }
    }
}
