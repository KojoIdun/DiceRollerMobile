//
//  JoinFormViewModel.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//


import SwiftUI
import Combine
import Foundation


@MainActor
final class JoinFormViewModel: ObservableObject {
    @Published var nameText: String = ""
    @Published var isSubmitting: Bool = false
    @Published var errorMessage: String? = nil

    var isGoEnabled: Bool {
        NameValidator.isValid(nameText)
    }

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

        // For now, just save the name. Networking to join will be added next step.
        playerStore.lastPlayerName = nameText.trimmingCharacters(in: .whitespacesAndNewlines)

        // TODO: When ready, call api.joinHost / api.joinPlayer
        // Navigate to lobby (will implement later)
        // router.path.append(Route.lobby(...))
    }
}
