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
    func disconnect() async { calls.withLock { $0.append("disconnect") } }
}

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

    @Test func theWindowKeepsItsSizeInEveryState() async {
        let model = model(StubTV(failure: .rejected))
        func height() -> CGFloat {
            NSHostingView(rootView: RootView(model: model)).fittingSize.height
        }
        model.save(ip: "192.168.1.50", mac: "")
        let remote = height()

        await model.discover()
        model.showsSettings = true
        #expect(height() == remote)
        await model.perform(.key(.up))
        #expect(height() == remote)
        model.dismissStatus()
        #expect(model.status == .idle)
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
