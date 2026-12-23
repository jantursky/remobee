import Foundation

/// Sends the "magic packet" that wakes a sleeping device.
public struct WakeOnLAN: Sendable {
    public var port: UInt16

    public init(port: UInt16 = 9) {
        self.port = port
    }

    static func magicPacket(for mac: MACAddress) -> [UInt8] {
        [UInt8](repeating: 0xFF, count: 6) + Array([[UInt8]](repeating: mac.bytes, count: 16).joined())
    }

    /// Sends the packet to every destination. Fails only when none of them accepts it.
    public func wake(_ mac: MACAddress, destinations: [String]) throws(TVError) {
        let descriptor = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP)
        guard descriptor >= 0 else { throw .unreachable }
        defer { close(descriptor) }
        var enabled: Int32 = 1
        setsockopt(descriptor, SOL_SOCKET, SO_BROADCAST, &enabled, socklen_t(MemoryLayout<Int32>.size))

        let packet = Self.magicPacket(for: mac)
        var delivered = false
        for destination in destinations {
            var address = sockaddr_in()
            address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
            address.sin_family = sa_family_t(AF_INET)
            address.sin_port = port.bigEndian
            guard inet_pton(AF_INET, destination, &address.sin_addr) == 1 else { continue }
            let sent = withUnsafePointer(to: &address) { pointer in
                pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                    sendto(descriptor, packet, packet.count, 0, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
                }
            }
            delivered = delivered || sent == packet.count
        }
        if !delivered { throw .unreachable }
    }
}
