import Foundation

/// Everything that can go wrong while talking to the TV, with a message fit for a user.
public enum TVError: Error, Equatable, LocalizedError {
    case invalidAddress(String)
    case invalidMAC(String)
    case unreachable
    case rejected
    case approvalTimedOut
    case appNotFound(TVApp)
    case unexpectedResponse

    public var errorDescription: String? {
        switch self {
        case .invalidAddress(let address):
            "\"\(address)\" is not a valid IP address. Check the settings."
        case .invalidMAC(let mac):
            mac.isEmpty
                ? "Power on needs the TV's MAC address. Add it in the settings."
                : "\"\(mac)\" is not a valid MAC address. Use the form AA:BB:CC:DD:EE:FF."
        case .unreachable:
            "The TV is off or unreachable. Check that it is on, on the same network, and that the IP address is right."
        case .rejected:
            "The TV refused the connection. On the TV open Settings › Connection › External Device Manager › "
                + "Device Connect Manager, remove RemoBee from the denied list and try again."
        case .approvalTimedOut:
            "The TV did not confirm the connection. Choose Allow in the prompt on the TV screen and try again."
        case .appNotFound(let app):
            "\(app.rawValue) could not be started. Check that it is installed on the TV."
        case .unexpectedResponse:
            "The TV sent an answer RemoBee does not understand."
        }
    }
}
