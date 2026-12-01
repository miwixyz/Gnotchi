import SwiftUI
import XCTest

/// Bilder des Teleprompters für die Sichtprüfung: mit `GNOTCHI_RENDER_DIR` als PNG, sonst nur „rendert“.
/// Das Textfeld oben ist eine AppKit-Ansicht und erscheint im ImageRenderer nicht; geprüft wird der Lauftext.
@MainActor
final class TeleprompterRenderTests: XCTestCase {
    private let sample = """
        Es war einmal vor gar nicht langer Zeit in einem Kino ganz in der Nähe.
        Die Lichter gehen aus, der Vorhang öffnet sich, und alle halten den Atem an.
        Heute zeigen wir, wie ein Teleprompter funktioniert: Der Text läuft ruhig von unten nach oben,
        und die Linie in der Mitte zeigt, wo du gerade bist.
        """

    private func render(tilted: Bool, translucent: Bool, name: String) throws {
        let suite = "dev.mwlr.gnotchi.tests.teleprompter-render.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = TeleprompterModel(defaults: defaults)
        model.text = sample
        model.fontSize = 44
        model.tilted = tilted
        model.translucent = translucent
        let t0 = Date(timeIntervalSince1970: 0)
        model.start(now: t0)
        model.pause(now: t0.addingTimeInterval(1))   // eine Sekunde gelaufen: erste Zeile knapp über der Linie
        let view = TeleprompterView(model: model)
            .frame(width: 820, height: 640)
            .background(translucent ? Color(red: 0.3, green: 0.5, blue: 0.8) : .clear)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        let cg = try XCTUnwrap(renderer.cgImage, "ImageRenderer lieferte kein Bild")
        guard let dir = ProcessInfo.processInfo.environment["GNOTCHI_RENDER_DIR"], !dir.isEmpty else { return }
        let png = try XCTUnwrap(NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]))
        let folder = URL(fileURLWithPath: dir, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try png.write(to: folder.appendingPathComponent("gnotchi-teleprompter-\(name).png"), options: .atomic)
    }

    func testRenderLooks() throws {
        try render(tilted: true, translucent: false, name: "weltraum")
        try render(tilted: false, translucent: false, name: "flach")
        try render(tilted: true, translucent: true, name: "durchsichtig")
    }
}
