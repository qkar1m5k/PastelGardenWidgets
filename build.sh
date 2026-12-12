#!/bin/zsh
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="PastelGardenWidgets.app"
EXT_NAME="PastelGardenWidgetExtension.appex"
BUILD_DIR="$PROJECT_DIR/build"
APP_DIR="$BUILD_DIR/$APP_NAME"
EXT_DIR="$APP_DIR/Contents/PlugIns/$EXT_NAME"
INSTALL_DIR="/Applications"

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$EXT_DIR/Contents/MacOS"

# 1. Build Widget Extension (.appex)
swiftc \
    -O \
    -parse-as-library \
    -application-extension \
    -Xlinker -e -Xlinker _NSExtensionMain \
    -module-name PastelGardenWidgetExtension \
    -framework Cocoa \
    -framework SwiftUI \
    -framework WidgetKit \
    -o "$EXT_DIR/Contents/MacOS/PastelGardenWidgetExtension" \
    "$PROJECT_DIR/Shared/ArtDensity.swift" \
    "$PROJECT_DIR/Shared/PastelPalette.swift" \
    "$PROJECT_DIR/Shared/ASCIIGenerator.swift" \
    "$PROJECT_DIR/Shared/ASCIIImageRenderer.swift" \
    "$PROJECT_DIR/WidgetExtension/PastelGardenWidget.swift"

cp "$PROJECT_DIR/WidgetExtension/Info.plist" "$EXT_DIR/Contents/Info.plist"

# 2. Build Host App (.app)
swiftc \
    -O \
    -parse-as-library \
    -module-name PastelGardenWidgets \
    -framework Cocoa \
    -framework SwiftUI \
    -framework WidgetKit \
    -o "$APP_DIR/Contents/MacOS/PastelGardenWidgets" \
    "$PROJECT_DIR/Shared/ArtDensity.swift" \
    "$PROJECT_DIR/Shared/PastelPalette.swift" \
    "$PROJECT_DIR/Shared/ASCIIGenerator.swift" \
    "$PROJECT_DIR/Shared/ASCIIImageRenderer.swift" \
    "$PROJECT_DIR/App/PastelGardenWidgetsApp.swift"

cp "$PROJECT_DIR/App/Info.plist" "$APP_DIR/Contents/Info.plist"

# 3. Sign inside-out (extension first with sandbox entitlements, then app)
codesign --force --sign - --entitlements "$PROJECT_DIR/WidgetExtension/Entitlements.plist" "$EXT_DIR"
codesign --force --sign - --entitlements "$PROJECT_DIR/WidgetExtension/Entitlements.plist" "$APP_DIR"

# 4. Install to /Applications and register with LaunchServices & pluginkit
rm -rf "$INSTALL_DIR/$APP_NAME"
cp -R "$APP_DIR" "$INSTALL_DIR/$APP_NAME"

/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$INSTALL_DIR/$APP_NAME"
pluginkit -a "$INSTALL_DIR/$APP_NAME/Contents/PlugIns/$EXT_NAME" || true

echo "Built and installed: $INSTALL_DIR/$APP_NAME"
