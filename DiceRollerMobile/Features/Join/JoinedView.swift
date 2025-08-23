//
//  JoinedView.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/23/25.
//

import SwiftUI

struct JoinedView: View {
    let role: JoinRole
    let code: SessionCode
    let playerId: UUID

    var body: some View {
        VStack(spacing: 16) {
            Text(role == .host ? "Hosting…" : "Joined Game")
                .font(.title2).bold()

            Text("Code: \(code.value)")
                .foregroundStyle(.secondary)

            Text("Player ID: \(playerId.uuidString.prefix(8))…")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(24)
    }
}
