//
//  Decks.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import SwiftUI
import SwiftData

struct Decks: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.name) private var categories: [Category]
    
    @Query(
        filter: #Predicate<Deck> { $0.isFavorite },
        sort: \Deck.updatedAt,
        order: .reverse
    )
    private var favoriteDecks: [Deck]
    
    @State private var categoryAction: CategoryAction?

    @State private var isPresentingDeckEditor = false
    @State private var presentedDeck: Deck?
    
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    if !favoriteDecks.isEmpty {
                        CategorySectionView(
                            title: "Favorite",
                            decks: favoriteDecks
                        )
                    }
                    
                    newDeckAction
                    
                    ForEach(categories) { category in
                        CategorySectionView(
                            title: category.name,
                            decks: category.decks.sorted {
                                $0.updatedAt > $1.updatedAt
                            },
                            onRename: {
                                categoryAction = .rename(category)
                            },
                            onDelete: {
                                categoryAction = .delete(category)
                            }
                        )
                    }
                }
                .enclosingScrollTopEdgePinned()
            }
            .padding(.horizontal)
            .navigationDestination(item: $presentedDeck) { deck in
                DeckView(deck: deck)
            }
            .sheet(isPresented: $isPresentingDeckEditor) {
                NavigationStack {
                    DeckEditor { deck in
                        openCreatedDeck(deck)
                    }
                }
                .interactiveDismissDisabled()
            }
            .categoryActions(
                action: $categoryAction,
                categories: categories
            )
        }
    }


    // MARK: - UI Elements

    private var newDeckAction: some View {
        Button {
            isPresentingDeckEditor = true
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "plus")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.tint)
                    .frame(width: 40, height: 40)
                    .background(.tint.opacity(0.12), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("New Deck")
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text("Create a deck and choose a category")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .contentShape(Rectangle())
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.primary.opacity(0.06))
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the deck editor")
    }


    // MARK: - Navigation

    private func openCreatedDeck(_ deck: Deck) {
        var transaction = Transaction()
        transaction.disablesAnimations = true

        withTransaction(transaction) {
            presentedDeck = deck
        }
    }
    
}





#Preview {
    Decks()
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
