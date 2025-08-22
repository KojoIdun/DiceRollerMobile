//
//  Route.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//


import SwiftUI
import Combine
import Foundation


enum Route: Hashable {
    case join(role: JoinRole, code: SessionCode)
}
