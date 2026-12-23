import Foundation
import Network
import Testing

@testable import RemoBeeKit

@Suite struct TVDiscoveryTests {
    @Test func readsNameAndAddressFromTheRecord() {
        let tv = DiscoveredTV(record: ["fn": "Living room", "se": "http://192.168.1.50:8001/api/v2/"])
        #expect(tv == DiscoveredTV(name: "Living room", host: IPv4("192.168.1.50")!))
        #expect(DiscoveredTV(record: ["se": "http://192.168.1.50:8001/api/v2/"])?.name == "Samsung TV")
    }

    @Test func ignoresRecordsWithoutAUsableAddress() {
        #expect(DiscoveredTV(record: ["fn": "x"]) == nil)
        #expect(DiscoveredTV(record: ["se": "http://tv.local:8001/"]) == nil)
    }

    /// Announces a pretend TV with Bonjour. CI runners do not reliably allow multicast.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["CI"] == nil), .timeLimit(.minutes(1)))
    func findsAnAnnouncedTV() async throws {
        let type = "_rbtest\(Int.random(in: 1000...9999))._tcp"
        let listener = try NWListener(using: .tcp, on: .any)
        let record = NWTXTRecord(["fn": "Fake TV", "se": "http://10.0.0.9:8001/api/v2/"])
        listener.service = NWListener.Service(name: "fake", type: type, txtRecord: record)
        listener.newConnectionHandler = { $0.cancel() }
        listener.start(queue: .global())
        defer { listener.cancel() }

        for await found in TVDiscovery.browse(type: type) where !found.isEmpty {
            #expect(found == [DiscoveredTV(name: "Fake TV", host: IPv4("10.0.0.9")!)])
            break
        }
    }
}
