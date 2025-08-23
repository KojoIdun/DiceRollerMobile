import Foundation
import Combine
import SwiftUI

@MainActor
final class JoinFormViewModel: ObservableObject {
    @Published var nameText: String = ""
    @Published var isSubmitting: Bool = false
    @Published var errorMessage: String? = nil

    var isGoEnabled: Bool { NameValidator.isValid(nameText) }

    func prefill(from store: PlayerStore) {
        if let last = store.lastPlayerName, !last.isEmpty {
            nameText = last
        }
    }

    func submit(role: JoinRole,
                code: SessionCode,
                api: ApiClient,
                playerStore: PlayerStore,
                router: AppRouter) async {
        guard isGoEnabled else { return }
        errorMessage = nil
        isSubmitting = true
        defer { isSubmitting = false }

        let trimmed = nameText.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            switch role {
            case .host:
                let res = try await api.joinHost(code: code, playerName: trimmed)
                if res.accepted, let id = res.playerId {
                    playerStore.lastPlayerName = trimmed
                    router.path.append(Route.joined(role: .host, code: code, playerId: id))
                } else {
                    errorMessage = res.reason ?? "Join as host failed."
                }
            case .player:
                let res = try await api.joinPlayer(code: code, playerName: trimmed)
                if res.accepted, let id = res.playerId {
                    playerStore.lastPlayerName = trimmed
                    router.path.append(Route.joined(role: .player, code: code, playerId: id))
                } else {
                    errorMessage = res.reason ?? "Join as player failed."
                }
            }
        } catch {
            errorMessage = "Network error: \(error.localizedDescription)"
        }
    }
}
