import AppKit
import SwiftUI

/// A real NSTextField so the system input method (Pinyin etc.) can compose
/// Chinese text. The panel must be the key window for this to receive keys.
struct SearchField: NSViewRepresentable {

    @Binding var text: String
    var onCommit: () -> Void
    var onCancel: () -> Void
    var onMoveVertical: (Int) -> Void
    var onMoveHorizontal: (Int) -> Void
    var onCycleCategory: (Bool) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSTextField {
        let field = NSTextField()
        field.isBordered = false
        field.drawsBackground = false
        field.focusRingType = .none
        field.font = .systemFont(ofSize: 14)
        field.placeholderString = "搜索符号：中文 / 英文 / 拼音"
        field.delegate = context.coordinator
        field.cell?.usesSingleLineMode = true
        field.lineBreakMode = .byTruncatingTail

        // Re-focus whenever the panel becomes key again (it is shown/hidden a lot).
        NotificationCenter.default.addObserver(
            forName: NSWindow.didBecomeKeyNotification,
            object: nil,
            queue: .main
        ) { [weak field] _ in
            guard let field, field.window?.isKeyWindow == true else { return }
            field.becomeFirstResponder()
        }
        return field
    }

    func updateNSView(_ field: NSTextField, context: Context) {
        if field.stringValue != text {
            field.stringValue = text
        }
    }

    final class Coordinator: NSObject, NSTextFieldDelegate {

        private let parent: SearchField

        init(_ parent: SearchField) {
            self.parent = parent
        }

        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSTextField else { return }
            parent.text = field.stringValue
        }

        func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
            switch selector {
            case #selector(NSResponder.insertNewline(_:)):
                parent.onCommit()
                return true
            case #selector(NSResponder.cancelOperation(_:)):
                parent.onCancel()
                return true
            case #selector(NSResponder.moveUp(_:)):
                parent.onMoveVertical(-1)
                return true
            case #selector(NSResponder.moveDown(_:)):
                parent.onMoveVertical(1)
                return true
            case #selector(NSResponder.moveLeft(_:)):
                parent.onMoveHorizontal(-1)
                return true
            case #selector(NSResponder.moveRight(_:)):
                parent.onMoveHorizontal(1)
                return true
            case #selector(NSResponder.insertTab(_:)):
                parent.onCycleCategory(true)
                return true
            case #selector(NSResponder.insertBacktab(_:)):
                parent.onCycleCategory(false)
                return true
            default:
                return false
            }
        }
    }
}
