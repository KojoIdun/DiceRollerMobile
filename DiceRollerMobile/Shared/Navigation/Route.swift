import Foundation

/// All navigation targets. Must be Hashable for NavigationStack.
enum Route: Hashable {
    case join(role: JoinRole, code: SessionCode)
    case joined(role: JoinRole, code: SessionCode, playerId: UUID)

    // Added for the game flow:
    case lobby(code: SessionCode, role: JoinRole, playerId: UUID, displayName: String)
    case game(code: SessionCode, role: JoinRole)
    case winner(code: SessionCode, role: JoinRole)
}
