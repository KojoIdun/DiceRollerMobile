import Foundation
import Combine

final class WSClient: ObservableObject {
    private var task: URLSessionWebSocketTask?
    private var session = URLSession(configuration: .default)
    private var isConnected = false

    private var lastCode: String?
    private var lastHello: WSOutbound?

    deinit { task?.cancel(with: .goingAway, reason: nil) }

    func connect(baseURL: URL, code: String, playerId: UUID, displayName: String, role: String) {
        var comps = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)!
        comps.scheme = (comps.scheme == "https") ? "wss" : "ws"
        comps.path = "/ws/session/\(code)"
        guard let url = comps.url else { return }

        lastCode = code
        lastHello = .hello(code: code, playerId: playerId, name: displayName, role: role)

        task?.cancel()
        task = session.webSocketTask(with: url)
        task?.resume()
        isConnected = true

        print("WS connecting →", url.absoluteString) // debug

        if let data = lastHello?.encode() {
            task?.send(.data(data)) { _ in }
        }

        receiveLoop()
    }

    func send(_ out: WSOutbound) {
        guard let data = out.encode() else { return }
        task?.send(.data(data)) { _ in }
    }

    private func receiveLoop() {
        task?.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure:
                self.isConnected = false
            case .success(let message):
                let data: Data?
                switch message {
                case .data(let d): data = d
                case .string(let s): data = s.data(using: .utf8)
                @unknown default: data = nil
                }
                if let data {
                    NotificationCenter.default.post(name: .wsInbound, object: data)
                }
            }
            if self.isConnected { self.receiveLoop() }
        }
    }
}
