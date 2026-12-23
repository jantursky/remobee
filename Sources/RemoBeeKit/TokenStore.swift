import Foundation
import Security

/// Keeps the token the TV hands out after the user allows the connection.
public protocol TokenStore: Sendable {
    func token(for host: String) -> String?
    /// Passing `nil` removes the stored token.
    func setToken(_ token: String?, for host: String)
}

/// Stores tokens as generic passwords in the login keychain.
public struct KeychainTokenStore: TokenStore {
    private let service: String

    public init(service: String = "com.apptiary.remobee") {
        self.service = service
    }

    private func query(_ host: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: host,
        ]
    }

    public func token(for host: String) -> String? {
        var request = query(host)
        request[kSecReturnData as String] = true
        var result: CFTypeRef?
        guard SecItemCopyMatching(request as CFDictionary, &result) == errSecSuccess, let data = result as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    public func setToken(_ token: String?, for host: String) {
        SecItemDelete(query(host) as CFDictionary)
        guard let token else { return }
        var item = query(host)
        item[kSecValueData as String] = Data(token.utf8)
        SecItemAdd(item as CFDictionary, nil)
    }
}
