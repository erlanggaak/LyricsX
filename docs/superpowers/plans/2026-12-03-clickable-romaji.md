# Clickable Romaji Implementation Plan

> **For agentic workers:** use superpowers:executing-plans to implement task-by-task.

**Goal:** One clickable menu bar lyric item showing Japanese readings in Latin letters.
**Architecture:** Extend the matching 1.9.2 source, reuse combined status-item mode,
and add a Foundation-only JapaneseRomanizer consumed by the menu bar controller.
**Tech Stack:** Swift, CoreFoundation Japanese tokenizer, AppKit, GitHub Actions.
**Spec:** ../specs/2026-12-03-clickable-romaji-design.md

## Global Constraints
- Local conversion, no network translation, preserve stored lyrics.
- Japanese only; preserve Latin text, emoji, punctuation, and non-Japanese lyrics.
- Preserve the original fork master; work on custom/clickable-romaji.
- Reuse the fresh isolated clone; no user checkout is modified.

## Review Focus
- Han-only Japanese with language hint versus Chinese text.
- Mixed Latin/Japanese and UTF-16 ranges including emoji.
- Toggling romaji while paused must refresh the current lyric.
- Blank/missing lines and no track must leave a clickable placeholder.
- Long romaji must continue to use the existing scrolling/timing behavior.

### Task 1: Japanese romanization
Files: LyricsXPackage/Sources/LyricsXFoundation/JapaneseRomanizer.swift;
LyricsXPackage/Tests/LyricsXFoundationTests/JapaneseRomanizerTests.swift;
Scripts/test-romaji.sh.
Interface: JapaneseRomanizer.romanize(_:language:) -> String.
- [x] Write real tokenizer tests for the screenshot phrase, kana, Han-only ja,
Chinese, English, mixed text, emoji, punctuation, whitespace, and empty input.
- [x] Run Scripts/test-romaji.sh; observe missing implementation failure.
- [x] Implement local Japanese tokenization and ASCII Latin output.
- [x] Run Scripts/test-romaji.sh; require all tests passing.

### Task 2: Menu bar integration
Files: LyricsX/Controller/MenuBarLyricsController.swift, LyricsX/Utility/Global.swift,
LyricsX/Supporting Files/UserDefaults.plist, LyricsX/Component/AppDelegate.swift.
Consumes Task 1; produces a checked menu toggle, immediate redraw, default single
item, and custom-build updater isolation.
- [x] Add MenuBarLyricsRomajiEnabled preference, default true, and CombinedMenubarLyrics true.
- [x] Apply conversion only to displayed content and refresh on preference changes.
- [x] Add a menu toggle and keep placeholder/menu attachment behavior intact.
- [x] Disable upstream automatic updater only when the custom Info.plist flag is set.
- [x] Validate plists and compile the app in Task 3.

### Task 3: Build and install
Files: .github/workflows/custom-build.yml, documentation for personal builds.
- [x] Add manual CI build/test workflow without upstream signing credentials.
- [x] Review full diff, push the authorized custom branch, dispatch build.
- [x] Inspect CI tests and build result; download and verify artifact.
- [x] Back up installed app/preferences, install personal build, enable preferences.
- [x] Verify one menu item and click-to-open behavior on the Mac; document limits.

## Verification

Completed on 2026-12-03. CI run 47029517373 passed full Release build, 11 XCTest tests, and 21 smoke scenarios. Package checksum and deep signature verified locally. Installed in /Applications/LyricsX.app; combined-item and romaji preferences enabled. User confirmed romaji, no separate icon, and click-to-open menu. Final metadata was stamped 1.9.2 (10903000) and ad-hoc signature reverified without recompiling code. Original app and preferences retained.
