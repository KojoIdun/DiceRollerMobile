//
//  NameTextField.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//


import SwiftUI
import Combine
import Foundation


struct NameTextField: View {
    @Binding var text: String

    var body: some View {
        TextField(AppStrings.playerName, text: $text)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled(false)
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(NameValidator.isValid(text) ? Color.green : Color.secondary, lineWidth: 1)
            )
    }
}
