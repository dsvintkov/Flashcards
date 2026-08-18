//
//  DeckHeaderView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 09.07.2026.
//

import SwiftUI
import SwiftData

struct DeckHeaderView: View {
    
    // MARK: - Properties
    let deck: Deck
    @Binding var sortOption: CardSortOption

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
                VStack(alignment: .leading, spacing: 4) {
                    Text(deck.title)
                        .font(.title.bold())

                    HStack(spacing: 6) {
                        Text("\(deck.cards.count) cards")

                        Text("•")
                            .accessibilityHidden(true)

                        sortMenu
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                AddCardButton {
                    onAddCard()
                }
            }
            .padding(.horizontal, 8)
        }
    }


    // MARK: - Sorting
    private var sortMenu: some View {
        Menu {
            Picker("Sort Cards", selection: $sortOption) {
                ForEach(CardSortOption.allCases) { option in
                    Text(option.title)
                        .tag(option)
                }
            }
        } label: {
            HStack(spacing: 3) {
                Image(systemName: "arrow.up.arrow.down")

                Text(sortOption.title)

                Image(systemName: "chevron.down")
                    .font(.caption2.bold())
            }
        }
    }
    
}





#Preview {
    DeckHeaderView(
        deck: PreviewSampleData.shared.deck,
        sortOption: .constant(.progress)
    ) {}
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
