/// Remote control keys, named as the TV expects them.
public enum TVKey: String, CaseIterable, Sendable {
    case power = "KEY_POWER"
    case volumeUp = "KEY_VOLUP"
    case volumeDown = "KEY_VOLDOWN"
    case mute = "KEY_MUTE"
    case up = "KEY_UP"
    case down = "KEY_DOWN"
    case left = "KEY_LEFT"
    case right = "KEY_RIGHT"
    case ok = "KEY_ENTER"
    case back = "KEY_RETURN"
    case home = "KEY_HOME"
    case source = "KEY_SOURCE"
}

/// Apps the library can start.
public enum TVApp: String, CaseIterable, Sendable {
    case netflix = "Netflix"
    case youTube = "YouTube"

    /// Application ids differ between model years, so they are tried in order.
    var identifiers: [String] {
        switch self {
        case .netflix: ["3201907018807", "11101200001"]
        case .youTube: ["111299001912"]
        }
    }
}
