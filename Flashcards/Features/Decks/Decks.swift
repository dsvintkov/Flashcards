//
//  Decks.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import SwiftUI
import SwiftData

struct Decks: View {
    @Query(sort: \Category.name) private var categories: [Category]
    
    @Query(
        filter: #Predicate<Deck> { $0.isFavorite },
        sort: \Deck.updatedAt,
        order: .reverse
    )
    private var favoriteDecks: [Deck]
    
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    if !favoriteDecks.isEmpty {
                        CategorySectionView(
                            title: "Favorite",
                            decks: favoriteDecks,
                            canAddDeck: false
                        )
                    }
                    
                    ForEach(categories) { category in
                        CategorySectionView(
                            title: category.name,
                            decks: category.decks.sorted {
                                $0.updatedAt > $1.updatedAt
                            },
                            category: category
                        )
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}





#Preview {
    Decks()
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
