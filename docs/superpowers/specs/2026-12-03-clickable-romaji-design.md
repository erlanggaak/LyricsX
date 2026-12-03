# Clickable menu bar lyrics with romaji

Approved in chat on 2026-12-03: use the installed MxIris LyricsX 1.9.2 source,
show a single clickable lyric item, and replace Japanese menu bar lyrics with
romaji. Preserve original lyrics and existing desktop behavior. Use local macOS
Japanese tokenization; no translation service, API key, or new runtime dependency.

Approaches: rebuilding the 2022 original would regress installed features;
extending the matching 1.9.2 fork preserves them. Existing combined-item mode
already provides click-to-open behavior, so enable it by default. Add a checked
menu option for romaji, enabled by default, that refreshes the current line
immediately. Non-Japanese lyrics stay unchanged. Keep the existing LyricsX
placeholder when there is no active lyric. Kanji readings can be ambiguous.

Build a personal app artifact on GitHub Actions because this Mac has Command Line
Tools but no full Xcode. Keep the fork's original master and put the modern code
and customization on custom/clickable-romaji. Preserve an installed-app backup
before replacement. A personal build has no upstream Developer ID/notarization;
do not publish it as an official release. Disable the upstream updater in this
custom build so it cannot overwrite the customization.
