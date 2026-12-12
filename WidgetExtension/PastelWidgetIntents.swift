import AppIntents
import WidgetKit

enum WidgetPaletteOption: String, AppEnum {
    case random = "random"
    case matchaSakura = "matcha_sakura"
    case lavenderMist = "lavender_mist"
    case warmTerracotta = "warm_terracotta"
    case nordicSage = "nordic_sage"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Pastel Palette"
    static var caseDisplayRepresentations: [WidgetPaletteOption: DisplayRepresentation] = [
        .random: "Cycle Random Pastel",
        .matchaSakura: "Matcha & Sakura",
        .lavenderMist: "Lavender Mist",
        .warmTerracotta: "Warm Terracotta",
        .nordicSage: "Nordic Sage"
    ]

    func resolvePaletteID() -> PastelPaletteID {
        switch self {
        case .random:
            return PastelPaletteID.allCases.randomElement() ?? .matchaSakura
        case .matchaSakura: return .matchaSakura
        case .lavenderMist: return .lavenderMist
        case .warmTerracotta: return .warmTerracotta
        case .nordicSage: return .nordicSage
        }
    }
}

enum WidgetStyleOption: String, AppEnum {
    case random = "random"
    case peony = "peony"
    case roseCurve = "rose_curve"
    case hydrangea = "hydrangea"
    case blossomTree = "blossom_tree"
    case mandalaFlower = "mandala_flower"
    case wildflowers = "wildflowers"
    case dandelion = "dandelion"
    case butterfly = "butterfly"
    case jellyfish = "jellyfish"
    case celestialMoon = "celestial_moon"
    case starburst = "starburst"
    case crystalGeometry = "crystal_geometry"
    case willowFern = "willow_fern"
    case fibonacciSpiral = "fibonacci_spiral"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "ASCII Art Form"
    static var caseDisplayRepresentations: [WidgetStyleOption: DisplayRepresentation] = [
        .random: "Random Mix (All 14)",
        .peony: "Lush Peony",
        .roseCurve: "Rose Curve",
        .hydrangea: "Hydrangea Cloud",
        .blossomTree: "Blossom Tree",
        .mandalaFlower: "Mandala Lotus",
        .wildflowers: "Wildflowers",
        .dandelion: "Dandelion Puff",
        .butterfly: "Pastel Butterfly",
        .jellyfish: "Sea Jellyfish",
        .celestialMoon: "Crescent & Stars",
        .starburst: "Starburst & Stars",
        .crystalGeometry: "Crystal Geometry",
        .willowFern: "Willow & Fern",
        .fibonacciSpiral: "Pastel Spiral"
    ]

    func resolveEnabledKinds() -> Set<ArtKind> {
        if self == .random {
            return Set(ArtKind.allCases)
        }
        if let kind = ArtKind(rawValue: rawValue) {
            return [kind]
        }
        return Set(ArtKind.allCases)
    }
}

enum WidgetIntervalOption: String, AppEnum {
    case min5 = "5m"
    case min15 = "15m"
    case min30 = "30m"
    case hour1 = "1h"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Change Every"
    static var caseDisplayRepresentations: [WidgetIntervalOption: DisplayRepresentation] = [
        .min5: "5 Minutes",
        .min15: "15 Minutes",
        .min30: "30 Minutes",
        .hour1: "1 Hour"
    ]

    var minutes: Int {
        switch self {
        case .min5: return 5
        case .min15: return 15
        case .min30: return 30
        case .hour1: return 60
        }
    }
}

enum WidgetSlotOption: String, AppEnum {
    case slot1 = "1"
    case slot2 = "2"
    case slot3 = "3"
    case slot4 = "4"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Widget Slot"
    static var caseDisplayRepresentations: [WidgetSlotOption: DisplayRepresentation] = [
        .slot1: "Widget #1",
        .slot2: "Widget #2",
        .slot3: "Widget #3",
        .slot4: "Widget #4"
    ]
}

struct PastelWidgetConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "PastelGarden Gallery"
    static var description = IntentDescription("Auto-changing pastel ASCII art gallery for your desktop.")

    @Parameter(title: "Palette", default: .random)
    var palette: WidgetPaletteOption

    @Parameter(title: "Art Form", default: .random)
    var artStyle: WidgetStyleOption

    @Parameter(title: "Change Every", default: .min5)
    var interval: WidgetIntervalOption

    @Parameter(title: "Widget Slot (for multiple widgets)", default: .slot1)
    var slot: WidgetSlotOption

    @Parameter(title: "Show Clock & Date", default: true)
    var showClock: Bool
}

struct RefreshPastelArtIntent: AppIntent {
    static var title: LocalizedStringResource = "Grow New Art"
    static var description = IntentDescription("Generates a fresh pastel ASCII art.")

    func perform() async throws -> some IntentResult {
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
