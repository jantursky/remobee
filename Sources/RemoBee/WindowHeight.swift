import AppKit
import SwiftUI

/// Gives the menu bar window the height of its content. The window does not do that by itself.
struct WindowHeight: NSViewRepresentable {
    let height: CGFloat

    func makeNSView(context: Context) -> NSView { NSView() }

    func updateNSView(_ view: NSView, context: Context) {
        // Resizing during a view update would lay the window out from inside its own layout.
        DispatchQueue.main.async { [height] in
            guard let window = view.window, height > 0, abs(window.frame.height - height) > 0.5 else { return }
            var frame = window.frame
            // The top edge stays under the menu bar.
            frame.origin.y += frame.height - height
            frame.size.height = height
            window.setFrame(frame, display: true)
        }
    }
}
