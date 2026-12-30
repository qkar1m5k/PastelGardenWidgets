#!/bin/zsh
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="PastelGardenWidgets.app"
EXT_NAME="PastelGardenWidgetExtension.appex"
BUILD_DIR="$PROJECT_DIR/build"
APP_DIR="$BUILD_DIR/$APP_NAME"
EXT_DIR="$APP_DIR/Contents/PlugIns/$EXT_NAME"
INSTALL_DIR="/Applications"

SHARED_SOURCES=(
    "$PROJECT_DIR/Shared/ArtDensity.swift"
    "$PROJECT_DIR/Shared/PastelPalette.swift"
    "$PROJECT_DIR/Shared/ASCIIGenerator.swift"
    "$PROJECT_DIR/Shared/ASCIIGenerator+NewYear.swift"
    "$PROJECT_DIR/Shared/ASCIIImageRenderer.swift"
    "$PROJECT_DIR/Shared/WidgetSettingsStore.swift"
)

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources" "$EXT_DIR/Contents/MacOS"

compile_ext_arch() {
    local arch="$1"
    local out="$2"
    swiftc \
        -O \
        -target "${arch}-apple-macosx14.0" \
        -parse-as-library \
        -application-extension \
        -Xlinker -e -Xlinker _NSExtensionMain \
        -module-name PastelGardenWidgetExtension \
        -framework Cocoa \
        -framework SwiftUI \
        -framework WidgetKit \
        -o "$out" \
        "${SHARED_SOURCES[@]}" \
        "$PROJECT_DIR/WidgetExtension/PastelGardenWidget.swift"
}

compile_app_arch() {
    local arch="$1"
    local out="$2"
    swiftc \
        -O \
        -target "${arch}-apple-macosx14.0" \
        -parse-as-library \
        -module-name PastelGardenWidgets \
        -framework Cocoa \
        -framework SwiftUI \
        -framework WidgetKit \
        -o "$out" \
        "${SHARED_SOURCES[@]}" \
        "$PROJECT_DIR/App/PastelGardenWidgetsApp.swift"
}

if [[ "${1:-}" == "--universal" || "${1:-}" == "--release" ]]; then
    EXT_ARM="$BUILD_DIR/ext-arm64"
    EXT_X86="$BUILD_DIR/ext-x86_64"
    APP_ARM="$BUILD_DIR/app-arm64"
    APP_X86="$BUILD_DIR/app-x86_64"

    compile_ext_arch "arm64" "$EXT_ARM"
    compile_ext_arch "x86_64" "$EXT_X86"
    lipo -create "$EXT_ARM" "$EXT_X86" -output "$EXT_DIR/Contents/MacOS/PastelGardenWidgetExtension"

    compile_app_arch "arm64" "$APP_ARM"
    compile_app_arch "x86_64" "$APP_X86"
    lipo -create "$APP_ARM" "$APP_X86" -output "$APP_DIR/Contents/MacOS/PastelGardenWidgets"

    rm -f "$EXT_ARM" "$EXT_X86" "$APP_ARM" "$APP_X86"
    echo "Built Universal binaries (arm64 + x86_64)"
else
    HOST_ARCH="$(uname -m)"
    compile_ext_arch "$HOST_ARCH" "$EXT_DIR/Contents/MacOS/PastelGardenWidgetExtension"
    compile_app_arch "$HOST_ARCH" "$APP_DIR/Contents/MacOS/PastelGardenWidgets"
    echo "Built native binaries ($HOST_ARCH)"
fi

cp "$PROJECT_DIR/WidgetExtension/Info.plist" "$EXT_DIR/Contents/Info.plist"
cp "$PROJECT_DIR/App/Info.plist" "$APP_DIR/Contents/Info.plist"
cp "$PROJECT_DIR/App/AppIcon.icns" "$APP_DIR/Contents/Resources/AppIcon.icns"

# Sign inside-out (extension with sandbox entitlement, then host app)
codesign --force --sign - --entitlements "$PROJECT_DIR/WidgetExtension/Entitlements.plist" "$EXT_DIR"
codesign --force --sign - "$APP_DIR"

if [[ "${1:-}" == "--release" ]]; then
    STAGE_DIR="$BUILD_DIR/release-stage"
    ZIP_PATH="$BUILD_DIR/PastelGardenWidgets-macOS-Universal.zip"
    rm -rf "$STAGE_DIR" "$ZIP_PATH"
    mkdir -p "$STAGE_DIR"
    cp -R "$APP_DIR" "$STAGE_DIR/$APP_NAME"
    cp "$PROJECT_DIR/install.sh" "$STAGE_DIR/Install PastelGardenWidgets.command"
    chmod +x "$STAGE_DIR/Install PastelGardenWidgets.command"
    (cd "$STAGE_DIR" && ditto -c -k --sequesterRsrc --keepParent . "$ZIP_PATH")
    rm -rf "$STAGE_DIR"
    echo "Created release archive: $ZIP_PATH"
fi

# Install to /Applications and register with LaunchServices & pluginkit
killall PastelGardenWidgets 2>/dev/null || true
rm -rf "$INSTALL_DIR/$APP_NAME"
cp -R "$APP_DIR" "$INSTALL_DIR/$APP_NAME"
xattr -dr com.apple.quarantine "$INSTALL_DIR/$APP_NAME" 2>/dev/null || true
touch "$INSTALL_DIR/$APP_NAME"

/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$INSTALL_DIR/$APP_NAME"
pluginkit -a "$INSTALL_DIR/$APP_NAME/Contents/PlugIns/$EXT_NAME" || true

echo "Built and installed: $INSTALL_DIR/$APP_NAME"
