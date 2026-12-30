import WidgetKit
import SwiftUI

struct PastelArtEntry: TimelineEntry {
    let date: Date
    let artImage: CGImage?
    let palette: PastelPalette
    let artTitle: String
    let infoMode: WidgetInfoMode
    let backgroundColor: NSColor
    let backgroundOpacity: Double
}

struct PastelArtProvider: TimelineProvider {
    let slotIndex: Int
    private let generator = ASCIIGenerator()

    func placeholder(in context: Context) -> PastelArtEntry {
        makeEntry(for: Date(), family: context.family, offset: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (PastelArtEntry) -> Void) {
        completion(makeEntry(for: Date(), family: context.family, offset: 0))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PastelArtEntry>) -> Void) {
        let settings = WidgetSettingsStore.load()
        var entries: [PastelArtEntry] = []
        let now = Date()
        let cal = Calendar.current

        for offset in 0..<8 {
            let entryDate = cal.date(byAdding: .minute, value: offset * 15, to: now) ?? now
            entries.append(makeEntry(for: entryDate, family: context.family, offset: offset, settings: settings))
        }

        // Ensure an entry right at next midnight so date / New Year countdown updates promptly
        let tomorrowStart = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: now) ?? now)
        if let lastDate = entries.last?.date, tomorrowStart > now && tomorrowStart < lastDate {
            entries.append(makeEntry(for: tomorrowStart, family: context.family, offset: 9, settings: settings))
            entries.sort { $0.date < $1.date }
        }

        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func makeEntry(
        for date: Date,
        family: WidgetFamily,
        offset: Int,
        settings passedSettings: PastelWidgetsSettings? = nil
    ) -> PastelArtEntry {
        let settings = passedSettings ?? WidgetSettingsStore.load()
        let sizeKey = Self.sizeKey(for: family)
        let config = settings.config(for: slotIndex, size: sizeKey)

        let randomOffset = offset == 0 ? Int.random(in: 0..<PastelPaletteID.allCases.count) : offset
        let paletteID = config.resolvePaletteID(slot: slotIndex, offset: randomOffset)
        let palette = PastelPalette.palette(for: paletteID)

        let cols: Int
        let rows: Int
        let pixelSize: CGSize
        let fontSize: CGFloat

        switch family {
        case .systemSmall:
            cols = 34
            rows = 18
            pixelSize = CGSize(width: 155, height: 145)
            fontSize = 6.8
        case .systemMedium:
            cols = (config.infoMode == .artOnly) ? 56 : 40
            rows = 20
            pixelSize = CGSize(width: (config.infoMode == .artOnly) ? 320 : 215, height: 150)
            fontSize = 7.2
        case .systemLarge:
            cols = 58
            rows = 30
            pixelSize = CGSize(width: 330, height: 300)
            fontSize = 8.4
        default:
            cols = 44
            rows = 24
            pixelSize = CGSize(width: 240, height: 200)
            fontSize = 7.5
        }

        let enabledKinds = config.resolveEnabledKinds(newYearMode: settings.newYearMode)
        let artwork = generator.generateRandom(
            cols: cols,
            rows: rows,
            enabledKinds: enabledKinds,
            density: settings.density
        )
        let cgImage = ASCIIImageRenderer.renderCGImage(
            artwork: artwork,
            palette: palette,
            cols: cols,
            rows: rows,
            pixelSize: pixelSize,
            fontSize: fontSize,
            snowflakesEnabled: settings.snowflakesEnabled
        )

        return PastelArtEntry(
            date: date,
            artImage: cgImage,
            palette: palette,
            artTitle: artwork.kind.displayName,
            infoMode: config.infoMode,
            backgroundColor: config.resolvedBackgroundColor(for: palette),
            backgroundOpacity: config.clampedOpacity
        )
    }

    private static func sizeKey(for family: WidgetFamily) -> WidgetSizeKey {
        switch family {
        case .systemMedium: return .medium
        case .systemLarge: return .large
        default: return .small
        }
    }
}

