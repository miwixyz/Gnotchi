import SwiftUI

// Live-Aktivitäten in der Insel (0.4.0, specs/2026-10-21-gnotchi-0.4.0-live-aktivitaeten.md).
// Gerätenamen vergibt der Nutzer frei, Titel kommen von beliebigen Websites → nur `Text(verbatim:)` (G5).
// Update-Texte nur aus festen Namen und geprüfter Version (G23).

/// Eine Zeile: farbiger Punkt (optional), Symbol, Text. Gemeinsam für Mikrofon/Kamera, Kopfhörer und Updates.
struct ActivityRow: View {
    var dot: Color?
    let symbol: String
    let text: String

    var body: some View {
        HStack(spacing: 5) {
            if let dot { Circle().fill(dot).frame(width: 6, height: 6) }
            Image(systemName: symbol).font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary)
                .frame(width: 14)
            Text(verbatim: text).font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
                .lineLimit(1).truncationMode(.tail)
        }
        .frame(height: 16)
        .accessibilityElement(children: .combine)
    }
}

/// Kleine Insel, Termin: Kalender-Symbol in der Kalenderfarbe, rechts „12 Min“; ohne Notch dazu „10:30 Titel“.
struct EventCompact: View {
    let event: KalliEvents.Event
    let privacy: ActivityModel.Privacy
    let pill: Bool
    let height: CGFloat
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            TimelineView(.everyMinute) { context in
                HStack(spacing: 6) {
                    Image(systemName: "calendar").font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(event.color.map(Color.init(rgb:)) ?? .white).frame(width: 18)
                    if pill {
                        Text(verbatim: "\(KalliEvents.timeText(event)) \(event.title)")
                            .font(.system(size: 11, weight: .medium)).foregroundStyle(.white)
                            .lineLimit(1).truncationMode(.tail)
                    }
                    Spacer(minLength: 0)
                    if privacy.isActive {
                        PrivacyDots(privacy: privacy)
                    } else {
                        let m = KalliEvents.minutesLeft(event, now: context.date)
                        Text(verbatim: pill ? "\(m) Min" : "\(m)′")
                            .font(.system(size: 11, weight: .semibold)).foregroundStyle(.white).fixedSize()
                    }
                }
            }
            .padding(.horizontal, pill ? 12 : 10)
            .frame(height: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: "Termin \(KalliEvents.timeText(event)), \(event.title), im Kalender öffnen"))
        .transition(.opacity)
    }
}

extension Color {
    init(rgb: KalliEvents.RGB) {
        self.init(red: rgb.r, green: rgb.g, blue: rgb.b)
    }
}

// MARK: Große Insel – „Eine Sache groß“ (0.5.0, Michael 21.10.: „Notch zu klein für die vielen Infos“)

/// Symbolleiste über der großen Sache: je Aktivität ein Symbol (die gezeigte hervorgehoben, Klick wechselt),
/// rechts Mikrofon/Kamera-Punkte und das Qotti-Kontingent. Nur Symbole und feste Texte.
struct ChipRow: View {
    let items: [LiveActivity]
    let current: LiveActivity?
    let event: KalliEvents.Event?
    let headphones: Headphones?
    let mediaApp: String?
    let privacy: ActivityModel.Privacy
    let quota: String?
    /// nil = Spiegel ausgeschaltet; sonst ob er gerade gezeigt wird.
    var mirror: Bool?
    /// nil = ein Timer läuft (dann steht er bei den Aktivitäten); sonst ob die Auswahl gerade gezeigt wird.
    var timerButton: Bool?
    /// Wetter (0.7.0): nil = keine Vorhersage; sonst Vorhersage und ob sie gerade groß gezeigt wird.
    var weather: (Weather.Forecast, Bool)?
    var onWeather: () -> Void = {}
    /// Ablage (0.8.0): nil = leer; sonst Anzahl und ob sie gerade groß gezeigt wird.
    var shelf: (Int, Bool)?
    var onShelf: () -> Void = {}
    /// Zwischenablage (0.11.0): nil = aus; sonst ob groß gezeigt.
    var clipboard: Bool?
    var onClipboard: () -> Void = {}
    let onSelect: (LiveActivity) -> Void
    var onMirror: () -> Void = {}
    var onTimer: () -> Void = {}
    /// Wach bleiben (0.21.0): (aktiv, groß gezeigt).
    var awake: (Bool, Bool)?
    var onAwake: () -> Void = {}
    var pinned = false
    var onPin: () -> Void = {}
    /// Stecknadel in der Leiste; mit Tasten-Ring (0.28.0) sitzt sie im Ring.
    var showPin = true
    /// Ungelesen-Zahlen (0.9.0, G33) rechts in der Leiste.
    var unread: [NotifyWire.Badge] = []

