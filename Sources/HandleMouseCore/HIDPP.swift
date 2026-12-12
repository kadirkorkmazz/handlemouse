/// HID++ 2.0, the protocol for settings stored inside Logitech mice.
///
/// Report layout: report id, device, feature index, function (high half) and software id (low half),
/// parameters. Feature indexes differ between mice, so they are asked for first.
public enum HIDPP {
    /// Over Bluetooth there are only long reports, 20 bytes in total.
    public static let reportID: UInt8 = 0x11
    static let reportLength = 20
    /// Addresses the connected device itself, as opposed to one behind a USB receiver.
    static let device: UInt8 = 0xFF
    /// Any number from 1 to 15. The mouse repeats it, which tells our replies from other apps'.
    static let softwareID: UInt8 = 0x0B

    public struct Request: Equatable, Sendable {
        let featureIndex, function: UInt8
        let parameters: [UInt8]

        private var address: UInt8 { function << 4 | HIDPP.softwareID }

        public var report: [UInt8] {
            let bytes = [HIDPP.reportID, HIDPP.device, featureIndex, address] + parameters
            return bytes + [UInt8](repeating: 0, count: HIDPP.reportLength - bytes.count)
        }

        /// Nil when the report is something else: movement, an event, or a reply to another request.
        public func reply(in report: [UInt8]) -> Reply? {
            // Some Bluetooth mice put 0 in the device field of replies.
            guard report.count >= 7, [0x10, 0x11].contains(report[0]), [HIDPP.device, 0].contains(report[1]) else {
                return nil
            }
            if report[2] == featureIndex, report[3] == address { return .success(Array(report[4...])) }
            // Errors have FF in place of the feature index, then repeat the request's two bytes.
            if report[2] == 0xFF, report[3] == featureIndex, report[4] == address { return .error(report[5]) }
            return nil
        }
    }

    public enum Reply: Equatable, Sendable {
        case success([UInt8])
        case error(UInt8)

        /// The mouse asks to try again later.
        public static let busy = Reply.error(8)
    }
}

/// The feature behind the wheel's two modes.
///
/// 0x2111 is 0x2110 with an extra function in front. Both take mode, speed limit and a third value;
/// 0 leaves a value as it is. The third is the stored default limit or the wheel's resistance,
/// neither of which is ours to change.
public enum SmartShift {
    public enum Failure: Error { case unsupported, refused(UInt8) }

    /// The wheel speed above which ratchet mode lets go. This value means never.
    private static let alwaysEngaged: UInt8 = 0xFF
    private static let features: [(id: UInt16, get: UInt8, set: UInt8)] = [(0x2110, 0, 1), (0x2111, 1, 2)]

    /// Returns false when the mouse was in this mode already, in which case nothing is written.
    /// `ask` sends a request and waits for its reply.
    public static func apply(_ mode: WheelMode, ask: (HIDPP.Request) throws -> HIDPP.Reply) throws -> Bool {
        let value: UInt8
        switch mode {
        case .unchanged: return false
        case .freeSpin: value = 1
        case .ratchet: value = 2
        }
        for feature in features {
            // Function 0 of the root feature, which always has index 0, finds the others.
            let lookup = HIDPP.Request(
                featureIndex: 0, function: 0, parameters: [UInt8(feature.id >> 8), UInt8(feature.id & 0xFF)]
            )
            guard case .success(let found) = try ask(lookup), found[0] != 0 else { continue }

            func call(_ function: UInt8, _ parameters: [UInt8] = []) throws -> [UInt8] {
                let request = HIDPP.Request(featureIndex: found[0], function: function, parameters: parameters)
                switch try ask(request) {
                case .success(let values): return values
                case .error(let code): throw Failure.refused(code)
                }
            }
            // The limit is set in free spin too, so that the mouse's own button switches to a plain ratchet.
            let wanted = [value, alwaysEngaged]
            if try call(feature.get).starts(with: wanted) { return false }
            _ = try call(feature.set, wanted + [0])
            return true
        }
        throw Failure.unsupported
    }
}
