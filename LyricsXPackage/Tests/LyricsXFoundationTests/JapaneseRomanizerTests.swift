import XCTest
#if ROMAJI_STANDALONE
@testable import RomajiCore
#else
@testable import LyricsXFoundation
#endif

final class JapaneseRomanizerTests: XCTestCase {
    func testScreenshotLineBecomesReadableLatin() {
        let result = JapaneseRomanizer.romanize("無計画に車を走らせた", language: "ja")
        XCTAssertTrue(result.contains("kuruma"), result)
        XCTAssertTrue(result.replacingOccurrences(of: " ", with: "").contains("hashiraseta"), result)
        XCTAssertFalse(result.unicodeScalars.contains { $0.value > 127 }, result)
        XCTAssertTrue(result.contains(" "), result)
    }

    func testKanaWithoutMetadata() {
        let result = JapaneseRomanizer.romanize("ありがとう", language: nil)
        XCTAssertEqual(result, "arigatou")
    }

    func testHanOnlyJapaneseUsesJapaneseReading() {
        XCTAssertEqual(JapaneseRomanizer.romanize("日本", language: "ja-JP"), "nippon")
    }

    func testChineseIsUnchanged() {
        XCTAssertEqual(JapaneseRomanizer.romanize("我喜欢音乐", language: "zh-Hans"), "我喜欢音乐")
        XCTAssertEqual(JapaneseRomanizer.romanize("我喜欢音乐", language: nil), "我喜欢音乐")
    }

    func testEnglishIsUnchangedEvenWithJapaneseHint() {
        XCTAssertEqual(JapaneseRomanizer.romanize("Hello, WORLD!", language: "ja"), "Hello, WORLD!")
    }

    func testMixedTextKeepsLatinAndEmoji() {
        let result = JapaneseRomanizer.romanize("🎵 君と Hello WORLD! 🌸", language: "ja")
        XCTAssertTrue(result.hasPrefix("🎵 "), result)
        XCTAssertTrue(result.hasSuffix(" Hello WORLD! 🌸"), result)
        XCTAssertFalse(result.contains("君"), result)
        XCTAssertFalse(result.contains("と"), result)
    }

    func testPunctuationAndWhitespaceSurvive() {
        let result = JapaneseRomanizer.romanize("  ありがとう！\nありがとう？  ", language: "ja")
        XCTAssertEqual(result, "  arigatou！\narigatou？  ")
    }

    func testEmptyAndWhitespaceAreUnchanged() {
        XCTAssertEqual(JapaneseRomanizer.romanize("", language: "ja"), "")
        XCTAssertEqual(JapaneseRomanizer.romanize(" \n ", language: nil), " \n ")
    }

    func testNonJapaneseScriptsAreUnchanged() {
        for text in ["안녕하세요", "Привет", "مرحبا", "café déjà vu"] {
            XCTAssertEqual(JapaneseRomanizer.romanize(text, language: nil), text)
        }
    }

    func testUnknownKanjiIsNeverDeleted() {
        XCTAssertEqual(JapaneseRomanizer.romanize("﨑", language: "ja"), "﨑")
        XCTAssertTrue(JapaneseRomanizer.romanize("𠮷野家で食べる", language: "ja").contains("𠮷"))
        XCTAssertTrue(JapaneseRomanizer.romanize("你好 ありがとう", language: "ja").contains("你好"))
    }

    func testBlankMenuBarLinesUsePlaceholder() {
        XCTAssertEqual(MenuBarLyricsLinePolicy.nonemptyText("", placeholder: "LyricsX"), "LyricsX")
        XCTAssertEqual(MenuBarLyricsLinePolicy.nonemptyText(" \n ", placeholder: "LyricsX"), "LyricsX")
        XCTAssertEqual(MenuBarLyricsLinePolicy.nonemptyText("  kimi  ", placeholder: "LyricsX"), "  kimi  ")
    }
}
