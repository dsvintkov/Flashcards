//
//  DecksView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import SwiftUI

struct DecksView: View {
    let categories: [Category]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ForEach(categories, id: \.id) { category in
                    CategorySectionView(category: category)
                }
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    let categories: [Category] = [
        Category(name: "Math", decks: [
            Deck(title: "Algebra"),
            Deck(title: "Geometry"),
        ]),
        Category(name: "History", decks: [
            Deck(title: "Ancient World"),
            Deck(title: "20th Century"),
            Deck(title: "21st Century"),
            Deck(title: "World Wars"),
            Deck(title: "19th Century"),
        ]),
    ]
    
    DecksView(categories: categories)
}
