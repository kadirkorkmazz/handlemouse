import XCTest
@testable import HandleMouseCore

final class SwipeRecognizerTests: XCTestCase {
    func testPressWithoutMovementIsClick() {
        var r = SwipeRecognizer()
        r.begin()
        XCTAssertNil(r.move(dx: 7, dy: -3)) // jitter recorded during a real two-second hold
        XCTAssertTrue(r.end())
    }

    func testDirections() {
        for (dx, dy, expected) in [
            (60, 5, SwipeRecognizer.Direction.right), (-60, 5, .left), (5, 60, .down), (5, -60, .up),
        ] as [(Int64, Int64, SwipeRecognizer.Direction)] {
            var r = SwipeRecognizer()
            r.begin()
            XCTAssertEqual(r.move(dx: dx, dy: dy), expected)
            XCTAssertFalse(r.end())
        }
    }

    func testFiresOncePerPressAndAgainOnNext() {
        var r = SwipeRecognizer()
        r.begin()
        XCTAssertNil(r.move(dx: 30, dy: 0))
        XCTAssertEqual(r.move(dx: 30, dy: 0), .right)
        XCTAssertNil(r.move(dx: 500, dy: 0))
        XCTAssertFalse(r.end())
        r.begin()
        XCTAssertEqual(r.move(dx: -80, dy: 0), .left)
    }

    func testInactiveIgnoresMovementAndRelease() {
        var r = SwipeRecognizer()
        XCTAssertNil(r.move(dx: 500, dy: 0))
        XCTAssertFalse(r.end())
        r.begin()
        r.cancel()
        XCTAssertFalse(r.end())
    }
}
