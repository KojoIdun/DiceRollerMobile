import Foundation
import Combine

/// Stores the last-used player name for convenience across app launches.
final class PlayerStore: ObservableObject {
    @Published var lastUsedName: String?

    private let key = "lastUsedName"

    init() {
        self.lastUsedName = UserDefaults.standard.string(forKey: key)
    }

    func set(name: String) {
        self.lastUsedName = name
        UserDefaults.standard.set(name, forKey: key)
    }
}
