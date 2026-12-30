import Cocoa

enum PastelPaletteID: String, CaseIterable {
    case matchaSakura = "matcha_sakura"
    case lavenderMist = "lavender_mist"
    case warmTerracotta = "warm_terracotta"
    case nordicSage = "nordic_sage"
    case winterFrost = "winter_frost"
    case evergreenGold = "evergreen_gold"

    var displayName: String {
        switch self {
        case .matchaSakura: return "Matcha & Sakura"
        case .lavenderMist: return "Lavender Mist"
        case .warmTerracotta: return "Warm Terracotta"
        case .nordicSage: return "Nordic Sage"
        case .winterFrost: return "Winter Frost"
        case .evergreenGold: return "Evergreen & Champagne"
        }
    }
}

enum CellRole {
    case seed
    case stem
    case leaf
    case petalPrimary
    case petalSecondary
    case accent
}

struct PastelPalette {
    let id: PastelPaletteID
    let background: NSColor
    let seedColor: NSColor
    let stemBase: NSColor
    let stemTip: NSColor
    let leafBase: NSColor
    let leafTip: NSColor
    let petalPrimary: NSColor
    let petalSecondary: NSColor
    let accent: NSColor

    static func palette(for id: PastelPaletteID) -> PastelPalette {
        switch id {
        case .matchaSakura:
            return PastelPalette(
                id: .matchaSakura,
                background: NSColor(srgbRed: 0.095, green: 0.102, blue: 0.108, alpha: 1.0),
                seedColor: NSColor(srgbRed: 0.89, green: 0.82, blue: 0.72, alpha: 1.0),
                stemBase: NSColor(srgbRed: 0.45, green: 0.42, blue: 0.39, alpha: 1.0),
                stemTip: NSColor(srgbRed: 0.56, green: 0.62, blue: 0.53, alpha: 1.0),
                leafBase: NSColor(srgbRed: 0.52, green: 0.65, blue: 0.56, alpha: 1.0),
                leafTip: NSColor(srgbRed: 0.68, green: 0.79, blue: 0.70, alpha: 1.0),
                petalPrimary: NSColor(srgbRed: 0.93, green: 0.74, blue: 0.78, alpha: 1.0),
                petalSecondary: NSColor(srgbRed: 0.96, green: 0.85, blue: 0.87, alpha: 1.0),
                accent: NSColor(srgbRed: 0.95, green: 0.91, blue: 0.80, alpha: 1.0)
            )
        case .lavenderMist:
            return PastelPalette(
                id: .lavenderMist,
                background: NSColor(srgbRed: 0.098, green: 0.095, blue: 0.125, alpha: 1.0),
                seedColor: NSColor(srgbRed: 0.84, green: 0.80, blue: 0.94, alpha: 1.0),
                stemBase: NSColor(srgbRed: 0.44, green: 0.44, blue: 0.53, alpha: 1.0),
                stemTip: NSColor(srgbRed: 0.57, green: 0.58, blue: 0.71, alpha: 1.0),
                leafBase: NSColor(srgbRed: 0.55, green: 0.64, blue: 0.76, alpha: 1.0),
                leafTip: NSColor(srgbRed: 0.71, green: 0.80, blue: 0.89, alpha: 1.0),
                petalPrimary: NSColor(srgbRed: 0.79, green: 0.71, blue: 0.90, alpha: 1.0),
                petalSecondary: NSColor(srgbRed: 0.90, green: 0.77, blue: 0.86, alpha: 1.0),
                accent: NSColor(srgbRed: 0.86, green: 0.91, blue: 0.96, alpha: 1.0)
            )
        case .warmTerracotta:
            return PastelPalette(
                id: .warmTerracotta,
                background: NSColor(srgbRed: 0.112, green: 0.098, blue: 0.094, alpha: 1.0),
                seedColor: NSColor(srgbRed: 0.94, green: 0.84, blue: 0.72, alpha: 1.0),
                stemBase: NSColor(srgbRed: 0.51, green: 0.42, blue: 0.37, alpha: 1.0),
                stemTip: NSColor(srgbRed: 0.66, green: 0.55, blue: 0.47, alpha: 1.0),
                leafBase: NSColor(srgbRed: 0.55, green: 0.64, blue: 0.54, alpha: 1.0),
                leafTip: NSColor(srgbRed: 0.72, green: 0.78, blue: 0.67, alpha: 1.0),
                petalPrimary: NSColor(srgbRed: 0.89, green: 0.65, blue: 0.57, alpha: 1.0),
                petalSecondary: NSColor(srgbRed: 0.94, green: 0.79, blue: 0.68, alpha: 1.0),
                accent: NSColor(srgbRed: 0.96, green: 0.89, blue: 0.77, alpha: 1.0)
            )
        case .nordicSage:
            return PastelPalette(
                id: .nordicSage,
                background: NSColor(srgbRed: 0.092, green: 0.106, blue: 0.118, alpha: 1.0),
                seedColor: NSColor(srgbRed: 0.85, green: 0.91, blue: 0.88, alpha: 1.0),
                stemBase: NSColor(srgbRed: 0.42, green: 0.48, blue: 0.50, alpha: 1.0),
                stemTip: NSColor(srgbRed: 0.54, green: 0.63, blue: 0.64, alpha: 1.0),
                leafBase: NSColor(srgbRed: 0.53, green: 0.69, blue: 0.67, alpha: 1.0),
                leafTip: NSColor(srgbRed: 0.70, green: 0.83, blue: 0.80, alpha: 1.0),
                petalPrimary: NSColor(srgbRed: 0.74, green: 0.84, blue: 0.90, alpha: 1.0),
                petalSecondary: NSColor(srgbRed: 0.87, green: 0.89, blue: 0.84, alpha: 1.0),
                accent: NSColor(srgbRed: 0.92, green: 0.85, blue: 0.78, alpha: 1.0)
            )
        case .winterFrost:
            return PastelPalette(
                id: .winterFrost,
                background: NSColor(srgbRed: 0.082, green: 0.098, blue: 0.130, alpha: 1.0),
                seedColor: NSColor(srgbRed: 0.91, green: 0.95, blue: 0.99, alpha: 1.0),
                stemBase: NSColor(srgbRed: 0.44, green: 0.52, blue: 0.62, alpha: 1.0),
                stemTip: NSColor(srgbRed: 0.60, green: 0.71, blue: 0.82, alpha: 1.0),
                leafBase: NSColor(srgbRed: 0.54, green: 0.70, blue: 0.78, alpha: 1.0),
                leafTip: NSColor(srgbRed: 0.74, green: 0.88, blue: 0.93, alpha: 1.0),
                petalPrimary: NSColor(srgbRed: 0.74, green: 0.86, blue: 0.97, alpha: 1.0),
                petalSecondary: NSColor(srgbRed: 0.87, green: 0.84, blue: 0.96, alpha: 1.0),
                accent: NSColor(srgbRed: 0.98, green: 0.94, blue: 0.84, alpha: 1.0)
            )
        case .evergreenGold:
            return PastelPalette(
                id: .evergreenGold,
                background: NSColor(srgbRed: 0.086, green: 0.106, blue: 0.098, alpha: 1.0),
                seedColor: NSColor(srgbRed: 0.96, green: 0.89, blue: 0.74, alpha: 1.0),
                stemBase: NSColor(srgbRed: 0.48, green: 0.41, blue: 0.36, alpha: 1.0),
                stemTip: NSColor(srgbRed: 0.58, green: 0.51, blue: 0.43, alpha: 1.0),
                leafBase: NSColor(srgbRed: 0.44, green: 0.62, blue: 0.53, alpha: 1.0),
                leafTip: NSColor(srgbRed: 0.64, green: 0.79, blue: 0.69, alpha: 1.0),
                petalPrimary: NSColor(srgbRed: 0.91, green: 0.66, blue: 0.67, alpha: 1.0),
                petalSecondary: NSColor(srgbRed: 0.95, green: 0.84, blue: 0.69, alpha: 1.0),
                accent: NSColor(srgbRed: 0.98, green: 0.93, blue: 0.78, alpha: 1.0)
            )
        }
    }

