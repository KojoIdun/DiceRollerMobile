import SwiftUI
import Combine
import Foundation

final class AppRouter: ObservableObject {
    @Published var path = NavigationPath()

    func resetToStart() {
        path.removeLast(path.count)
    }

    func goToJoin(role: JoinRole, code: SessionCode) {
        path.append(Route.join(role: role, code: code))
    }
}