    var body: some View {
        HStack(spacing: 6) {
            ForEach(items, id: \.self) { item in
                Button { onSelect(item) } label: {
                    chip(item)
                        .frame(width: 26, height: 18)
                        .background(Capsule().fill(.white.opacity(item == current ? 0.22 : 0)))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: label(item)))
                .accessibilityAddTraits(item == current ? .isSelected : [])
            }
            if let timerButton {
                fixedButton("timer", label: "Timer", selected: timerButton, action: onTimer)
            }
            if let (on, shown) = awake {
                fixedButton(on ? "cup.and.saucer.fill" : "cup.and.saucer", label: on ? "Wach bleiben, an" : "Wach bleiben",
                            selected: shown, action: onAwake)
            }
            if let (w, shown) = weather {
                Button(action: onWeather) {
                    Image(systemName: Weather.symbol(w.code, day: w.isDay)).font(.system(size: 13, weight: .semibold))
                        .symbolRenderingMode(.multicolor)
                        .frame(width: 26, height: 18)
                        .background(Capsule().fill(.white.opacity(shown ? 0.22 : 0)))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: "Wetter"))
                .accessibilityAddTraits(shown ? .isSelected : [])
            }
            if let (count, shown) = shelf {
                fixedButton("tray.full.fill", label: "Ablage, \(count)", selected: shown, action: onShelf)
            }
            if let clipboard {
                fixedButton("doc.on.clipboard", label: "Zwischenablage", selected: clipboard, action: onClipboard)
            }
            if let mirror {
                Button(action: onMirror) {
                    Image(systemName: "web.camera.fill").font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(mirror ? .white : .secondary)
                        .frame(width: 26, height: 18)
                        .background(Capsule().fill(.white.opacity(mirror ? 0.22 : 0)))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: "Spiegel"))
                .accessibilityAddTraits(mirror ? .isSelected : [])
            }
            if showPin {
                fixedButton(pinned ? "pin.fill" : "pin", label: pinned ? "Lösen" : "Anheften", selected: pinned, action: onPin)
            }
            Spacer(minLength: 0)
            if !unread.isEmpty { UnreadMini(badges: unread) }
            if let quota {
                Text(verbatim: quota).font(.system(size: 10, weight: .medium)).foregroundStyle(.secondary)
                    .lineLimit(1).truncationMode(.tail)
            }
            if privacy.isActive { PrivacyDots(privacy: privacy) }
        }
        .frame(height: 20)
    }

    @ViewBuilder private func chip(_ item: LiveActivity) -> some View {
        let tint: Color = item == current ? .white : .secondary
        switch item {
        case .media:
            if let mediaApp { AppSymbol(bundleID: mediaApp, size: 14) } else { symbol("music.note", tint) }
        case .event:
            symbol("calendar", event?.color.map(Color.init(rgb:)) ?? tint)
        case .timer:
            symbol("timer", tint)
        case .headphones:
            symbol(headphones?.symbol ?? "headphones", tint)
        case .claude:
            symbol("sparkles", tint)
        case .download:
            symbol("arrow.down.circle", tint)
        case .update(let app):
            AppSymbol(bundleID: app.bundleID, size: 14)
        }
    }

    private func fixedButton(_ name: String, label: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: name).font(.system(size: 13, weight: .semibold))
                .foregroundStyle(selected ? .white : .secondary)
                .frame(width: 26, height: 18)
                .background(Capsule().fill(.white.opacity(selected ? 0.22 : 0)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: label))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func symbol(_ name: String, _ color: Color) -> some View {
        Image(systemName: name).font(.system(size: 11, weight: .semibold)).foregroundStyle(color)
    }

    private func label(_ item: LiveActivity) -> String {
        switch item {
        case .media: "Musik"
        case .event: "Termin"
        case .timer: "Timer"
        case .headphones: "Kopfhörer"
        case .claude: "Claude"
        case .download: "Downloads"
        case .update(let app): "Update \(app.name)"
        }
    }
}

