import Cocoa
import SwiftUI
import WidgetKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        if let icon = Bundle.main.image(forResource: "AppIcon") {
            NSApp.applicationIconImage = icon
        }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            for window in sender.windows {
                window.makeKeyAndOrderFront(nil)
            }
        }
        sender.activate(ignoringOtherApps: true)
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct PastelGardenWidgetsApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Window("PastelGarden Widgets", id: "main") {
            WidgetsSettingsView()
                .frame(minWidth: 800, minHeight: 610)
        }
        .defaultSize(width: 860, height: 650)
    }
}

struct WidgetsSettingsView: View {
    @State private var settings: PastelWidgetsSettings = WidgetSettingsStore.load()
    @State private var selectedSlot: Int = 1
    @State private var selectedSize: WidgetSizeKey = .medium
    @State private var previewImage: NSImage?
    @State private var previewArtTitle: String = ""
    @State private var previewPalette: PastelPalette = PastelPalette.palette(for: .winterFrost)
    @State private var statusText: String = "Changes sync automatically to WidgetKit"

    private let generator = ASCIIGenerator()
    private let tileColorPresets: [(name: String, hex: String)] = [
        ("Slate", "#181A1F"),
        ("Pine", "#161E1B"),
        ("Plum", "#201826"),
        ("Espresso", "#211B18"),
        ("Ocean", "#13202B"),
        ("Black", "#000000")
    ]

    private var currentConfig: WidgetSlotConfig {
        settings.config(for: selectedSlot, size: selectedSize)
    }

    private var previewTileBackground: NSColor {
        currentConfig.resolvedBackgroundColor(for: previewPalette)
    }

