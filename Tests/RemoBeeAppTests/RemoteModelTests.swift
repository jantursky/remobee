import AppKit
import Foundation
import RemoBeeKit
import SwiftUI
import Testing
import os

@testable import RemoBee

private final class StubTV: TVControlling {
    let calls = OSAllocatedUnfairLock<[String]>(initialState: [])
    let failure: TVError?

    init(failure: TVError? = nil) {
        self.failure = failure
    }

    private func record(_ call: String) throws {
        calls.withLock { $0.append(call) }
        if let failure { throw failure }
    }

    func press(_ key: TVKey) async throws { try record(key.rawValue) }
    func type(_ text: String) async throws { try record("type \(text)") }
    func powerOn() async throws { try record("powerOn") }
    func powerOff() async throws { try record("powerOff") }
    func launch(_ app: TVApp) async throws { try record(app.rawValue) }
    func deviceInfo() async throws -> DeviceInfo {
        try record("deviceInfo")
        throw TVError.unexpectedResponse
    }
    func isInstalled(_ app: TVApp) async throws -> Bool {
        if let failure { throw failure }
        return app == .netflix || app == .voyoSK
    }
    func disconnect() async { calls.withLock { $0.append("disconnect") } }
}

/// Serialized, because the tests that press the mouse disturb each other when run side by side.
@Suite(.serialized)
@MainActor
struct RemoteModelTests {
    private let defaults = UserDefaults(suiteName: "remobee-tests-\(UUID().uuidString)")!

    private func model(_ tv: StubTV) -> RemoteModel {
        let found = [DiscoveredTV(name: "Fake TV", host: IPv4("192.168.1.77")!)]
        let discovery: RemoteModel.Discovery = {
            AsyncStream {
                $0.yield(found)
                $0.finish()
            }
        }
        return RemoteModel(defaults: defaults, discovery: discovery) { _, _ in tv }
    }

    @Test func startsInSettingsUntilAnAddressIsSaved() {
        let first = model(StubTV())
        #expect(first.showsSettings)

        #expect(first.save(ip: "192.168.1.50", mac: "aa-bb-cc-dd-ee-ff"))

        let second = model(StubTV())
        #expect(!second.showsSettings)
        #expect(second.ip == "192.168.1.50")
        #expect(second.mac == "AA:BB:CC:DD:EE:FF")
    }

