import Foundation
import Observation
import RemoBeeKit

/// What the views need from a TV.
protocol TVControlling: Sendable {
    func press(_ key: TVKey) async throws
    func type(_ text: String) async throws
    func powerOn() async throws
    func powerOff() async throws
    func launch(_ app: TVApp) async throws
    func isInstalled(_ app: TVApp) async throws -> Bool
    func deviceInfo() async throws -> DeviceInfo
    func disconnect() async
}

extension TVRemote: TVControlling {}

enum RemoteAction: Equatable {
    case key(TVKey)
    case text(String)
    case powerOn
    case powerOff
    case launch(TVApp)
}

enum Status: Equatable {
    case idle
    case busy(String)
    case success(String)
    case failure(String)
}

/// Light or dark, or whatever macOS uses.
enum Appearance: String, CaseIterable {
    case system, light, dark
}

extension TVKey {
    /// Keys that keep being sent while their button is held.
    var repeats: Bool {
        [.volumeUp, .volumeDown, .channelUp, .channelDown, .up, .down, .left, .right].contains(self)
    }
}

/// State of the menu bar window. Every network call is awaited, so the window never blocks.
@MainActor
@Observable
final class RemoteModel {
    typealias Factory = @Sendable (IPv4, MACAddress?) -> any TVControlling
    typealias Discovery = @Sendable () -> AsyncStream<[DiscoveredTV]>

    private(set) var status = Status.idle
    private(set) var ip: String
    private(set) var mac: String
    /// Name of the chosen TV, empty until the TV or the network has told it.
    private(set) var name: String
    /// The app buttons at the bottom of the remote, in their order.
    private(set) var apps: [TVApp]
    static let appSlots = 5
    /// Apps the TV said it has. Empty until the app picker asks, or when the TV does not answer.
    private(set) var installed: Set<TVApp> = []
    /// Whether the TV answered the last time it was asked.
    private(set) var online = false
    var appearance: Appearance {
        didSet { defaults.set(appearance.rawValue, forKey: "appearance") }
    }
    var showsSettings: Bool {
        didSet {
            if showsSettings { showsKeyboard = false }
            picksApps = false
        }
    }
    /// The text field covers the remote, so typing does not press remote keys.
    var showsKeyboard = false {
        didSet { if showsKeyboard { showsSettings = false } }
    }
    /// The app picker is open inside the settings.
    var picksApps = false
    private(set) var found: [DiscoveredTV] = []

    private let defaults: UserDefaults
    private let factory: Factory
    private let discovery: Discovery
    private var remote: (any TVControlling)?
    private var sending: Set<TVKey> = []

    init(
        defaults: UserDefaults = .standard,
        discovery: @escaping Discovery = { TVDiscovery.browse() },
        factory: @escaping Factory = { TVRemote(host: $0, mac: $1) }
    ) {
        self.discovery = discovery
        self.defaults = defaults
        self.factory = factory
        ip = defaults.string(forKey: "ip") ?? ""
        mac = defaults.string(forKey: "mac") ?? ""
        name = defaults.string(forKey: "name") ?? ""
        let stored = defaults.stringArray(forKey: "apps")?.compactMap(TVApp.init)
        apps = Array((stored ?? [.netflix, .youTube, .primeVideo, .disneyPlus, .spotify]).prefix(Self.appSlots))
        appearance = defaults.string(forKey: "appearance").flatMap(Appearance.init) ?? .system
        showsSettings = (defaults.string(forKey: "ip") ?? "").isEmpty
    }

    /// Validates and stores the settings. Returns `false` and explains why when they are wrong.
    @discardableResult
    func save(ip: String, mac: String) -> Bool {
        let mac = mac.trimmingCharacters(in: .whitespaces)
        guard let address = IPv4(ip) else {
            status = .failure(TVError.invalidAddress(ip).localizedDescription)
            return false
        }
        let hardware = MACAddress(mac)
        guard mac.isEmpty || hardware != nil else {
            status = .failure(TVError.invalidMAC(mac).localizedDescription)
            return false
        }
        store(ip: address.description, mac: hardware?.description ?? "")
        showsSettings = false
        status = .idle
        return true
    }

    /// Adds the app behind the others, or removes it. Nothing is added when every slot is taken.
    func toggle(_ app: TVApp) {
        if apps.contains(app) {
            apps.removeAll { $0 == app }
        } else if apps.count < Self.appSlots {
            apps.append(app)
        }
        defaults.set(apps.map(\.rawValue), forKey: "apps")
    }

