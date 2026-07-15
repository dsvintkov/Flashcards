//
//  TagChip.swift
//  Flashcards
//
//  Created by Denis Svintkov on 15.07.2026.
//

import SwiftUI

struct TagChip: View {
    let name: String
    let isSelected: Bool
    let action: () -> Void
    
    
    // MARK: - Body
    var body: some View {
        Button(action: action) {
            Text(name)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .foregroundStyle(isSelected ? Color.accentColor : .primary)
                .background(
                    isSelected ? Color.accentColor.opacity(0.14) : Color.secondary.opacity(0.12),
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
    }
}




#Preview {
    var isSelected = true
    
    TagChip(name: "tag", isSelected: isSelected) {}
}
