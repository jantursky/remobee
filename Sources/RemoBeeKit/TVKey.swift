/// Remote control keys, named as the TV expects them.
public enum TVKey: String, CaseIterable, Sendable {
    case power = "KEY_POWER"
    case volumeUp = "KEY_VOLUP"
    case volumeDown = "KEY_VOLDOWN"
    case mute = "KEY_MUTE"
    case channelUp = "KEY_CHUP"
    case channelDown = "KEY_CHDOWN"
    case play = "KEY_PLAY"
    case pause = "KEY_PAUSE"
    case rewind = "KEY_REWIND"
    case fastForward = "KEY_FF"
    case digit0 = "KEY_0"
    case digit1 = "KEY_1"
    case digit2 = "KEY_2"
    case digit3 = "KEY_3"
    case digit4 = "KEY_4"
    case digit5 = "KEY_5"
    case digit6 = "KEY_6"
    case digit7 = "KEY_7"
    case digit8 = "KEY_8"
    case digit9 = "KEY_9"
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
    case primeVideo = "Prime Video"
    case disneyPlus = "Disney+"
    case spotify = "Spotify"
    case appleTV = "Apple TV"

    /// Application ids differ between model years, so they are tried in order.
    var identifiers: [String] {
        switch self {
        case .netflix: ["3201907018807", "11101200001"]
        case .youTube: ["111299001912"]
        case .primeVideo: ["3201910019365", "3201512006785"]
        case .disneyPlus: ["3201901017640", "3202009021709", "3202204027038"]
        case .spotify: ["3201606009684"]
        case .appleTV: ["3201807016597"]
        }
    }
}
