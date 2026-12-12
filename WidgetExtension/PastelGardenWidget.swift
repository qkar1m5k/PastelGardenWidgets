import WidgetKit
import SwiftUI

struct PastelArtEntry: TimelineEntry {
    let date: Date
    let artImage: CGImage?
    let palette: PastelPalette
    let artTitle: String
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
        var entries: [PastelArtEntry] = []
        let now = Date()
        for offset in 0..<8 {
            let entryDate = Calendar.current.date(byAdding: .minute, value: offset * 5, to: now) ?? now
            entries.append(makeEntry(for: entryDate, family: context.family, offset: offset))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func makeEntry(for date: Date, family: WidgetFamily, offset: Int) -> PastelArtEntry {
        let palettes = PastelPaletteID.allCases
        let paletteID = palettes[(slotIndex + offset + Int.random(in: 0..<palettes.count)) % palettes.count]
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
            cols = 40
            rows = 20
            pixelSize = CGSize(width: 215, height: 150)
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

        let artwork = generator.generateRandom(
            cols: cols,
            rows: rows,
            enabledKinds: Set(ArtKind.allCases),
            density: .lush
        )
        let cgImage = ASCIIImageRenderer.renderCGImage(
            artwork: artwork,
            palette: palette,
            cols: cols,
            rows: rows,
            pixelSize: pixelSize,
            fontSize: fontSize
        )

        return PastelArtEntry(
            date: date,
            artImage: cgImage,
            palette: palette,
            artTitle: artwork.kind.displayName
        )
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
            Color(nsColor: entry.palette.background)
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

    private var smallLayout: some View {
        ZStack(alignment: .topLeading) {
            artView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Text(entry.date, format: .dateTime.hour().minute())
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(Color(nsColor: entry.palette.accent).opacity(0.88))
        }
    }

    private var mediumLayout: some View {
        HStack(spacing: 10) {
            artView
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(alignment: .trailing, spacing: 4) {
                Spacer()
                Text(entry.date, format: .dateTime.hour().minute())
                    .font(.system(size: 26, weight: .light, design: .monospaced))
                    .foregroundStyle(Color(nsColor: entry.palette.petalSecondary))
                Text(entry.date, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated))
                    .font(.system(size: 11, weight: .regular, design: .monospaced))
                    .foregroundStyle(Color(nsColor: entry.palette.leafTip).opacity(0.85))
                Text(entry.artTitle)
                    .font(.system(size: 10, weight: .regular, design: .monospaced))
                    .foregroundStyle(Color(nsColor: entry.palette.accent).opacity(0.65))
            }
            .padding(.vertical, 4)
        }
    }

    private var largeLayout: some View {
        VStack(spacing: 6) {
            HStack {
                Text(entry.date, format: .dateTime.weekday(.wide).day().month(.abbreviated))
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(Color(nsColor: entry.palette.leafTip).opacity(0.85))
                Spacer()
                Text(entry.artTitle)
                    .font(.system(size: 11, weight: .regular, design: .monospaced))
                    .foregroundStyle(Color(nsColor: entry.palette.accent).opacity(0.75))
            }

            artView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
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
        .description("Auto-changing pastel ASCII gallery.")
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
        .description("Independent pastel ASCII gallery.")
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
        .description("Independent pastel ASCII gallery.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
