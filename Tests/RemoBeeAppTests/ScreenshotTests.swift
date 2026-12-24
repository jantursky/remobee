import AppKit
import RemoBeeKit
import SwiftUI
import Testing

@testable import RemoBee
@testable import RemoBeeKit

/// A TV that answers, so the pictures show one that is online.
private struct PictureTV: TVControlling {
    func press(_ key: TVKey) async throws {}
    func type(_ text: String) async throws {}
    func powerOn() async throws {}
    func powerOff() async throws {}
    func launch(_ app: TVApp) async throws {}
    func disconnect() async {}
    func isInstalled(_ app: TVApp) async throws -> Bool { [.netflix, .youTube, .max, .voyoSK].contains(app) }

    func deviceInfo() async throws -> DeviceInfo {
        try DeviceInfo(data: Data(#"{"device":{"name":"Living room TV"}}"#.utf8))
    }
}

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
            for screen in ["remote", "settings", "keyboard", "apps"] {
                // A made-up TV, so no real one ends up in a committed picture.
                let living = [DiscoveredTV(name: "Living room TV", host: IPv4("192.168.1.50")!)]
                let model = RemoteModel(
                    defaults: defaults,
                    discovery: {
                        AsyncStream {
                            $0.yield(living); $0.finish()
                        }
                    }, factory: { _, _ in PictureTV() })
                await model.discover()
                model.showsSettings = screen == "settings" || screen == "apps"
                model.picksApps = screen == "apps"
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
