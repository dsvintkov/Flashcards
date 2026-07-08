//
//  CategorySectionView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import SwiftUI
import SwiftData

struct CategorySectionView: View {
    var category: Category
    
    
    // MARK: - Body
    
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
    CategorySectionView(category: PreviewSampleData.shared.categories.first!)
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
