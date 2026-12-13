import AppKit
import ApplicationServices

/// Tries strategies in order until one is likely to have worked:
/// 1. `AXSelectedText` — no side effects, works where the app supports it.
/// 2. Pasteboard + synthetic ⌘V — the most reliable path while a Chinese IME
///    is active, because IMEs pass command shortcuts through.
/// 3. Raw Unicode keyboard event — last resort.
final class InsertionEngine {

    func insert(_ text: String, target: AXUIElement?, bundleID: String?) {
        if let target, AXInserter.insert(text, into: target) {
            log("insert via AX into \(bundleID ?? "?")")
            return
        }

        if PasteboardInserter.paste(text) {
            log("insert via paste into \(bundleID ?? "?")")
            return
        }

        UnicodeInserter.type(text)
        log("insert via unicode into \(bundleID ?? "?")")
    }

    private func log(_ message: String) {
        #if DEBUG
        NSLog("[SymbolPalette] %@", message)
        #endif
    }
}

enum AXInserter {

    static func insert(_ text: String, into element: AXUIElement) -> Bool {
        var settable = DarwinBoolean(false)
        let settableResult = AXUIElementIsAttributeSettable(
            element,
            kAXSelectedTextAttribute as CFString,
            &settable
        )
        guard settableResult == .success, settable.boolValue else { return false }

        let result = AXUIElementSetAttributeValue(
            element,
            kAXSelectedTextAttribute as CFString,
            text as CFString
        )
        return result == .success
    }
}

enum PasteboardInserter {

    @discardableResult
    static func paste(_ text: String) -> Bool {
        let pasteboard = NSPasteboard.general
        let snapshot = PasteboardSnapshot.capture(pasteboard)

        pasteboard.clearContents()
        guard pasteboard.setString(text, forType: .string) else {
            snapshot.restore(to: pasteboard)
            return false
        }

        let ownChangeCount = pasteboard.changeCount

        InputSourceGuard.withASCIIInput {
            postCommandV()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            // Only restore if nobody else wrote to the pasteboard meanwhile.
            if pasteboard.changeCount == ownChangeCount {
                snapshot.restore(to: pasteboard)
            }
        }
        return true
    }

    private static func postCommandV() {
        let source = CGEventSource(stateID: .combinedSessionState)
        let down = CGEvent(keyboardEventSource: source, virtualKey: 9, keyDown: true)
        down?.flags = .maskCommand
        let up = CGEvent(keyboardEventSource: source, virtualKey: 9, keyDown: false)
        up?.flags = .maskCommand
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }
}

enum UnicodeInserter {

    static func type(_ text: String) {
        var units = Array(text.utf16)
        guard !units.isEmpty else { return }

        if let down = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: true) {
            down.keyboardSetUnicodeString(stringLength: units.count, unicodeString: &units)
            down.post(tap: .cghidEventTap)
        }
        if let up = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: false) {
            up.keyboardSetUnicodeString(stringLength: units.count, unicodeString: &units)
            up.post(tap: .cghidEventTap)
        }
    }
}
