import XCTest
@testable import HandleMouseCore

final class SettingsImportTests: XCTestCase {
    private let oldName = "handlemouse.tests.old", newName = "handlemouse.tests.new"
    private let keys = ["settings", "language"]
    private var new: UserDefaults!

    override func setUp() {
        new = UserDefaults(suiteName: newName)
        tearDown()
    }

    override func tearDown() {
        for name in [oldName, newName] { new.removePersistentDomain(forName: name) }
    }

    func testCopiesOnceAndKeepsTheOldDomain() {
        new.setPersistentDomain(["settings": Data([1]), "language": "tr", "other": 1], forName: oldName)
        new.importOnce(keys, fromDomain: oldName)
        XCTAssertEqual(new.data(forKey: "settings"), Data([1]))
        XCTAssertEqual(new.string(forKey: "language"), "tr")
        XCTAssertNil(new.object(forKey: "other"))
        XCTAssertEqual(new.persistentDomain(forName: oldName)?.count, 3)

        // Going back to the system language removes the value; the next launch must not bring it back.
        keys.forEach(new.removeObject)
        new.importOnce(keys, fromDomain: oldName)
        XCTAssertNil(new.object(forKey: "language"))
    }

    func testSavedValuesWin() {
        new.setPersistentDomain(["settings": Data([1]), "language": "tr"], forName: oldName)
        new.set(Data([2]), forKey: "settings")
        new.importOnce(keys, fromDomain: oldName)
        XCTAssertEqual(new.data(forKey: "settings"), Data([2]))
        XCTAssertNil(new.object(forKey: "language"))
    }

    func testNothingToCopy() {
        new.importOnce(keys, fromDomain: oldName)
        XCTAssertTrue(keys.allSatisfy { new.object(forKey: $0) == nil })
    }
}
