import Darwin
import Foundation
import Testing

@testable import RemoBeeKit

private let localhost = IPv4("127.0.0.1")!

private func remote(_ tv: FakeTV, tokens: MemoryTokenStore = .init(), mac: String? = "AA:BB:CC:DD:EE:FF") -> TVRemote {
    var options = tv.options
    options.wakePort = 9
    return TVRemote(host: localhost, mac: mac.flatMap(MACAddress.init), tokens: tokens, options: options)
}

private func eventually(_ condition: () -> Bool) async -> Bool {
    for _ in 0..<200 {
        if condition() { return true }
        try? await Task.sleep(for: .milliseconds(10))
    }
    return false
}

@Suite(.serialized)
struct TVRemoteTests {
    @Test func sendsKeyOverOneConnectionAndKeepsToken() async throws {
        let tv = try await FakeTV()
        let tokens = MemoryTokenStore()
        let remote = remote(tv, tokens: tokens)

        try await remote.press(.volumeUp)
        try await remote.press(.ok)

        #expect(await eventually { tv.commands.count == 2 })
        #expect(tv.commands[0].contains(#""DataOfCmd":"KEY_VOLUP""#))
        #expect(tv.commands[1].contains(#""DataOfCmd":"KEY_ENTER""#))
        #expect(tv.connections == 1)
        #expect(tokens.token(for: "127.0.0.1") == "12345678")
    }

    @Test func typesTextAsBase64AndEndsTheInput() async throws {
        let tv = try await FakeTV()

        try await remote(tv).type("čaj")

        #expect(await eventually { tv.commands.count == 2 })
        #expect(tv.commands[0].contains(#""TypeOfRemote":"SendInputString""#))
        #expect(tv.commands[0].contains(Data("čaj".utf8).base64EncodedString().replacingOccurrences(of: "/", with: #"\/"#)))
        #expect(tv.commands[1].contains(#""TypeOfRemote":"SendInputEnd""#))
    }

    @Test func concurrentPressesShareTheHandshake() async throws {
        let tv = try await FakeTV()
        let remote = remote(tv)

        async let first: Void = remote.press(.up)
        async let second: Void = remote.press(.down)
        _ = try await (first, second)

        #expect(await eventually { tv.commands.count == 2 })
        #expect(tv.connections == 1)
    }

    @Test func reconnectsAfterTheTVClosesTheConnection() async throws {
        let tv = try await FakeTV()
        let remote = remote(tv)
        try await remote.press(.left)
        #expect(await eventually { tv.commands.count == 1 })

        tv.dropConnections()
        try await Task.sleep(for: .milliseconds(300))
        try await remote.press(.right)

        #expect(await eventually { tv.commands.count == 2 })
        #expect(tv.connections == 2)
    }

    @Test func refusalDropsTheStoredToken() async throws {
        let tv = try await FakeTV()
        tv.state.withLock { $0.greeting = .deny }
        let tokens = MemoryTokenStore()
        tokens.setToken("old", for: "127.0.0.1")

        await #expect(throws: TVError.rejected) { try await remote(tv, tokens: tokens).press(.mute) }
        #expect(tokens.token(for: "127.0.0.1") == nil)
    }

    @Test(arguments: [FakeTV.Greeting.timeOut, .silence])
    func missingApprovalIsReported(greeting: FakeTV.Greeting) async throws {
        let tv = try await FakeTV()
        tv.state.withLock { $0.greeting = greeting }

        await #expect(throws: TVError.approvalTimedOut) { try await remote(tv).press(.home) }
    }

    @Test func nothingListeningMeansUnreachable() async {
        var options = TVRemote.Options()
        options.restPort = 1
        options.timeout = .seconds(1)
        let remote = TVRemote(host: localhost, tokens: MemoryTokenStore(), options: options)

        await #expect(throws: TVError.unreachable) { try await remote.press(.back) }
    }

    @Test func powerOffPressesPowerOnlyWhileTheTVIsOn() async throws {
        let tv = try await FakeTV()
        let remote = remote(tv)

        try await remote.powerOff()
        #expect(await eventually { tv.commands.count == 1 })
        #expect(tv.commands[0].contains("KEY_POWER"))

        tv.state.withLock { $0.powerState = "standby" }
        try await remote.powerOff()
        #expect(tv.commands.count == 1)
    }

    @Test func powerOnWakesAStandbyTVAndLeavesARunningOneAlone() async throws {
        let tv = try await FakeTV()
        let remote = remote(tv)

        try await remote.powerOn()
        #expect(tv.commands.isEmpty)

        tv.state.withLock { $0.powerState = "standby" }
        try await remote.powerOn()
        #expect(await eventually { tv.commands.count == 1 })
    }

    @Test func powerOnOfAnAbsentTVNeedsAMACAddress() async {
        var options = TVRemote.Options()
        options.restPort = 1
        options.timeout = .seconds(1)
        let remote = TVRemote(host: localhost, tokens: MemoryTokenStore(), options: options)

        await #expect(throws: TVError.invalidMAC("")) { try await remote.powerOn() }
    }