    @Test(arguments: [("tv", ""), ("192.168.1.50", "zz")])
    func rejectsBadSettings(ip: String, mac: String) {
        let model = model(StubTV())
        #expect(!model.save(ip: ip, mac: mac))
        guard case .failure = model.status else { return #expect(Bool(false), "expected an explanation") }
    }

    @Test func performsEveryKindOfAction() async {
        let tv = StubTV()
        let model = model(tv)
        model.save(ip: "192.168.1.50", mac: "")

        for action: RemoteAction in [.key(.mute), .text("news"), .powerOn, .powerOff, .launch(.netflix)] {
            await model.perform(action)
        }

        #expect(tv.calls.withLock { $0 } == ["KEY_MUTE", "type news", "powerOn", "powerOff", "Netflix"])
        #expect(model.status == .idle)
    }

    @Test func showsWhyAnActionFailed() async {
        let model = model(StubTV(failure: .unreachable))
        model.save(ip: "192.168.1.50", mac: "")

        await model.perform(.key(.up))
        #expect(model.status == .failure(TVError.unreachable.localizedDescription))

        await model.testConnection()
        #expect(model.status == .failure(TVError.unreachable.localizedDescription))
    }

    @Test func asksForTheAddressBeforeAnything() async {
        let tv = StubTV()
        let model = model(tv)
        model.showsSettings = false

        await model.perform(.powerOn)

        #expect(model.showsSettings)
        #expect(tv.calls.withLock { $0 }.isEmpty)
    }

    @Test func listsFoundTVsAndUsesTheChosenOne() async {
        let tv = StubTV()
        let model = model(tv)
        model.save(ip: "192.168.1.50", mac: "AA:BB:CC:DD:EE:FF")

        await model.discover()
        #expect(model.found.map(\.name) == ["Fake TV"])
        await model.choose(model.found[0])

        #expect(model.ip == "192.168.1.77")
        // The old TV's address for waking it must not carry over.
        #expect(model.mac.isEmpty)
        #expect(!model.showsSettings)
    }

    @Test func theKeyboardAndStatusKeepTheHeightOfTheRemote() async {
        let model = model(StubTV(failure: .rejected))
        func height() -> CGFloat {
            NSHostingView(rootView: RootView(model: model)).fittingSize.height
        }
        model.save(ip: "192.168.1.50", mac: "")
        let remote = height()

        model.showsKeyboard = true
        #expect(height() == remote)
        await model.perform(.key(.up))
        #expect(height() == remote)
        model.dismissStatus()
        #expect(model.status == .idle)
    }

    @Test func theWindowTakesTheHeightOfTheSettingsAndKeepsItsTop() async throws {
        let model = model(StubTV())
        model.save(ip: "192.168.1.50", mac: "")
        let view = NSHostingView(rootView: RootView(model: model))
        // Without this the window takes its size from the content by itself, which the menu bar window does not.
        view.sizingOptions = []
        let height = NSHostingView(rootView: RootView(model: model)).fittingSize.height
        let window = NSWindow(
            contentRect: NSRect(x: 100, y: 100, width: 272, height: height), styleMask: .borderless, backing: .buffered,
            defer: false)
        window.contentView = view
        window.orderFrontRegardless()
        try await Task.sleep(for: .milliseconds(300))
        let top = window.frame.maxY
        let remote = window.frame.height

        model.showsSettings = true
        try await Task.sleep(for: .milliseconds(300))
        #expect(window.frame.height != remote)
        #expect(window.frame.height == NSHostingView(rootView: RootView(model: model)).fittingSize.height)
        #expect(window.frame.maxY == top)

        model.showsSettings = false
        try await Task.sleep(for: .milliseconds(300))
        #expect(window.frame.height == remote)
        #expect(window.frame.maxY == top)
    }

    @Test func remembersTheAppearance() {
        let first = model(StubTV())
        #expect(first.appearance == .system)

        first.appearance = .light

        #expect(model(StubTV()).appearance == .light)
    }

    @Test func remembersTheNameOfTheChosenTVUntilTheAddressChanges() async {
        let model = model(StubTV())
        await model.discover()
        await model.choose(model.found[0])
        #expect(model.name == "Fake TV")
        #expect(self.model(StubTV()).name == "Fake TV")

        model.save(ip: "192.168.1.50", mac: "")

        #expect(model.name.isEmpty)
    }

    @Test func holdingAButtonSendsItsKeyAgainAndAgain() async throws {
        let tv = StubTV()
        let model = model(tv)
        model.save(ip: "192.168.1.50", mac: "")
        let view = NSHostingView(rootView: RootView(model: model))
        view.frame.size = view.fittingSize
        let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.contentView = view
        NSApplication.shared.setActivationPolicy(.accessory)
        window.orderFrontRegardless()
        try await Task.sleep(for: .milliseconds(500))

        func mouse(_ type: NSEvent.EventType) throws {
            // The middle of the volume up half of the left rocker.
            let event = try #require(
                NSEvent.mouseEvent(
                    with: type, location: NSPoint(x: 58, y: view.frame.height - 426), modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                    context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
            window.sendEvent(event)
        }
        try mouse(.leftMouseDown)
        try await Task.sleep(for: .seconds(1.5))
        try mouse(.leftMouseUp)
        try await Task.sleep(for: .milliseconds(100))

        let sent = tv.calls.withLock { $0 }.filter { $0 == "KEY_VOLUP" }.count
        #expect(sent > 2, "sent \(sent) times")
    }

    /// Points are measured from the middle of the wheel, the corners of each quarter included.
    @Test(arguments: [
        (0.0, -80.0, "KEY_UP"), (0, 80, "KEY_DOWN"), (-80, 0, "KEY_LEFT"), (80, 0, "KEY_RIGHT"),
        (78, -55, "KEY_RIGHT"), (55, -78, "KEY_UP"), (-78, 55, "KEY_LEFT"), (0, 0, "KEY_ENTER"),
    ])
    func eachPartOfTheWheelSendsItsOwnKey(x: Double, y: Double, key: String) async throws {
        let tv = StubTV()
        let model = model(tv)
        model.save(ip: "192.168.1.50", mac: "")
        let view = NSHostingView(rootView: RootView(model: model))
        view.frame.size = view.fittingSize
        let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.contentView = view
        NSApplication.shared.setActivationPolicy(.accessory)
        window.orderFrontRegardless()
        try await Task.sleep(for: .milliseconds(300))

        for type: NSEvent.EventType in [.leftMouseDown, .leftMouseUp] {
            let event = try #require(
                NSEvent.mouseEvent(
                    with: type, location: NSPoint(x: 136 + x, y: view.frame.height - 214 - y), modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                    context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
            window.sendEvent(event)
        }
        try await Task.sleep(for: .milliseconds(200))

        #expect(tv.calls.withLock { $0 }.filter { $0.hasPrefix("KEY_") } == [key])
    }

    @Test func keepsUpToFiveAppButtonsInTheChosenOrder() {
        let first = model(StubTV())
        #expect(first.apps == [.netflix, .youTube, .primeVideo, .disneyPlus, .spotify])

        first.toggle(.appleTV)
        #expect(!first.apps.contains(.appleTV), "every slot is taken")

        first.toggle(.netflix)
        first.toggle(.appleTV)

        #expect(model(StubTV()).apps == [.youTube, .primeVideo, .disneyPlus, .spotify, .appleTV])
    }

    @Test func movesAChosenAppAndRemembersTheOrder() {
        let first = model(StubTV())

        first.move(.spotify, to: 0)
        first.move(.netflix, to: 9)
        first.move(.appleTV, to: 0)

        #expect(model(StubTV()).apps == [.spotify, .netflix, .youTube, .primeVideo, .disneyPlus])
    }

    @Test func learnsWhichAppsTheTVHas() async {
        let model = model(StubTV())
        model.save(ip: "192.168.1.50", mac: "")

        await model.findInstalledApps()
        #expect(model.installed == [.netflix, .voyoSK])

        model.save(ip: "192.168.1.51", mac: "")
        #expect(model.installed.isEmpty)
    }

    @Test func onlyOneThingCoversTheRemote() {
        let model = model(StubTV())
        model.showsKeyboard = true
        #expect(!model.showsSettings)
        model.showsSettings = true
        #expect(!model.showsKeyboard)
    }

    @Test func shortcutNames() {
        #expect(Shortcut.label(.upArrow, []) == "↑")
        #expect(Shortcut.label("p", .command) == "⌘P")
        #expect(Shortcut.label(.return, []) == "Return")
    }
}
