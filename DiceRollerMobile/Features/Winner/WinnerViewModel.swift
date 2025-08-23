import Foundation
import Combine

/// View-model for the Winner screen.
/// Aligns with server payloads defined in `WSMessage.swift` (WSScoreLine, StartGame, GameOver, etc.)
final class WinnerViewModel: ObservableObject {

    /// Raw scores as sent by the server at GameOver.
    @Published var scores: [WSScoreLine]

    init(initialScores: [WSScoreLine] = []) {
        self.scores = initialScores.sorted { $0.total > $1.total }
    }

    /// Convenience: tuples for simple lists (id, name, total), already ranked DESC.
    var rankedTuples: [(UUID, String, Int)] {
        scores
            .sorted { $0.total > $1.total }
            .map { ($0.playerId, $0.name, $0.total) }
    }

    /// Call this from your WS handler when a message arrives.
    func applyInbound(_ msg: WSInbound) {
        switch msg {
        case .gameOver(let lines):
            // Server already provides name + total in WSScoreLine
            self.scores = lines.sorted { $0.total > $1.total }
        default:
            break
        }
    }

    // Optional helper if you prefer setting directly from decoded data.
    func setScores(_ lines: [WSScoreLine]) {
        self.scores = lines.sorted { $0.total > $1.total }
    }
}
