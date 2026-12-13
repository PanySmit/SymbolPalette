import AppKit
import SwiftUI

/// A borderless, non-activating panel: it can show above the frontmost app
/// without stealing activation, so the insertion target stays valid.
final class PalettePanel: NSPanel {

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    init(contentSize: NSSize) {
        super.init(
            contentRect: NSRect(origin: .zero, size: contentSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .popUpMenu
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
        hidesOnDeactivate = false
        isMovable = true
        // Borderless panels have no title bar; this makes any non-control area
        // (search bar, padding) a drag handle.
        isMovableByWindowBackground = true
        isReleasedWhenClosed = false
        becomesKeyOnlyIfNeeded = false
        // NOTE: do NOT add .transient here. A transient panel is hidden by the
        // system as soon as the owning app is inactive — and this app is never
        // active (accessory + nonactivating panel), so the palette would never stay on.
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        animationBehavior = .utilityWindow
    }
}

/// Without this, the first click on a non-key panel is swallowed by macOS
/// (it only activates the window instead of hitting the SwiftUI control).
final class FirstMouseHostingView<Content: View>: NSHostingView<Content> {

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// A plain view used as the panel's contentView so the SwiftUI hosting view and
/// any sibling overlays share a stable, non-flipped coordinate space.
final class PanelContainerView: NSView {}
