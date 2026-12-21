import Foundation

/// Favoriten-Geräte im Mixer (0.31.0): je Liste (Ausgabe, Mikrofon) bis zu `maxPerList` Geräte, gemerkt an der festen
/// Geräte-UID (nicht an Name oder Objektnummer, die sich ändern). Ein nicht angeschlossenes Favoriten-Gerät bleibt gemerkt,
/// erscheint aber nicht in der Reihe. Die Reihenfolge ist die des Festlegens.
enum MixerFavorites {
    enum List: String, Sendable {
        case output = "mixerFavoritesOutput"
        case input = "mixerFavoritesInput"
    }

    nonisolated static let maxPerList = 6

    /// Die Favoriten, die gerade angeschlossen sind, in Favoriten-Reihenfolge.
    nonisolated static func shown(_ uids: [String], in devices: [OutputDevices.Device]) -> [OutputDevices.Device] {
        uids.compactMap { uid in devices.first { $0.uid == uid } }
    }

    /// Setzt oder entfernt `uid`. Neue Favoriten kommen ans Ende; ist die Liste voll, bleibt sie unverändert.
    nonisolated static func toggled(_ uids: [String], uid: String) -> [String] {
        if uids.contains(uid) { return uids.filter { $0 != uid } }
        guard uids.count < maxPerList else { return uids }
        return uids + [uid]
    }

    nonisolated static func load(_ list: List, from defaults: UserDefaults) -> [String] {
        let raw = defaults.stringArray(forKey: list.rawValue) ?? []
        var seen = Set<String>()
        return raw.filter { !$0.isEmpty && seen.insert($0).inserted }.prefix(maxPerList).map { $0 }
    }

    nonisolated static func save(_ uids: [String], _ list: List, to defaults: UserDefaults) {
        defaults.set(uids, forKey: list.rawValue)
    }

    // MARK: Sicherung gegen versehentliches Entfernen (Michael 21.12.: „versehentlich die erkannten Geräte gelöscht“)

    /// Ein entfernter Favorit mit seinem alten Platz. Je Liste die letzten `maxRemoved`, gespeichert, damit „Rückgängig“
    /// auch nach einem Neustart geht. Nur UIDs, keine Gerätenamen.
    struct Removed: Equatable, Sendable {
        let uid: String
        let index: Int
    }

    nonisolated static let maxRemoved = 12

    nonisolated static func removedKey(_ list: List) -> String { list.rawValue + "Removed" }

    /// Was zwischen `previous` und `new` weggefallen ist, mit dem Platz in `previous`.
    nonisolated static func removals(previous: [String], new: [String]) -> [Removed] {
        previous.enumerated().filter { !new.contains($0.element) }.map { Removed(uid: $0.element, index: $0.offset) }
    }

    /// Setzt `r` an seinen alten Platz zurück (am Ende, wenn die Liste kürzer ist). Unverändert, wenn schon drin oder voll.
    nonisolated static func restored(_ uids: [String], _ r: Removed) -> [String] {
        guard !uids.contains(r.uid), uids.count < maxPerList else { return uids }
        var out = uids
        out.insert(r.uid, at: min(max(r.index, 0), out.count))
        return out
    }

    /// Neue Sicherung: alte Einträge ohne die wieder aufgenommenen und ohne doppelte, neu Entfernte hinten, gekürzt.
    nonisolated static func log(_ old: [Removed], current: [String], gone: [Removed]) -> [Removed] {
        let kept = old.filter { r in !current.contains(r.uid) && !gone.contains { $0.uid == r.uid } }
        return Array((kept + gone).suffix(maxRemoved))
    }

    /// Speichert die Liste und merkt sich, was dabei entfernt wurde.
    nonisolated static func store(_ uids: [String], _ list: List, previous: [String], to defaults: UserDefaults) {
        save(uids, list, to: defaults)
        saveRemoved(log(removed(list, from: defaults), current: uids, gone: removals(previous: previous, new: uids)),
                    list, to: defaults)
    }

    /// Gespeichert als „Platz|UID“; Unlesbares wird übersprungen.
    nonisolated static func removed(_ list: List, from defaults: UserDefaults) -> [Removed] {
        (defaults.stringArray(forKey: removedKey(list)) ?? []).compactMap { entry in
            let parts = entry.split(separator: "|", maxSplits: 1).map(String.init)
            guard parts.count == 2, let index = Int(parts[0]), !parts[1].isEmpty else { return nil }
            return Removed(uid: parts[1], index: index)
        }.suffix(maxRemoved).map { $0 }
    }

    nonisolated static func saveRemoved(_ entries: [Removed], _ list: List, to defaults: UserDefaults) {
        defaults.set(entries.map { "\($0.index)|\($0.uid)" }, forKey: removedKey(list))
    }

    /// Holt den zuletzt entfernten Eintrag zurück: neue Liste, oder nil, wenn nichts zu holen ist oder die Liste voll ist.
    nonisolated static func undo(_ uids: [String], _ list: List, defaults: UserDefaults) -> [String]? {
        var entries = removed(list, from: defaults).filter { !uids.contains($0.uid) }
        guard let last = entries.last, uids.count < maxPerList else { return nil }
        entries.removeLast()
        saveRemoved(entries, list, to: defaults)
        return restored(uids, last)
    }
}
