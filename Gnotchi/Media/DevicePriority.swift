import Foundation

/// Geräte-Rangfolge (21.12., specs/2026-12-21-gnotchi-geraeteprioritaet.md, G71): Auf welches Gerät stellt Gnotchi nach dem
/// Anschließen oder Trennen um? Reine Rechnung, getestet (DevicePriorityTests). Die Rangfolge sind die Mixer-Favoriten:
/// Platz 1 hat den höchsten Rang. Alles läuft über feste Geräte-UIDs, nie über Namen.
enum DevicePriority {

    /// Ein Gerätewechsel, über alle Ereignisse einer Entprellung zusammengefasst.
    struct Event: Equatable, Sendable {
        /// UIDs aller jetzt angeschlossenen Geräte dieser Art (Ausgabe bzw. Mikrofon).
        var connected: Set<String>
        /// Standardgerät vor dem Ereignis (letzter ruhiger Stand) und jetzt (nach macOS' eigener Wahl).
        var previous: String?
        var current: String?
        var appeared: Set<String>
        var vanished: Set<String>
    }

    /// UID, auf die umgeschaltet wird, oder nil (nichts tun).
    /// 1. Ein Favorit kommt hinzu, der über dem vorherigen Gerät steht → der höchste davon.
    /// 2. Das vorherige Gerät ist weg → der höchste noch angeschlossene Favorit (keiner da → macOS entscheidet).
    /// 3. macOS hat beim Anschließen/Trennen selbst auf ein niedrigeres Gerät gewechselt, das vorherige ist noch da → zurück.
    /// Ohne Anschließen oder Trennen nie: Eine Wahl von Hand bleibt bis zum nächsten Gerätewechsel stehen.
    nonisolated static func decide(ranking: [String], _ e: Event) -> String? {
        guard !e.appeared.isEmpty || !e.vanished.isEmpty else { return nil }
        let candidates = ranking.filter(e.connected.contains)
        func rank(_ uid: String?) -> Int { uid.flatMap { ranking.firstIndex(of: $0) } ?? Int.max }
        let target: String?
        if let best = candidates.first(where: e.appeared.contains), rank(best) < rank(e.previous) {
            target = best
        } else if let p = e.previous, e.vanished.contains(p) {
            target = candidates.first
        } else if let p = e.previous, e.connected.contains(p), e.current != p, rank(p) < rank(e.current) {
            target = p
        } else {
            target = nil
        }
        return target == e.current ? nil : target
    }

    /// Ziehen in der Rangfolge: Eintrag von `from` vor die Stelle `to` (SwiftUI-`onMove`-Zählung, `to` = Einfügestelle).
    /// Ungültige Stellen ändern nichts.
    nonisolated static func moved(_ uids: [String], from: Int, to: Int) -> [String] {
        guard uids.indices.contains(from), (0...uids.count).contains(to) else { return uids }
        var list = uids
        let item = list.remove(at: from)
        list.insert(item, at: to > from ? to - 1 : to)
        return list
    }

    /// Pfeil hoch/runter (Tastatur, Bedienungshilfen): einen Platz verschieben, am Rand nichts.
    nonisolated static func stepped(_ uids: [String], index: Int, up: Bool) -> [String] {
        let target = up ? index - 1 : index + 1
        guard uids.indices.contains(index), uids.indices.contains(target) else { return uids }
        var list = uids
        list.swapAt(index, target)
        return list
    }
}
