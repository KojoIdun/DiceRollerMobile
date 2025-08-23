import SwiftUI

struct WinnerView: View {
    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var ws: WSClient
    @StateObject var vm = WinnerViewModel()

    var body: some View {
        VStack(spacing: 12) {
            Text("Winner").font(.title).bold()
            if let top = vm.scores.sorted(by: { $0.2 > $1.2 }).first {
                Text(top.1).font(.largeTitle).bold()
            }
            List(vm.scores.sorted(by: { $0.2 > $1.2 }), id: \.0) { row in
                Text("\(row.1) — \(row.2)")
            }
            HStack {
                Button("Exit") {
                    ws.send(.exit)
                    router.path = []
                }
                .buttonStyle(.bordered)

                Button("Play Again") {
                    ws.send(.playAgain)
                    // go back to lobby wait
                    router.path.removeAll(where: { _ in true })
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }
}
