#!/bin/zsh
set -euo pipefail

REPO="qkar1m5k/PastelGardenWidgets"
APP_NAME="PastelGardenWidgets.app"
EXT_NAME="PastelGardenWidgetExtension.appex"
ASSET_NAME="PastelGardenWidgets-macOS-Universal.zip"
INSTALL_DIR="/Applications"
TARGET_APP="$INSTALL_DIR/$APP_NAME"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOCAL_APP="$SCRIPT_DIR/$APP_NAME"

echo "Installing PastelGarden Widgets..."

killall PastelGardenWidgets 2>/dev/null || true

if [[ -d "$LOCAL_APP" ]]; then
    rm -rf "$TARGET_APP"
    cp -R "$LOCAL_APP" "$TARGET_APP"
else
    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_DIR"' EXIT
    DOWNLOAD_URL="https://github.com/$REPO/releases/latest/download/$ASSET_NAME"
    echo "Downloading latest release from $DOWNLOAD_URL..."
    curl -fsSL "$DOWNLOAD_URL" -o "$TMP_DIR/$ASSET_NAME"
    ditto -x -k "$TMP_DIR/$ASSET_NAME" "$TMP_DIR/extracted"

    FOUND_APP="$(find "$TMP_DIR/extracted" -maxdepth 3 -name "$APP_NAME" -type d | head -n 1)"
    if [[ -z "$FOUND_APP" ]]; then
        echo "Error: $APP_NAME not found in release archive." >&2
        exit 1
    fi
    rm -rf "$TARGET_APP"
    cp -R "$FOUND_APP" "$TARGET_APP"
fi

xattr -dr com.apple.quarantine "$TARGET_APP" 2>/dev/null || true

# Re-sign inside-out preserving extension sandbox entitlements
codesign --force --sign - --preserve-metadata=entitlements "$TARGET_APP/Contents/PlugIns/$EXT_NAME"
codesign --force --sign - "$TARGET_APP"
touch "$TARGET_APP"

/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$TARGET_APP"
pluginkit -a "$TARGET_APP/Contents/PlugIns/$EXT_NAME" || true

echo "Installed: $TARGET_APP"
echo "Opening PastelGarden Widgets settings..."
open "$TARGET_APP"
