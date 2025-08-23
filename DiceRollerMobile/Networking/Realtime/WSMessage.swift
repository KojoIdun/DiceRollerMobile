import Foundation

// MARK: - Inbound messages from TV (server)

/// Player brief matching server shape.
public struct WSPlayerBrief: Decodable, Equatable, Hashable {
    public let playerId: UUID
    public let displayName: String
}

/// Score line for GameOver (kept flexible if server later adds fields).
public struct WSScoreLine: Decodable, Equatable, Hashable {
    public let playerId: UUID
    public let name: String
    public let total: Int
}

enum WSInbound: Equatable {
    case helloAck(playerId: UUID)

    /// A single player joined; server may also send the full roster.
    case playerJoined(playerId: UUID, displayName: String, players: [WSPlayerBrief])

    /// Lobby settings changed (we currently only use rounds).
    case lobbySettings(rounds: Int)

    /// Game is starting; includes first player and roster.
    case startGame(firstPlayerId: UUID, round: Int, turnNumber: Int, rounds: Int, players: [WSPlayerBrief])

    /// Turn update.
    case yourTurn(playerId: UUID, round: Int, turnNumber: Int)

    /// A roll was resolved.
    case rollResult(playerId: UUID, value: Int, round: Int, turnNumber: Int)

    /// Final scoreboard.
    case gameOver(scores: [WSScoreLine])

    case unknown(String)

    // MARK: Decoding

    static func decode(_ data: Data) -> WSInbound? {
        // Try to read the "type" (or "event") first
        guard
            let any = try? JSONSerialization.jsonObject(with: data, options: []),
            let dict = any as? [String: Any],
            let type = (dict["type"] as? String) ?? (dict["event"] as? String)
        else { return nil }

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601

        switch type {

        case "HelloAck":
            struct Top: Decodable { let type: String; let playerId: UUID }
            if let t = try? dec.decode(Top.self, from: data) {
                return .helloAck(playerId: t.playerId)
            }

        case "PlayerJoined":
            struct Top: Decodable {
                let type: String
                let playerId: UUID
                let displayName: String
                let players: [WSPlayerBrief]?
            }
            if let t = try? dec.decode(Top.self, from: data) {
                return .playerJoined(
                    playerId: t.playerId,
                    displayName: t.displayName,
                    players: t.players ?? []
                )
            }

        case "LobbySettings":
            struct Top: Decodable { let type: String; let rounds: Int }
            if let t = try? dec.decode(Top.self, from: data) {
                return .lobbySettings(rounds: t.rounds)
            }

        case "StartGame":
            struct Top: Decodable {
                let type: String
                let firstPlayerId: UUID
                let round: Int
                let turnNumber: Int
                let rounds: Int
                let players: [WSPlayerBrief]
            }
            if let t = try? dec.decode(Top.self, from: data) {
                return .startGame(
                    firstPlayerId: t.firstPlayerId,
                    round: t.round,
                    turnNumber: t.turnNumber,
                    rounds: t.rounds,
                    players: t.players
                )
            }

        case "YourTurn":
            struct Top: Decodable { let type: String; let playerId: UUID; let round: Int; let turnNumber: Int }
            if let t = try? dec.decode(Top.self, from: data) {
                return .yourTurn(playerId: t.playerId, round: t.round, turnNumber: t.turnNumber)
            }

        case "RollResult":
            struct Top: Decodable { let type: String; let playerId: UUID; let value: Int; let round: Int; let turnNumber: Int }
            if let t = try? dec.decode(Top.self, from: data) {
                return .rollResult(playerId: t.playerId, value: t.value, round: t.round, turnNumber: t.turnNumber)
            }

        case "GameOver":
            struct Top: Decodable { let type: String; let scores: [WSScoreLine] }
            if let t = try? dec.decode(Top.self, from: data) {
                return .gameOver(scores: t.scores)
            }

        default:
            return .unknown(type)
        }

        return nil
    }
}

// MARK: - Outbound messages to TV (server)
// IMPORTANT: Server expects top-level fields (no nested `payload`).
enum WSOutbound {
    case hello(code: String, playerId: UUID, name: String, role: String)
    case requestStartGame(code: String)
    case rollStart(playerId: UUID, round: Int, turn: Int)

    func encode() -> Data? {
        switch self {
        case let .hello(code, playerId, name, role):
            struct HelloTop: Encodable {
                let type: String = "Hello"
                let playerId: UUID
                let name: String
                let role: String
                let code: String
            }
            return try? JSONEncoder().encode(HelloTop(playerId: playerId, name: name, role: role, code: code))

        case let .requestStartGame(code):
            struct StartTop: Encodable { let type: String = "RequestStartGame"; let code: String }
            return try? JSONEncoder().encode(StartTop(code: code))

        case let .rollStart(playerId, round, turn):
            struct RollTop: Encodable { let type: String = "RollStart"; let playerId: UUID; let round: Int; let turn: Int }
            return try? JSONEncoder().encode(RollTop(playerId: playerId, round: round, turn: turn))
        }
    }
}