/// Große Sache außer Musik, in Player-Größe (Michael 21.10.: Hinweis-Größe war zu klein): Symbol links,
/// Titel (bis zwei Zeilen) und eine Zeile darunter, rechts optional ein Knopf. Titel und Namen nur `Text(verbatim:)`.
struct ActivityCard<Leading: View>: View {
    let title: String
    let subtitle: String
    var action: String?
    var onTap: (() -> Void)?
    var height: CGFloat = IslandGeometry.expandedSize.height - 12
    @ViewBuilder let leading: () -> Leading

    var body: some View {
        let content = HStack(spacing: 14) {
            leading().frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: title).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                    .lineLimit(2).truncationMode(.tail)
                Text(verbatim: subtitle).font(.system(size: 13)).foregroundStyle(.secondary)
                    .lineLimit(1).truncationMode(.tail)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let action {
                Text(verbatim: action).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white).fixedSize()
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Capsule().fill(.white.opacity(0.18)))
            }
        }
        .padding(.horizontal, 16)
        .frame(height: height)
        .contentShape(Rectangle())
        if let onTap {
            Button(action: onTap) { content }.buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: "\(title), \(subtitle), \(action ?? "")"))
        } else {
            content.accessibilityElement(children: .combine)
        }
    }
}

/// Termin groß: Kalender-Symbol in der Kalenderfarbe, Titel, „18:56 · in 10 Min“, Klick öffnet Apple Kalender.
struct EventCard: View {
    let event: KalliEvents.Event
    let onOpen: () -> Void

    var body: some View {
        TimelineView(.everyMinute) { context in
            ActivityCard(title: event.title,
                         subtitle: "\(KalliEvents.timeText(event)) · in \(KalliEvents.minutesLeft(event, now: context.date)) Min",
                         action: "Kalender", onTap: onOpen, leading: {
                Image(systemName: "calendar").font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(event.color.map(Color.init(rgb:)) ?? .white)
            })
        }
    }
}

// MARK: Timer (0.5.0)

/// Kleine Insel, Timer: Symbol links, Restzeit rechts; ohne Notch dazu „Timer“.
struct TimerCompact: View {
    let timer: CountdownTimer
    let pill: Bool
    let height: CGFloat

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            HStack(spacing: 6) {
                Image(systemName: timer.isPaused ? "pause.fill" : "timer").font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.orange).frame(width: 18)
                if pill {
                    Text(verbatim: "Timer").font(.system(size: 11, weight: .medium)).foregroundStyle(.white)
                }
                Spacer(minLength: 0)
                let left = timer.remaining(now: context.date)
                Text(verbatim: pill ? CountdownTimer.clock(left) : CountdownTimer.shortClock(left))
                    .font(.system(size: 12, weight: .semibold).monospacedDigit()).foregroundStyle(.white).fixedSize()
            }
            .padding(.horizontal, pill ? 12 : 10)
            .frame(height: height)
        }
        .accessibilityElement(children: .combine)
        .transition(.opacity)
    }
}

