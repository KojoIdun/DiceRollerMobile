import SwiftUI

/// Merged ContentView:
/// - Keeps your existing Start → Join → Joined flow.
/// - Adds a shared WS client to the environment (for realtime updates).
/// - Adds navigation destinations for Lobby, Game, and Winner screens.
/// - Captures `myPlayerId` from the `.joined` route so we can pass it later if needed.
struct ContentView: View {
    @StateObject private var router = AppRouter()
    @StateObject private var api = ApiClient.shared
    @StateObject private var ws = WSClient()
    @StateObject private var playerStore = PlayerStore()

    // Remember the playerId you receive after joining
    @State private var myPlayerId: UUID?

    var body: some View {
        NavigationStack(path: $router.path) {
            StartView()
                .environmentObject(router)
                .environmentObject(api)
                .environmentObject(playerStore)
                .environmentObject(ws)
                .navigationDestination(for: Route.self) { route in
                    switch route {

                    case .join(let role, let code):
                        JoinFormView(role: role, code: code)
                            .environmentObject(router)
                            .environmentObject(api)
                            .environmentObject(playerStore)
                            .environmentObject(ws)

                    case .joined(let role, let code, let playerId):
                        // Show your existing "joined" confirmation view, and remember `playerId`
                        JoinedView(role: role, code: code, playerId: playerId)
                            .environmentObject(router)
                            .environmentObject(api)
                            .environmentObject(playerStore)
                            .environmentObject(ws)
                            .onAppear { myPlayerId = playerId }

                    // NEW: lobby waiting/settings screen (host sees controls, players see waiting)
                    case .lobby(let code, let role, let playerId, let displayName):
                        LobbyWaitView(role: role, code: code, playerId: playerId, displayName: displayName)
                            .environmentObject(router)
                            .environmentObject(api)
                            .environmentObject(ws)

                    // NEW: in-game screen (phone UI shows "It's your turn", 3D dice, countdown)
                    case .game(let code, let role):
                        // NOTE: If you have your real playerId available, pass it here instead of generating one.
                        GameView(me: myPlayerId ?? UUID(), role: role, code: code, ws: ws)
                            .environmentObject(router)
                            .environmentObject(ws)

                    // NEW: winner screen
                    case .winner(let code, let role):
                        WinnerView()
                            .environmentObject(router)
                            .environmentObject(ws)
                    }
                }
        }
    }
}

#Preview { ContentView() }
