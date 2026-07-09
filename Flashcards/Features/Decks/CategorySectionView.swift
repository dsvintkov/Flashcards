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
    var category: Category?
    var canAddDeck = true

    @State private var isPresentingDeckEditor = false
    
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.title3.bold())
                
                Spacer()
                
                if canAddDeck, category != nil {
                    Button {
                        isPresentingDeckEditor = true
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
        .sheet(isPresented: $isPresentingDeckEditor) {
            if let category {
                NavigationStack {
                    DeckEditor(category: category)
                }
                .interactiveDismissDisabled()
            }
        }
    }
}





#Preview {
    let category = PreviewSampleData.shared.categories.first!
    
    NavigationStack {
        CategorySectionView(
            title: category.name,
            decks: category.decks,
            category: category
        )
            .modelContainer(PreviewSampleData.shared.modelContainer)
    }
}
