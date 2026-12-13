// Renders the app icon (1024x1024 PNG). Run via tools/make-icon.sh
import AppKit

let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon.png"
let size = 1024

guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: size,
    pixelsHigh: size,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
) else { fatalError("bitmap alloc failed") }

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

let s = CGFloat(size)
let full = NSRect(x: 0, y: 0, width: s, height: s)

// macOS icon grid: 824x824 content box centred on a 1024 canvas.
let content = full.insetBy(dx: 100, dy: 100)
let body = NSBezierPath(roundedRect: content, xRadius: 185, yRadius: 185)

let gradient = NSGradient(colors: [
    NSColor(srgbRed: 0.36, green: 0.44, blue: 0.99, alpha: 1),
    NSColor(srgbRed: 0.57, green: 0.33, blue: 0.95, alpha: 1)
])
gradient?.draw(in: body, angle: -90)

// Soft top highlight.
NSColor.white.withAlphaComponent(0.12).setStroke()
body.lineWidth = 8
body.stroke()

// Glyph: a large ≈ reads as "symbols" at every size.
let glyph = "≈" as NSString
let font = NSFont.systemFont(ofSize: 470, weight: .semibold)
let attributes: [NSAttributedString.Key: Any] = [
    .font: font,
    .foregroundColor: NSColor.white
]
let textSize = glyph.size(withAttributes: attributes)
glyph.draw(
    at: NSPoint(x: (s - textSize.width) / 2, y: (s - textSize.height) / 2 - 10),
    withAttributes: attributes
)

NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("png encode failed")
}
try png.write(to: URL(fileURLWithPath: outputPath))
print("wrote \(outputPath)")
