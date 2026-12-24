import AppKit
import RemoBeeKit
import SwiftUI
import Testing

@testable import RemoBee

/// Writes the README screenshots: `REMOBEE_SCREENSHOTS=.github/assets swift test --filter Screenshot`.
@MainActor
struct ScreenshotTests {
    @Test(.enabled(if: ProcessInfo.processInfo.environment["REMOBEE_SCREENSHOTS"] != nil))
    func renderWindow() async throws {
        let directory = URL(filePath: ProcessInfo.processInfo.environment["REMOBEE_SCREENSHOTS"]!)
        let defaults = UserDefaults(suiteName: "remobee-screenshots-\(UUID().uuidString)")!
        defaults.set("192.168.1.50", forKey: "ip")
        defaults.set("AA:BB:CC:DD:EE:FF", forKey: "mac")
        defaults.set("Living room TV", forKey: "name")

        for (name, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            for screen in ["remote", "settings", "keyboard"] {
                // A made-up TV, so no real one ends up in a committed picture.
                let living = [DiscoveredTV(name: "Living room TV", host: IPv4("192.168.1.50")!)]
                let model = RemoteModel(
                    defaults: defaults,
                    discovery: {
                        AsyncStream {
                            $0.yield(living); $0.finish()
                        }
                    })
                await model.discover()
                model.showsSettings = screen == "settings"
                model.showsKeyboard = screen == "keyboard"
                let view = NSHostingView(rootView: RootView(model: model))
                view.frame.size = view.fittingSize
                let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
                window.appearance = NSAppearance(named: appearance)
                window.contentView = view
                try await Task.sleep(for: .milliseconds(300))
                let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
                view.cacheDisplay(in: view.bounds, to: bitmap)
                let png = try #require(bitmap.representation(using: .png, properties: [:]))
                try png.write(to: directory.appending(path: "\(screen)-\(name).png"))
            }
        }
    }
}
