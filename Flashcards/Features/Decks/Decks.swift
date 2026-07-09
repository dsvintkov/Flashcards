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
    
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    ForEach(categories) { category in
                        CategorySectionView(category: category)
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
