//
//  Item.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
