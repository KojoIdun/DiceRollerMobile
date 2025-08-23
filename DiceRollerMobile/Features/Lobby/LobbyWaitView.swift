import SwiftUI
import Combine

/// Lobby screen on iPhone (host or player).
/// - Connects to WS when shown
/// - Reacts to StartGame by navigating to .game
struct LobbyWaitView: View {
    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var ws: WSClient
    @EnvironmentObject var api: ApiClient

    let role: JoinRole
    let code: SessionCode
    let playerId: UUID
    let displayName: String

    @State private var rounds: Int = 3
    @State private var players: [String] = []

    var body: some View {
        VStack(spacing: 16) {
            Text("Lobby: \(code.rawValue)").font(.title2).bold()

            if role == .host {
                HStack {
                    Text("Rounds: \(rounds)")
                    Spacer()
                    Button("Start Game") {
                        Task { try? await api.postStartGame(code: code) }
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                Text("Waiting for host to start the game…").foregroundStyle(.secondary)
            }

            Divider().padding(.vertical, 8)

            VStack(alignment: .leading, spacing: 8) {
                Text("Players").font(.headline)
                ForEach(players, id: \.self) { name in
                    HStack {
                        Circle().fill(Color.green).frame(width: 10, height: 10)
                        Text(name)
                    }
                }
            }

            Spacer()
        }
        .padding()
        .onAppear {
            // Connect WS and say Hello. Use the same baseURL the REST client is using.
            ws.connect(baseURL: api.baseURL,
                       code: code.rawValue,
                       playerId: playerId,
                       displayName: displayName,
                       role: role.rawValue)
        }
        .onReceive(NotificationCenter.default.publisher(for: .wsInbound)) { note in
            guard let data = note.object as? Data,
                  let msg = WSInbound.decode(data) else { return }

            switch msg {
            case let .playerJoined(_, name):
                if !players.contains(name) { players.append(name) }
            case let .lobbySettings(r):
                rounds = r
            case .startGame:
                router.path.append(.game(code: code, role: role))
            default:
                break
            }
        }
    }
}