/// Download von loadwlr in der kleinen Insel (G72): links ein Ring mit dem Fortschritt, rechts Prozent (bzw. der Timer
/// daneben). Nur feste Texte und Zahlen, nichts aus der Meldung. Klick holt loadwlr nach vorn.
struct DownloadCompact: View {
    let summary: LoadwlrLink.Summary
    let pill: Bool
    let height: CGFloat
    let color: Color
    var sideTimer: CountdownTimer?
    var sideTimerColor: Color = .orange
    let onOpen: () -> Void

    var body: some View {
        let texts = LoadwlrLink.texts(summary)
        Button(action: onOpen) {
            HStack(spacing: 6) {
                DownloadGlyph(summary: summary, color: color, size: 14)
                if pill {
                    Text(verbatim: texts.title).font(.system(size: 11, weight: .semibold)).foregroundStyle(.white)
                        .lineLimit(1).truncationMode(.tail)
                }
                Spacer(minLength: 0)
                if let sideTimer {
                    SideTimerClock(timer: sideTimer, pill: pill, color: sideTimerColor)
                } else if !texts.value.isEmpty {
                    Text(verbatim: texts.value).font(.system(size: 12, weight: .semibold).monospacedDigit())
                        .foregroundStyle(color).fixedSize()
                }
            }
            .padding(.horizontal, pill ? 12 : 10)
            .frame(height: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: "\(texts.title) \(texts.value), loadwlr öffnen"))
        .transition(.opacity)
    }
}

/// Symbol je Zustand: Fortschrittsring, Häkchen, Warnung.
struct DownloadGlyph: View {
    let summary: LoadwlrLink.Summary
    let color: Color
    let size: CGFloat

    var body: some View {
        switch summary {
        case .running(_, let fraction):
            ZStack {
                Circle().stroke(color.opacity(0.25), lineWidth: 2)
                Circle().trim(from: 0, to: max(0.02, fraction)).stroke(color, style: .init(lineWidth: 2, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: size, height: size)
        case .stale:
            Image(systemName: "exclamationmark.circle").font(.system(size: size - 2, weight: .semibold)).foregroundStyle(.yellow)
        case .done:
            Image(systemName: "checkmark.circle.fill").font(.system(size: size - 2, weight: .semibold)).foregroundStyle(.green)
        case .failed:
            Image(systemName: "xmark.octagon.fill").font(.system(size: size - 2, weight: .semibold)).foregroundStyle(.red)
        }
    }
}

/// Timer klein neben Musik oder Claude (21.12., „Timer daneben zeigen“). Mit Notch passt in den 40-pt-Flügel nur die
/// Kurzform „25′“, ohne Notch Symbol und „12:40“. Ziffern mit fester Breite, damit nichts jede Sekunde springt.
struct SideTimerClock: View {
    let timer: CountdownTimer
    let pill: Bool
    let color: Color

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let left = timer.remaining(now: context.date)
            HStack(spacing: 3) {
                if pill {
                    Image(systemName: timer.isPaused ? "pause.fill" : "timer").font(.system(size: 10, weight: .semibold))
                }
                Text(verbatim: pill ? CountdownTimer.clock(left) : CountdownTimer.shortClock(left))
                    .font(.system(size: 12, weight: .semibold).monospacedDigit())
            }
            .foregroundStyle(color)
            .fixedSize()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: "Timer \(CountdownTimer.clock(left))\(timer.isPaused ? ", pausiert" : "")"))
        }
    }
}

/// Glas-Schicht über dem Player („Wiedergabe immer groß“): Symbol, Titel, eine Zeile; optional anklickbar.
struct OverlayCard: View {
    let symbol: String
    let tint: Color
    let title: String
    let subtitle: String
    var onTap: (() -> Void)?

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        let content = HStack(spacing: 10) {
            Image(systemName: symbol).font(.system(size: 20, weight: .semibold)).foregroundStyle(tint).frame(width: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text(verbatim: title).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                Text(verbatim: subtitle).font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .lineLimit(1).truncationMode(.tail)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(shape.fill(.black.opacity(0.35)))
        .familyGlass(in: shape)
        .contentShape(shape)
        if let onTap {
            Button(action: onTap) { content }.buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: "\(title), \(subtitle)"))
        } else {
            content.accessibilityElement(children: .combine)
        }
    }
}

