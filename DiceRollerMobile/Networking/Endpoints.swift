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
    static let hostStatus = "/host/status"   // GET ?code=ABCDE -> { hasHost: Bool }
    static let joinHost   = "/joinHost"      // POST { code, playerName } -> { ... }
    static let joinPlayer = "/joinPlayer"    // POST { code, playerName } -> { ... }
}
