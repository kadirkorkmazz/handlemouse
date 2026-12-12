import CoreGraphics
import Foundation
import IOKit.hidsystem

/// Tells whether an event came from the MX Master, connected directly ("MX Master 3")
/// or through Universal Control ("V-MX Master 3"). Used only on the event thread.
final class DeviceLookup {
    private var names: [UInt64: String] = [:]
    private var lastReload: TimeInterval = 0

    init() { reload() }

    func isMXMaster(_ event: CGEvent) -> Bool {
        guard let hidEvent = PrivateAPI.copyHIDEvent?(event)?.takeRetainedValue(),
              let id = PrivateAPI.getSenderID?(hidEvent), id != 0 else { return false }
        if names[id] == nil, ProcessInfo.processInfo.systemUptime - lastReload > 1 { reload() }
        return names[id]?.contains("MX Master") ?? false
    }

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
