import AppKit

/// A background agent with no Dock icon and no menu-bar item. The palette is
/// the only UI; quit from its context menu (right-click on the panel).
final class AppDelegate: NSObject, NSApplicationDelegate {

    private var permissionTimer: Timer?

    private let store = SymbolStore()
    private let inserter = InsertionEngine()
    private lazy var palette = PaletteController(store: store)
    private lazy var trigger = EventTapService()

    func applicationDidFinishLaunching(_ notification: Notification) {
        wire()
        palette.prewarm()

        startTriggerOrRequestPermission()
        // TCC changes take effect without relaunching: poll until granted.
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            self?.startTriggerIfPossible()
        }

        // Debug helper: `open -n build/SymbolPalette.app --args --show`
        if CommandLine.arguments.contains("--show") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                self?.palette.show()
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        trigger.stop()
        permissionTimer?.invalidate()
    }

    // MARK: - Wiring

    private func wire() {
        palette.onCommit = { [weak self] symbol in
            guard let self else { return }
            self.store.recordUse(symbol)
            self.inserter.insert(
                symbol.char,
                target: self.palette.targetElement,
                bundleID: self.palette.targetBundleID
            )
        }

        trigger.shouldInterceptKeys = { [weak self] in
            self?.palette.isVisible ?? false
        }
        trigger.onKeyDown = { [weak self] event in
            self?.palette.handleKey(event) ?? false
        }
        trigger.onMouseDown = { [weak self] in
            self?.palette.handleOutsideClick()
        }
        trigger.onTrigger = { [weak self] in
            self?.palette.toggle()
        }
    }

    // MARK: - Permissions / trigger

    private func startTriggerOrRequestPermission() {
        if AccessibilityPermission.isTrusted {
            startTriggerIfPossible()
        } else {
            AccessibilityPermission.request()
        }
    }

    private func startTriggerIfPossible() {
        guard !trigger.isRunning else { return }
        guard AccessibilityPermission.isTrusted else { return }
        guard trigger.start() else { return }
        NSLog("[SymbolPalette] event tap started")
    }
}
