import Foundation
import Combine

@MainActor
final class WinnerViewModel: ObservableObject {
    @Published var scores: [(UUID,String,Int)] = []

    private var bag = Set<AnyCancellable>()

    init() {
        NotificationCenter.default.publisher(for: .wsInbound)
            .sink { [weak self] note in
                guard let data = note.object as? Data, let msg = WSInbound.decode(data) else { return }
                if case .gameOver(let s) = msg { self?.scores = s }
            }.store(in: &bag)
    }
}
