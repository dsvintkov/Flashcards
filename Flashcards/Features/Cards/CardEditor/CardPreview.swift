//
//  CardPreview.swift
//  Flashcards
//
//  Created by Denis Svintkov on 15.07.2026.
//

import SwiftUI

struct CardPreview: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let verticalPadding: CGFloat = 32
        static let horizontalPadding: CGFloat = 32
    }
    
    
    // MARK: - Properties
    let content: FlashcardContent
    
    
    // MARK: - Body
    var body: some View {
        FlashcardView(content: content)
            .padding(.horizontal, Constants.horizontalPadding)
            .padding(.bottom, Constants.verticalPadding)
            .navigationTitle("Card Preview")
            .navigationBarTitleDisplayMode(.inline)
    }
    
}





#Preview {
    let flashcard = FlashcardContent(card: PreviewSampleData.shared.cards.first!)
    
    NavigationStack {
        CardPreview(content: flashcard)
    }
}
