import SwiftUI
import Foundation

/// Winner screen on iPhone.
/// No outbound `exit` WS is sent (that case isn't in WSOutbound).
/// Exit resets to Start. Play Again simply returns to the start for now.
struct WinnerView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var vm: WinnerViewModel

    init(code: SessionCode, role: JoinRole, results: [(UUID, String, Int)]) {
        let lines = results.map { WSScoreLine(playerId: $0.0, name: $0.1, total: $0.2) }
        _vm = StateObject(wrappedValue: WinnerViewModel(initialScores: lines))
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Results").font(.largeTitle).bold()

            if vm.scores.isEmpty {
                Text("Waiting for results…").foregroundStyle(.secondary)
            } else {
                List {
                    ForEach(vm.scores.indices, id: \.self) { i in
                        let line = vm.scores[i]
                        HStack {
                            Text("#\(i + 1)")
                                .font(.headline)
                                .frame(width: 36, alignment: .leading)
                            Text(line.name)
                                .font(i == 0 ? .title3.bold() : .body)
                            Spacer()
                            Text("\(line.total)")
                                .font(.headline)
                                .monospacedDigit()
                        }
                    }
                }
                .listStyle(.plain)
            }

            HStack(spacing: 16) {
                Button("Exit") {
                    // Back to start screen
                    router.resetToStart()
                }
                .buttonStyle(.bordered)

                Button("Play Again") {
                    // Minimal behavior: also reset to Start, user can re-join same/new code.
                    router.resetToStart()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.top, 8)
        }
        .padding()
    }
}
