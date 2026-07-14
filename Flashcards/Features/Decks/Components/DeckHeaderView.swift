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
    
    var onAddCard: () -> Void


    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StoredImage(
                imageData: deck.imageData,
                fallback: Image(AppAssets.Images.fallbackDeckCover)
            )
            .scaledToFit()
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            .padding(.bottom, 8)
            
            HStack {
                VStack(alignment: .leading) {
                    Text(deck.title)
                        .font(.title)
                    
                    Text("\(deck.cards.count) words")
                        .foregroundStyle(.gray)
                }
                .bold()
                
                Spacer()
                
                AddCardButton {
                    onAddCard()
                }
            }
            .padding(.horizontal, 8)
        }
    }
}





#Preview {
    DeckHeaderView(deck: PreviewSampleData.shared.deck){}
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
