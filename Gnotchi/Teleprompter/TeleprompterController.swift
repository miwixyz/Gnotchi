import AppKit
import Carbon.HIToolbox
import OSLog
import SwiftUI

/// Teleprompter-Fenster und seine drei globalen Kürzel (Carbon, keine Freigabe nötig, wie `HotKeyCenter`):
/// ⌥⇧Leertaste startet/pausiert (Fenster zu → öffnet es), ⌥⇧↑ schneller, ⌥⇧↓ langsamer.
/// Das Fenster schwebt über allen anderen, auch über Vollbild-Apps, und folgt in jeden Space.
/// Schalter „Teleprompter“ in den Einstellungen, ab Werk aus: Erst dann sind die Kürzel belegt.
@MainActor
final class TeleprompterController {
    private static let log = Logger(subsystem: "dev.mwlr.gnotchi", category: "teleprompter")

    /// Tastencodes sind lageunabhängig (Leertaste, Pfeiltasten).
    static let toggleKey = Preferences.HotKey(keyCode: UInt32(kVK_Space), modifiers: UInt32(optionKey | shiftKey))
    static let fasterKey = Preferences.HotKey(keyCode: UInt32(kVK_UpArrow), modifiers: UInt32(optionKey | shiftKey))
    static let slowerKey = Preferences.HotKey(keyCode: UInt32(kVK_DownArrow), modifiers: UInt32(optionKey | shiftKey))

    let model = TeleprompterModel()
    private var panel: NSPanel?
    private var hotKeyIDs: [UInt32] = []
    private var closeObserver: NSObjectProtocol?

    var isOpen: Bool { panel?.isVisible == true }

    func setEnabled(_ on: Bool) {
        if on, hotKeyIDs.isEmpty {
            let pairs: [(Preferences.HotKey, () -> Void)] = [
                (Self.toggleKey, { [weak self] in self?.hotKeyToggle() }),
                (Self.fasterKey, { [weak self] in self?.model.faster() }),
                (Self.slowerKey, { [weak self] in self?.model.slower() }),
            ]
            for (key, action) in pairs {
                if let id = HotKeyCenter.shared.register(key, action: action) {
                    hotKeyIDs.append(id)
                } else {
                    Self.log.error("Kürzel \(HotKeyCenter.display(key), privacy: .public) nicht registriert")
                }
            }
            Self.log.notice("Teleprompter an, \(self.hotKeyIDs.count, privacy: .public) Kürzel")
        } else if !on, !hotKeyIDs.isEmpty || panel != nil {
            hotKeyIDs.forEach { HotKeyCenter.shared.unregister($0) }
            hotKeyIDs.removeAll()
            model.pause()
            panel?.close()
            Self.log.notice("Teleprompter aus")
        }
    }

    /// Stream Deck (0.55): wie die Kürzel. Start/Pause öffnet ein geschlossenes Fenster.
    func perform(_ act: DeckWire.FeatureAct) {
        switch act {
        case .open: show()
        case .toggle: hotKeyToggle()
        case .faster: model.faster()
        case .slower: model.slower()
        }
    }

    private func hotKeyToggle() {
        if isOpen { model.toggle() } else { show() }
    }

    func show() {
        let p = panel ?? makePanel()
        panel = p
        NSApp.activate()
        p.makeKeyAndOrderFront(nil)
    }

    private func makePanel() -> NSPanel {
        let p = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 820, height: 640),
                        styleMask: [.titled, .closable, .resizable, .fullSizeContentView],
                        backing: .buffered, defer: false)
        p.title = String(localized: "Teleprompter")
        p.titlebarAppearsTransparent = true
        p.titleVisibility = .hidden
        p.isMovableByWindowBackground = true
        // Durchsichtig schaltbar: Fenster selbst klar, die Ansicht malt ihren Hintergrund (deckend oder halb).
        p.isOpaque = false
        p.backgroundColor = .clear
        // Über allen Fenstern, auch neben Vollbild-Apps, in jedem Space; bleibt sichtbar, wenn eine andere App vorn ist.
        p.level = .floating
        p.isFloatingPanel = true
        p.hidesOnDeactivate = false
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.isReleasedWhenClosed = false
        p.identifier = NSUserInterfaceItemIdentifier("teleprompter")
        p.minSize = NSSize(width: 520, height: 420)
        p.contentView = NSHostingView(rootView: TeleprompterView(model: model))
        p.center()
        p.setFrameAutosaveName("GnotchiTeleprompter")
        // Fenster zu → Lauf anhalten, sonst springt der Text beim nächsten Öffnen weit nach vorn.
        closeObserver = NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: p,
                                                               queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.model.pause() }
        }
        return p
    }
}

#if DEBUG
extension TeleprompterController {
    /// Fensterbilder über den Debug-Befehlskanal (Bild-Testkopie): ERFUNDENER Text, läuft, damit Schräglage und
    /// Lese-Linie sichtbar sind. „…-durchsichtig“ schaltet den halb durchsichtigen Hintergrund und Hellblau ein.
    nonisolated static let demoWindows: Set<String> = ["teleprompter", "teleprompter-durchsichtig"]

    func showDemo(_ id: String) {
        model.text = """
            Es war einmal vor gar nicht langer Zeit in einem Kino ganz in der Nähe. Die Lichter gehen aus, \
            der Vorhang öffnet sich, und alle halten den Atem an.

            Heute zeigen wir, wie ein Teleprompter funktioniert: Der Text läuft ruhig von unten nach oben, \
            und die dünne Linie in der Mitte zeigt, wo du gerade bist.

            Mit option, shift und Leertaste hältst du ihn an, mit den Pfeiltasten wird er schneller oder langsamer.
            """
        model.translucent = id.hasSuffix("durchsichtig")
        model.textColor = id.hasSuffix("durchsichtig") ? TeleprompterModel.TextColor.presets[2].color : .crawlYellow
        model.tilted = true
        model.pause()
        model.rewind()
        model.start(now: Date().addingTimeInterval(-4))
        show()
        panel?.identifier = NSUserInterfaceItemIdentifier(id)   // Debug-Kanal sucht das Fenster über diese Kennung
    }
}
#endif
