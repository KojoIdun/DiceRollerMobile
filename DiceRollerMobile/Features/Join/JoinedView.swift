import SwiftUI

struct JoinedView: View {
    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var playerStore: PlayerStore

    let role: JoinRole
    let code: SessionCode
    let playerId: UUID

    var body: some View {
        VStack(spacing: 16) {
            Text("Joined \(code.rawValue)")
                .font(.title2).bold()
            Text(role == .host ? "You are the host" : "Waiting room")
                .foregroundStyle(.secondary)
            ProgressView().padding(.top, 8)
        }
        .padding()
        .onAppear {
            let trimmed = playerStore.lastUsedName?.trimmingCharacters(in: .whitespacesAndNewlines)
            let display = (trimmed?.isEmpty == false) ? trimmed! : "Player"

            router.path.append(.lobby(code: code,
                                      role: role,
                                      me: playerId,
                                      displayName: display))
        }
    }
}
