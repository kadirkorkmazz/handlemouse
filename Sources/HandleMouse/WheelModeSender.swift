import Foundation
import HandleMouseCore
import IOKit.hid

/// Puts the MX Master's main wheel into the chosen mode when the setting changes, at launch and when the
/// mouse connects. In between, the button on top of the mouse is free to change it.
///
/// Only the Mac the mouse is connected to can do this; Universal Control's "V-" copy does not pass it on.
/// Everything runs on its own queue, where waiting for the mouse holds up nothing else. While the mode
/// is left alone, the app neither watches for the mouse nor opens it.
final class WheelModeSender {
    /// Called on the main thread. Set before the first `apply`.
    var onStatus: ((WheelModeStatus?) -> Void)?

    private let queue = DispatchQueue(label: "io.github.kadirkorkmazz.handlemouse.wheelmode", qos: .utility, autoreleaseFrequency: .workItem)
    private var mode = WheelMode.unchanged
    /// Exists only while watching.
    private var port: IONotificationPortRef?
    private var iterators: [io_iterator_t] = []
    private var mice: [io_service_t] = []

    /// Safe on any thread. Does nothing if the mode is the same as last time.
    func apply(_ new: WheelMode) {
        queue.async { [self] in
            guard new != mode else { return }
            mode = new
            if mode == .unchanged {
                stopWatching()
            } else if port == nil {
                startWatching()
            } else {
                send(to: mice)
            }
        }
    }

    // MARK: - Watching

    private func startWatching() {
        guard let port = IONotificationPortCreate(kIOMainPortDefault) else { return report(.failed) }
        self.port = port
        IONotificationPortSetDispatchQueue(port, queue)
        watch(kIOTerminatedNotification) { context, iterator in
            Unmanaged<WheelModeSender>.fromOpaque(context!).takeUnretainedValue().removeMice(iterator)
        }
        watch(kIOFirstMatchNotification) { context, iterator in
            Unmanaged<WheelModeSender>.fromOpaque(context!).takeUnretainedValue().addMice(iterator)
        }
    }

    /// Calls back once right away, for the devices that are there already. Emptying the iterator is
    /// what makes later notifications arrive.
    private func watch(_ type: String, _ callback: @escaping IOServiceMatchingCallback) {
        let matching = IOServiceMatching(kIOHIDDeviceKey) as NSMutableDictionary
        matching[kIOHIDVendorIDKey] = 0x046D
        matching[kIOHIDProductIDKey] = 0xB023
        // The sender lives as long as the app.
        let context = Unmanaged.passUnretained(self).toOpaque()
        var iterator: io_iterator_t = 0
        let result = IOServiceAddMatchingNotification(port, type, matching, callback, context, &iterator)
        guard result == KERN_SUCCESS else {
            logger.error("cannot watch for the mouse: \(result)")
            return report(.failed)
        }
        iterators.append(iterator)
        callback(context, iterator)
    }

    private func stopWatching() {
        if let port { IONotificationPortDestroy(port) }
        port = nil
        (iterators + mice).forEach { IOObjectRelease($0) }
        iterators = []
        mice = []
        report(nil)
    }

    private func addMice(_ iterator: io_iterator_t) {
        var added: [io_service_t] = []
        while case let service = IOIteratorNext(iterator), service != 0 {
            let name = IORegistryEntryCreateCFProperty(service, kIOHIDProductKey as CFString, nil, 0)?
                .takeRetainedValue() as? String ?? ""
            if name.hasPrefix("V-") {
                IOObjectRelease(service)
            } else {
                added.append(service)
            }
        }
        mice += added
        send(to: added)
    }

    private func removeMice(_ iterator: io_iterator_t) {
        let wasConnected = !mice.isEmpty
        while case let service = IOIteratorNext(iterator), service != 0 {
            mice.removeAll {
                guard IOObjectIsEqualTo($0, service) != 0 else { return false }
                IOObjectRelease($0)
                return true
            }
            IOObjectRelease(service)
        }
        if wasConnected, mice.isEmpty { report(.notConnected) }
    }

    // MARK: - Sending