    func color(for role: CellRole, depth: Double) -> NSColor {
        let d = max(0.0, min(1.0, depth))
        switch role {
        case .seed:
            return seedColor
        case .stem:
            return Self.lerp(stemBase, stemTip, t: d)
        case .leaf:
            return Self.lerp(leafBase, leafTip, t: d)
        case .petalPrimary:
            return Self.lerp(petalPrimary, petalSecondary, t: d * 0.6)
        case .petalSecondary:
            return Self.lerp(petalSecondary, accent, t: d * 0.5)
        case .accent:
            return accent
        }
    }

    static func lerp(_ a: NSColor, _ b: NSColor, t: Double) -> NSColor {
        let ca = a.usingColorSpace(.sRGB) ?? a
        let cb = b.usingColorSpace(.sRGB) ?? b
        let factor = CGFloat(max(0.0, min(1.0, t)))
        return NSColor(
            srgbRed: ca.redComponent + (cb.redComponent - ca.redComponent) * factor,
            green: ca.greenComponent + (cb.greenComponent - ca.greenComponent) * factor,
            blue: ca.blueComponent + (cb.blueComponent - ca.blueComponent) * factor,
            alpha: ca.alphaComponent + (cb.alphaComponent - ca.alphaComponent) * factor
        )
    }
}
