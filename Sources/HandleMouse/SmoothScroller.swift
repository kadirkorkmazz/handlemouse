import CoreGraphics
import Foundation
import HandleMouseCore

/// Plays wheel ticks as short trackpad-like scrolls. Safe to call from any thread.
///
/// Events are posted at the session level, after the HID level where MouseEngine listens,
/// so the app never handles its own events.
final class SmoothScroller {
    /// Guards everything below and runs the timer.
    private let queue = DispatchQueue(label: "io.github.kadirkorkmazz.handlemouse.scroll", qos: .userInteractive)
    private var animation = ScrollAnimation()
    /// Exists only while animating.
    private var timer: DispatchSourceTimer?
    private var flags = CGEventFlags()
    private var horizontal = false
    private var lines = WholeNumberCarry()
    private var hasBegun = false

    private var now: TimeInterval { ProcessInfo.processInfo.systemUptime }

    /// The first pixels are posted before this returns.
    func scroll(_ distance: Double, horizontal: Bool, flags: CGEventFlags) {
        let flags = flags.intersection([.maskShift, .maskControl, .maskAlternate, .maskCommand, .maskSecondaryFn])
        queue.sync {
            // What is left of a plain scroll must not turn into a zoom, or the other way round.
            if timer != nil, flags != self.flags || horizontal != self.horizontal { finish() }
            self.flags = flags
            self.horizontal = horizontal
            post(animation.add(distance, at: now))
            if timer == nil { startTimer() }
        }
    }

    func stop() {
        queue.sync { if timer != nil { finish() } }
    }

    private func startTimer() {
        // Strict, so that App Nap and timer coalescing do not delay frames.
        let timer = DispatchSource.makeTimerSource(flags: .strict, queue: queue)
        let frame = ScrollAnimation.frameDuration
        timer.schedule(deadline: .now() + frame, repeating: frame, leeway: .nanoseconds(0))
        timer.setEventHandler { [weak self] in
            guard let self, self.timer != nil else { return }
            post(animation.step(to: now))
            if !animation.isActive { finish() }
        }
        self.timer = timer
        timer.resume()
    }

    /// Ends the gesture where it is; any distance left is dropped.
    private func finish() {
        timer?.cancel()
        timer = nil
        if animation.isActive { animation = ScrollAnimation() }
        if hasBegun { Self.makeEvent(pixels: 0, lines: 0, horizontal: false, phase: .ended, flags: flags)?.post(tap: .cgSessionEventTap) }
        hasBegun = false
    }

    private func post(_ pixels: Int64) {
        guard pixels != 0 else { return }
        // Sideways scrolls get no phases: with them, browsers can take Shift+wheel for a page swipe.
        let phase: CGScrollPhase? = horizontal ? nil : hasBegun ? .changed : .began
        Self.makeEvent(
            pixels: pixels, lines: lines.take(Double(pixels) / 10), horizontal: horizontal, phase: phase, flags: flags
        )?.post(tap: .cgSessionEventTap)
        hasBegun = phase != nil
    }

    static func makeEvent(
        pixels: Int64, lines: Int64, horizontal: Bool, phase: CGScrollPhase?, flags: CGEventFlags
    ) -> CGEvent? {
        guard let event = CGEvent(
            scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 2, wheel1: 0, wheel2: 0, wheel3: 0
        ) else { return nil }
        // Ten pixels per line is what macOS itself uses to relate the three.
        ScrollAxis(horizontal: horizontal).set(event, lines: lines, points: pixels, fixed: Double(pixels) / 10)
        event.setIntegerValueField(.scrollWheelEventScrollPhase, value: Int64(phase?.rawValue ?? 0))
        event.flags = flags
        return event
    }
}
