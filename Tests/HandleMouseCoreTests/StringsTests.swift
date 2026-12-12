import XCTest
@testable import HandleMouseCore

final class StringsTests: XCTestCase {
    func testSystemLanguage() {
        for (preferred, expected) in [
            (["tr-TR", "en-US"], .turkish), (["tr"], .turkish), (["en-TR", "tr-TR"], .english),
            (["de-DE", "tr-TR"], .english), (["trv-TW"], .english), ([], .english),
        ] as [([String], Language)] {
            XCTAssertEqual(Language(preferredLanguages: preferred), expected, "\(preferred)")
        }
    }

    func testStoredLanguagesStayReadable() {
        XCTAssertEqual(Language(rawValue: "tr"), .turkish)
        XCTAssertEqual(Language(rawValue: "en"), .english)
    }

    func testTitlesAreDistinct() {
        for strings in Language.allCases.map(Strings.init) {
            let actions = Action.Kind.allCases.map { strings.title($0) }
            XCTAssertEqual(Set(actions).count, actions.count)
            XCTAssertFalse(actions.contains(""))
        }
    }

    func testSpeedUsesTheLanguagesDecimalSeparator() {
        XCTAssertEqual(Strings(.turkish).speedValue(1.25), "1,25x")
        XCTAssertEqual(Strings(.english).speedValue(1.25), "1.25x")
        XCTAssertEqual(Strings(.english).speedValue(2), "2x")
    }
}
