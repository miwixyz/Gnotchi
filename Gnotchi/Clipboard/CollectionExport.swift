import Foundation

/// Sammlungen exportieren (0.51.0, docs/SECURE-DESIGN.md G67): für den Umzug auf einen anderen Mac. Der Verlauf-Schlüssel
/// liegt nur im Schlüsselbund dieses Macs, eine kopierte Verlaufsdatei wäre dort unlesbar (Michael 28.11.: Sammlungen
/// am MacBook verloren, am Mac mini noch da).
///
/// Format = Feldnamen des PastePal-Exports, damit der vorhandene, strenge Import (G41) die Datei liest – kein zweiter
/// Parser. Nur reiner Text. Nie: Tresor-Sammlungen, Tresor-Einträge, erkannte Geheimnisse (G43), Bilder/Dateien ohne Text.
enum CollectionExport {
    struct Folder: Encodable {
        let id: String
        let name: String
        let icon: String
        let color: String
        let createdAt: Double
    }

    struct Item: Encodable {
        let id: String
        let string: String
        let createdAt: Double
        let collectionId: String
    }

    struct File: Encodable {
        let folders: [Folder]
        let items: [Item]
    }

    struct Result {
        let data: Data
        let collections: Int
        let items: Int
        /// Weggelassen: Geheimnisse, Einträge ohne Text, zu große Texte.
        let skipped: Int
    }

    enum ExportError: Error, Equatable {
        case nothingToExport, tooManyItems
    }

    @MainActor
    static func make(from store: ClipboardStore) throws -> Result {
        var folders: [Folder] = []
        var items: [Item] = []
        var skipped = 0
        for collection in store.collections() where !collection.isVault {
            let entries = store.entries(in: collection)
            folders.append(Folder(id: collection.id.uuidString, name: collection.name, icon: collection.symbol,
                                  color: collection.colorRaw,
                                  createdAt: collection.createdAt.timeIntervalSinceReferenceDate))
            for entry in entries.reversed() {   // älteste zuerst, wie PastePal
                // Geheimnis-Erkennung hier immer, auch wenn der Schalter (G43) aus ist: die Datei ist Klartext.
                guard !store.isConcealed(entry), let payload = store.payload(entry), SecretDetector.kind(of: payload) == nil,
                      case let text = payload.plain,
                      !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                      text.utf8.count <= PastePalImport.maxTextBytes else { skipped += 1; continue }
                items.append(Item(id: entry.id.uuidString, string: text,
                                  createdAt: entry.createdAt.timeIntervalSinceReferenceDate,
                                  collectionId: collection.id.uuidString))
            }
        }
        // Leere Sammlungen nur mitnehmen, wenn es eigene sind („Angeheftet“ ohne Inhalt wäre beim Import nur Ballast).
        let used = Set(items.map(\.collectionId))
        let pinnedID = store.pinned?.id.uuidString
        folders.removeAll { $0.id == pinnedID && !used.contains($0.id) }
        guard !items.isEmpty || !folders.isEmpty else { throw ExportError.nothingToExport }
        guard items.count <= PastePalImport.maxItems else { throw ExportError.tooManyItems }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(File(folders: folders, items: items))
        return Result(data: data, collections: folders.count, items: items.count, skipped: skipped)
    }

    /// Schreibt nur für Michael lesbar (0600) – die Datei enthält Klartext.
    static func write(_ data: Data, to url: URL) throws {
        // Erst eine leere Datei mit 0600 anlegen, dann füllen: so ist der Klartext nie, auch nicht kurz, für andere lesbar.
        let fm = FileManager.default
        if fm.fileExists(atPath: url.path) { try fm.removeItem(at: url) }   // Speichern-Dialog hat „Ersetzen“ bestätigt
        guard fm.createFile(atPath: url.path, contents: nil, attributes: [.posixPermissions: 0o600]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        let handle = try FileHandle(forWritingTo: url)
        defer { try? handle.close() }
        try handle.write(contentsOf: data)
        try handle.synchronize()
    }
}