    /// Moves a chosen app to another place in the row.
    func move(_ app: TVApp, to place: Int) {
        guard let from = apps.firstIndex(of: app), apps.indices.contains(place), from != place else { return }
        apps.remove(at: from)
        apps.insert(app, at: place)
        defaults.set(apps.map(\.rawValue), forKey: "apps")
    }

    /// Asks the TV about every app, a few at a time, and fills in `installed` as the answers come.
    func findInstalledApps() async {
        guard !ip.isEmpty, let remote = currentRemote() else { return }
        let asked = ip
        var waiting = TVApp.allCases[...]
        var failures = 0
        await withTaskGroup(of: (TVApp, Bool?).self) { group in
            func ask() {
                guard let app = waiting.popFirst() else { return }
                group.addTask { (app, try? await remote.isInstalled(app)) }
            }
            for _ in 0..<6 { ask() }
            for await (app, answer) in group {
                if let answer {
                    if answer { installed.insert(app) } else { installed.remove(app) }
                } else {
                    failures += 1
                }
                // One lost answer is nothing among hundreds, several mean the TV is gone.
                guard asked == ip, !Task.isCancelled, failures < 3 else {
                    group.cancelAll()
                    return
                }
                ask()
            }
        }
    }

    func dismissStatus() {
        status = .idle
    }

    /// Asks the TV whether it is there. Silent, the settings only show the answer.
    func checkTV() async {
        guard !ip.isEmpty, let remote = currentRemote() else { return }
        let asked = ip
        let info = try? await remote.deviceInfo()
        guard asked == ip else { return }
        online = info != nil
        if let info { store(name: info.name) }
    }

    /// Keeps the list of TVs on the network up to date until the task is cancelled.
    func discover() async {
        for await tvs in discovery() {
            found = tvs
        }
    }

    /// Uses a TV found on the network. The MAC address is read from it again.
    func choose(_ tv: DiscoveredTV) async {
        guard save(ip: tv.host.description, mac: tv.host.description == ip ? mac : "") else { return }
        store(name: tv.name)
        await testConnection()
    }

    /// Asks a TV set up earlier for its name. Silent, because the user did not ask for anything.
    func refreshName() async {
        guard name.isEmpty, !ip.isEmpty, let remote = currentRemote() else { return }
        let asked = ip
        guard let info = try? await remote.deviceInfo(), asked == ip else { return }
        store(name: info.name)
    }

    /// Connects once to check the settings and fills in the MAC address the TV reports.
    func testConnection() async {
        guard let remote = currentRemote() else { return }
        status = .busy("Looking for the TV…")
        do {
            let info = try await remote.deviceInfo()
            if mac.isEmpty, let found = info.mac {
                store(ip: ip, mac: found.description)
            }
            store(name: info.name)
            online = true
            status = .success("Found \(info.name)")
        } catch {
            online = false
            status = .failure(error.localizedDescription)
        }
    }

    func perform(_ action: RemoteAction) async {
        guard let remote = currentRemote() else { return }
        // A held key repeats. While the TV is slow to take one, further repeats are dropped,
        // or they would all arrive at once, for example as a jump in volume.
        var held: TVKey?
        if case .key(let key) = action, key.repeats {
            guard sending.insert(key).inserted else { return }
            held = key
        }
        defer { if let held { sending.remove(held) } }
        // Plain keys stay silent unless they fail, so the status line does not flicker.
        switch action {
        case .powerOn: status = .busy("Turning the TV on…")
        case .powerOff: status = .busy("Turning the TV off…")
        case .launch(let app): status = .busy("Opening \(app.rawValue)…")
        case .key, .text: break
        }
        do {
            switch action {
            case .key(let key): try await remote.press(key)
            case .text(let text): try await remote.type(text)
            case .powerOn: try await remote.powerOn()
            case .powerOff: try await remote.powerOff()
            case .launch(let app): try await remote.launch(app)
            }
            status = .idle
        } catch {
            status = .failure(error.localizedDescription)
        }
    }

    private func store(name: String) {
        self.name = name
        defaults.set(name, forKey: "name")
    }

    private func store(ip: String, mac: String) {
        if ip != self.ip {
            store(name: "")
            online = false
            installed = []
        }
        if ip != self.ip || mac != self.mac {
            let old = remote
            remote = nil
            Task { await old?.disconnect() }
        }
        self.ip = ip
        self.mac = mac
        defaults.set(ip, forKey: "ip")
        defaults.set(mac, forKey: "mac")
    }

    private func currentRemote() -> (any TVControlling)? {
        if let remote { return remote }
        guard let address = IPv4(ip) else {
            showsSettings = true
            status = .failure("Enter the TV's IP address first.")
            return nil
        }
        remote = factory(address, MACAddress(mac))
        return remote
    }
}
