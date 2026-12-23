import Foundation

/// The TV signs its own certificate. It is accepted for the TV's address and nowhere else.
final class TrustDelegate: NSObject, URLSessionDelegate {
    private let host: String

    init(host: String) {
        self.host = host
    }

    static func accepts(challengeHost: String, method: String, tvHost: String) -> Bool {
        method == NSURLAuthenticationMethodServerTrust && challengeHost == tvHost
    }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge
    ) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        let space = challenge.protectionSpace
        guard Self.accepts(challengeHost: space.host, method: space.authenticationMethod, tvHost: host),
            let trust = space.serverTrust
        else { return (.performDefaultHandling, nil) }
        return (.useCredential, URLCredential(trust: trust))
    }
}
