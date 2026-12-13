import AppKit
import ApplicationServices

final class PaletteController {

    private let store: SymbolStore
    let model = PaletteModel()

    private var panel: PalettePanel?
    var onCommit: ((Symbol) -> Void)?

    private(set) var targetElement: AXUIElement?
    private(set) var targetBundleID: String?

    private let panelSize = NSSize(width: 560, height: 200)

    private var dragMonitor: Any?
    private var pendingMouseDown: NSEvent?
    private var isDraggingPanel = false
    private var dragStartOrigin: NSPoint = .zero
    private var dragStartMouse: NSPoint = .zero
    private var outsideWatch: Timer?

    init(store: SymbolStore) {
        self.store = store
        model.attach(store)
    }

    var isVisible: Bool {
        panel?.isVisible ?? false
    }

    /// Build the panel ahead of time: first-time SwiftUI construction can take
    /// long enough to trip the event-tap timeout if done inside the callback.
    func prewarm() {
        _ = ensurePanel()
    }

    // MARK: - Show / hide

    func toggle() {
        if isVisible { hide() } else { show() }
    }

    func show() {
        captureTarget()
        model.reset()
        let panel = ensurePanel()
        // Restore the position the user dragged it to last time; fall back to
        // centring if there is no saved frame or it is off-screen now.
        if !restoreFrame(panel) {
            position(panel)
        }
        panel.orderFrontRegardless()
        // Key (without activating the app) so the search field can receive the
        // system input method and compose Chinese.
        panel.makeKey()
        startOutsideClickWatch()
    }

