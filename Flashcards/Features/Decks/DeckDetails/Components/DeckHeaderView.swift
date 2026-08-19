//
//  DeckHeaderView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 09.07.2026.
//

import SwiftUI
import SwiftData

struct DeckHeaderView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let coverImageHeight: CGFloat = 300
    }
    
    
    // MARK: - Properties
    let deck: Deck
    let readyCardCount: Int
    @Binding var sortOption: CardSortOption

    var onAddCard: () -> Void
    var onPractice: () -> Void


    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            deckCover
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

                HStack(spacing: 10) {
                    AddCardButton {
                        onAddCard()
                    }

                    DeckPracticeButton(
                        readyCardCount: readyCardCount,
                        action: onPractice
                    )
                }
            }
            .padding(.horizontal, 8)
        }
    }


    // MARK: - Cover
    private var deckCover: some View {
        GeometryReader { proxy in
            StoredImage(
                imageData: deck.imageData,
                fallback: Image(AppAssets.Images.fallbackDeckCover)
            )
            .frame(
                width: proxy.size.width,
                height: proxy.size.height
            )
        }
        .frame(height: Constants.coverImageHeight)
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
        readyCardCount: 8,
        sortOption: .constant(.progress)
    ) {
    } onPractice: {
    }
    .modelContainer(PreviewSampleData.shared.modelContainer)
}
