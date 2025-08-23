import SwiftUI

struct GameView: View {
    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var ws: WSClient
    @StateObject var vm: GameViewModel

    init(me: UUID, role: JoinRole, code: SessionCode, ws: WSClient) {
        _vm = StateObject(wrappedValue: GameViewModel(me: me, role: role, code: code, ws: ws))
    }

    var body: some View {
        VStack(spacing: 16) {
            if vm.isMyTurn {
                Text("IT’S YOUR TURN").font(.title2).bold()
                Text("Shake the Dice").foregroundStyle(.secondary)
                Text("Countdown: \(vm.countdown)s").monospacedDigit()
            } else {
                Text("Waiting for your turn…").foregroundStyle(.secondary)
            }
            DiceSceneView(isRolling: vm.isRolling, value: vm.rolledValue)
                .frame(height: 240)
            if let v = vm.rolledValue {
                Text("You rolled \(v)").font(.title3)
            }
            Spacer()
        }
        .padding()
        .onReceive(NotificationCenter.default.publisher(for: .wsInbound)) { note in
            guard let data = note.object as? Data, let msg = WSInbound.decode(data) else { return }
            if case .gameOver = msg {
                router.path.append(.winner(code: vm.code, role: vm.role))
            }
        }
    }
}
