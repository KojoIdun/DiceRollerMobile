//
//  ApiClient.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//


import SwiftUI
import Combine
import Foundation


@MainActor
final class ApiClient: ObservableObject {
    static let shared = ApiClient()

    // TODO: Set your TV host IP/port here (same LAN). Example: "http://192.168.0.50:8080"
    @Published var baseURL: URL = URL(string: "http://192.168.0.50:8080")!

    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 8
        config.timeoutIntervalForResource = 8
        self.session = URLSession(configuration: config)
    }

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

    // Stubs for next step:
    // func joinHost(...)
    // func joinPlayer(...)
}
