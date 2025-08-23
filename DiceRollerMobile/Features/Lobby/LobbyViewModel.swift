import Foundation
import Combine

/// Optional VM for Lobby (used if you bind the list to a VM instead of local state).
/// Keeps an array of (id, name) tuples and applies WS updates.
final class LobbyViewModel: ObservableObject {
    @Published var players: [(UUID, String)] = []
    @Published var rounds: Int = 3

    private var bag = Set<AnyCancellable>()

    init() {
        NotificationCenter.default.publisher(for: .wsInbound)
            .compactMap { $0.object as? Data }
            .compactMap(WSInbound.decode)
            .sink { [weak self] msg in
                self?.apply(msg)
            }
            .store(in: &bag)
    }

    func apply(_ msg: WSInbound) {
        switch msg {
        case let .playerJoined(id, name):
            if !players.contains(where: { $0.0 == id }) {
                players.append((id, name))  // append tuple to array (not assign)
            }
        case let .lobbySettings(r):
            rounds = r
        default:
            break
        }
    }
}
