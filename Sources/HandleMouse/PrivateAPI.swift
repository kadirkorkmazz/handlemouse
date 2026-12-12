import CoreGraphics
import Foundation

/// macOS functions without public headers, looked up at runtime so a missing one
/// disables a feature instead of preventing launch.
enum PrivateAPI {
    typealias CopyHIDEvent = @convention(c) (CGEvent) -> Unmanaged<CFTypeRef>?
    typealias GetSenderID = @convention(c) (CFTypeRef) -> UInt64
    typealias GetHIDInteger = @convention(c) (CFTypeRef, UInt32) -> Int
    typealias GetHIDFloat = @convention(c) (CFTypeRef, UInt32) -> Double
    typealias SetHIDFloat = @convention(c) (CFTypeRef, UInt32, Double) -> Void
    typealias DockNotify = @convention(c) (CFString, Int32) -> Int32
    typealias HotKeyValue = @convention(c) (
        Int32, UnsafeMutablePointer<UInt16>, UnsafeMutablePointer<UInt16>, UnsafeMutablePointer<UInt32>
    ) -> Int32

    static let copyHIDEvent = symbol("CGEventCopyIOHIDEvent", as: CopyHIDEvent.self)
    static let getSenderID = symbol("IOHIDEventGetSenderID", as: GetSenderID.self)
    static let getHIDInteger = symbol("IOHIDEventGetIntegerValue", as: GetHIDInteger.self)
    static let getHIDFloat = symbol("IOHIDEventGetFloatValue", as: GetHIDFloat.self)
    static let setHIDFloat = symbol("IOHIDEventSetFloatValue", as: SetHIDFloat.self)
    static let dockNotify = symbol("CoreDockSendNotification", as: DockNotify.self)
    static let hotKeyValue = symbol("CGSGetSymbolicHotKeyValue", as: HotKeyValue.self)

    /// Covers CoreGraphics, IOKit and the Dock functions, all of which it loads.
    private static let library = dlopen(
        "/System/Library/Frameworks/ApplicationServices.framework/ApplicationServices", RTLD_LAZY
    )

    private static func symbol<T>(_ name: String, as type: T.Type) -> T? {
        guard let pointer = dlsym(library, name) else {
            logger.error("missing system function \(name, privacy: .public)")
            return nil
        }
        return unsafeBitCast(pointer, to: type)
    }
}
