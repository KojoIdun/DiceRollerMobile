//
//  Endpoints.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//


import SwiftUI
import Combine
import Foundation


enum Endpoints {
    static let hostStatus = "/host/status"
    static let joinHost   = "/joinHost"
    static let joinPlayer = "/joinPlayer"

    static let lobbySettings = "/lobby/settings" // PUT ?code&rounds
    static let startGame     = "/game/start"     // POST ?code

    static func wsSession(_ code: String) -> String { "/ws/session/\(code)" }
}
