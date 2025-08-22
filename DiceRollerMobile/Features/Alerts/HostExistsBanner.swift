//
//  HostExistsBanner.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/22/25.
//

import SwiftUI
import Combine
import Foundation

struct HostExistsBanner: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .imageScale(.medium)
            Text(AppStrings.hostAlreadyExists)
                .font(.footnote)
                .bold()
        }
        .foregroundColor(.white)
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.red.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
