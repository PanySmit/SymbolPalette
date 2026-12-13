import Carbon
import Foundation

/// Temporarily switches to an ASCII input source around a synthetic ⌘V.
///
/// While a Chinese IME is active, some IMEs intercept the key stream and the
/// paste can land in the candidate window instead of the document. Switching to
/// ABC for the duration of the paste avoids that. The previous input source is
/// always restored afterwards.
enum InputSourceGuard {

    static func withASCIIInput<T>(_ body: () -> T) -> T {
        guard let current = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue() else {
            return body()
        }

        if isASCII(inputSourceID(current)) {
            return body()
        }

        guard let ascii = TISCopyInputSourceForLanguage("en" as CFString)?.takeRetainedValue() else {
            return body()
        }

        TISSelectInputSource(ascii)
        Thread.sleep(forTimeInterval: 0.06)

        let result = body()

        TISSelectInputSource(current)
        return result
    }

    private static func inputSourceID(_ source: TISInputSource) -> String? {
        guard let pointer = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else {
            return nil
        }
        return Unmanaged<CFString>.fromOpaque(pointer).takeUnretainedValue() as String
    }

    private static func isASCII(_ id: String?) -> Bool {
        guard let id else { return false }
        return id == "com.apple.keylayout.ABC" || id == "com.apple.keylayout.US"
    }
}
