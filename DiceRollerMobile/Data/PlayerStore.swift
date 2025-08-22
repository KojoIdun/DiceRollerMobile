//
//  PlayerStore.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//


import SwiftUI
import Combine
import Foundation


final class PlayerStore: ObservableObject {
    private let key = "lastPlayerName"

    @Published var lastPlayerName: String? {
        didSet { UserDefaults.standard.set(lastPlayerName, forKey: key) }
    }

    init() {
        lastPlayerName = UserDefaults.standard.string(forKey: key)
    }
}
