import CoreGraphics
import Foundation

/// Leiste (0.66.0): eine schwebende Kapsel mit vier Reitern unter der großen Insel statt bis zu 15 runder Tasten ringsum.
/// Alle übrigen Werkzeuge liegen als Kacheln auf der Werkzeugseite. Reine Rechnungen, getestet (IslandDockTests); die
/// Ansicht steht in `IslandView+Dock`, Zustand und Aktionen in `ActivityModel+Dock`.
enum DockTab: String, CaseIterable, Sendable, Hashable { case home, shelf, clipboard, tools }

/// Seiten, die es nur mit der Leiste gibt. `shelf`/`clipboard`/`idle` sind die Leerseiten: Ein Reiter tut nie still nichts.
enum DockPage: Equatable, Sendable { case tools, shelf, clipboard, idle }

enum Dock {
    static let tab = CGSize(width: 96, height: 44)
    static let inset: CGFloat = 5
    /// Abstand zur Insel.
    static let gap: CGFloat = 10
    static let size = CGSize(width: tab.width * CGFloat(DockTab.allCases.count) + 2 * inset, height: tab.height + 2 * inset)

    /// Einheitliche Höhe der großen Insel mit Leiste: Die Reiter bleiben beim Umschalten unter der Maus stehen.
    static let islandHeight: CGFloat = 220
    /// Kleine Insel ohne Notch, etwas höher als die Menüleiste (30 pt am 3440er).
    static let pillHeight: CGFloat = 32
    /// So lange klappt die Insel nach einem Klick auf einen Reiter nicht zu: Von einer höheren Seite (Wetter, Mixer) rutscht
    /// die Leiste unter der Maus weg.
    static let hold: Duration = .milliseconds(1500)

    /// Kapsel, Ursprung oben links an der Insel, y nach unten (SwiftUI-Richtung), mittig unter der Insel.
    nonisolated static func rect(island: CGSize) -> CGRect {
        CGRect(x: (island.width - size.width) / 2, y: island.height + gap, width: size.width, height: size.height)
    }

    /// Höhe der Insel: einheitlich, nur Ansichten mit mehr Inhalt werden höher; die Symbolzeile kommt dazu.
    nonisolated static func height(_ big: ActivityModel.BigContent, chipRow: Bool) -> CGFloat {
        let content: CGFloat = switch big {
        case .mirror: IslandGeometry.mirrorHeight
        case .weather: IslandGeometry.weatherHeight
        default: IslandController.tallHeight(big) ?? 0
        }
        return max(islandHeight, content) + (chipRow ? IslandGeometry.privacyLineHeight : 0)
    }

    // MARK: Werkzeugseite

    static let columns = 6
    static let tileSpacing: CGFloat = 8

    /// Kacheln: wie im Ring eingeschaltet und verfügbar, ohne das, was einen eigenen Reiter oder Platz im Kopf hat.
    nonisolated static func tools(enabled: Set<RingButton>, available: Set<RingButton>) -> [RingButton] {
        Ring.visible(enabled: enabled, available: available)
            .filter { ![.shelf, .clipboard, .pin, .settings].contains($0) }
    }

    /// Kachelhöhe: füllt den Platz, bei ein oder zwei Reihen gleich groß (keine riesigen Kacheln bei wenigen Werkzeugen).
    nonisolated static func tileHeight(count: Int, available: CGFloat) -> CGFloat {
        let rows = CGFloat(max(2, (count + columns - 1) / columns))
        return max(0, (available - (rows - 1) * tileSpacing) / rows)
    }
}

extension RingLayout {
    /// Flächen neben der Insel, über denen sie offen bleibt: Ring-Tasten und Leiste, in Bildschirmkoordinaten.
    func zones(island: CGRect) -> [CGRect] {
        var z = Ring.zones(buttons: buttons, island: island)
        if let dock {
            z.append(CGRect(x: island.minX + dock.minX, y: island.maxY - dock.maxY, width: dock.width, height: dock.height)
                .insetBy(dx: -Dock.gap, dy: -Dock.gap))
        }
        return z
    }
}
