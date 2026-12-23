import Foundation
import Network
import Security
import os

@testable import RemoBeeKit

/// A TV on localhost: the REST endpoint over TCP and the control channel over TLS WebSocket.
final class FakeTV: Sendable {
    enum Greeting: Sendable {
        case allow(token: String)
        case deny
        case timeOut
        case silence
    }

    struct State {
        var greeting = Greeting.allow(token: "12345678")
        var powerState = "on"
        var appStatus: [String: Int] = [:]
        var commands: [String] = []
        var requests: [String] = []
        var sockets: [NWConnection] = []
        var paths = 0
    }

    let state = OSAllocatedUnfairLock(initialState: State())
    private let rest: NWListener
    private let control: NWListener
    private let queue = DispatchQueue(label: "fake-tv")

    var commands: [String] { state.withLock { $0.commands } }
    var requests: [String] { state.withLock { $0.requests } }
    var connections: Int { state.withLock { $0.paths } }

    var options: TVRemote.Options {
        var options = TVRemote.Options()
        options.restPort = Int(rest.port!.rawValue)
        options.securePort = Int(control.port!.rawValue)
        options.timeout = .seconds(2)
        options.approvalTimeout = .seconds(2)
        return options
    }

    init() async throws {
        rest = try NWListener(using: .tcp, on: .any)

        let tls = NWProtocolTLS.Options()
        sec_protocol_options_set_local_identity(tls.securityProtocolOptions, sec_identity_create(try Self.identity())!)
        let parameters = NWParameters(tls: tls)
        parameters.defaultProtocolStack.applicationProtocols.insert(NWProtocolWebSocket.Options(), at: 0)
        control = try NWListener(using: parameters, on: .any)

        rest.newConnectionHandler = { [weak self] in self?.serveREST($0) }
        control.newConnectionHandler = { [weak self] in self?.serveChannel($0) }
        try await start(rest)
        try await start(control)
    }

    deinit {
        rest.cancel()
        control.cancel()
        state.withLock { $0.sockets.forEach { $0.cancel() } }
    }

    /// Closes every control connection, as a TV does with idle clients.
    func dropConnections() {
        state.withLock {
            $0.sockets.forEach { $0.cancel() }
            $0.sockets = []
        }
    }

    private func start(_ listener: NWListener) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            listener.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    listener.stateUpdateHandler = nil
                    continuation.resume()
                case .failed(let error):
                    listener.stateUpdateHandler = nil
                    continuation.resume(throwing: error)
                default: break
                }
            }
            listener.start(queue: queue)
        }
    }

    private func serveREST(_ connection: NWConnection) {
        connection.start(queue: queue)
        connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [weak self] data, _, _, _ in
            guard let self, let data, let line = String(decoding: data, as: UTF8.self).split(separator: "\r\n").first else { return }
            let parts = line.split(separator: " ").map(String.init)
            let (method, path) = (parts[0], parts[1])
            let (status, body) = state.withLock { state -> (Int, String) in
                state.requests.append("\(method) \(path)")
                if path == "/api/v2/" {
                    return (
                        200,
                        #"{"device":{"name":"Fake TV","modelName":"QE65Q7FAAU","wifiMac":"aa:bb:cc:dd:ee:ff","PowerState":"\#(state.powerState)"}}"#
                    )
                }
                return (state.appStatus[String(path.split(separator: "/").last!)] ?? 200, "{}")
            }
            let response =
                "HTTP/1.1 \(status) X\r\nContent-Type: application/json\r\nContent-Length: \(body.utf8.count)\r\nConnection: close\r\n\r\n\(body)"
            connection.send(content: Data(response.utf8), completion: .contentProcessed { _ in connection.cancel() })
        }
    }

    private func serveChannel(_ connection: NWConnection) {
        connection.stateUpdateHandler = { [weak self] state in
            guard let self, case .ready = state else { return }
            let greeting = self.state.withLock {
                $0.paths += 1
                $0.sockets.append(connection)
                return $0.greeting
            }
            switch greeting {
            case .allow(let token):
                send(#"{"event":"ed.edenTV.update"}"#, on: connection)
                send(#"{"event":"ms.channel.connect","data":{"token":"\#(token)"}}"#, on: connection)
            case .deny: send(#"{"event":"ms.channel.unauthorized"}"#, on: connection)
            case .timeOut: send(#"{"event":"ms.channel.timeOut"}"#, on: connection)
            case .silence: break
            }
            receive(on: connection)
        }
        connection.start(queue: queue)
    }

    private func receive(on connection: NWConnection) {
        connection.receiveMessage { [weak self] data, _, _, error in
            guard let self, error == nil, let data, !data.isEmpty else { return }
            state.withLock { $0.commands.append(String(decoding: data, as: UTF8.self)) }
            receive(on: connection)
        }
    }

    private func send(_ text: String, on connection: NWConnection) {
        let metadata = NWProtocolWebSocket.Metadata(opcode: .text)
        let context = NWConnection.ContentContext(identifier: "text", metadata: [metadata])
        connection.send(content: Data(text.utf8), contentContext: context, isComplete: true, completion: .idempotent)
    }

    /// A throwaway self-signed certificate, made once per test run so no key is committed.
    private static let certificate = Result<Data, any Error> {
        let directory = FileManager.default.temporaryDirectory.appending(path: "remobee-fake-tv-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        func openssl(_ arguments: [String]) throws {
            let process = Process()
            process.executableURL = URL(filePath: "/usr/bin/openssl")
            process.arguments = arguments
            process.currentDirectoryURL = directory
            process.standardError = Pipe()
            try process.run()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else { throw CocoaError(.executableLoad) }
        }
        try openssl([
            "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-keyout", "key.pem", "-out", "cert.pem", "-days", "1",
            "-subj", "/CN=FakeTV",
        ])
        try openssl(["pkcs12", "-export", "-inkey", "key.pem", "-in", "cert.pem", "-out", "tv.p12", "-passout", "pass:test"])
        return try Data(contentsOf: directory.appending(path: "tv.p12"))
    }

    private static func identity() throws -> SecIdentity {
        var options: [String: Any] = [kSecImportExportPassphrase as String: "test"]
        if #available(macOS 15, *) { options[kSecImportToMemoryOnly as String] = true }
        var items: CFArray?
        let status = SecPKCS12Import(try certificate.get() as CFData, options as CFDictionary, &items)
        guard status == errSecSuccess, let entry = (items as? [[String: Any]])?.first else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
        return entry[kSecImportItemIdentity as String] as! SecIdentity
    }
}

final class MemoryTokenStore: TokenStore {
    private let tokens = OSAllocatedUnfairLock<[String: String]>(initialState: [:])

    func token(for host: String) -> String? {
        tokens.withLock { $0[host] }
    }

    func setToken(_ token: String?, for host: String) {
        tokens.withLock { $0[host] = token }
    }
}
