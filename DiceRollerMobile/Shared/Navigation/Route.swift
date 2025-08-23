import Foundation

/// App-wide navigation routes (code-first ordering).
enum Route {
    case join(code: SessionCode, role: JoinRole)
    case joined(code: SessionCode, role: JoinRole, playerId: UUID)
    case lobby(code: SessionCode, role: JoinRole, me: UUID, displayName: String)
    case game(code: SessionCode, role: JoinRole, me: UUID)
    case winner(code: SessionCode, role: JoinRole, results: [(UUID, String, Int)])
}

// MARK: - Equatable
extension Route: Equatable {
    static func == (lhs: Route, rhs: Route) -> Bool {
        switch (lhs, rhs) {
        case let (.join(c1, r1), .join(c2, r2)):
            return c1 == c2 && r1 == r2
        case let (.joined(c1, r1, id1), .joined(c2, r2, id2)):
            return c1 == c2 && r1 == r2 && id1 == id2
        case let (.lobby(c1, r1, me1, name1), .lobby(c2, r2, me2, name2)):
            return c1 == c2 && r1 == r2 && me1 == me2 && name1 == name2
        case let (.game(c1, r1, me1), .game(c2, r2, me2)):
            return c1 == c2 && r1 == r2 && me1 == me2
        case let (.winner(c1, r1, a1), .winner(c2, r2, a2)):
            return c1 == c2 && r1 == r2 && a1.elementsEqual(a2, by: { $0.0 == $1.0 && $0.1 == $1.1 && $0.2 == $1.2 })
        default:
            return false
        }
    }
}

// MARK: - Hashable
extension Route: Hashable {
    func hash(into hasher: inout Hasher) {
        switch self {
        case let .join(code, role):
            hasher.combine(0); hasher.combine(code); hasher.combine(role.rawValue)
        case let .joined(code, role, playerId):
            hasher.combine(1); hasher.combine(code); hasher.combine(role.rawValue); hasher.combine(playerId)
        case let .lobby(code, role, me, displayName):
            hasher.combine(2); hasher.combine(code); hasher.combine(role.rawValue); hasher.combine(me); hasher.combine(displayName)
        case let .game(code, role, me):
            hasher.combine(3); hasher.combine(code); hasher.combine(role.rawValue); hasher.combine(me)
        case let .winner(code, role, results):
            hasher.combine(4); hasher.combine(code); hasher.combine(role.rawValue)
            for (id, name, total) in results {
                hasher.combine(id); hasher.combine(name); hasher.combine(total)
            }
        }
    }
}

