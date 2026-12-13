import ApplicationServices

enum AccessibilityPermission {

    static var isTrusted: Bool {
        AXIsProcessTrusted()
    }

    /// Asks the system to show the "grant accessibility access" prompt.
    @discardableResult
    static func request() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }
}
