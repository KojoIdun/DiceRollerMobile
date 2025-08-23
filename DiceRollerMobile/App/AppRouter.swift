import SwiftUI
import Combine
import Foundation

/// App-wide router using a **typed** path so `Route.winner / .game / .lobby`
/// are resolved correctly by the compiler.
final class AppRouter: ObservableObject {
    /// Typed navigation path (fixes “Type 'Decodable' has no member 'winner'”).
    @Published var path: [Route] = []

    // MARK: - Convenience

    func resetToStart() {
        path.removeAll()
    }

    func goToJoin(role: JoinRole, code: SessionCode) {
        path.append(.join(role: role, code: code))
    }

    // Optional helpers you can use elsewhere if desired
    func goToJoined(role: JoinRole, code: SessionCode, playerId: UUID) {
        path.append(.joined(role: role, code: code, playerId: playerId))
    }

    func goToLobby(code: SessionCode, role: JoinRole, playerId: UUID, displayName: String) {
        path.append(.lobby(code: code, role: role, playerId: playerId, displayName: displayName))
    }

    func goToGame(code: SessionCode, role: JoinRole) {
        path.append(.game(code: code, role: role))
    }

    func goToWinner(code: SessionCode, role: JoinRole) {
        path.append(.winner(code: code, role: role))
    }
}
