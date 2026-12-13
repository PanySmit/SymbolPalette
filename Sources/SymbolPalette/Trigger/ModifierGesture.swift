import AppKit

/// Recognises "double-tap modifier" and "hold modifier" on a single modifier key.
///
/// Runs on the main thread (same run loop as the event tap), so no locking is needed.
final class ModifierGesture {

    private let keyCode: Int64
    private let doubleTapWindow: CFTimeInterval
    private let longPressDelay: CFTimeInterval
    private let onFire: () -> Void

    private var isDown = false
    private var lastReleaseTime: CFTimeInterval = 0
    private var holdTimer: Timer?
    private var firedForThisPress = false

    init(keyCode: Int64 = 61, // right Option
         doubleTapWindow: CFTimeInterval = 0.32,
         longPressDelay: CFTimeInterval = 0.45,
         onFire: @escaping () -> Void) {
        self.keyCode = keyCode
        self.doubleTapWindow = doubleTapWindow
        self.longPressDelay = longPressDelay
        self.onFire = onFire
    }

    func handleFlagsChanged(keyCode: Int64, flags: CGEventFlags) {
        guard keyCode == self.keyCode else { return }
        // Right Option is .maskAlternate; so is left Option, hence the keyCode check.
        let isPressed = flags.contains(.maskAlternate)

        if isPressed && !isDown {
            isDown = true
            pressBegan()
        } else if !isPressed && isDown {
            isDown = false
            pressEnded()
        }
    }

    /// Called on any ordinary key-down: a shortcut like ⌥A must not arm the
    /// double-tap window for the next Option press.
    func cancelPending() {
        holdTimer?.invalidate()
        holdTimer = nil
        lastReleaseTime = 0
    }

    // MARK: - Private

    private func pressBegan() {
        firedForThisPress = false

        let now = CACurrentMediaTime()
        if lastReleaseTime > 0, now - lastReleaseTime <= doubleTapWindow {
            lastReleaseTime = 0
            firedForThisPress = true
            onFire()
            return
        }

        holdTimer?.invalidate()
        holdTimer = Timer.scheduledTimer(withTimeInterval: longPressDelay, repeats: false) { [weak self] _ in
            guard let self, self.isDown, !self.firedForThisPress else { return }
            self.firedForThisPress = true
            self.onFire()
        }
    }

    private func pressEnded() {
        holdTimer?.invalidate()
        holdTimer = nil
        if !firedForThisPress {
            lastReleaseTime = CACurrentMediaTime()
        }
    }
}
