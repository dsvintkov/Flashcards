//
//  CategorySectionView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import SwiftUI
import SwiftData

struct CategorySectionView: View {
    let title: String
    let decks: [Deck]
    var canAddDeck = true
    
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.title3.bold())
                
                Spacer()
                
                if canAddDeck {
                    Button() {
                        
                    } label: {
                        Label("New Deck", systemImage: "plus")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .foregroundStyle(.tint)
                            .background(.tint.opacity(0.12), in: Capsule())
                    }
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(decks) { deck in
                        NavigationLink {
                            DeckView(deck: deck)
                        } label: {
                            DeckPreviewView(deck: deck)
                                .frame(width: 180)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            
        }
    }
}





#Preview {
    let category = PreviewSampleData.shared.categories.first!
    
    NavigationStack {
        CategorySectionView(title: category.name, decks: category.decks)
            .modelContainer(PreviewSampleData.shared.modelContainer)
    }
}
