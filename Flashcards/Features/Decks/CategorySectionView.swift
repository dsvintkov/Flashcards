//
//  CategorySectionView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import SwiftUI

struct CategorySectionView: View {
    var category: Category
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(category.name)
                .font(.title3.bold())
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(category.decks, id: \.id) { deck in
                        DeckPreviewView(deck: deck)
                            .frame(width: 180)
                    }
                }
            }
            
        }
    }
}

#Preview {
    let category = Category(name: "Math", decks: [
        Deck(title: "Algebra"),
        Deck(title: "Geometry"),
        Deck(title: "Statistics"),
        Deck(title: "Probability"),
    ])
    
    CategorySectionView(category: category)
}
