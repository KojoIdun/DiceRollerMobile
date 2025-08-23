import SwiftUI

struct ContentView: View {
    @StateObject private var router = AppRouter()
    @StateObject private var api = ApiClient.shared
    @StateObject private var playerStore = PlayerStore()
    @StateObject private var ws = WSClient()

    var body: some View {
        NavigationStack(path: $router.path) {
            StartView()
                .environmentObject(router)
                .environmentObject(api)
                .environmentObject(playerStore)
                .environmentObject(ws)
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .join(let code, let role):
                        JoinFormView(role: role, code: code)
                            .environmentObject(router)
                            .environmentObject(api)
                            .environmentObject(playerStore)
                            .environmentObject(ws)

                    case .joined(let code, let role, let playerId):
                        JoinedView(role: role, code: code, playerId: playerId)
                            .environmentObject(router)
                            .environmentObject(playerStore)

                    case .lobby(let code, let role, let me, let displayName):
                        LobbyWaitView(role: role,
                                      code: code,
                                      playerId: me,
                                      displayName: displayName)
                            .environmentObject(router)
                            .environmentObject(api)
                            .environmentObject(ws)

                    case .game(let code, let role, let me):
                        GameView(me: me, role: role, code: code, ws: ws)
                            .environmentObject(router)
                            .environmentObject(api)

                    case .winner(let code, let role, let results):
                        WinnerView(code: code, role: role, results: results)
                            .environmentObject(router)
                    }
                }
        }
    }
}

#Preview { ContentView() }
