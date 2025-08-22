//
//  PrimaryButton.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//


import SwiftUI
import Combine
import Foundation


struct PrimaryButton: View {
    let title: String
    let enabled: Bool
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView().tint(.white)
                }
                Text(title)
                    .bold()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundColor(.white)
        .background(enabled ? Color.accentColor : Color.gray.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .disabled(!enabled || isLoading)
    }
}
