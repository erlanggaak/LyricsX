import Foundation

// Command Line Tools have Foundation but do not ship XCTest. This smoke test
// exercises the production converter there; full Xcode also runs XCTest.
@main
enum RomajiSmokeTest {
    static func main() {
        let screenshot = JapaneseRomanizer.romanize("無計画に車を走らせた", language: "ja")
        precondition(screenshot.contains("kuruma"), screenshot)
        precondition(screenshot.replacingOccurrences(of: " ", with: "").contains("hashiraseta"), screenshot)
        precondition(screenshot.unicodeScalars.allSatisfy { $0.value < 128 }, screenshot)
        for (text, language, expected) in [
            ("ありがとう", nil, "arigatou"),
            ("日本", "ja-JP", "nippon"),
            ("我喜欢音乐", "zh-Hans", "我喜欢音乐"),
            ("我喜欢音乐", nil, "我喜欢音乐"),
            ("Hello, WORLD!", "ja", "Hello, WORLD!"),
            ("  ありがとう！\nありがとう？  ", "ja", "  arigatou！\narigatou？  "),
            ("", "ja", ""),
            (" \n ", nil, " \n "),
            ("안녕하세요", nil, "안녕하세요"),
            ("Привет", nil, "Привет"),
            ("مرحبا", nil, "مرحبا"),
            ("café déjà vu", nil, "café déjà vu"),
        ] as [(String, String?, String)] {
            let actual = JapaneseRomanizer.romanize(text, language: language)
            precondition(actual == expected, "\(text): expected \(expected), got \(actual)")
        }
        let mixed = JapaneseRomanizer.romanize("🎵 君と Hello WORLD! 🌸", language: "ja")
        precondition(mixed.hasPrefix("🎵 ") && mixed.hasSuffix(" Hello WORLD! 🌸"), mixed)
        precondition(!mixed.contains("君") && !mixed.contains("と"), mixed)
        precondition(JapaneseRomanizer.romanize("﨑", language: "ja") == "﨑")
        precondition(JapaneseRomanizer.romanize("𠮷野家で食べる", language: "ja").contains("𠮷"))
        precondition(JapaneseRomanizer.romanize("你好 ありがとう", language: "ja").contains("你好"))
        precondition(MenuBarLyricsLinePolicy.nonemptyText("", placeholder: "LyricsX") == "LyricsX")
        precondition(MenuBarLyricsLinePolicy.nonemptyText(" \n ", placeholder: "LyricsX") == "LyricsX")
        precondition(MenuBarLyricsLinePolicy.nonemptyText("  kimi  ", placeholder: "LyricsX") == "  kimi  ")
        print("Romaji smoke tests passed (21 scenarios). Screenshot: \(screenshot)")
    }
}
