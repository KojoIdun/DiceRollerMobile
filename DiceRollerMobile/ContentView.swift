import SwiftUI
import Combine
import Foundation


struct ContentView: View {
    @StateObject private var router = AppRouter()
    @StateObject private var api = ApiClient.shared
    @StateObject private var playerStore = PlayerStore()

    var body: some View {
        NavigationStack(path: $router.path) {
            StartView()
                .environmentObject(router)
                .environmentObject(api)
                .environmentObject(playerStore)
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .join(let role, let code):
                        JoinFormView(role: role, code: code)
                            .environmentObject(router)
                            .environmentObject(api)
                            .environmentObject(playerStore)
                    }
                }
        }
    }
}

#Preview {
    ContentView()
}
