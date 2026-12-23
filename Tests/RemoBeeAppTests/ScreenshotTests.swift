import AppKit
import RemoBeeKit
import SwiftUI
import Testing

@testable import RemoBee

/// Writes the README screenshots: `REMOBEE_SCREENSHOTS=.github/assets swift test --filter Screenshot`.
@MainActor
struct ScreenshotTests {
    @Test(.enabled(if: ProcessInfo.processInfo.environment["REMOBEE_SCREENSHOTS"] != nil))
    func renderWindow() throws {
        let directory = URL(filePath: ProcessInfo.processInfo.environment["REMOBEE_SCREENSHOTS"]!)
        let defaults = UserDefaults(suiteName: "remobee-screenshots-\(UUID().uuidString)")!
        defaults.set("192.168.1.50", forKey: "ip")
        defaults.set("AA:BB:CC:DD:EE:FF", forKey: "mac")

        for (name, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            for settings in [false, true] {
                let model = RemoteModel(defaults: defaults)
                model.showsSettings = settings
                let view = NSHostingView(rootView: RootView(model: model))
                view.frame.size = view.fittingSize
                let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
                window.appearance = NSAppearance(named: appearance)
                window.contentView = view
                RunLoop.main.run(until: Date().addingTimeInterval(0.3))
                let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
                view.cacheDisplay(in: view.bounds, to: bitmap)
                let png = try #require(bitmap.representation(using: .png, properties: [:]))
                try png.write(to: directory.appending(path: "\(settings ? "settings" : "remote")-\(name).png"))
            }
        }
    }
}