    var body: some View {
        HStack(spacing: 0) {
            // Left Sidebar: Global Holiday Controls + 9 Widgets Grid
            VStack(alignment: .leading, spacing: 16) {
                headerBlock

                GroupBox("New Year & Global Style") {
                    VStack(alignment: .leading, spacing: 10) {
                        Toggle("New Year Mode (15 holiday arts)", isOn: Binding(
                            get: { settings.newYearMode },
                            set: { newVal in
                                settings.newYearMode = newVal
                                saveAndRefresh(message: newVal ? "New Year Mode enabled" : "Classic Garden Mode enabled")
                            }
                        ))

                        Toggle("Static Snowflakes on widgets", isOn: Binding(
                            get: { settings.snowflakesEnabled },
                            set: { newVal in
                                settings.snowflakesEnabled = newVal
                                saveAndRefresh(message: newVal ? "Static snowflakes enabled" : "Snowflakes hidden")
                            }
                        ))

                        HStack {
                            Text("Detail Density")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Picker("", selection: Binding(
                                get: { settings.densityRaw },
                                set: { newVal in
                                    settings.densityRaw = newVal
                                    saveAndRefresh(message: "Density updated")
                                }
                            )) {
                                ForEach(ArtDensity.allCases, id: \.rawValue) { d in
                                    Text(d.rawValue.capitalized).tag(d.rawValue)
                                }
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                            .frame(width: 190)
                        }
                    }
                    .padding(6)
                }

                GroupBox("9 Desktop Widgets (3 Slots × 3 Sizes)") {
                    VStack(spacing: 8) {
                        ForEach(1...3, id: \.self) { slot in
                            HStack(spacing: 6) {
                                Text("#\(slot)")
                                    .font(.system(.subheadline, design: .monospaced).bold())
                                    .frame(width: 24, alignment: .leading)
                                    .foregroundStyle(.secondary)

                                ForEach(WidgetSizeKey.allCases) { size in
                                    let isSelected = (selectedSlot == slot && selectedSize == size)
                                    let cellCfg = settings.config(for: slot, size: size)
                                    Button {
                                        selectedSlot = slot
                                        selectedSize = size
                                        regeneratePreview()
                                    } label: {
                                        VStack(spacing: 2) {
                                            HStack(spacing: 4) {
                                                Circle()
                                                    .fill(tileIndicatorColor(for: cellCfg, slot: slot))
                                                    .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 0.5))
                                                    .frame(width: 7, height: 7)
                                                Text(size.displayName)
                                                    .font(.caption.weight(.semibold))
                                            }
                                            Text(shortSummary(for: cellCfg))
                                                .font(.system(size: 9))
                                                .foregroundStyle(isSelected ? .white.opacity(0.85) : .secondary)
                                                .lineLimit(1)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 6)
                                        .padding(.horizontal, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 7)
                                                .fill(isSelected ? Color.accentColor : Color.primary.opacity(0.06))
                                        )
                                        .foregroundStyle(isSelected ? .white : .primary)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(6)
                }

                Spacer()

                HStack {
                    Button("Reset Defaults") {
                        settings = PastelWidgetsSettings.defaultSettings
                        saveAndRefresh(message: "Reset all 9 widgets to defaults")
                    }
                    Spacer()
                    Button("Apply to All 9") {
                        let base = currentConfig
                        for s in 1...3 {
                            for sz in WidgetSizeKey.allCases {
                                settings.setConfig(base, for: s, size: sz)
                            }
                        }
                        saveAndRefresh(message: "Copied #\(selectedSlot) \(selectedSize.displayName) settings to all 9 widgets")
                    }
                }
            }
            .padding(18)
            .frame(width: 360)

            Divider()

            // Right Inspector: Selected Widget Configuration & Live Preview
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("PastelGarden #\(selectedSlot) • \(selectedSize.displayName)")
                            .font(.title3.weight(.semibold))
                        Text("Configure art, palette, and static info for this widget size")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        regeneratePreview()
                    } label: {
                        Label("New Preview", systemImage: "sparkles")
                    }
                }

                // Live Widget Preview Card
                previewCard
                    .frame(maxWidth: .infinity)
                    .frame(height: 235)

                GroupBox("Widget Settings") {
                    VStack(spacing: 12) {
                        HStack {
                            Text("Artwork")
                                .frame(width: 115, alignment: .trailing)
                                .foregroundStyle(.secondary)
                            Picker("", selection: Binding(
                                get: { currentConfig.artChoice },
                                set: { newVal in
                                    var cfg = currentConfig
                                    cfg.artChoice = newVal
                                    settings.setConfig(cfg, for: selectedSlot, size: selectedSize)
                                    saveAndRefresh(message: "Artwork updated for #\(selectedSlot) \(selectedSize.displayName)")
                                }
                            )) {
                                Text("Auto (\(settings.newYearMode ? "New Year Pool" : "Classic Pool"))").tag("auto")
                                Divider()
                                Section("New Year (15)") {
                                    ForEach(ArtKind.newYearCases, id: \.rawValue) { kind in
                                        Text(kind.displayName).tag(kind.rawValue)
                                    }
                                }
                                Section("Classic (14)") {
                                    ForEach(ArtKind.classicCases, id: \.rawValue) { kind in
                                        Text(kind.displayName).tag(kind.rawValue)
                                    }
                                }
                            }
                            .labelsHidden()
                        }

                        HStack {
                            Text("Color Palette")
                                .frame(width: 115, alignment: .trailing)
                                .foregroundStyle(.secondary)
                            Picker("", selection: Binding(
                                get: { currentConfig.paletteChoice },
                                set: { newVal in
                                    var cfg = currentConfig
                                    cfg.paletteChoice = newVal
                                    settings.setConfig(cfg, for: selectedSlot, size: selectedSize)
                                    saveAndRefresh(message: "Palette updated for #\(selectedSlot) \(selectedSize.displayName)")
                                }
                            )) {
                                Text("Auto Cycle").tag("auto")
                                Divider()
                                ForEach(PastelPaletteID.allCases, id: \.rawValue) { pid in
                                    Text(pid.displayName).tag(pid.rawValue)
                                }
                            }
                            .labelsHidden()
                        }

                        HStack {
                            Text("Static Data")
                                .frame(width: 115, alignment: .trailing)
                                .foregroundStyle(.secondary)
                            Picker("", selection: Binding(
                                get: { currentConfig.infoMode },
                                set: { newVal in
                                    var cfg = currentConfig
                                    cfg.infoMode = newVal
                                    settings.setConfig(cfg, for: selectedSlot, size: selectedSize)
                                    saveAndRefresh(message: "Static info updated for #\(selectedSlot) \(selectedSize.displayName)")
                                }
                            )) {
                                ForEach(WidgetInfoMode.allCases) { mode in
                                    Text(mode.displayName).tag(mode)
                                }
                            }
                            .labelsHidden()
                        }

                        Divider()

                        HStack {
                            Text("Tile Color")
                                .frame(width: 115, alignment: .trailing)
                                .foregroundStyle(.secondary)

                            HStack(spacing: 7) {
                                Button {
                                    var cfg = currentConfig
                                    cfg.customBackgroundHex = nil
                                    settings.setConfig(cfg, for: selectedSlot, size: selectedSize)
                                    saveAndRefresh(message: "Tile color set to palette default")
                                } label: {
                                    Text("Palette")
                                        .font(.caption.weight(.medium))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6)
                                                .fill(currentConfig.customBackgroundHex == nil ? Color.accentColor : Color.primary.opacity(0.08))
                                        )
                                        .foregroundStyle(currentConfig.customBackgroundHex == nil ? .white : .primary)
                                }
                                .buttonStyle(.plain)

                                ForEach(tileColorPresets, id: \.hex) { preset in
                                    let isPresetSelected = currentConfig.customBackgroundHex?.uppercased() == preset.hex
                                    Button {
                                        var cfg = currentConfig
                                        cfg.customBackgroundHex = preset.hex
                                        settings.setConfig(cfg, for: selectedSlot, size: selectedSize)
                                        saveAndRefresh(message: "Tile color set to \(preset.name)")
                                    } label: {
                                        Circle()
                                            .fill(Color(nsColor: NSColor.fromHex(preset.hex) ?? .black))
                                            .frame(width: 18, height: 18)
                                            .overlay(
                                                Circle()
                                                    .stroke(isPresetSelected ? Color.accentColor : Color.white.opacity(0.35), lineWidth: isPresetSelected ? 2.2 : 0.8)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                    .help(preset.name)
                                }

                                ColorPicker(
                                    "",
                                    selection: Binding(
                                        get: {
                                            Color(nsColor: currentConfig.resolvedBackgroundColor(for: previewPalette))
                                        },
                                        set: { newColor in
                                            let ns = NSColor(newColor)
                                            var cfg = currentConfig
                                            cfg.customBackgroundHex = ns.toHexString()
                                            settings.setConfig(cfg, for: selectedSlot, size: selectedSize)
                                            saveAndRefresh(message: "Custom tile color updated")
                                        }
                                    ),
                                    supportsOpacity: false
                                )
                                .labelsHidden()
                                .help("Pick any custom tile color")

                                Spacer()
                            }
                        }

                        HStack {
                            Text("Tile Opacity")
                                .frame(width: 115, alignment: .trailing)
                                .foregroundStyle(.secondary)

                            Slider(
                                value: Binding(
                                    get: { currentConfig.clampedOpacity },
                                    set: { newVal in
                                        var cfg = currentConfig
                                        cfg.backgroundOpacity = newVal
                                        settings.setConfig(cfg, for: selectedSlot, size: selectedSize)
                                        WidgetSettingsStore.save(settings, reloadWidgets: false)
                                        statusText = "Opacity \(Int(round(newVal * 100)))% (click Refresh or release)"
                                    }
                                ),
                                in: 0.0...1.0,
                                step: 0.05
                            ) { editing in
                                if !editing {
                                    saveAndRefresh(message: "Tile opacity \(Int(round(currentConfig.clampedOpacity * 100)))%")
                                }
                            }

                            Text("\(Int(round(currentConfig.clampedOpacity * 100)))%")
                                .font(.system(.caption, design: .monospaced))
                                .frame(width: 40, alignment: .trailing)
                        }
                    }
                    .padding(8)
                }

                Spacer()

                HStack {
                    Text(statusText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        WidgetSettingsStore.save(settings, reloadWidgets: true)
                        regeneratePreview()
                        statusText = "Widgets reloaded ✓"
                    } label: {
                        Label("Refresh Widgets Now", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            regeneratePreview()
        }
    }

    private var headerBlock: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 1) {
                Text("PastelGarden Widgets")
                    .font(.headline)
                Text("v1.2.0 • New Year Edition")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var previewCard: some View {
        let cardSize = previewCardDimensions
        ZStack {
            // Desktop-like backdrop so tile color and transparency are clearly visible
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.22, green: 0.28, blue: 0.39),
                            Color(red: 0.34, green: 0.26, blue: 0.38),
                            Color(red: 0.19, green: 0.31, blue: 0.34)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    HStack(spacing: 28) {
                        Circle()
                            .fill(Color.white.opacity(0.10))
                            .frame(width: 90, height: 90)
                            .offset(x: -40, y: -25)
                        Circle()
                            .fill(Color.pink.opacity(0.12))
                            .frame(width: 120, height: 120)
                            .offset(x: 45, y: 30)
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))

            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(nsColor: previewTileBackground).opacity(currentConfig.clampedOpacity))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.white.opacity(0.16), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.22), radius: 8, y: 4)

                previewCardContent
                    .padding(12)
            }
            .frame(width: cardSize.width, height: cardSize.height)
        }
    }

    private var previewCardDimensions: CGSize {
        switch selectedSize {
        case .small: return CGSize(width: 170, height: 170)
        case .medium: return CGSize(width: 345, height: 170)
        case .large: return CGSize(width: 240, height: 222)
        }
    }

    @ViewBuilder
    private var previewCardContent: some View {
        let mode = currentConfig.infoMode
        switch selectedSize {
        case .small:
            VStack(spacing: 3) {
                if mode != .artOnly && mode != .titleOnly {
                    HStack {
                        Text(previewSmallTopText(mode: mode))
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .foregroundStyle(Color(nsColor: previewPalette.leafTip).opacity(0.9))
                            .lineLimit(1)
                        Spacer()
                    }
                }
                previewArtImageView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                if mode == .dateAndTitle || mode == .titleOnly || mode == .newYearCountdown || mode == .paletteAndTitle {
                    HStack {
                        Text(previewArtTitle)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(Color(nsColor: previewPalette.accent).opacity(0.82))
                            .lineLimit(1)
                        Spacer()
                    }
                }
            }
        case .medium:
            if mode == .artOnly {
                previewArtImageView.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                HStack(spacing: 10) {
                    previewArtImageView.frame(maxWidth: .infinity, maxHeight: .infinity)
                    VStack(alignment: .trailing, spacing: 4) {
                        Spacer()
                        if mode == .dateAndTitle || mode == .dateOnly {
                            Text(formattedDate("d"))
                                .font(.system(size: 26, weight: .light, design: .monospaced))
                                .foregroundStyle(Color(nsColor: previewPalette.petalSecondary))
                            Text(formattedDate("MMM • EEE"))
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(Color(nsColor: previewPalette.leafTip).opacity(0.88))
                        } else if mode == .newYearCountdown {
                            Text("1d")
                                .font(.system(size: 24, weight: .light, design: .monospaced))
                                .foregroundStyle(Color(nsColor: previewPalette.petalSecondary))
                            Text("New Year Eve")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(Color(nsColor: previewPalette.leafTip).opacity(0.88))
                        } else if mode == .paletteAndTitle {
                            Text(previewPalette.id.displayName)
                                .font(.system(size: 12, weight: .medium, design: .monospaced))
                                .foregroundStyle(Color(nsColor: previewPalette.petalSecondary))
                                .multilineTextAlignment(.trailing)
                        }
                        if mode != .dateOnly {
                            Text(previewArtTitle)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(Color(nsColor: previewPalette.accent).opacity(0.8))
                                .multilineTextAlignment(.trailing)
                                .lineLimit(2)
                        }
                    }
                    .frame(minWidth: 100)
                }
            }
        case .large:
            VStack(spacing: 6) {
                if mode != .artOnly {
                    HStack {
                        if mode != .titleOnly {
                            Text(mode == .paletteAndTitle ? previewPalette.id.displayName : formattedDate("EEEE, d MMM"))
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundStyle(Color(nsColor: previewPalette.leafTip).opacity(0.88))
                                .lineLimit(1)
                        }
                        Spacer()
                        if mode != .dateOnly {
                            Text(previewArtTitle)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(Color(nsColor: previewPalette.accent).opacity(0.82))
                                .lineLimit(1)
                        }
                    }
                }
                previewArtImageView.frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    @ViewBuilder
    private var previewArtImageView: some View {
        if let previewImage {
            Image(nsImage: previewImage)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
        }
    }

    private func previewSmallTopText(mode: WidgetInfoMode) -> String {
        switch mode {
        case .dateAndTitle, .dateOnly: return formattedDate("EEE, d MMM")
        case .newYearCountdown: return "1d to 2027"
        case .paletteAndTitle: return previewPalette.id.displayName
        default: return ""
        }
    }

    private func formattedDate(_ format: String) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = format
        return fmt.string(from: Date())
    }

    private func tileIndicatorColor(for cfg: WidgetSlotConfig, slot: Int) -> Color {
        let palette = PastelPalette.palette(for: cfg.resolvePaletteID(slot: slot, offset: 0))
        return Color(nsColor: cfg.resolvedBackgroundColor(for: palette)).opacity(max(0.2, cfg.clampedOpacity))
    }

    private func shortSummary(for cfg: WidgetSlotConfig) -> String {
        let base: String
        if cfg.artChoice != "auto", let kind = ArtKind(rawValue: cfg.artChoice) {
            base = kind.displayName
        } else {
            base = cfg.infoMode.displayName
        }
        let pct = Int(round(cfg.clampedOpacity * 100))
        return pct < 100 ? "\(pct)% • \(base)" : base
    }

    private func saveAndRefresh(message: String) {
        WidgetSettingsStore.save(settings, reloadWidgets: true)
        regeneratePreview()
        statusText = "\(message) • Widgets reloaded ✓"
    }

    private func regeneratePreview() {
        let cfg = currentConfig
        let paletteID = cfg.resolvePaletteID(slot: selectedSlot, offset: 0)
        let palette = PastelPalette.palette(for: paletteID)
        let enabledKinds = cfg.resolveEnabledKinds(newYearMode: settings.newYearMode)

        let cols: Int
        let rows: Int
        let pixelSize: CGSize
        let fontSize: CGFloat

        switch selectedSize {
        case .small:
            cols = 34; rows = 18; pixelSize = CGSize(width: 155, height: 145); fontSize = 6.8
        case .medium:
            cols = (cfg.infoMode == .artOnly) ? 56 : 40
            rows = 20
            pixelSize = CGSize(width: (cfg.infoMode == .artOnly) ? 320 : 215, height: 150)
            fontSize = 7.2
        case .large:
            cols = 58; rows = 30; pixelSize = CGSize(width: 330, height: 300); fontSize = 8.4
        }

        let artwork = generator.generateRandom(cols: cols, rows: rows, enabledKinds: enabledKinds, density: settings.density)
        previewPalette = palette
        previewArtTitle = artwork.kind.displayName
        previewImage = ASCIIImageRenderer.render(
            artwork: artwork,
            palette: palette,
            cols: cols,
            rows: rows,
            pixelSize: pixelSize,
            fontSize: fontSize,
            snowflakesEnabled: settings.snowflakesEnabled
        )
    }
}
