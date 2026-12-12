/// Turns movement made while the thumb button is held into at most one swipe per press.
public struct SwipeRecognizer {
    public enum Direction: Equatable { case left, right, up, down }

    /// Change only between presses.
    public var threshold: Int64
    private var x: Int64 = 0
    private var y: Int64 = 0
    private var fired = false
    public private(set) var isActive = false

    public init(threshold: Int64 = 50) {
        self.threshold = threshold
    }

    public mutating func begin() {
        x = 0
        y = 0
        fired = false
        isActive = true
    }

    /// Returns a direction the moment the movement crosses the threshold, then nil until the next press.
    public mutating func move(dx: Int64, dy: Int64) -> Direction? {
        guard isActive, !fired else { return nil }
        x += dx
        y += dy
        guard max(abs(x), abs(y)) >= threshold else { return nil }
        fired = true
        if abs(x) >= abs(y) { return x > 0 ? .right : .left }
        return y > 0 ? .down : .up
    }

    /// Returns true when the press ended without a swipe, i.e. it was a click.
    public mutating func end() -> Bool {
        defer { isActive = false }
        return isActive && !fired
    }

    public mutating func cancel() {
        isActive = false
    }
}
