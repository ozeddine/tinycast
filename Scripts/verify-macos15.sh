#!/bin/bash
# Verify that the current tree builds cleanly for macOS 15.0 (Sequoia) against the macOS 26 SDK,
# with minos 15.0 on the app and all embedded helpers and weak linkage for macOS 26-only symbols.
#
# Usage:
#   ./Scripts/verify-macos15.sh
#   ./Scripts/verify-macos15.sh --keep-build   # leave built Tinycast.app in /tmp for inspection
set -euo pipefail

KEEP_BUILD=0
for arg in "$@"; do
    case "$arg" in
        --keep-build) KEEP_BUILD=1 ;;
        -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "Unknown argument: $arg" >&2; exit 64 ;;
    esac
done

REPO_ROOT="$(cd "$(dirname "$0")/.." && git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

DERIVED="$(mktemp -d /tmp/tinycast-verify-macos15.XXXXXX)"
cleanup() {
    if [ "$KEEP_BUILD" -eq 0 ]; then
        rm -rf "$DERIVED"
    else
        echo "▸ Kept build output at: $DERIVED/Build/Products/Release/Tinycast.app"
    fi
}
trap cleanup EXIT

echo "▸ Building Tinycast (Release, arm64, unsigned verification build)…"
LOG="$DERIVED/build.log"
if ! xcodebuild -project Tinycast.xcodeproj -scheme Tinycast -configuration Release \
    -destination "platform=macOS,arch=arm64" \
    -derivedDataPath "$DERIVED" \
    SWIFT_COMPILATION_MODE=incremental \
    CODE_SIGNING_ALLOWED=NO \
    build > "$LOG" 2>&1; then
    grep -E "error:|While emitting IR|While running pass|BUILD FAILED" "$LOG" | tail -n 40
    echo "✗ Build failed (full log: $LOG)" >&2
    KEEP_BUILD=1
    exit 1
fi

APP="$DERIVED/Build/Products/Release/Tinycast.app"
BIN="$APP/Contents/MacOS/Tinycast"

echo "▸ Checking LSMinimumSystemVersion…"
PLIST_MIN="$(/usr/libexec/PlistBuddy -c 'Print :LSMinimumSystemVersion' "$APP/Contents/Info.plist")"
if [ "$PLIST_MIN" != "15.0" ]; then
    echo "✗ Expected LSMinimumSystemVersion 15.0, got '$PLIST_MIN'" >&2
    exit 2
fi
echo "  ✓ LSMinimumSystemVersion = $PLIST_MIN"

echo "▸ Checking minos 15.0 on app and embedded helpers…"
for target in \
    "$BIN" \
    "$APP/Contents/Helpers/ClipboardTextHelper" \
    "$APP/Contents/Helpers/FileIndexHelper" \
    "$APP/Contents/Helpers/Tinycast Dictation.app/Contents/MacOS/Tinycast Dictation"
do
    [ -f "$target" ] || { echo "✗ Missing binary: $target" >&2; exit 2; }
    MINOS="$(xcrun vtool -arch arm64 -show-build-version "$target" | awk '/minos/{print $2}')"
    if [ "$MINOS" != "15.0" ]; then
        echo "✗ $(basename "$target"): expected minos 15.0, got '$MINOS'" >&2
        exit 2
    fi
    echo "  ✓ $(basename "$target"): minos $MINOS"
done

echo "▸ Checking FoundationModels weak linkage…"
FM_LINE="$(otool -L "$BIN" | grep 'FoundationModels.framework' || true)"
if [ -n "$FM_LINE" ] && ! grep -q 'weak)' <<< "$FM_LINE"; then
    echo "✗ FoundationModels.framework is strongly linked — would crash at launch on macOS 15:" >&2
    echo "  $FM_LINE" >&2
    exit 3
fi
echo "  ✓ FoundationModels linkage ok (${FM_LINE:+weak-linked})"

echo "▸ Checking for non-weak macOS 26-only symbols…"
STRONG="$(xcrun nm -m -arch arm64 "$BIN" 2>/dev/null \
    | grep -i -E 'glass|FoundationModels|LanguageModel|TranslationSession' \
    | grep -v weak || true)"
if [ -n "$STRONG" ]; then
    echo "✗ Found non-weak macOS 26-only symbols:" >&2
    echo "$STRONG" | head -n 20 >&2
    exit 3
fi
echo "  ✓ Zero strong macOS 26-only symbols"

echo "✓ macOS 15.0 verification passed"
