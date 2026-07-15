//
//  DeckStatsView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 09.07.2026.
//

import SwiftUI

struct DeckStatsView: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let horizontalSpacing: CGFloat = 12
        static let spacingBetweenTextAndImage: CGFloat = 2
    }
    
    
    // MARK: - Properties
    let cardsCount: Int
    
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: Constants.horizontalSpacing) {
            Spacer()
            
            HStack(spacing: Constants.spacingBetweenTextAndImage) {
                Text("\(cardsCount)")
                Image(systemName: "rectangle.stack")
            }
            .foregroundStyle(.green)
            
            Image(systemName: "graduationcap")
                .foregroundStyle(.blue)
            
            Image(systemName: "checkmark.circle")
                .foregroundStyle(.orange)
            
            Spacer()
        }
    }
}

#Preview {
    let deck = PreviewSampleData.shared.deck
    
    DeckStatsView(cardsCount: deck.cards.count)
}
