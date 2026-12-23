import SwiftUI

/// Große Musikansicht mit Leiste (0.66.0): Cover und Titel oben, darunter Fortschritt und große Tasten in der Mitte.
extension IslandView {
    static let playerCover: CGFloat = 84

    func tallPlayer(_ info: NowPlayingInfo) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                cover(Self.playerCover, radius: 14)
                VStack(alignment: .leading, spacing: 4) {
                    appHeader(info.appBundleID)
                    Text(verbatim: info.title).font(.system(size: 19, weight: .semibold)).foregroundStyle(.white)
                        .contentTransition(.opacity)
                    if let a = info.artist {
                        Text(verbatim: a).font(.system(size: 14)).foregroundStyle(.secondary).contentTransition(.opacity)
                    }
                }
                .lineLimit(1).truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .overlay(alignment: .topTrailing) { if model.route.label != nil { outputButton } }   // Name des Geräts, sonst reicht die Taste unten
            Spacer(minLength: 8)
            ProgressRow(info: info, thickness: 5) { model.seek(to: $0) }
            Spacer(minLength: 8)
            playerRow(info)
        }
        .padding(EdgeInsets(top: 18, leading: 20, bottom: 18, trailing: 20))
        .transition(.opacity)
    }

    /// Zufall · Zurück · Pause · Weiter · Ausgabe. Ohne Zufall (Browser & Co.) hält ein leerer Platz Pause in der Mitte.
    private func playerRow(_ info: NowPlayingInfo) -> some View {
        let icon: CGFloat = 23, spacing: CGFloat = 30
        return HStack(spacing: spacing) {
            if !model.canShuffle { Color.clear.frame(width: icon + 7, height: icon + 7) }
            PlayerButtons(model: model, isPlaying: info.isPlaying, iconSize: icon, spacing: spacing)
            Button(action: onOutputMenu) {
                Image(systemName: model.route.symbol ?? "airplayaudio").font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(width: icon + 7, height: icon + 7).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: "Ausgabe wählen"))
            .accessibilityValue(Text(verbatim: model.route.label ?? ""))
        }
    }
}
