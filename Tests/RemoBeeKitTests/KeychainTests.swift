import Foundation
import Testing

@testable import RemoBeeKit

/// Uses the real login keychain, so it is skipped on CI.
@Test(.enabled(if: ProcessInfo.processInfo.environment["CI"] == nil))
func keychainKeepsAndForgetsAToken() {
    let store = KeychainTokenStore(service: "com.apptiary.remobee.tests-\(UUID().uuidString)")
    defer { store.setToken(nil, for: "host") }

    #expect(store.token(for: "host") == nil)
    store.setToken("one", for: "host")
    store.setToken("two", for: "host")
    #expect(store.token(for: "host") == "two")
    store.setToken(nil, for: "host")
    #expect(store.token(for: "host") == nil)
}