    @Test func launchFallsBackToTheNextApplicationId() async throws {
        let tv = try await FakeTV()
        tv.state.withLock { $0.appStatus = ["3201907018807": 404] }

        try await remote(tv).launch(.netflix)

        #expect(
            tv.requests == ["POST /api/v2/applications/3201907018807", "POST /api/v2/applications/11101200001"])
    }

    @Test func launchOfAMissingAppFails() async throws {
        let tv = try await FakeTV()
        tv.state.withLock { $0.appStatus = ["111299001912": 404] }

        await #expect(throws: TVError.appNotFound(.youTube)) { try await remote(tv).launch(.youTube) }
    }

    @Test func asksWhetherAnAppIsInstalledWithoutStartingIt() async throws {
        let tv = try await FakeTV()
        tv.state.withLock { $0.appStatus = ["3201907018807": 404, "111299001912": 404] }

        #expect(try await remote(tv).isInstalled(.netflix), "the second id answers")
        #expect(try await !remote(tv).isInstalled(.youTube))
        #expect(tv.requests.allSatisfy { $0.hasPrefix("GET ") })
    }

    @Test func readsDeviceInfo() async throws {
        let tv = try await FakeTV()
        let info = try await remote(tv).deviceInfo()

        #expect(info.name == "Fake TV")
        #expect(info.model == "QE65Q7FAAU")
        #expect(info.mac == MACAddress("AA:BB:CC:DD:EE:FF"))
        #expect(!info.isStandby)
    }
}

@Suite struct ParsingTests {
    @Test func macAddresses() {
        #expect(MACAddress("aa-bb-cc-0d-ee-ff")?.description == "AA:BB:CC:0D:EE:FF")
        #expect(MACAddress("aa:bb:cc") == nil)
        #expect(MACAddress("aa:bb:cc:dd:ee:gg") == nil)
        #expect(MACAddress("aaa:bb:cc:dd:ee:ff") == nil)
    }

    @Test func ipAddresses() {
        #expect(IPv4(" 192.168.1.50 ")?.subnetBroadcast == "192.168.1.255")
        #expect(IPv4("tv.local") == nil)
        #expect(IPv4("192.168.1.300") == nil)
    }

    @Test func certificateIsAcceptedForTheTVAddressOnly() {
        let trust = NSURLAuthenticationMethodServerTrust
        #expect(TrustDelegate.accepts(challengeHost: "192.168.1.50", method: trust, tvHost: "192.168.1.50"))
        #expect(!TrustDelegate.accepts(challengeHost: "192.168.1.51", method: trust, tvHost: "192.168.1.50"))
        #expect(!TrustDelegate.accepts(challengeHost: "192.168.1.50", method: NSURLAuthenticationMethodHTTPBasic, tvHost: "192.168.1.50"))
    }

    @Test func rejectsAnAnswerThatIsNotDeviceInfo() {
        #expect(throws: TVError.unexpectedResponse) { try DeviceInfo(data: Data("<html>".utf8)) }
    }

    @Test func everyErrorExplainsItself() {
        let errors: [TVError] = [
            .invalidAddress("x"), .invalidMAC(""), .invalidMAC("x"), .unreachable, .rejected, .approvalTimedOut,
            .appNotFound(.netflix), .unexpectedResponse,
        ]
        for error in errors { #expect(error.errorDescription?.isEmpty == false) }
    }

    @Test func magicPacketRepeatsTheAddress() {
        let mac = MACAddress("01:02:03:04:05:06")!
        let packet = WakeOnLAN.magicPacket(for: mac)
        #expect(packet.count == 102)
        #expect(Array(packet.prefix(6)) == [UInt8](repeating: 0xFF, count: 6))
        #expect(Array(packet.suffix(6)) == mac.bytes)
    }

    @Test func magicPacketArrivesOverUDP() throws {
        let receiver = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP)
        defer { close(receiver) }
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_addr.s_addr = inet_addr("127.0.0.1")
        var length = socklen_t(MemoryLayout<sockaddr_in>.size)
        var timeout = timeval(tv_sec: 2, tv_usec: 0)
        setsockopt(receiver, SOL_SOCKET, SO_RCVTIMEO, &timeout, socklen_t(MemoryLayout<timeval>.size))
        _ = withUnsafeMutablePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(receiver, $0, length) == 0 && getsockname(receiver, $0, &length) == 0
            }
        }
        let mac = MACAddress("01:02:03:04:05:06")!

        try WakeOnLAN(port: UInt16(bigEndian: address.sin_port)).wake(mac, destinations: ["127.0.0.1", "not an address"])

        var buffer = [UInt8](repeating: 0, count: 200)
        let received = recv(receiver, &buffer, buffer.count, 0)
        #expect(Array(buffer.prefix(max(received, 0))) == WakeOnLAN.magicPacket(for: mac))
    }

    @Test func wakingNowhereFails() {
        #expect(throws: TVError.unreachable) { try WakeOnLAN().wake(MACAddress("01:02:03:04:05:06")!, destinations: []) }
    }
}

@Test func everyAppHasItsOwnNameAndIds() {
    let ids = TVApp.allCases.flatMap(\.identifiers)
    #expect(Set(ids).count == ids.count)
    #expect(TVApp.allCases.allSatisfy { !$0.identifiers.isEmpty })
    #expect(Set(TVApp.allCases.map { $0.rawValue.lowercased() }).count == TVApp.allCases.count)
    #expect(TVApp.allCases.count == 356)
}
