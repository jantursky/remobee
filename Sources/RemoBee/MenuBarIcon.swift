import AppKit

/// The remote in the menu bar, drawn on an 18 pt grid.
enum MenuBarIcon {
    /// A template image, so macOS colors it to match the menu bar.
    static let image: NSImage = {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
            NSColor.black.set()

            let body = NSBezierPath(roundedRect: NSRect(x: 4.65, y: 1.15, width: 8.7, height: 15.7), xRadius: 4.35, yRadius: 4.35)
            body.lineWidth = 1.3
            body.stroke()

            NSBezierPath(ovalIn: NSRect(x: 7, y: 3.6, width: 4, height: 4)).fill()
            for x in [7.5, 10.5] {
                for y in [10.3, 13.1] {
                    NSBezierPath(ovalIn: NSRect(x: x - 0.85, y: y - 0.85, width: 1.7, height: 1.7)).fill()
                }
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "RemoBee"
        return image
    }()
}
