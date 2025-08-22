import SwiftUI
import Combine
import Foundation

struct HostStatusResponse: Codable, Hashable {
    let hasHost: Bool
}

struct JoinHostRequest: Codable, Hashable {
    let code: String
    let playerName: String
}

struct JoinHostResponse: Codable, Hashable {
    let accepted: Bool
    let reason: String?
    let playerId: UUID?
}

// Similarly for player join
struct JoinPlayerRequest: Codable, Hashable {
    let code: String
    let playerName: String
}

struct JoinPlayerResponse: Codable, Hashable {
    let accepted: Bool
    let reason: String?
    let playerId: UUID?
}
