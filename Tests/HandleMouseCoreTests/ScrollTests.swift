import XCTest
@testable import HandleMouseCore

final class WholeNumberCarryTests: XCTestCase {
    func testSlowSpeedKeepsSmallMovements() {
        var carry = WholeNumberCarry()
        XCTAssertEqual((0..<8).map { _ in carry.take(0.25) }, [0, 0, 0, 1, 0, 0, 0, 1])
        carry = WholeNumberCarry()
        XCTAssertEqual((0..<100).reduce(0) { sum, _ in sum + carry.take(-0.1) }, -10)
    }

    func testVerySlowSpeedsAreEven() {
        for speed in [0.05, 0.1, 0.15, 0.2, 0.35] {
            for delta in [1.0, 2, 3, 10] {
                var carry = WholeNumberCarry()
                let steps = (0..<2000).map { _ in carry.take(delta * speed) }
                XCTAssertEqual(Double(steps.reduce(0, +)), (2000 * delta * speed).rounded())
                // Steps differ by at most one, and so do the pauses between the larger ones.
                let large = steps.indices.filter { steps[$0] == steps.max() }
                let pauses = zip(large.dropFirst(), large).map { $0 - $1 }
                XCTAssertLessThanOrEqual(steps.max()! - steps.min()!, 1)
                XCTAssertLessThanOrEqual((pauses.max() ?? 0) - (pauses.min() ?? 0), 1, "\(speed) \(delta)")
            }
        }
    }

    func testReversalDropsRest() {
        var carry = WholeNumberCarry()
        XCTAssertEqual(carry.take(0.9), 0)
        XCTAssertEqual(carry.take(-1), -1)
        XCTAssertEqual(carry.take(0), 0)
    }

    func testRoundingUpIsPaidBack() {
        var carry = WholeNumberCarry()
        XCTAssertEqual(carry.take(0.3, rounding: .up), 1)
        XCTAssertEqual(carry.take(0.3, rounding: .up), 0)
        XCTAssertEqual(carry.take(0.3, rounding: .toNearestOrAwayFromZero), 0)
        XCTAssertEqual(carry.take(1.1), 1)
    }
}

final class ScrollAnimationTests: XCTestCase {
    private let frame = ScrollAnimation.frameDuration

    /// Runs until the animation ends. Returns every frame's pixels.
    private func finish(_ animation: inout ScrollAnimation, from time: Double, frame: Double? = nil) -> [Int64] {
        var frames: [Int64] = []
        while animation.isActive, frames.count < 1000 {
            frames.append(animation.step(to: time + Double(frames.count + 1) * (frame ?? self.frame)))
        }
        return frames
    }

    func testFirstOutputIsImmediateEvenForTinyTicks() {
        for distance in [0.3, 1, 10, 40, 400] {
            var animation = ScrollAnimation()
            XCTAssertGreaterThan(animation.add(distance, at: 5), 0)
            animation = ScrollAnimation()
            XCTAssertLessThan(animation.add(-distance, at: 5), 0)
        }
    }

    func testTotalIsConservedAtAnyFrameRate() {
        for distance in [1, -7, 40, -40, 1000] as [Double] {
            for frame in [1.0 / 30, 1.0 / 60, 1.0 / 120, 1.0 / 144] {
                var animation = ScrollAnimation()
                let first = animation.add(distance, at: 5)
                XCTAssertEqual(first + finish(&animation, from: 5, frame: frame).reduce(0, +), Int64(distance))
            }
        }
    }

    func testFractionsCarryOverToLaterTicks() {
        var animation = ScrollAnimation()
        var total: Int64 = 0
        for tick in 0..<100 {
            total += animation.add(0.4, at: Double(tick))
            total += finish(&animation, from: Double(tick)).reduce(0, +)
        }
        XCTAssertEqual(total, 40)
    }

    func testIsShortAndSlowsDown() {
        var animation = ScrollAnimation()
        let frames = [animation.add(40, at: 5)] + finish(&animation, from: 5)
        XCTAssertLessThan(Double(frames.count) * frame, 0.15)
        XCTAssertGreaterThanOrEqual(frames.prefix(4).reduce(0, +), 20) // half within 25 ms
        XCTAssertGreaterThan(frames[0], frames[6])
        XCTAssertTrue(frames.allSatisfy { $0 >= 0 })

        animation = ScrollAnimation()
        _ = animation.add(1000, at: 5)
        XCTAssertLessThan(Double(finish(&animation, from: 5).count) * frame, 0.25)
    }

    func testTicksAccumulate() {
        var animation = ScrollAnimation()
        var total: Int64 = 0
        var peak: Int64 = 0
        for tick in 0..<10 {
            let pixels = animation.add(40, at: 5 + Double(tick) * 0.01)
            total += pixels
            peak = max(peak, pixels)
        }
        total += finish(&animation, from: 5.09).reduce(0, +)
        XCTAssertEqual(total, 400)
        XCTAssertGreaterThan(peak, 30) // much faster than the 10 pixels of a single tick
    }

    func testReversalTakesEffectAtOnce() {
        var animation = ScrollAnimation()
        _ = animation.add(400, at: 5)
        let first = animation.add(-40, at: 5 + frame)
        let rest = finish(&animation, from: 5 + frame)
        XCTAssertLessThan(first, 0)
        XCTAssertTrue(rest.allSatisfy { $0 <= 0 })
        XCTAssertEqual(first + rest.reduce(0, +), -40)
    }

    func testLongPauseFinishesInOneStep() {
        var animation = ScrollAnimation()
        let first = animation.add(40, at: 5)
        XCTAssertEqual(first + animation.step(to: 3600), 40)
        XCTAssertFalse(animation.isActive)
        XCTAssertEqual(animation.step(to: 3601), 0)
    }
}