    private func observeResignKey(_ panel: NSPanel) {
        NotificationCenter.default.addObserver(
            forName: NSWindow.didResignKeyNotification,
            object: panel,
            queue: .main
        ) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self, self.panel?.isVisible == true else { return }
                self.hide()
            }
        }
    }

    // MARK: - Outside click dismiss
    //
    // `CGEventSource.buttonState` needs no TCC permission, unlike a CGEventTap,
    // so the panel still closes on an outside click when accessibility access
    // has not been granted yet.

    private func startOutsideClickWatch() {
        outsideWatch?.invalidate()
        outsideWatch = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            guard let self, let panel = self.panel, panel.isVisible, !self.isDraggingPanel else { return }
            guard CGEventSource.buttonState(.combinedSessionState, button: .left) else { return }
            if !panel.frame.contains(NSEvent.mouseLocation) {
                self.hide()
            }
        }
    }

    private func stopOutsideClickWatch() {
        outsideWatch?.invalidate()
        outsideWatch = nil
    }

    private let frameKey = "SymbolPalettePanelFrame"

    private func restoreFrame(_ panel: NSPanel) -> Bool {
        guard let raw = UserDefaults.standard.string(forKey: frameKey) else { return false }
        let saved = NSRectFromString(raw)
        guard saved.width > 1, saved.height > 1 else { return false }
        // Restore the position only: the panel size is ours to control and
        // changing it should not be overridden by an old saved frame.
        panel.setFrame(NSRect(origin: saved.origin, size: panelSize), display: false)
        return isOnAnyScreen(panel)
    }

    private func isOnAnyScreen(_ panel: NSPanel) -> Bool {
        NSScreen.screens.contains { $0.visibleFrame.intersects(panel.frame) }
    }

    // MARK: - Window dragging
    //
    // SwiftUI installs its own gesture recognisers, so neither
    // `isMovableByWindowBackground` nor a `mouseDown` override on the hosting
    // view reliably fires. A local event monitor sees the raw events before
    // SwiftUI does: a press that moves more than a few points becomes a window
    // drag, a press that does not stays a normal click on a symbol.

    private func installDragMonitor(for panel: NSPanel) {
        guard dragMonitor == nil else { return }
        dragMonitor = NSEvent.addLocalMonitorForEvents(
            matching: [.leftMouseDown, .leftMouseDragged, .leftMouseUp]
        ) { [weak self, weak panel] event in
            guard let self, let panel, event.window === panel else { return event }
            let consumed = self.handleDragEvent(event, panel: panel)
            return consumed ? nil : event
        }
    }

    /// Returns true when the event must not reach SwiftUI (mid-drag).
    private func handleDragEvent(_ event: NSEvent, panel: NSPanel) -> Bool {
        switch event.type {
        case .leftMouseDown:
            pendingMouseDown = event
            isDraggingPanel = false
            dragStartOrigin = panel.frame.origin
            dragStartMouse = NSEvent.mouseLocation
            return false

        case .leftMouseDragged:
            guard pendingMouseDown != nil else { return false }
            let current = NSEvent.mouseLocation
            let dx = current.x - dragStartMouse.x
            let dy = current.y - dragStartMouse.y

            if !isDraggingPanel {
                // Below the threshold this is still a click on a symbol.
                guard abs(dx) > 8 || abs(dy) > 8 else { return false }
                isDraggingPanel = true
            }

            panel.setFrameOrigin(NSPoint(x: dragStartOrigin.x + dx, y: dragStartOrigin.y + dy))
            return true

        case .leftMouseUp:
            pendingMouseDown = nil
            if isDraggingPanel {
                isDraggingPanel = false
                UserDefaults.standard.set(NSStringFromRect(panel.frame), forKey: frameKey)
                return true
            }
            return false

        default:
            return false
        }
    }

    func hide() {
        stopOutsideClickWatch()
        panel?.orderOut(nil)
    }

    func handleOutsideClick() {
        guard let panel, panel.isVisible else { return }
        if !panel.frame.contains(NSEvent.mouseLocation) {
            hide()
        }
    }

    // MARK: - Keyboard

    /// Returns true when the event should be swallowed.
    func handleKey(_ event: CGEvent) -> Bool {
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        let flags = event.flags

        // Let system shortcuts (⌘C, ⌃Space …) pass through.
        if flags.contains(.maskCommand) || flags.contains(.maskControl) {
            return false
        }

        switch keyCode {
        case 53: // esc
            hide()
            return true
        case 36, 76: // return / keypad enter
            if let symbol = model.selectedSymbol {
                commit(symbol)
            } else {
                hide()
            }
            return true
        case 51: // delete
            model.deleteBackward()
            return true
        case 48: // tab
            model.cycleCategory(forward: !flags.contains(.maskShift))
            return true
        case 123:
            model.moveSelection(dx: -1)
            return true
        case 124:
            model.moveSelection(dx: 1)
            return true
        case 125:
            model.moveSelection(dy: 1)
            return true
        case 126:
            model.moveSelection(dy: -1)
            return true
        default:
            break
        }

        var length = 0
        var buffer = [UniChar](repeating: 0, count: 8)
        event.keyboardGetUnicodeString(
            maxStringLength: 8,
            actualStringLength: &length,
            unicodeString: &buffer
        )
        guard length > 0 else { return true }

        let text = String(utf16CodeUnits: buffer, count: length)
        if text.unicodeScalars.allSatisfy({ !CharacterSet.controlCharacters.contains($0) }) {
            model.appendCharacter(text)
        }
        return true
    }

    // MARK: - Commit

    private func commit(_ symbol: Symbol) {
        hide()
        // Give the frontmost app a moment to regain focus before injecting.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.07) { [weak self] in
            self?.onCommit?(symbol)
        }
    }

    // MARK: - Panel plumbing

    private func ensurePanel() -> PalettePanel {
        if let panel { return panel }

        let panel = PalettePanel(contentSize: panelSize)
        let root = PaletteView(
            model: model,
            onPick: { [weak self] symbol in self?.commit(symbol) },
            onDismiss: { [weak self] in self?.hide() }
        )
        let hosting = FirstMouseHostingView(rootView: root)
        hosting.frame = NSRect(origin: .zero, size: panelSize)
        hosting.autoresizingMask = [.width, .height]

        let container = PanelContainerView(frame: NSRect(origin: .zero, size: panelSize))
        container.addSubview(hosting)

        panel.contentView = container
        panel.setContentSize(panelSize)

        self.panel = panel
        installDragMonitor(for: panel)
        observeResignKey(panel)

        return panel
    }

    private func position(_ panel: NSPanel) {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main
        guard let visible = screen?.visibleFrame else { return }

        let size = panel.frame.size
        let x = visible.midX - size.width / 2
        let y = visible.midY - size.height / 2 + 48
        panel.setFrameOrigin(NSPoint(x: x.rounded(), y: y.rounded()))
    }

    private func captureTarget() {
        targetBundleID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier

        let system = AXUIElementCreateSystemWide()
        var value: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(
            system,
            kAXFocusedUIElementAttribute as CFString,
            &value
        )
        if result == .success, let value, CFGetTypeID(value) == AXUIElementGetTypeID() {
            targetElement = unsafeBitCast(value, to: AXUIElement.self)
        } else {
            targetElement = nil
        }
    }
}
