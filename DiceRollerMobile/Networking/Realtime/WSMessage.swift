import Foundation

// MARK: - Inbound messages from TV (server)
enum WSInbound: Equatable {
    case playerJoined(id: UUID, name: String)
    case lobbySettings(rounds: Int)
    case startGame
    case yourTurn(playerId: UUID, round: Int, turn: Int)
    case rollResult(playerId: UUID, value: Int, round: Int, turn: Int)
    case gameOver(scores: [ScoreLine])
    case unknown(String)

    struct ScoreLine: Decodable, Equatable {
        let playerId: UUID
        let name: String
        let total: Int
    }

    static func decode(_ data: Data) -> WSInbound? {
        guard
            let obj = try? JSONSerialization.jsonObject(with: data, options: []),
            let dict = obj as? [String: Any],
            let type = (dict["type"] as? String) ?? (dict["event"] as? String)
        else { return nil }

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601

        switch type {
        case "PlayerJoined":
            struct Payload: Decodable { let playerId: UUID; let name: String }
            if let payload = try? dec.decode(Envelope<Payload>.self, from: data).payload {
                return .playerJoined(id: payload.playerId, name: payload.name)
            }
        case "LobbySettings":
            struct Payload: Decodable { let rounds: Int }
            if let payload = try? dec.decode(Envelope<Payload>.self, from: data).payload {
                return .lobbySettings(rounds: payload.rounds)
            }
        case "StartGame":
            return .startGame
        case "YourTurn":
            struct Payload: Decodable { let playerId: UUID; let round: Int; let turn: Int }
            if let payload = try? dec.decode(Envelope<Payload>.self, from: data).payload {
                return .yourTurn(playerId: payload.playerId, round: payload.round, turn: payload.turn)
            }
        case "RollResult":
            struct Payload: Decodable { let playerId: UUID; let value: Int; let round: Int; let turn: Int }
            if let payload = try? dec.decode(Envelope<Payload>.self, from: data).payload {
                return .rollResult(playerId: payload.playerId, value: payload.value, round: payload.round, turn: payload.turn)
            }
        case "GameOver":
            struct Payload: Decodable { let scores: [ScoreLine] }
            if let payload = try? dec.decode(Envelope<Payload>.self, from: data).payload {
                return .gameOver(scores: payload.scores)
            }
        default:
            return .unknown(type)
        }
        return nil
    }
}

// MARK: - Outbound messages to TV (server)
enum WSOutbound: Encodable {
    case hello(code: String, playerId: UUID, name: String, role: String)
    case requestStartGame(code: String)
    case rollStart(playerId: UUID, round: Int, turn: Int)

    func encode() -> Data? {
        let enc = JSONEncoder()
        struct AnyPayload: Encodable {
            let type: String
            let payload: Encodable?
            func encode(to encoder: Encoder) throws {
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encode(type, forKey: .type)
                if let payload = payload {
                    try payload.encode(to: c.superEncoder(forKey: .payload))
                }
            }
            enum CodingKeys: String, CodingKey { case type, payload }
        }

        switch self {
        case let .hello(code, playerId, name, role):
            struct Payload: Encodable { let code: String; let playerId: UUID; let name: String; let role: String }
            return try? enc.encode(AnyPayload(type: "Hello", payload: Payload(code: code, playerId: playerId, name: name, role: role)))
        case let .requestStartGame(code):
            struct Payload: Encodable { let code: String }
            return try? enc.encode(AnyPayload(type: "RequestStartGame", payload: Payload(code: code)))
        case let .rollStart(playerId, round, turn):
            struct Payload: Encodable { let playerId: UUID; let round: Int; let turn: Int }
            return try? enc.encode(AnyPayload(type: "RollStart", payload: Payload(playerId: playerId, round: round, turn: turn)))
        }
    }
}

// NOTE: We intentionally DO NOT declare Notification.Name.wsInbound here
// to avoid "Invalid redeclaration of 'wsInbound'". Keep using the existing one elsewhere.

private struct Envelope<T: Decodable>: Decodable {
    let type: String
    let payload: T?
}
