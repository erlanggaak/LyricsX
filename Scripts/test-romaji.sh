#!/bin/bash
# Test the Foundation-only romanizer without fetching the full app dependencies.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
scratch="$(mktemp -d "${TMPDIR:-/tmp}/lyricsx-romaji.XXXXXX")"
trap 'rm -rf "$scratch"' EXIT
export CLANG_MODULE_CACHE_PATH="$root/build/romaji-module-cache"
export SWIFTPM_MODULECACHE_OVERRIDE="$CLANG_MODULE_CACHE_PATH"
swiftc -module-cache-path "$CLANG_MODULE_CACHE_PATH" \
    "$root/LyricsXPackage/Sources/LyricsXFoundation/JapaneseRomanizer.swift" \
    "$root/LyricsXPackage/Sources/LyricsXFoundation/MenuBarLyricsLinePolicy.swift" \
    "$root/Scripts/check-romaji.swift" -o "$scratch/romaji-smoke"
"$scratch/romaji-smoke"
if [[ "$(xcode-select -p)" == */CommandLineTools ]]; then
    exit 0
fi
mkdir -p "$scratch/Sources/RomajiCore" "$scratch/Tests/RomajiCoreTests"
cat > "$scratch/Package.swift" <<'SWIFT'
// swift-tools-version: 6.2
import PackageDescription
let package = Package(name: "RomajiCore", platforms: [.macOS(.v12)], targets: [
    .target(name: "RomajiCore"),
    .testTarget(name: "RomajiCoreTests", dependencies: ["RomajiCore"],
        swiftSettings: [.define("ROMAJI_STANDALONE")]),
])
SWIFT
cp "$root/LyricsXPackage/Sources/LyricsXFoundation/JapaneseRomanizer.swift" "$scratch/Sources/RomajiCore/"
cp "$root/LyricsXPackage/Sources/LyricsXFoundation/MenuBarLyricsLinePolicy.swift" "$scratch/Sources/RomajiCore/"
cp "$root/LyricsXPackage/Tests/LyricsXFoundationTests/JapaneseRomanizerTests.swift" "$scratch/Tests/RomajiCoreTests/"
swift test --package-path "$scratch" --disable-sandbox \
    --cache-path "$scratch/cache" --config-path "$scratch/config" \
    --security-path "$scratch/security" \
    -Xswiftc -module-cache-path -Xswiftc "$scratch/module-cache"