/// Abgelaufener Timer, klein: pulsiert orange, bis man klickt. Ohne Notch dazu „Timer abgelaufen“.
struct AlarmCompact: View {
    let pill: Bool
    let height: CGFloat
    let onDismiss: () -> Void

    var body: some View {
        Button(action: onDismiss) {
            HStack(spacing: 6) {
                Image(systemName: "timer").font(.system(size: 12, weight: .bold)).foregroundStyle(.white).frame(width: 18)
                if pill {
                    Text(verbatim: "Timer abgelaufen").font(.system(size: 11, weight: .semibold)).foregroundStyle(.white)
                }
                Spacer(minLength: 0)
                Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
            }
            .padding(.horizontal, pill ? 12 : 10)
            .frame(height: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: "Timer abgelaufen, bestätigen"))
    }
}

/// Orangefarbenes Pulsieren hinter dem Alarm (1 s an/ab).
struct AlarmPulse: View {
    var body: some View {
        PhaseAnimator([0.25, 0.85]) { opacity in
            Color.orange.opacity(opacity)
        } animation: { _ in .easeInOut(duration: 0.8) }
    }
}

/// Abgelaufener Timer, groß: pulsierender Rahmen, „OK“ beendet.
struct AlarmCard: View {
    var name: String? = nil
    let onDismiss: () -> Void

    var body: some View {
        ActivityCard(title: name ?? "Timer abgelaufen",
                     subtitle: name == nil ? "Zum Beenden klicken" : "Timer abgelaufen · zum Beenden klicken", action: "OK", onTap: onDismiss,
                     leading: {
            Image(systemName: "timer").font(.system(size: 28, weight: .bold)).foregroundStyle(.white)
                .frame(width: 44, height: 44).background(Circle().fill(Color.orange.opacity(0.9)))
        })
        .background(AlarmPulse().opacity(0.6).clipShape(RoundedRectangle(cornerRadius: 14)).padding(.horizontal, 8))
    }
}

/// Timer groß: Restzeit groß, darunter „von 25 Min“, rechts Pause/Weiter und Stopp.
struct TimerCard: View {
    let timer: CountdownTimer
    let onPauseResume: () -> Void
    let onStop: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            HStack(spacing: 14) {
                Image(systemName: "timer").font(.system(size: 30, weight: .semibold)).foregroundStyle(.orange)
                    .frame(width: 44, height: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: CountdownTimer.clock(timer.remaining(now: context.date)))
                        .font(.system(size: 28, weight: .semibold).monospacedDigit()).foregroundStyle(.white)
                    Text(verbatim: TimerCard.subtitle(timer))
                        .font(.system(size: 13)).foregroundStyle(.secondary).lineLimit(1).truncationMode(.tail)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                roundButton(timer.isPaused ? "play.fill" : "pause.fill", label: timer.isPaused ? "Weiter" : "Pause",
                            action: onPauseResume)
                roundButton("xmark", label: "Timer stoppen", action: onStop)
            }
            .padding(.horizontal, 16)
            .frame(height: IslandGeometry.expandedSize.height - 12)
        }
    }

    /// „Tee · pausiert · von 5 Min“ – Name nur, wenn vergeben.
    static func subtitle(_ t: CountdownTimer) -> String {
        ([t.name, t.isPaused ? "pausiert" : nil].compactMap { $0 } + ["von \(Int(t.duration / 60)) Min"])
            .joined(separator: " · ")
    }

    private func roundButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                .frame(width: 36, height: 36).background(Circle().fill(.white.opacity(0.18)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: label))
    }
}

/// Punkte für Mikrofon (orange) und Kamera (grün), wie macOS in der Menüleiste.
struct PrivacyDots: View {
    let privacy: ActivityModel.Privacy