    private func send(to services: [io_service_t]) {
        if mice.isEmpty { return report(.notConnected) }
        for service in services { report(send(to: service)) }
    }

    private func send(to service: io_service_t) -> WheelModeStatus {
        do {
            let connection = try HIDPPConnection(service)
            let changed = try SmartShift.apply(mode, ask: connection.ask)
            logger.notice("wheel mode \(self.mode.rawValue, privacy: .public): \(changed ? "sent" : "already set", privacy: .public)")
            return .applied
        } catch {
            logger.error("wheel mode not sent: \(String(describing: error), privacy: .public)")
            if case HIDPPConnection.Failure.cannotOpen(kIOReturnNotPermitted) = error { return .notPermitted }
            return .failed
        }
    }

    private func report(_ status: WheelModeStatus?) {
        DispatchQueue.main.async { [self] in onStatus?(status) }
    }
}

/// An open connection to the mouse, shared with the system so that normal input goes on.
/// To be used within one block of a queue: replies arrive on the run loop of the current thread.
private final class HIDPPConnection {
    enum Failure: Error { case cannotOpen(IOReturn), noReply }

    private static let attempts = 3
    private static let timeout: TimeInterval = 1
    /// Not a common mode, so that nothing else runs while waiting.
    private static let runLoopMode = "io.github.kadirkorkmazz.handlemouse.hidpp" as CFString

    private let device: IOHIDDevice
    private let runLoop: CFRunLoop = CFRunLoopGetCurrent()
    private let buffer: UnsafeMutableBufferPointer<UInt8>
    private var request: HIDPP.Request?
    private var reply: HIDPP.Reply?

    init(_ service: io_service_t) throws {
        guard let device = IOHIDDeviceCreate(nil, service) else { throw Failure.cannotOpen(kIOReturnNoDevice) }
        let result = IOHIDDeviceOpen(device, IOOptionBits(kIOHIDOptionsTypeNone))
        guard result == kIOReturnSuccess else { throw Failure.cannotOpen(result) }
        self.device = device
        let size = IOHIDDeviceGetProperty(device, kIOHIDMaxInputReportSizeKey as CFString) as? Int ?? 0
        buffer = .allocate(capacity: max(size, 64))

        IOHIDDeviceRegisterInputReportCallback(device, buffer.baseAddress!, buffer.count, { context, _, _, _, _, report, length in
            let connection = Unmanaged<HIDPPConnection>.fromOpaque(context!).takeUnretainedValue()
            // Movement arrives here too and is ignored.
            guard let request = connection.request,
                  let reply = request.reply(in: Array(UnsafeBufferPointer(start: report, count: length))) else { return }
            connection.reply = reply
        }, Unmanaged.passUnretained(self).toOpaque())
        IOHIDDeviceScheduleWithRunLoop(device, runLoop, Self.runLoopMode)
    }

    deinit {
        IOHIDDeviceUnscheduleFromRunLoop(device, runLoop, Self.runLoopMode)
        IOHIDDeviceClose(device, IOOptionBits(kIOHIDOptionsTypeNone))
        buffer.deallocate()
    }

    /// Sends the request and waits for its reply. All our requests can be repeated safely.
    func ask(_ request: HIDPP.Request) throws -> HIDPP.Reply {
        self.request = request
        defer { self.request = nil }
        let report = request.report
        for attempt in 1...Self.attempts {
            // A mouse that has only just connected may need a moment.
            if attempt > 1 { Thread.sleep(forTimeInterval: 0.2) }
            reply = nil
            let result = IOHIDDeviceSetReport(
                device, kIOHIDReportTypeOutput, CFIndex(HIDPP.reportID), report, report.count
            )
            guard result == kIOReturnSuccess else { continue }
            let deadline = ProcessInfo.processInfo.systemUptime + Self.timeout
            while reply == nil, case let left = deadline - ProcessInfo.processInfo.systemUptime, left > 0 {
                // Finished means there is nothing to wait for any more.
                if CFRunLoopRunInMode(CFRunLoopMode(Self.runLoopMode), left, true) == .finished { break }
            }
            if let reply, reply != .busy { return reply }
        }
        throw Failure.noReply
    }
}
