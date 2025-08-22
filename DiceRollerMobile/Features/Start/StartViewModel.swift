import SwiftUI
import Combine
import Foundation

@MainActor
final class StartViewModel: ObservableObject {
    @Published var codeText: String = ""
    @Published var hostExists: Bool? = nil
    @Published var isCheckingHost: Bool = false
    @Published var errorMessage: String? = nil

    var isCodeValid: Bool {
        SessionCode(text: codeText).isValid
    }

    func onAppear() {
        hostExists = nil
        errorMessage = nil
    }

    func handleJoinAsHost(api: ApiClient, router: AppRouter) async {
        guard let code = SessionCode(text: codeText).normalizedValid else {
            errorMessage = AppStrings.invalidCode
            return
        }
        errorMessage = nil
        hostExists = nil
        isCheckingHost = true
        defer { isCheckingHost = false }

        do {
            let status = try await api.fetchHostStatus(code: code)
            hostExists = status.hasHost
            if status.hasHost {
                // show banner; do not navigate
                return
            } else {
                router.goToJoin(role: .host, code: code)
            }
        } catch {
            errorMessage = "Network error: \(error.localizedDescription)"
        }
    }

    func handleJoinAsPlayer(router: AppRouter) {
        guard let code = SessionCode(text: codeText).normalizedValid else { return }
        router.goToJoin(role: .player, code: code)
    }
}
