//
//  JoinRole.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//


import SwiftUI
import Combine
import Foundation


enum JoinRole: String, Codable, Hashable {
    case host
    case player

    var title: String {
        switch self {
        case .host: return "Join as Host"
        case .player: return "Join as Player"
        }
    }
}
