//
//  DeckHeaderView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 09.07.2026.
//

import SwiftUI
import SwiftData

struct DeckHeaderView: View {
    @Bindable var deck: Deck


    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack (alignment: .topTrailing){
                DeckCoverImage(imageData: deck.imageData)
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .frame(height: 300)

                FavoriteButton(isFavorite: $deck.isFavorite)
                    .padding(8)
            }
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
                    
                }
            }
            .padding(.horizontal, 8)
        }
    }
}





#Preview {
    DeckHeaderView(deck: PreviewSampleData.shared.deck)
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
