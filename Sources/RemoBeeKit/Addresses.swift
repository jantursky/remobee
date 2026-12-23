import Foundation

/// A hardware address used for Wake-on-LAN.
public struct MACAddress: Equatable, Sendable, CustomStringConvertible {
    public let bytes: [UInt8]

    public init?(_ string: String) {
        let parts = string.trimmingCharacters(in: .whitespaces).split(whereSeparator: { $0 == ":" || $0 == "-" })
        let bytes = parts.compactMap { $0.count <= 2 ? UInt8($0, radix: 16) : nil }
        guard parts.count == 6, bytes.count == 6 else { return nil }
        self.bytes = bytes
    }

    public var description: String {
        bytes.map { String(format: "%02X", $0) }.joined(separator: ":")
    }
}

/// An IPv4 address on the local network.
public struct IPv4: Equatable, Sendable, CustomStringConvertible {
    public let description: String

    public init?(_ string: String) {
        let trimmed = string.trimmingCharacters(in: .whitespaces)
        var address = in_addr()
        guard inet_pton(AF_INET, trimmed, &address) == 1 else { return nil }
        description = trimmed
    }

    /// The broadcast address of the /24 network, the usual home setup.
    var subnetBroadcast: String {
        description.split(separator: ".").dropLast().joined(separator: ".") + ".255"
    }
}
