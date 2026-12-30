import Foundation
import WidgetKit

enum WidgetSizeKey: String, Codable, CaseIterable, Identifiable {
    case small = "small"
    case medium = "medium"
    case large = "large"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        }
    }
}

enum WidgetInfoMode: String, Codable, CaseIterable, Identifiable {
    case dateAndTitle = "date_and_title"
    case dateOnly = "date_only"
    case titleOnly = "title_only"
    case newYearCountdown = "new_year_countdown"
    case paletteAndTitle = "palette_and_title"
    case artOnly = "art_only"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dateAndTitle: return "Date & Art Name"
        case .dateOnly: return "Date Only"
        case .titleOnly: return "Art Name Only"
        case .newYearCountdown: return "New Year Countdown & Art"
        case .paletteAndTitle: return "Palette & Art Name"
        case .artOnly: return "Pure Art (No Text)"
        }
    }
}

struct WidgetSlotConfig: Codable, Equatable {
    var artChoice: String       // "auto" or ArtKind.rawValue
    var paletteChoice: String   // "auto" or PastelPaletteID.rawValue
    var infoMode: WidgetInfoMode

    static func defaultConfig(slot: Int, size: WidgetSizeKey) -> WidgetSlotConfig {
        let info: WidgetInfoMode
        switch (slot, size) {
        case (1, .small): info = .titleOnly
        case (1, .medium): info = .dateAndTitle
        case (1, .large): info = .dateAndTitle
        case (2, .small): info = .dateOnly
        case (2, .medium): info = .newYearCountdown
        case (2, .large): info = .newYearCountdown
        case (3, .small): info = .artOnly
        case (3, .medium): info = .paletteAndTitle
        default: info = .dateAndTitle
        }
        return WidgetSlotConfig(artChoice: "auto", paletteChoice: "auto", infoMode: info)
    }

    func resolvePaletteID(slot: Int, offset: Int) -> PastelPaletteID {
        if paletteChoice != "auto", let explicit = PastelPaletteID(rawValue: paletteChoice) {
            return explicit
        }
        let all = PastelPaletteID.allCases
        return all[(slot + offset) % all.count]
    }

    func resolveEnabledKinds(newYearMode: Bool) -> Set<ArtKind> {
        if artChoice != "auto", let explicit = ArtKind(rawValue: artChoice) {
            return [explicit]
        }
        return Set(newYearMode ? ArtKind.newYearCases : ArtKind.classicCases)
    }
}

struct PastelWidgetsSettings: Codable, Equatable {
    var newYearMode: Bool
    var snowflakesEnabled: Bool
    var densityRaw: String
    var widgets: [String: WidgetSlotConfig]

    static func key(slot: Int, size: WidgetSizeKey) -> String {
        "\(slot)-\(size.rawValue)"
    }

    static var defaultSettings: PastelWidgetsSettings {
        var map: [String: WidgetSlotConfig] = [:]
        for slot in 1...3 {
            for size in WidgetSizeKey.allCases {
                map[key(slot: slot, size: size)] = WidgetSlotConfig.defaultConfig(slot: slot, size: size)
            }
        }
        return PastelWidgetsSettings(
            newYearMode: true,
            snowflakesEnabled: true,
            densityRaw: ArtDensity.lush.rawValue,
            widgets: map
        )
    }

    func config(for slot: Int, size: WidgetSizeKey) -> WidgetSlotConfig {
        widgets[Self.key(slot: slot, size: size)] ?? WidgetSlotConfig.defaultConfig(slot: slot, size: size)
    }

    mutating func setConfig(_ config: WidgetSlotConfig, for slot: Int, size: WidgetSizeKey) {
        widgets[Self.key(slot: slot, size: size)] = config
    }

    var density: ArtDensity {
        ArtDensity(rawValue: densityRaw) ?? .lush
    }
}

enum WidgetSettingsStore {
    static let extensionBundleID = "com.pastelgarden.widgets.extension"

    static var settingsFileURL: URL {
        let baseDir: URL
        if Bundle.main.bundleIdentifier == extensionBundleID {
            baseDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
        } else {
            baseDir = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Library/Containers/\(extensionBundleID)/Data/Library/Application Support")
        }
        return baseDir
            .appendingPathComponent("PastelGardenWidgets", isDirectory: true)
            .appendingPathComponent("settings.json")
    }

    static func load() -> PastelWidgetsSettings {
        let url = settingsFileURL
        guard let data = try? Data(contentsOf: url),
              var decoded = try? JSONDecoder().decode(PastelWidgetsSettings.self, from: data) else {
            return PastelWidgetsSettings.defaultSettings
        }
        for slot in 1...3 {
            for size in WidgetSizeKey.allCases {
                let k = PastelWidgetsSettings.key(slot: slot, size: size)
                if decoded.widgets[k] == nil {
                    decoded.widgets[k] = WidgetSlotConfig.defaultConfig(slot: slot, size: size)
                }
            }
        }
        return decoded
    }

    static func save(_ settings: PastelWidgetsSettings, reloadWidgets: Bool = true) {
        let url = settingsFileURL
        let dir = url.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? encoder.encode(settings) {
            try? data.write(to: url, options: .atomic)
        }
        if reloadWidgets {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}
