import CoreGraphics
import HandleMouseCore

/// The fields in which a scroll event repeats the same movement in different units.
struct ScrollAxis {
    let line, point, fixed: CGEventField

    static let vertical = ScrollAxis(horizontal: false)
    static let horizontal = ScrollAxis(horizontal: true)

    init(horizontal: Bool) {
        line = horizontal ? .scrollWheelEventDeltaAxis2 : .scrollWheelEventDeltaAxis1
        point = horizontal ? .scrollWheelEventPointDeltaAxis2 : .scrollWheelEventPointDeltaAxis1
        fixed = horizontal ? .scrollWheelEventFixedPtDeltaAxis2 : .scrollWheelEventFixedPtDeltaAxis1
    }

    func moves(_ event: CGEvent) -> Bool {
        event.getIntegerValueField(line) != 0 || event.getIntegerValueField(point) != 0
            || event.getDoubleValueField(fixed) != 0
    }

    func set(_ event: CGEvent, lines: Int64, points: Int64, fixed value: Double) {
        // Setting the line delta recalculates the other two, so it goes first.
        event.setIntegerValueField(line, value: lines)
        event.setIntegerValueField(point, value: points)
        event.setDoubleValueField(fixed, value: value)
    }
}

/// Applies the wheel settings to scroll events of the MX Master. Used only on the event thread,
/// except for `stop`.
///
/// Connected directly, the mouse reports one step per notch, which macOS turns into line-based
/// events. Pixel-based ones, which another Mac or a high-resolution mode might send, work too.
final class ScrollHandler {
    /// What browsers scroll per line.
    private static let pixelsPerLine = 40.0
    private static let hidX: UInt32 = 6 << 16
    private static let hidY: UInt32 = 6 << 16 | 1

    private let scroller = SmoothScroller()
    private var wheelCarry = (lines: WholeNumberCarry(), points: WholeNumberCarry())
    private var thumbCarry = (lines: WholeNumberCarry(), points: WholeNumberCarry())

    /// Safe on any thread.
    func stop() { scroller.stop() }

    /// Returns true when the event must not reach other apps.
    func handle(_ event: CGEvent, _ settings: Settings) -> Bool {
        let hidEvent = PrivateAPI.copyHIDEvent?(event)?.takeRetainedValue()
        let movesY = ScrollAxis.vertical.moves(event), movesX = ScrollAxis.horizontal.moves(event)
        let rawX = hidValue(hidEvent, Self.hidX), rawY = hidValue(hidEvent, Self.hidY)

        // With Shift, macOS makes the wheel scroll sideways. It normally does so inside the receiving
        // app, after us, but in case it already happened, the hardware event tells which wheel moved.
        let turned = !movesY && movesX && rawY != 0 && rawX == 0
        let wheel = settings.wheel, thumbWheel = settings.thumbWheel
        let hasPhase = event.getIntegerValueField(.scrollWheelEventScrollPhase) != 0
            || event.getIntegerValueField(.scrollWheelEventMomentumPhase) != 0

        if movesX, !turned, !thumbWheel.isNoOp {
            let factor = thumbWheel.reversed ? -thumbWheel.speed : thumbWheel.speed
            scale(event, .horizontal, by: factor, carry: &thumbCarry, hidEvent, Self.hidX)
            // At low speeds an event can end up with nothing but a remainder for later.
            if !movesY, !ScrollAxis.horizontal.moves(event), !hasPhase { return true }
        }

        guard movesY || turned, !wheel.isNoOp else { return false }
        let axis = turned ? ScrollAxis.horizontal : .vertical
        let factor = wheel.reversed ? -wheel.speed : wheel.speed
        // An event with phases is part of a gesture that is smooth already.
        guard wheel.smooth, !hasPhase else {
            scale(event, axis, by: factor, carry: &wheelCarry, hidEvent, Self.hidY)
            return false
        }
        // Apps turn only line-based events sideways, not the pixel-based ones we post.
        scroller.scroll(
            factor * pixels(event, axis, raw: rawY),
            horizontal: turned || event.flags.contains(.maskShift), flags: event.flags
        )
        // Both wheels can move in one event; the thumb wheel's part still has to get through.
        guard movesX, !turned else { return true }
        axis.set(event, lines: 0, points: 0, fixed: 0)
        setHIDValue(hidEvent, Self.hidY, 0)
        return false
    }

    private func pixels(_ event: CGEvent, _ axis: ScrollAxis, raw: Double) -> Double {
        let lines = event.getIntegerValueField(axis.line)
        let points = event.getDoubleValueField(axis.point)
        let fixed = event.getDoubleValueField(axis.fixed)
        if event.getIntegerValueField(.scrollWheelEventIsContinuous) != 0 {
            return points != 0 ? points : fixed * 10
        }
        // macOS shrinks a slow notch to a tenth of a line. Scroll at least one line per full notch,
        // and the matching part of it when a high-resolution mode reports parts of a notch.
        let notch = raw != 0 ? min(abs(raw), 1) : min(abs(Double(lines)), 1)
        let isNegative = fixed != 0 ? fixed < 0 : lines != 0 ? lines < 0 : points < 0
        let distance = max(abs(fixed), notch) * Self.pixelsPerLine
        return isNegative ? -distance : distance
    }

    private func scale(
        _ event: CGEvent, _ axis: ScrollAxis, by factor: Double,
        carry: inout (lines: WholeNumberCarry, points: WholeNumberCarry), _ hidEvent: CFTypeRef?, _ hidField: UInt32
    ) {
        let lines = Double(event.getIntegerValueField(axis.line))
        let points = event.getDoubleValueField(axis.point)
        // Apps that find 0 here use the whole lines, which at low speeds come rarely and as a jump.
        let reported = event.getDoubleValueField(axis.fixed)
        let fixed = reported != 0 ? reported : lines
        axis.set(
            event, lines: carry.lines.take(lines * factor), points: carry.points.take(points * factor),
            fixed: fixed * factor
        )
        setHIDValue(hidEvent, hidField, hidValue(hidEvent, hidField) * factor)
    }

    private func hidValue(_ hidEvent: CFTypeRef?, _ field: UInt32) -> Double {
        guard let hidEvent else { return 0 }
        return PrivateAPI.getHIDFloat?(hidEvent, field) ?? 0
    }

    private func setHIDValue(_ hidEvent: CFTypeRef?, _ field: UInt32, _ value: Double) {
        if let hidEvent { PrivateAPI.setHIDFloat?(hidEvent, field, value) }
    }
}
