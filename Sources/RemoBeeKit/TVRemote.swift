import Foundation

/// Controls one Samsung TV over the local network.
public actor TVRemote {
    /// Network settings that only tests normally change.
    public struct Options: Sendable {
        public var securePort: Int = 8002
        public var restPort: Int = 8001
        public var wakePort: UInt16 = 9
        /// How long to wait for an ordinary answer.
        public var timeout: Duration = .seconds(4)
        /// How long to wait for the user to choose Allow on the TV.
        public var approvalTimeout: Duration = .seconds(30)
        /// Name shown on the TV's permission prompt.
        public var clientName = "RemoBee"

        public init() {}
    }

    public let host: IPv4
    private let mac: MACAddress?
    private let tokens: any TokenStore
    private let options: Options
    private let session: URLSession
    private var socket: URLSessionWebSocketTask?
    private var connecting: Task<URLSessionWebSocketTask, any Error>?

    public init(host: IPv4, mac: MACAddress? = nil, tokens: any TokenStore = KeychainTokenStore(), options: Options = .init()) {
        self.host = host
        self.mac = mac
        self.tokens = tokens
        self.options = options
        session = URLSession(
            configuration: .ephemeral,
            delegate: TrustDelegate(host: host.description),
            delegateQueue: nil
        )
    }

    deinit {
        session.invalidateAndCancel()
    }

    // MARK: - Actions

    public func press(_ key: TVKey) async throws {
        try await send(Command.click(key))
    }

    /// Types into the text field that has focus on the TV. Without one the TV ignores it.
    public func type(_ text: String) async throws {
        try await send(Command.input(text))
        try await send(Command.inputEnd)
    }

    private func send(_ text: String) async throws {
        let command = URLSessionWebSocketTask.Message.string(text)
        let connection = try await connection()
        do {
            try await connection.send(command)
        } catch {
            // The TV drops idle connections, so one fresh attempt is normal.
            drop(connection)
            do {
                try await self.connection().send(command)
            } catch let error as TVError {
                throw error
            } catch {
                disconnect()
                throw TVError.unreachable
            }
        }
    }

    /// Wakes the TV, whether it is in standby or has left the network.
    public func powerOn() async throws {
        let info = try? await deviceInfo()
        if let info, !info.isStandby { return }
        if let mac {
            try WakeOnLAN(port: options.wakePort)
                .wake(mac, destinations: [host.description, host.subnetBroadcast, "255.255.255.255"])
        } else if info == nil {
            throw TVError.invalidMAC("")
        }
        if info != nil { try await press(.power) }
    }

    /// The power key toggles, so it is sent only to a TV that is on.
    public func powerOff() async throws {
        if try await deviceInfo().isStandby { return }
        try await press(.power)
        disconnect()
    }

    public func launch(_ app: TVApp) async throws {
        for identifier in app.identifiers {
            let status = try await rest("applications/\(identifier)", method: "POST").status
            if (200..<300).contains(status) { return }
        }
        throw TVError.appNotFound(app)
    }

    /// Whether the TV has the app. Only asks, nothing starts.
    public func isInstalled(_ app: TVApp) async throws -> Bool {
        for identifier in app.identifiers {
            let status = try await rest("applications/\(identifier)").status
            if (200..<300).contains(status) { return true }
        }
        return false
    }

    public func deviceInfo() async throws -> DeviceInfo {
        let response = try await rest("")
        guard response.status == 200 else { throw TVError.unexpectedResponse }
        return try DeviceInfo(data: response.data)
    }

    public func disconnect() {
        socket?.cancel(with: .normalClosure, reason: nil)
        socket = nil
    }

    // MARK: - Connection

    private func connection() async throws -> URLSessionWebSocketTask {
        if let socket { return socket }
        // Key presses that arrive during the handshake share it.
        if let connecting { return try await connecting.value }
        let task = Task { try await self.open() }
        connecting = task
        defer { connecting = nil }
        return try await task.value
    }

    private func drop(_ connection: URLSessionWebSocketTask) {
        connection.cancel()
        if socket === connection { socket = nil }
    }

    private func open() async throws -> URLSessionWebSocketTask {
        // Asking first tells an unreachable TV apart from one waiting for the user's approval.
        _ = try await deviceInfo()

        let stored = tokens.token(for: host.description)
        let task = session.webSocketTask(with: channelURL(token: stored))
        task.resume()

        let limit = stored == nil ? options.approvalTimeout : options.timeout
        let watchdog = Task {
            try await Task.sleep(for: limit)
            task.cancel()
        }
        defer { watchdog.cancel() }
        let started = ContinuousClock.now

        do {
            while true {
                switch ChannelEvent(try await task.receive()) {
                case .connected(let token):
                    if let token { tokens.setToken(token, for: host.description) }
                    socket = task
                    listen(on: task)
                    return task
                case .unauthorized:
                    tokens.setToken(nil, for: host.description)
                    task.cancel()
                    throw TVError.rejected
                case .timedOut:
                    task.cancel()
                    throw TVError.approvalTimedOut
                case .other:
                    continue
                }
            }
        } catch let error as TVError {
            throw error
        } catch {
            task.cancel()
            throw ContinuousClock.now - started >= limit ? TVError.approvalTimedOut : TVError.unreachable
        }
    }

    /// Reading is what notices that the TV closed the connection.
    private func listen(on task: URLSessionWebSocketTask) {
        Task { [weak self] in
            while (try? await task.receive()) != nil {}
            await self?.drop(task)
        }
    }

    // MARK: - Requests

    private func channelURL(token: String?) -> URL {
        var components = URLComponents()
        components.scheme = "wss"
        components.host = host.description
        components.port = options.securePort
        components.path = "/api/v2/channels/samsung.remote.control"
        components.queryItems = [URLQueryItem(name: "name", value: Data(options.clientName.utf8).base64EncodedString())]
        if let token { components.queryItems?.append(URLQueryItem(name: "token", value: token)) }
        // Every part is validated or constant.
        return components.url!
    }

    private func rest(_ route: String, method: String = "GET") async throws(TVError) -> (status: Int, data: Data) {
        var request = URLRequest(url: URL(string: "http://\(host):\(options.restPort)/api/v2/\(route)")!)
        request.httpMethod = method
        request.timeoutInterval = Double(options.timeout.components.seconds)
        do {
            let (data, response) = try await session.data(for: request)
            return ((response as? HTTPURLResponse)?.statusCode ?? 0, data)
        } catch {
            throw .unreachable
        }
    }
}