    var body: some View {
        HStack(spacing: 3) {
            if privacy.mic { Circle().fill(.orange).frame(width: 6, height: 6) }
            if privacy.camera { Circle().fill(.green).frame(width: 6, height: 6) }
        }
        .frame(height: 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: privacy.compactLabel ?? ""))
    }
}

/// Kleine Insel, Kopfhörer: mit Notch nur das Symbol im linken Flügel (40 pt fassen keinen Namen),
/// ohne Notch Symbol und Gerätename. Rechts die Mikrofon/Kamera-Punkte, falls aktiv.
struct HeadphonesCompact: View {
    let headphones: Headphones
    let privacy: ActivityModel.Privacy
    let pill: Bool
    let height: CGFloat

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: headphones.symbol).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                .frame(width: 18)
            if pill {
                Text(verbatim: headphones.name).font(.system(size: 11, weight: .medium)).foregroundStyle(.white)
                    .lineLimit(1).truncationMode(.tail)
            }
            Spacer(minLength: 0)
            if privacy.isActive { PrivacyDots(privacy: privacy) }
        }
        .padding(.horizontal, pill ? 12 : 10)
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "Kopfhörer: \(headphones.name)"))
        .transition(.opacity)
    }
}

/// Kleine Insel, Update: App-Symbol aus dem lokalen Bundle, ohne Notch dazu „Kalli 0.11.0 bereit“.
/// Ein Klick öffnet die App (G24); Überfahren klappt wie sonst auf.
struct UpdateCompact: View {
    let entry: FamilyUpdates.Entry
    let privacy: ActivityModel.Privacy
    let pill: Bool
    let height: CGFloat
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 6) {
                AppSymbol(bundleID: entry.app.bundleID, size: 18)
                if pill {
                    Text(verbatim: entry.label).font(.system(size: 11, weight: .medium)).foregroundStyle(.white)
                        .lineLimit(1).truncationMode(.tail)
                }
                Spacer(minLength: 0)
                if privacy.isActive {
                    PrivacyDots(privacy: privacy)
                } else {
                    Image(systemName: "arrow.down.circle.fill").font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }
            .padding(.horizontal, pill ? 12 : 10)
            .frame(height: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: "\(entry.label), öffnen"))
        .transition(.opacity)
    }
}

/// App-Symbol aus dem lokalen Bundle (AppIcons, zwischengespeichert); ohne installierte App ein Platzhalter.
struct AppSymbol: View {
    let bundleID: String
    let size: CGFloat

    var body: some View {
        Group {
            if let icon = AppIcons.icon(for: bundleID) {
                Image(nsImage: icon).resizable()
            } else {
                Image(systemName: "app.badge").font(.system(size: size * 0.7)).foregroundStyle(.white)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Trackwechsel (0.4.0): 3 s breiter. Mit Notch links Cover und Titel, rechts Interpret und Pegel – die Mitte
/// verdeckt die Hardware. Ohne Notch Cover, „Titel · Interpret“ und Pegel in einer Zeile.
struct TrackFlash<Cover: View, Bars: View>: View {
    let info: NowPlayingInfo
    /// Breite der Notch; nil = Bildschirm ohne Notch.
    let notchWidth: CGFloat?
    let height: CGFloat
    @ViewBuilder let cover: () -> Cover
    @ViewBuilder let bars: () -> Bars

    var body: some View {
        HStack(spacing: 8) {
            cover()
            if let notchWidth {
                Text(verbatim: info.title).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Color.clear.frame(width: notchWidth)
                Text(verbatim: info.artist ?? "").font(.system(size: 12)).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            } else {
                Text(verbatim: [info.title, info.artist].compactMap { $0 }.joined(separator: " · "))
                    .font(.system(size: 12, weight: .medium)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            bars()
        }
        .lineLimit(1)
        .truncationMode(.tail)
        .padding(.horizontal, 10)
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: [info.title, info.artist].compactMap { $0 }.joined(separator: ", ")))
        .transition(.opacity)
    }
}
