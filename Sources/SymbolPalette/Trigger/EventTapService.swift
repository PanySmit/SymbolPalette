import AppKit
import Carbon

/// Owns the CGEventTap. Must be created and started on the main thread so the
/// callback shares the main run loop with the UI (no locking required).
final class EventTapService {

    /// Fired when the double-tap / hold gesture is recognised.
    var onTrigger: (() -> Void)?
    /// Whether the palette is up and we should consume keystrokes.
    var shouldInterceptKeys: () -> Bool = { false }
    /// Return true to swallow the key-down event.
    var onKeyDown: ((CGEvent) -> Bool)?
    /// Called on mouse-down while the palette is visible (controller decides).
    var onMouseDown: (() -> Void)?

    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var gesture: ModifierGesture?

    private(set) var isRunning = false

    var modifierKeyCode: Int64 = 61 {
        didSet { rebuildGesture() }
    }

    // MARK: - Lifecycle

    func start() -> Bool {
        guard tap == nil else { return isRunning }

        rebuildGesture()

        let mask: CGEventMask =
            (1 << CGEventType.flagsChanged.rawValue) |
            (1 << CGEventType.keyDown.rawValue) |
            (1 << CGEventType.leftMouseDown.rawValue) |
            (1 << CGEventType.rightMouseDown.rawValue)

        guard let created = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: { _, type, event, userInfo in
                guard let userInfo else { return Unmanaged.passUnretained(event) }
                let service = Unmanaged<EventTapService>.fromOpaque(userInfo).takeUnretainedValue()
                return service.handle(type: type, event: event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            isRunning = false
            return false
        }

        tap = created
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, created, 0)
        source = runLoopSource
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: created, enable: true)
        isRunning = true
        return true
    }

    func stop() {
        if let tap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let source {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
        }
        tap = nil
        source = nil
        isRunning = false
    }

    private func rebuildGesture() {
        let gesture = ModifierGesture(keyCode: modifierKeyCode) { [weak self] in
            self?.onTrigger?()
        }
        self.gesture = gesture
    }

    // MARK: - Event handling

    private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let tap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passUnretained(event)

        case .flagsChanged:
            gesture?.handleFlagsChanged(
                keyCode: event.getIntegerValueField(.keyboardEventKeycode),
                flags: event.flags
            )
            return Unmanaged.passUnretained(event)

        case .keyDown:
            // The panel owns a real text field, so the input method must see
            // every key. Navigation keys are handled by the field's delegate.
            gesture?.cancelPending()
            return Unmanaged.passUnretained(event)

        case .leftMouseDown, .rightMouseDown:
            if shouldInterceptKeys() {
                onMouseDown?()
            }
            return Unmanaged.passUnretained(event)

        default:
            return Unmanaged.passUnretained(event)
        }
    }
}
