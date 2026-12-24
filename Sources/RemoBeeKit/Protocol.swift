import Foundation

/// What the TV reports about itself on its REST endpoint.
public struct DeviceInfo: Equatable, Sendable {
    public let name: String
    public let model: String
    public let mac: MACAddress?
    /// `true` when the TV answers on the network but its screen is off.
    public let isStandby: Bool

    init(data: Data) throws(TVError) {
        struct Response: Decodable {
            struct Device: Decodable {
                let name: String?
                let modelName: String?
                let wifiMac: String?
                let powerState: String?

                enum CodingKeys: String, CodingKey {
                    case name, modelName, wifiMac
                    case powerState = "PowerState"
                }
            }
            let device: Device
        }
        guard let device = try? JSONDecoder().decode(Response.self, from: data).device else { throw .unexpectedResponse }
        name = device.name ?? "Samsung TV"
        model = device.modelName ?? ""
        mac = device.wifiMac.flatMap(MACAddress.init)
        isStandby = device.powerState == "standby"
    }
}

enum ChannelEvent: Equatable {
    case connected(token: String?)
    case unauthorized
    case timedOut
    case other

    init(_ message: URLSessionWebSocketTask.Message) {
        let data: Data =
            switch message {
            case .string(let text): Data(text.utf8)
            case .data(let data): data
            @unknown default: Data()
            }
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        switch json?["event"] as? String {
        case "ms.channel.connect":
            let payload = json?["data"] as? [String: Any]
            self = .connected(token: payload?["token"] as? String)
        case "ms.channel.unauthorized": self = .unauthorized
        case "ms.channel.timeOut": self = .timedOut
        default: self = .other
        }
    }
}

enum Command {
    static func click(_ key: TVKey) -> String {
        control(["Cmd": "Click", "DataOfCmd": key.rawValue, "Option": "false", "TypeOfRemote": "SendRemoteKey"])
    }

    /// Replaces the content of the text field that has focus on the TV.
    static func input(_ text: String) -> String {
        control(["Cmd": Data(text.utf8).base64EncodedString(), "DataOfCmd": "base64", "TypeOfRemote": "SendInputString"])
    }

    static let inputEnd = control(["TypeOfRemote": "SendInputEnd"])

    private static func control(_ params: [String: String]) -> String {
        let payload: [String: Any] = ["method": "ms.remote.control", "params": params]
        // A dictionary of strings always serializes.
        let data = try! JSONSerialization.data(withJSONObject: payload, options: .sortedKeys)
        return String(decoding: data, as: UTF8.self)
    }
}
