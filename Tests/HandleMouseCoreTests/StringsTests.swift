import XCTest
@testable import HandleMouseCore

final class StringsTests: XCTestCase {
    func testSystemLanguage() {
        for (preferred, expected) in [
            (["tr-TR", "en-US"], .turkish), (["tr"], .turkish), (["en-TR", "tr-TR"], .english),
            (["de-AT", "tr-TR"], .german), (["fr-CA"], .french), (["es-419"], .spanish),
            (["ja-JP", "tr-TR"], .english), (["trv-TW"], .english), ([], .english),
        ] as [([String], Language)] {
            XCTAssertEqual(Language(preferredLanguages: preferred), expected, "\(preferred)")
        }
    }

    func testStoredLanguagesStayReadable() {
        for (stored, language) in [
            ("de", .german), ("en", .english), ("es", .spanish), ("fr", .french), ("tr", .turkish),
        ] as [(String, Language)] {
            XCTAssertEqual(Language(rawValue: stored), language)
        }
    }

    func testTitlesAreDistinct() {
        for strings in Language.allCases.map(Strings.init) {
            let actions = Action.Kind.allCases.map { strings.title($0) }
            XCTAssertEqual(Set(actions).count, actions.count)
            XCTAssertFalse(actions.contains(""))
        }
    }

    func testSpeedUsesTheLanguagesDecimalSeparator() {
        for language in [Language.german, .spanish, .french, .turkish] {
            XCTAssertEqual(Strings(language).speedValue(1.25), "1,25x")
        }
        XCTAssertEqual(Strings(.english).speedValue(1.25), "1.25x")
        XCTAssertEqual(Strings(.english).speedValue(2), "2x")
    }
}
