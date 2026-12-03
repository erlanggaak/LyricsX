import Foundation
import CoreFoundation

/// Local Japanese readings for display. Never changes the stored lyric text.
public enum JapaneseRomanizer {
    public static func romanize(_ text: String, language: String?) -> String {
        guard !text.isEmpty else { return text }
        if let language, !language.isEmpty {
            guard language.lowercased().hasPrefix("ja") else { return text }
        } else {
            let hasKana = text.unicodeScalars.contains(where: isKana)
            let detected = CFStringTokenizerCopyBestStringLanguage(
                text as CFString, CFRange(location: 0, length: (text as NSString).length)
            ) as String?
            guard hasKana || detected == "ja" else { return text }
        }

        let source = text as NSString
        let tokenizer = CFStringTokenizerCreate(
            nil, text as CFString, CFRange(location: 0, length: source.length),
            kCFStringTokenizerUnitWord, Locale(identifier: "ja") as NSLocale
        )
        var result = ""
        var position = 0
        var previousWasRomanized = false
        while CFStringTokenizerAdvanceToNextToken(tokenizer) != [] {
            let tokenRange = CFStringTokenizerGetCurrentTokenRange(tokenizer)
            let range = NSRange(location: tokenRange.location, length: tokenRange.length)
            guard range.location >= position, NSMaxRange(range) <= source.length else { continue }
            let gap = source.substring(with: NSRange(location: position, length: range.location - position))
            let token = source.substring(with: range)
            let isJapanese = token.unicodeScalars.contains { isKana($0) || isHan($0) }
            var displayed = token
            if isJapanese {
                let reading = CFStringTokenizerCopyCurrentTokenAttribute(
                    tokenizer, kCFStringTokenizerAttributeLatinTranscription
                ) as? String
                // Kana can still be read if the dictionary has no token reading.
                let kanaReading = token.unicodeScalars.contains(where: isHan)
                    ? nil : token.applyingTransform(.toLatin, reverse: false)
                let availableReading = reading.flatMap { $0.isEmpty ? nil : $0 }
                displayed = (availableReading ?? kanaReading ?? token)
                    .applyingTransform(.stripDiacritics, reverse: false) ?? token
                if displayed.isEmpty { displayed = token }
            }
            let wasRomanized = displayed != token
            result += gap
            if gap.isEmpty, !result.isEmpty,
               previousWasRomanized || wasRomanized,
               result.last?.isLetter == true, displayed.first?.isLetter == true {
                result += " "
            }
            result += displayed
            position = NSMaxRange(range)
            previousWasRomanized = wasRomanized
        }
        result += source.substring(from: position)
        return result
    }

    private static func isKana(_ scalar: Unicode.Scalar) -> Bool {
        (0x3040...0x30FF).contains(scalar.value)
            || (0x31F0...0x31FF).contains(scalar.value)
            || (0xFF66...0xFF9F).contains(scalar.value)
    }

    private static func isHan(_ scalar: Unicode.Scalar) -> Bool {
        (0x3400...0x9FFF).contains(scalar.value)
            || (0xF900...0xFAFF).contains(scalar.value)
            || (0x20000...0x323AF).contains(scalar.value)
    }
}
