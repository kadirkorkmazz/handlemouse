import Foundation

extension UserDefaults {
    /// Copies values saved under an earlier bundle identifier, which is left as it is. Runs only once, so
    /// that a value removed later does not come back, and never replaces anything saved already.
    public func importOnce(_ keys: [String], fromDomain earlier: String) {
        let marker = "importedEarlierSettings"
        guard !bool(forKey: marker) else { return }
        set(true, forKey: marker)
        guard let saved = persistentDomain(forName: earlier), keys.allSatisfy({ object(forKey: $0) == nil }) else { return }
        for key in keys { set(saved[key], forKey: key) }
    }
}
