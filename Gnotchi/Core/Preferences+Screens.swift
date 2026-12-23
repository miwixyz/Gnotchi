import Foundation

/// Bildschirmauswahl der Insel (0.46), eigener Block, damit die Klasse unter der Längengrenze bleibt.
extension Preferences {
    nonisolated static func validScreen(_ defaults: UserDefaults) -> String {
        String((defaults.string(forKey: Key.desktopMusicScreen) ?? "").prefix(64))
    }

    nonisolated static func validStyle(_ defaults: UserDefaults) -> DesktopStyle {
        defaults.string(forKey: Key.desktopMusicStyle).flatMap(DesktopStyle.init(rawValue:)) ?? .card
    }

    func isIslandScreenShown(_ uuid: String) -> Bool {
        !islandHiddenScreens.contains(uuid)
    }

    /// Nur Zeichenketten aus `[0-9A-Fa-f-]` (Bildschirm-UUID), je höchstens 64 Zeichen, ohne Doppelte, höchstens 16.
    nonisolated static func validScreens(_ stored: Any?) -> [String] {
        guard let raw = stored as? [Any] else { return [] }
        var out: [String] = []
        for case let id as String in raw
        where !id.isEmpty && id.count <= 64 && id.allSatisfy({ $0.isHexDigit || $0 == "-" }) && !out.contains(id) {
            out.append(id)
            if out.count == 16 { break }
        }
        return out
    }
}
