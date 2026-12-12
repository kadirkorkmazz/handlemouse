import XCTest
@testable import HandleMouseCore

final class HIDPPTests: XCTestCase {
    private let request = HIDPP.Request(featureIndex: 0x0E, function: 1, parameters: [2, 0xFF, 0])

    private func padded(_ bytes: [UInt8]) -> [UInt8] { bytes + [UInt8](repeating: 0, count: 20 - bytes.count) }

    func testRequestLayout() {
        XCTAssertEqual(request.report, padded([0x11, 0xFF, 0x0E, 0x1B, 2, 0xFF]))
    }

    func testReplyIsRecognized() {
        XCTAssertEqual(request.reply(in: [0x11, 0xFF, 0x0E, 0x1B, 2, 0xFF, 0x10]), .success([2, 0xFF, 0x10]))
        XCTAssertEqual(request.reply(in: [0x11, 0x00, 0x0E, 0x1B, 2, 0xFF, 0x10]), .success([2, 0xFF, 0x10]))
        XCTAssertEqual(request.reply(in: padded([0x11, 0xFF, 0xFF, 0x0E, 0x1B, 8])), .busy)
        XCTAssertEqual(request.reply(in: padded([0x11, 0xFF, 0xFF, 0x0E, 0x1B, 2])), .error(2))
    }

    func testOtherReportsAreIgnored() {
        for report: [UInt8] in [
            [], [0x11], [0x11, 0xFF, 0x0E, 0x1B], // too short
            padded([0x02, 0xFF, 0x0E, 0x1B]), // movement
            padded([0x11, 0x01, 0x0E, 0x1B]), // another device
            padded([0x11, 0xFF, 0x0D, 0x1B]), // another feature
            padded([0x11, 0xFF, 0x0E, 0x2B]), // another function
            padded([0x11, 0xFF, 0x0E, 0x18]), // another app
            padded([0x11, 0xFF, 0x0E, 0x10]), // an event
            padded([0x11, 0xFF, 0xFF, 0x0E, 0x18, 8]), // another app's error
        ] {
            XCTAssertNil(request.reply(in: report), "\(report)")
        }
    }
}

final class SmartShiftTests: XCTestCase {
    /// Answers like a mouse that has one feature at index 9.
    private final class FakeMouse {
        let feature: [UInt8], get: UInt8, set: UInt8
        var state: [UInt8]
        var writes: [[UInt8]] = []

        init(feature: UInt16, get: UInt8, set: UInt8, state: [UInt8]) {
            self.feature = [UInt8(feature >> 8), UInt8(feature & 0xFF)]
            (self.get, self.set, self.state) = (get, set, state)
        }

        func ask(_ request: HIDPP.Request) -> HIDPP.Reply {
            if request.featureIndex == 0, request.function == 0 {
                return .success([request.parameters == feature ? 9 : 0, 0, 0])
            }
            guard request.featureIndex == 9 else { return .error(6) }
            switch request.function {
            case get: return .success(state)
            case set:
                writes.append(request.parameters)
                for (i, value) in request.parameters.enumerated() where value != 0 { state[i] = value }
                return .success(request.parameters)
            default: return .error(7)
            }
        }
    }

    func testBothFeatureVersions() throws {
        for (id, get, set) in [(0x2110, 0, 1), (0x2111, 1, 2)] as [(UInt16, UInt8, UInt8)] {
            let mouse = FakeMouse(feature: id, get: get, set: set, state: [1, 16, 30])
            XCTAssertTrue(try SmartShift.apply(.ratchet, ask: mouse.ask))
            XCTAssertEqual(mouse.state, [2, 0xFF, 30]) // always engaged, third value untouched
            XCTAssertFalse(try SmartShift.apply(.ratchet, ask: mouse.ask))
            XCTAssertTrue(try SmartShift.apply(.freeSpin, ask: mouse.ask))
            XCTAssertEqual(mouse.state, [1, 0xFF, 30])
            XCTAssertEqual(mouse.writes, [[2, 0xFF, 0], [1, 0xFF, 0]])
        }
    }

    func testAutomaticSwitchingIsTurnedOffInRatchetMode() throws {
        let mouse = FakeMouse(feature: 0x2110, get: 0, set: 1, state: [2, 16, 16])
        XCTAssertTrue(try SmartShift.apply(.ratchet, ask: mouse.ask))
        XCTAssertEqual(mouse.state, [2, 0xFF, 16])
    }

    func testUnchangedAsksNothing() throws {
        XCTAssertFalse(try SmartShift.apply(.unchanged) { _ in
            XCTFail("nothing may be sent")
            return .busy
        })
    }

    func testFailures() {
        let other = FakeMouse(feature: 0x2121, get: 0, set: 1, state: [0, 0, 0])
        XCTAssertThrowsError(try SmartShift.apply(.ratchet, ask: other.ask))
        XCTAssertEqual(other.writes, [])
        XCTAssertThrowsError(try SmartShift.apply(.ratchet) { $0.featureIndex == 0 ? .success([9, 0, 0]) : .error(5) })
    }
}
