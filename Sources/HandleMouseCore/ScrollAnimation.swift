import Foundation

/// Spreads wheel ticks over a few display frames, fast at first and slowing down.
///
/// The distance left shrinks exponentially, so ticks simply add up: each one moves the same way
/// whether or not others are still running. Output is in whole pixels and sums up to the input.
public struct ScrollAnimation {
    public static let frameDuration = 1.0 / 120
    /// After this long 63% of a tick is done. One 40 pixel tick takes about 0.12 s in total.
    static let timeConstant = 0.03

    private var remaining = 0.0
    private var lastTime = 0.0
    private var pixels = WholeNumberCarry()

    public var isActive: Bool { remaining != 0 }

    public init() {}

    /// Returns the pixels to scroll right now: the first frame is not waited for.
    public mutating func add(_ distance: Double, at time: TimeInterval) -> Int64 {
        if distance * remaining < 0 { remaining = 0 }
        let earlier = advance(to: time)
        let first = distance * Self.share(of: Self.frameDuration)
        remaining += distance - first
        return pixels.take(earlier + first, rounding: .up)
    }

    /// Call once per frame while `isActive`.
    public mutating func step(to time: TimeInterval) -> Int64 {
        let moved = advance(to: time)
        guard abs(remaining) < 0.5 else { return pixels.take(moved) }
        defer { remaining = 0 }
        return pixels.take(moved + remaining, rounding: .toNearestOrAwayFromZero)
    }

    private mutating func advance(to time: TimeInterval) -> Double {
        defer { lastTime = time }
        let moved = remaining * Self.share(of: max(0, time - lastTime))
        remaining -= moved
        return moved
    }

    private static func share(of duration: TimeInterval) -> Double {
        1 - exp(-duration / timeConstant)
    }
}
