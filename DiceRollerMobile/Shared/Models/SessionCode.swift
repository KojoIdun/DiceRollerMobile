//
//  SessionCode.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//

import SwiftUI
import Combine
import Foundation

struct SessionCode: Codable, Hashable {
    let value: String

    init(value: String) { self.value = value }

    /// Build from free text; uppercase + filter + trim
    init(text: String) {
        let allowed = CharacterSet(charactersIn: "ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        let s = text.uppercased().unicodeScalars
            .filter { allowed.contains($0) }
            .map { String($0) }
            .joined()
        self.value = String(s.prefix(5))
    }

    /// Convenience for callers that expect `rawValue`
    var rawValue: String { value }

    var isValid: Bool { value.count == 5 }

    /// Returns a normalized code if valid; otherwise nil.
    var normalizedValid: SessionCode? { isValid ? self : nil }
}
