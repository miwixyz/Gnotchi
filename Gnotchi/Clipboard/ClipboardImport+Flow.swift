import AppKit

/// Ablauf „Aus PastePal importieren …“ (G41): Datei wählen → Vorschau mit Zahlen und Tresor-Auswahl → ggf. einmal
/// Touch ID → alles oder nichts → Exportdatei in den Papierkorb. Ergebnis als Satz für die Einstellungen.
extension ClipboardLink {
    func importPastePal(done: @escaping @MainActor (String) -> Void) {
        guard let store else { return done(String(localized: "Erst die Zwischenablage einschalten.")) }
        let open = NSOpenPanel()
        open.allowedContentTypes = [.json]
        open.allowsMultipleSelection = false
        open.message = String(localized: "Exportdatei wählen (PastePal → Einstellungen → Exportieren, oder Gnotchi → Sammlungen exportieren)")
        NSApp.activate()
        guard open.runModal() == .OK, let url = open.url else { return }

        let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        guard size <= PastePalImport.maxFileBytes, let data = try? Data(contentsOf: url),
              let plan = try? PastePalImport.plan(from: data) else {
            return done(String(localized: "Die Datei ist kein lesbarer Export (PastePal oder Gnotchi)."))
        }
        guard let vaultIDs = Self.askVault(plan) else { return }

        let finish: @MainActor (SymmetricKeyProvider?) -> Void = { key in
            do {
                let count = try PastePalImport.run(plan, vaultIDs: vaultIDs, store: store, vaultKey: key)
                NSWorkspace.shared.recycle([url]) { _, error in
                    Task { @MainActor in
                        done(error == nil
                             ? String(localized: "\(count) Einträge übernommen. Die Exportdatei liegt im Papierkorb – leere ihn, sie enthält alles im Klartext.")
                             : String(localized: "\(count) Einträge übernommen. Die Exportdatei konnte nicht in den Papierkorb – bitte selbst löschen, sie enthält alles im Klartext."))
                    }
                }
            } catch {
                done(String(localized: "Import abgebrochen, nichts übernommen."))
            }
        }
        if vaultIDs.isEmpty {
            finish(nil)
        } else {
            unlockVault { key in
                guard let key else { return done(String(localized: "Tresor nicht entsperrt, nichts übernommen.")) }
                finish(SymmetricKeyProvider(key: key))
            }
        }
    }

    /// „Sammlungen exportieren …“ (G67): Zahlen + Klartext-Warnung → Speichern-Dialog → Datei 0600.
    /// Auf dem anderen Mac über „Aus PastePal oder Gnotchi importieren …“ einlesen; der Import legt die Datei danach
    /// in den Papierkorb.
    func exportCollections(done: @escaping @MainActor (String) -> Void) {
        guard let store else { return done(String(localized: "Erst die Zwischenablage einschalten.")) }
        let result: CollectionExport.Result
        do {
            result = try CollectionExport.make(from: store)
        } catch CollectionExport.ExportError.tooManyItems {
            return done(String(localized: "Zu viele Einträge für eine Exportdatei (höchstens 10 000)."))
        } catch {
            return done(String(localized: "Keine Sammlungen zum Exportieren."))
        }
        let alert = NSAlert()
        alert.messageText = String(localized: "Sammlungen exportieren")
        let skippedNote = result.skipped > 0
            ? String(localized: " \(result.skipped) Einträge bleiben draußen (erkannte Geheimnisse, Bilder ohne Text).") : ""
        alert.informativeText = String(localized: "\(result.collections) Sammlungen mit \(result.items) Einträgen, nur reiner Text. Der Tresor kommt nicht mit.\(skippedNote) Die Datei enthält alles im Klartext. Nach dem Import auf dem anderen Mac landet sie dort im Papierkorb.")
        alert.addButton(withTitle: String(localized: "Exportieren …"))
        alert.addButton(withTitle: String(localized: "Abbrechen"))
        NSApp.activate()
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        let save = NSSavePanel()
        save.allowedContentTypes = [.json]
        save.nameFieldStringValue = "Gnotchi-Sammlungen.json"
        save.message = String(localized: "Enthält Klartext. Am besten per AirDrop oder USB-Stick weitergeben.")
        guard save.runModal() == .OK, let url = save.url else { return }
        do {
            try CollectionExport.write(result.data, to: url)
            done(String(localized: "\(result.items) Einträge in \(result.collections) Sammlungen exportiert."))
        } catch {
            done(String(localized: "Export fehlgeschlagen, keine Datei geschrieben."))
        }
    }

    /// Vorschau: Sammlungen mit Anzahl, je ein Häkchen „Tresor“. Vorschlag bei Namen wie „Keys“, „Passwort“, „Token“.
    /// Inhalte erscheinen nie. Rückgabe nil = abgebrochen.
    private static func askVault(_ plan: PastePalImport.Plan) -> Set<String>? {
        let alert = NSAlert()
        alert.messageText = String(localized: "Sammlungen importieren")
        let total = plan.collections.reduce(0) { $0 + $1.items.count }
        alert.informativeText = String(localized: "\(plan.collections.count) Sammlungen mit \(total) Einträgen. Formatierungen kommen nicht mit, die Datei enthält nur reinen Text. Haken = in den Tresor (nur mit Touch ID lesbar).")
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        var boxes: [(String, NSButton)] = []
        for c in plan.collections {
            let box = NSButton(checkboxWithTitle: "\(c.name) (\(c.items.count)) – Tresor", target: nil, action: nil)
            let lower = c.name.lowercased()
            box.state = ["key", "schlüssel", "passw", "token", "secret", "api"].contains(where: lower.contains) ? .on : .off
            stack.addArrangedSubview(box)
            boxes.append((c.id, box))
        }
        stack.frame = NSRect(x: 0, y: 0, width: 300, height: CGFloat(boxes.count) * 24)
        alert.accessoryView = stack
        alert.addButton(withTitle: String(localized: "Importieren"))
        alert.addButton(withTitle: String(localized: "Abbrechen"))
        NSApp.activate()
        guard alert.runModal() == .alertFirstButtonReturn else { return nil }
        return Set(boxes.filter { $0.1.state == .on }.map(\.0))
    }
}
