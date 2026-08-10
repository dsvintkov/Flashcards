//
//  MultipleChoicePromptCard.swift
//  Flashcards
//
//  Created by Codex on 10.08.2026.
//

import SwiftUI

struct MultipleChoicePromptCard: View {

    // MARK: - Private Constants
    private enum Constants {
        static let minimumHeight: CGFloat = 230
        static let cornerRadius: CGFloat = 22
    }


    // MARK: - Properties
    let text: String


    // MARK: - Body
    var body: some View {
        Text(text)
            .font(.largeTitle.bold())
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Constants.minimumHeight)
            .padding(.horizontal, 24)
            .background(
                Color(.systemBackground),
                in: RoundedRectangle(cornerRadius: Constants.cornerRadius)
            )
            .overlay {
                RoundedRectangle(cornerRadius: Constants.cornerRadius)
                    .strokeBorder(
                        Color.secondary.opacity(0.2),
                        lineWidth: 1
                    )
            }
            .shadow(
                color: .black.opacity(0.06),
                radius: 12,
                y: 5
            )
    }
    
}





#Preview {
    MultipleChoicePromptCard(text: "Resilient")
        .padding()
}
