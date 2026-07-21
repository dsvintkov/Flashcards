//
//  PracticeModeSettingsView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 20.07.2026.
//

import SwiftUI

struct PracticeModeSettingsRow: View {
    let title: String
    let systemImage: String
    let isEnabled: Bool
    let summary: String
    
    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .foregroundStyle(.primary)
                
                Text(isEnabled ? summary : "Disabled")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: systemImage)
        }
    }
}





#Preview {
    PracticeModeSettingsRow(title: "Recall",
                            systemImage: "brain",
                            isEnabled: true,
                            summary: "23 cards"
    )
}
