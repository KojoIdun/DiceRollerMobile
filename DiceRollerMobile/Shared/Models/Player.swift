//
//  Player.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//


import SwiftUI
import Combine
import Foundation


struct Player: Identifiable, Codable, Hashable {
    var id: UUID = .init()
    var displayName: String
}