struct PastelGardenWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: PastelArtEntry

    var body: some View {
        Group {
            switch family {
            case .systemMedium:
                mediumLayout
            case .systemLarge:
                largeLayout
            default:
                smallLayout
            }
        }
        .containerBackground(for: .widget) {
            Color(nsColor: entry.backgroundColor)
                .opacity(entry.backgroundOpacity)
        }
    }

    @ViewBuilder
    private var artView: some View {
        if let cgImage = entry.artImage {
            Image(decorative: cgImage, scale: 2.0)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
        }
    }

    // MARK: - Small Widget

    private var smallLayout: some View {
        VStack(spacing: 3) {
            if entry.infoMode != .artOnly && entry.infoMode != .titleOnly {
                HStack {
                    Text(smallTopText)
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(Color(nsColor: entry.palette.leafTip).opacity(0.9))
                        .lineLimit(1)
                    Spacer()
                }
            }

            artView
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            if showsTitle {
                HStack {
                    Text(entry.artTitle)
                        .font(.system(size: 10, weight: .regular, design: .monospaced))
                        .foregroundStyle(Color(nsColor: entry.palette.accent).opacity(0.82))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer()
                }
            }
        }
    }

    private var smallTopText: String {
        switch entry.infoMode {
        case .dateAndTitle, .dateOnly:
            return shortDateString(entry.date)
        case .newYearCountdown:
            return countdownInfo(for: entry.date).compact
        case .paletteAndTitle:
            return entry.palette.id.displayName
        case .titleOnly, .artOnly:
            return ""
        }
    }

    // MARK: - Medium Widget

    @ViewBuilder
    private var mediumLayout: some View {
        if entry.infoMode == .artOnly {
            artView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            HStack(spacing: 10) {
                artView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                VStack(alignment: .trailing, spacing: 4) {
                    Spacer()
                    mediumPrimaryBlock
                    if showsTitle {
                        Text(entry.artTitle)
                            .font(.system(size: 10, weight: .regular, design: .monospaced))
                            .foregroundStyle(Color(nsColor: entry.palette.accent).opacity(0.78))
                            .multilineTextAlignment(.trailing)
                            .lineLimit(2)
                    }
                }
                .frame(minWidth: 105)
                .padding(.vertical, 4)
            }
        }
    }

    @ViewBuilder
    private var mediumPrimaryBlock: some View {
        switch entry.infoMode {
        case .dateAndTitle, .dateOnly:
            Text(dayNumberString(entry.date))
                .font(.system(size: 28, weight: .light, design: .monospaced))
                .foregroundStyle(Color(nsColor: entry.palette.petalSecondary))
            Text(monthWeekdayString(entry.date))
                .font(.system(size: 11, weight: .regular, design: .monospaced))
                .foregroundStyle(Color(nsColor: entry.palette.leafTip).opacity(0.88))
        case .newYearCountdown:
            let info = countdownInfo(for: entry.date)
            Text(info.headline)
                .font(.system(size: 24, weight: .light, design: .monospaced))
                .foregroundStyle(Color(nsColor: entry.palette.petalSecondary))
            Text(info.subtitle)
                .font(.system(size: 11, weight: .regular, design: .monospaced))
                .foregroundStyle(Color(nsColor: entry.palette.leafTip).opacity(0.88))
        case .paletteAndTitle:
            Text(entry.palette.id.displayName)
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundStyle(Color(nsColor: entry.palette.petalSecondary))
                .multilineTextAlignment(.trailing)
            Text(shortDateString(entry.date))
                .font(.system(size: 10, weight: .regular, design: .monospaced))
                .foregroundStyle(Color(nsColor: entry.palette.leafTip).opacity(0.8))
        case .titleOnly:
            Text(entry.palette.id.displayName)
                .font(.system(size: 10, weight: .regular, design: .monospaced))
                .foregroundStyle(Color(nsColor: entry.palette.leafTip).opacity(0.65))
        case .artOnly:
            EmptyView()
        }
    }

    // MARK: - Large Widget

    private var largeLayout: some View {
        VStack(spacing: 6) {
            if entry.infoMode != .artOnly {
                HStack {
                    if let leftText = largeLeftText {
                        Text(leftText)
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundStyle(Color(nsColor: entry.palette.leafTip).opacity(0.88))
                            .lineLimit(1)
                    }
                    Spacer()
                    if showsTitle {
                        Text(entry.artTitle)
                            .font(.system(size: 11, weight: .regular, design: .monospaced))
                            .foregroundStyle(Color(nsColor: entry.palette.accent).opacity(0.82))
                            .lineLimit(1)
                    }
                }
            }

            artView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var largeLeftText: String? {
        switch entry.infoMode {
        case .dateAndTitle, .dateOnly:
            return longDateString(entry.date)
        case .newYearCountdown:
            let info = countdownInfo(for: entry.date)
            return "\(shortDateString(entry.date)) • \(info.compact)"
        case .paletteAndTitle:
            return entry.palette.id.displayName
        case .titleOnly, .artOnly:
            return nil
        }
    }

    private var showsTitle: Bool {
        switch entry.infoMode {
        case .dateAndTitle, .titleOnly, .newYearCountdown, .paletteAndTitle:
            return true
        case .dateOnly, .artOnly:
            return false
        }
    }

    // MARK: - Static Date & Countdown Formatting

    private func dayNumberString(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "d"
        return fmt.string(from: date)
    }

    private func monthWeekdayString(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMM • EEE"
        return fmt.string(from: date)
    }

    private func shortDateString(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEE, d MMM"
        return fmt.string(from: date)
    }

    private func longDateString(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE, d MMM"
        return fmt.string(from: date)
    }

    private func countdownInfo(for date: Date) -> (headline: String, subtitle: String, compact: String) {
        let cal = Calendar.current
        let today = cal.startOfDay(for: date)
        let year = cal.component(.year, from: today)
        let month = cal.component(.month, from: today)
        let day = cal.component(.day, from: today)

        if month == 1 && day <= 7 {
            return ("\(year)", "Happy New Year!", "Happy \(year)!")
        }

        let nextYear = year + 1
        var comps = DateComponents()
        comps.year = nextYear
        comps.month = 1
        comps.day = 1
        let jan1 = cal.date(from: comps) ?? today
        let daysLeft = max(0, cal.dateComponents([.day], from: today, to: jan1).day ?? 0)
        if daysLeft == 1 {
            return ("1d", "New Year Eve", "1d to \(nextYear)")
        }
        return ("\(daysLeft)d", "to \(nextYear)", "\(daysLeft)d to \(nextYear)")
    }
}

@main
struct PastelGardenWidgetBundle: WidgetBundle {
    var body: some Widget {
        PastelGardenWidgetSlot1()
        PastelGardenWidgetSlot2()
        PastelGardenWidgetSlot3()
    }
}

struct PastelGardenWidgetSlot1: Widget {
    let kind: String = "com.pastelgarden.widgets.ascii.1"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PastelArtProvider(slotIndex: 1)) { entry in
            PastelGardenWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("PastelGarden #1")
        .description("Pastel & New Year ASCII gallery (Slot 1).")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct PastelGardenWidgetSlot2: Widget {
    let kind: String = "com.pastelgarden.widgets.ascii.2"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PastelArtProvider(slotIndex: 2)) { entry in
            PastelGardenWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("PastelGarden #2")
        .description("Pastel & New Year ASCII gallery (Slot 2).")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct PastelGardenWidgetSlot3: Widget {
    let kind: String = "com.pastelgarden.widgets.ascii.3"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PastelArtProvider(slotIndex: 3)) { entry in
            PastelGardenWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("PastelGarden #3")
        .description("Pastel & New Year ASCII gallery (Slot 3).")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
