import Foundation
import Combine

@MainActor
final class ApiClient: ObservableObject {
    static let shared = ApiClient()

    // ⚠️ Set this to your TV's LAN IP before testing:
    // Example: "http://192.168.1.97:8080"
    @Published var baseURL: URL = URL(string: "http://127.0.0.1:8080")!

    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 8
        config.timeoutIntervalForResource = 8
        self.session = URLSession(configuration: config)
    }

    // --- Existing host-status check ---
    func fetchHostStatus(code: SessionCode) async throws -> HostStatusResponse {
        var comps = URLComponents(url: baseURL.appendingPathComponent(Endpoints.hostStatus), resolvingAgainstBaseURL: false)!
        comps.queryItems = [URLQueryItem(name: "code", value: code.value)]
        let url = comps.url!

        var req = URLRequest(url: url)
        req.httpMethod = "GET"

        let (data, resp) = try await session.data(for: req)
        guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(HostStatusResponse.self, from: data)
    }

    // --- NEW: Claim host slot ---
    func joinHost(code: SessionCode, playerName: String) async throws -> JoinHostResponse {
        var comps = URLComponents(url: baseURL.appendingPathComponent(Endpoints.joinHost), resolvingAgainstBaseURL: false)!
        comps.queryItems = [
            URLQueryItem(name: "code", value: code.value),
            URLQueryItem(name: "playerName", value: playerName)
        ]
        var req = URLRequest(url: comps.url!)
        req.httpMethod = "POST"

        let (data, resp) = try await session.data(for: req)
        guard let http = resp as? HTTPURLResponse, (200..<500).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(JoinHostResponse.self, from: data)
    }

    // --- NEW: Join as player ---
    func joinPlayer(code: SessionCode, playerName: String) async throws -> JoinPlayerResponse {
        var comps = URLComponents(url: baseURL.appendingPathComponent(Endpoints.joinPlayer), resolvingAgainstBaseURL: false)!
        comps.queryItems = [
            URLQueryItem(name: "code", value: code.value),
            URLQueryItem(name: "playerName", value: playerName)
        ]
        var req = URLRequest(url: comps.url!)
        req.httpMethod = "POST"

        let (data, resp) = try await session.data(for: req)
        guard let http = resp as? HTTPURLResponse, (200..<500).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(JoinPlayerResponse.self, from: data)
    }
    
    func putLobbySettings(rounds: Int, code: SessionCode) async throws {
        var comps = URLComponents(url: baseURL.appendingPathComponent(Endpoints.lobbySettings), resolvingAgainstBaseURL: false)!
        comps.queryItems = [URLQueryItem(name: "code", value: code.value),
                            URLQueryItem(name: "rounds", value: String(rounds))]
        var req = URLRequest(url: comps.url!)
        req.httpMethod = "PUT"
        _ = try await session.data(for: req)
    }

    func postStartGame(code: SessionCode) async throws {
        var comps = URLComponents(url: baseURL.appendingPathComponent(Endpoints.startGame), resolvingAgainstBaseURL: false)!
        comps.queryItems = [URLQueryItem(name: "code", value: code.value)]
        var req = URLRequest(url: comps.url!)
        req.httpMethod = "POST"
        _ = try await session.data(for: req)
    }
}
