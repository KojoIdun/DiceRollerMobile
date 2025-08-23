import SwiftUI
import Combine
import Foundation

final class AppRouter: ObservableObject {
    @Published var path = NavigationPath()

    func resetToStart() {
        path.removeLast(path.count)
    }

    /// Push the join form using **code-first** route.
    func goToJoin(role: JoinRole, code: SessionCode) {
        path.append(Route.join(code: code, role: role))
    }
}
