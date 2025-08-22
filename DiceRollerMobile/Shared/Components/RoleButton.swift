//
//  RoleButton.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//


import SwiftUI
import Combine
import Foundation


struct RoleButton: View {
    let title: String
    let enabled: Bool
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        PrimaryButton(title: title, enabled: enabled, isLoading: isLoading, action: action)
    }
}
