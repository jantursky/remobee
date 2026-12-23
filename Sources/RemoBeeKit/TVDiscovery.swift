import Foundation
import Network

/// A TV that announced itself on the local network.
public struct DiscoveredTV: Hashable, Identifiable, Sendable {
    public let name: String
    public let host: IPv4

    public var id: String { host.description }

    public init(name: String, host: IPv4) {
        self.name = name
        self.host = host
    }

    /// Samsung TVs put their name in `fn` and the address of their REST endpoint in `se`.
    init?(record: [String: String]) {
        guard let endpoint = record["se"].flatMap(URL.init(string:)), let host = endpoint.host().flatMap(IPv4.init) else { return nil }
        self.init(name: record["fn"] ?? "Samsung TV", host: host)
    }
}

/// Finds Samsung TVs with Bonjour.
public enum TVDiscovery {
    public static let serviceType = "_samsungmsf._tcp"

    /// The TVs visible right now, sent again whenever that changes. Browsing stops with the stream.
    public static func browse(type: String = serviceType) -> AsyncStream<[DiscoveredTV]> {
        AsyncStream { continuation in
            let browser = NWBrowser(for: .bonjourWithTXTRecord(type: type, domain: nil), using: .tcp)
            browser.browseResultsChangedHandler = { results, _ in
                let found = results.compactMap { result -> DiscoveredTV? in
                    guard case .bonjour(let record) = result.metadata else { return nil }
                    return DiscoveredTV(record: record.dictionary)
                }
                // A TV reachable over two interfaces is listed once.
                continuation.yield(Set(found).sorted { ($0.name, $0.id) < ($1.name, $1.id) })
            }
            continuation.onTermination = { _ in browser.cancel() }
            browser.start(queue: DispatchQueue(label: "com.apptiary.remobee.discovery"))
        }
    }
}
