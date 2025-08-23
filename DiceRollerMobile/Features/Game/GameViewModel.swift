import Foundation
import Combine

/// Game state for the iPhone view.
/// Listens to WS inbound messages and exposes simple UI flags/values.
final class GameViewModel: ObservableObject {
    // Identity/context
    let me: UUID
    let role: JoinRole
    let code: SessionCode
    private let ws: WSClient

    // UI state
    @Published var isMyTurn: Bool = false
    @Published var isRolling: Bool = false
    @Published var countdown: Int = 0
    @Published var rolledValue: Int? = nil

    // Turn info from server
    private var currentRound: Int = 0
    private var currentTurn: Int = 0

    private var bag = Set<AnyCancellable>()
    private var timer: Timer?

    init(me: UUID, role: JoinRole, code: SessionCode, ws: WSClient) {
        self.me = me
        self.role = role
        self.code = code
        self.ws = ws

        NotificationCenter.default.publisher(for: .wsInbound)
            .compactMap { $0.object as? Data }
            .compactMap(WSInbound.decode)
            .sink { [weak self] msg in
                self?.handle(msg)
            }
            .store(in: &bag)
    }

    deinit {
        timer?.invalidate()
    }

    // MARK: - Inbound handling

    private func handle(_ msg: WSInbound) {
        switch msg {
        case let .yourTurn(playerId, round, turn):
            currentRound = round
            currentTurn = turn
            rolledValue = nil
            isMyTurn = (playerId == me)

            if isMyTurn {
                // Begin "rolling" state and show a 15s countdown.
                startCountdown(seconds: 15)
            } else {
                stopCountdown()
                isRolling = false
            }

        case let .rollResult(playerId, value, _, _):
            if playerId == me {
                rolledValue = value
                isRolling = false
                isMyTurn = false
                stopCountdown()
            }

        case .gameOver:
            // Navigation to Winner is handled in GameView via onReceive.
            stopCountdown()

        default:
            break
        }
    }

    // MARK: - Outbound actions

    /// Call this when the user shakes the phone (only valid during their turn).
    func sendRollStart() {
        guard isMyTurn else { return }
        // Now includes required round & turn
        ws.send(.rollStart(playerId: me, round: currentRound, turn: currentTurn))
        // Keep spinning until we receive RollResult
        isRolling = true
    }

    // MARK: - Countdown

    private func startCountdown(seconds: Int) {
        timer?.invalidate()
        countdown = seconds
        isRolling = true

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] t in
            guard let self else { return }
            if self.countdown <= 0 {
                t.invalidate()
                // If player never shook, still keep waiting for server decision;
                // you might want to auto-send a roll here. For now do nothing.
            } else {
                self.countdown -= 1
            }
        }
    }

    private func stopCountdown() {
        timer?.invalidate()
        timer = nil
        countdown = 0
    }
}
