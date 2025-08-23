//
//  GameViewModel.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/23/25.
//


import Foundation
import Combine

@MainActor
final class GameViewModel: ObservableObject {
    @Published var isMyTurn: Bool = false
    @Published var countdown: Int = 0
    @Published var isRolling: Bool = false
    @Published var rolledValue: Int? = nil

    private let timer = CountdownTimer()
    private let shaker = ShakeDetector()
    private var bag = Set<AnyCancellable>()

    let me: UUID
    let role: JoinRole
    let code: SessionCode
    let ws: WSClient

    init(me: UUID, role: JoinRole, code: SessionCode, ws: WSClient) {
        self.me = me; self.role = role; self.code = code; self.ws = ws
        NotificationCenter.default.publisher(for: .wsInbound)
            .sink { [weak self] note in
                guard let self, let data = note.object as? Data, let msg = WSInbound.decode(data) else { return }
                switch msg {
                case .yourTurn(let pid, _, _):
                    let mine = (pid == self.me)
                    self.isMyTurn = mine
                    if mine {
                        self.rolledValue = nil
                        self.isRolling = true
                        self.countdown = 15
                        self.timer.onTick = { [weak self] v in self?.countdown = v }
                        self.timer.onDone = { [weak self] in self?.isRolling = false }
                        self.timer.start(seconds: 15)
                        self.shaker.onShake = { [weak self] in
                            guard let self else { return }
                            self.ws.send(.rollStart(playerId: self.me))
                        }
                        self.shaker.start()
                    } else {
                        self.isMyTurn = false
                        self.isRolling = false
                        self.shaker.stop()
                        self.timer.cancel()
                    }
                case .rollResult(let pid, let value, _, _):
                    if pid == self.me { self.rolledValue = value }
                    self.isRolling = false
                    self.shaker.stop()
                    self.timer.cancel()
                case .gameOver:
                    // UI will navigate from upper level when received
                    break
                default: break
                }
            }.store(in: &bag)
    }
}
