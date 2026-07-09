//
//  DeckHeaderView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 09.07.2026.
//

import SwiftUI
import SwiftData

struct DeckHeaderView: View {
    let deck: Deck
    
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(deck.image ?? AppAssets.Images.fallbackDeckCover)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(height: 300)
                .padding(.bottom, 8)
            
            Group {
                Text(deck.title)
                    .font(.title)
                
                Text("\(deck.cards.count) words")
                    .foregroundStyle(.gray)
            }
            .bold()
            .padding(.horizontal, 8)
        }
    }
}

#Preview {
    DeckHeaderView(deck: PreviewSampleData.shared.deck)
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
