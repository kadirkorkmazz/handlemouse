import CoreGraphics
import Foundation
import IOKit.hidsystem

/// Tells whether an event came from the MX Master, connected directly ("MX Master 3")
/// or through Universal Control ("V-MX Master 3"). Used only on the event thread.
final class DeviceLookup {
    private var names: [UInt64: String] = [:]
    private var lastReload: TimeInterval = 0
    private var retryTimes: [UInt64: TimeInterval] = [:]

    init() { reload() }

    enum Origin { case mxMaster, otherDevice, unknown }

    /// `.unknown` means the event carries no device information, as when an app posted it, or that
    /// macOS does not list the device (yet), as right after a reconnect.
    func origin(of event: CGEvent) -> Origin {
        guard let hidEvent = PrivateAPI.copyHIDEvent?(event)?.takeRetainedValue(),
              let id = PrivateAPI.getSenderID?(hidEvent), id != 0 else { return .unknown }
        let now = ProcessInfo.processInfo.systemUptime
        if names[id] == nil, now >= retryTimes[id] ?? lastReload + 1 {
            reload()
            // A device that is still missing at the second try must not cost a reload every second.
            if names[id] == nil { retryTimes[id] = now + (retryTimes[id] == nil ? 1 : 10) }
        }
        guard let name = names[id] else { return .unknown }
        return name.contains("MX Master") ? .mxMaster : .otherDevice
    }

    func isMXMaster(_ event: CGEvent) -> Bool { origin(of: event) == .mxMaster }

    /// Device ids change on reconnect, so unknown ids trigger a reload (at most once a second).
    /// A client keeps the device list from when it was created, so each reload needs a new one.
    private func reload() {
        lastReload = ProcessInfo.processInfo.systemUptime
        names.removeAll()
        let client = IOHIDEventSystemClientCreateSimpleClient(kCFAllocatorDefault)
        for service in IOHIDEventSystemClientCopyServices(client) as? [IOHIDServiceClient] ?? [] {
            guard let id = IOHIDServiceClientGetRegistryID(service) as? NSNumber else { continue }
            names[id.uint64Value] = IOHIDServiceClientCopyProperty(service, "Product" as CFString) as? String ?? ""
        }
        let mice = names.filter { $0.value.contains("MX Master") }
            .map { "\($0.value) 0x\(String($0.key, radix: 16))" }.joined(separator: ", ")
        logger.notice("devices reloaded: \(mice, privacy: .public)")
    }
}
