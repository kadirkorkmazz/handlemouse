import XCTest
@testable import HandleMouseCore

final class SettingsTests: XCTestCase {
    private func load(_ json: String, legacy: Bool = false) -> Settings {
        Settings.load(from: Data(json.utf8), legacyReverseScroll: legacy)
    }

    func testDefaultsAreV1Behaviour() {
        let s = Settings()
        XCTAssertEqual(s.thumb.left, Action(.spaceRight))
        XCTAssertEqual(s.thumb.right, Action(.spaceLeft))
        XCTAssertEqual(s.thumb.up, Action(.missionControl))
        XCTAssertEqual(s.thumb.down, Action(.appExpose))
        XCTAssertEqual(s.thumb.click, Action(.missionControl))
        XCTAssertEqual(s.swipeThreshold, 50)
        XCTAssertEqual(s.forward, Action(.smartZoom))
        XCTAssertEqual(s.back, Action(.back))
        XCTAssertEqual(s.middle, Action(.middleClick))
        XCTAssertEqual(s.wheelMode, .unchanged)
        XCTAssertTrue(s.wheel.isNoOp)
        XCTAssertTrue(s.thumbWheel.isNoOp)
    }

    func testRoundTrip() throws {
        var s = Settings()
        s.thumb = .media
        s.thumb.click = Action(shortcut: KeyShortcut(keyCode: 23, modifiers: [.command, .shift]))
        s.swipeThreshold = 80
        s.forward = Action(.forward)
        s.back = Action(.nothing)
        s.middle = Action(.customShortcut) // nothing recorded yet
        s.wheel.reversed = true
        s.wheel.speed = 2.5
        s.wheel.smooth = true
        s.wheelMode = .freeSpin
        s.thumbWheel.reversed = true
        s.thumbWheel.speed = 0.5
        XCTAssertEqual(try JSONDecoder().decode(Settings.self, from: JSONEncoder().encode(s)), s)
    }

    func testMissingKeysUseDefaults() {
        XCTAssertEqual(load("{}"), Settings())
        var expected = Settings()
        expected.thumb.up = Action(.mute)
        expected.wheel.speed = 2
        XCTAssertEqual(load(#"{"thumb":{"up":{"kind":"mute"}},"wheel":{"speed":2}}"#), expected)
    }

    func testUnknownValuesFallBackPerField() {
        var expected = Settings()
        expected.thumb.down = Action(.mute)
        expected.back = Action(.forward)
        expected.wheel.smooth = true
        XCTAssertEqual(load("""
        {"future": 1, "swipeThreshold": "far", "forward": {"kind": "teleport"}, "back": {"kind": "forward"},
         "thumb": {"left": {"kind": "teleport"}, "right": 5, "down": {"kind": "mute"}},
         "wheel": {"reversed": "yes", "smooth": true, "extra": []}, "thumbWheel": null}
        """), expected)
    }

    func testWheelModeLoading() {
        XCTAssertEqual(load(#"{"wheelMode":"ratchet"}"#).wheelMode, .ratchet)
        for json in [#"{"wheelMode":"turbo","wheel":{"speed":2}}"#, #"{"wheelMode":1,"wheel":{"speed":2}}"#, #"{"wheel":{"speed":2}}"#] {
            XCTAssertEqual(load(json).wheelMode, .unchanged)
            XCTAssertEqual(load(json).wheel.speed, 2)
        }
    }

    func testThumbWheelKeepsEarlierAndLowSpeeds() {
        for speed in [0.05, 0.1, 0.25, 0.5, 2] {
            XCTAssertEqual(load(#"{"thumbWheel":{"speed":\#(speed)}}"#).thumbWheel.speed, speed)
        }
    }

    func testOutOfRangeValuesAreClamped() {
        var s = load(#"{"swipeThreshold":0,"wheel":{"speed":-3},"thumbWheel":{"speed":99}}"#)
        XCTAssertEqual(s.swipeThreshold, Settings.swipeThresholdRange.lowerBound)
        XCTAssertEqual(s.wheel.speed, Settings.Wheel.speedRange.lowerBound)
        XCTAssertEqual(s.thumbWheel.speed, Settings.ThumbWheel.speedRange.upperBound)
        s.swipeThreshold = 9999
        s.wheel.speed = 99
        s.thumbWheel.speed = 0
        XCTAssertEqual(s.swipeThreshold, Settings.swipeThresholdRange.upperBound)
        XCTAssertEqual(s.wheel.speed, Settings.Wheel.speedRange.upperBound)
        XCTAssertEqual(s.thumbWheel.speed, Settings.ThumbWheel.speedRange.lowerBound)
    }

    func testMigrationFromV1() {
        var reversed = Settings()
        reversed.wheel.reversed = true
        XCTAssertEqual(Settings.load(from: nil, legacyReverseScroll: false), Settings())
        XCTAssertEqual(Settings.load(from: nil, legacyReverseScroll: true), reversed)
        XCTAssertEqual(load("not json", legacy: true), reversed)
        // Once settings are saved, the old value no longer counts.
        XCTAssertEqual(load("{}", legacy: true), Settings())
    }

    func testEachWheelSettingIsDetected() {
        for change in [{ $0.reversed = true }, { $0.speed = 1.5 }, { $0.smooth = true }] as [(inout Settings.Wheel) -> Void] {
            var s = Settings()
            change(&s.wheel)
            XCTAssertFalse(s.wheel.isNoOp)
            XCTAssertTrue(s.thumbWheel.isNoOp)
        }
        for change in [{ $0.reversed = true }, { $0.speed = 1.5 }] as [(inout Settings.ThumbWheel) -> Void] {
            var s = Settings()
            change(&s.thumbWheel)
            XCTAssertFalse(s.thumbWheel.isNoOp)
            XCTAssertTrue(s.wheel.isNoOp)
        }
    }

    func testPresetMatching() {
        XCTAssertEqual(ThumbPreset(matching: Settings().thumb), .navigation)
        XCTAssertEqual(ThumbPreset(matching: .media), .media)
        var custom = ThumbActions.media
        custom.click = Action(.mute)
        XCTAssertNil(ThumbPreset(matching: custom))
    }

    func testActionKindAndShortcutStayConsistent() {
        let shortcut = KeyShortcut(keyCode: 0, modifiers: .command)
        var action = Action(.back)
        action.shortcut = shortcut
        XCTAssertEqual(action, Action(shortcut: shortcut))
        action.kind = .back
        XCTAssertEqual(action, Action(.back))
    }

    func testModifiersDropUnrelatedBits() {
        // Left Cmd + arrow key as reported by NSEvent: device, numeric pad and caps lock bits are noise.
        XCTAssertEqual(KeyShortcut.Modifiers(rawValue: 0xB10108), [.command, .function])
        let stored = load(#"{"back":{"kind":"customShortcut","shortcut":{"keyCode":123,"modifiers":11600136}}}"#)
        XCTAssertEqual(stored.back.shortcut?.modifiers, [.command, .function])
    }

    func testDamagedShortcutFallsBack() {
        for shortcut in [#"{"keyCode":70000,"modifiers":0}"#, #"{"keyCode":1}"#, "7"] {
            XCTAssertEqual(load(#"{"back":{"kind":"customShortcut","shortcut":\#(shortcut)}}"#), Settings())
        }
    }
}
