import Foundation

/// Merkt sich, ob die aktuelle Kopie entstanden ist, während eine vertrauliche App (Passwörter, Schlüsselbund) vorne war
/// (18.12.2026, Handtest: Passwort aus der App Passwörter wurde bei ⇧⌘V zurückgeholt statt geleert). Liest nie Inhalt,
/// nur `changeCount` beim App-Wechsel – keine Dauerabfrage der Zwischenablage (G60).
struct ConfidentialOrigin {
    /// `changeCount`, als die vertrauliche App nach vorne kam (nil = gerade keine vorne).
    private var enteredAt: Int?
    /// Kopie, die beim Verlassen der vertraulichen App in der Zwischenablage lag und dort entstanden ist.
    private(set) var confidentialChange: Int?

    /// Bei jedem App-Wechsel: welche App jetzt vorne ist, und der `changeCount` in diesem Moment.
    mutating func activated(_ bundleID: String?, change: Int) {
        if let entered = enteredAt, change != entered { confidentialChange = change }
        enteredAt = ClipboardCapture.isConfidentialSource(bundleID) ? change : nil
    }

    /// Ist die Kopie mit diesem `changeCount` vertraulich? Auch, wenn die vertrauliche App noch vorne ist und seitdem kopiert wurde.
    func isConfidential(change: Int) -> Bool {
        if change == confidentialChange { return true }
        if let entered = enteredAt, change != entered { return true }
        return false
    }
}
