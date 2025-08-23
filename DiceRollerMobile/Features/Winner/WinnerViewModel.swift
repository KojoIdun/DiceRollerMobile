import Foundation
import Combine

/// Holds the final scoreboard pushed by the server.
final class WinnerViewModel: ObservableObject {
    @Published var scores: [WSInbound.ScoreLine] = []

    private var bag = Set<AnyCancellable>()

    init() {
        NotificationCenter.default.publisher(for: .wsInbound)
            .compactMap { $0.object as? Data }
            .compactMap(WSInbound.decode)
            .sink { [weak self] msg in
                guard case let .gameOver(scores) = msg else { return }
                self?.scores = scores
            }
            .store(in: &bag)
    }
}
