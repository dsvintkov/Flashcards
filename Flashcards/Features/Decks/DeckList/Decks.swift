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
    
    @State private var categoryAction: CategoryAction?

    @State private var isPresentingDeckEditor = false
    @State private var presentedDeck: Deck?
    @State private var deckAction: DeckAction?
    
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    newDeckAction
                    
                    if !favoriteDecks.isEmpty {
                        CategorySectionView(
                            title: "Favorite",
                            decks: favoriteDecks,
                            onEditDeck: editDeck,
                            onDeleteDeck: confirmDeckDeletion
                        )
                        .transition(
                            .opacity.combined(with: .blurReplace)
                        )
                    }
                    
                    ForEach(categories) { category in
                        CategorySectionView(
                            title: category.name,
                            decks: category.decks.sorted {
                                $0.updatedAt > $1.updatedAt
                            },
                            onEditDeck: editDeck,
                            onDeleteDeck: confirmDeckDeletion,
                            onRename: {
                                categoryAction = .rename(category)
                            },
                            onDelete: {
                                categoryAction = .delete(category)
                            }
                        )
                    }
                }
                .animation(
                    DeckAnimation.removal,
                    value: favoriteDecks.map(\.id)
                )
                .enclosingScrollTopEdgePinned()
            }
            .scrollClipDisabled()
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
            .deckActions(action: $deckAction)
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

    private func editDeck(_ deck: Deck) {
        deckAction = .edit(deck)
    }

    private func confirmDeckDeletion(_ deck: Deck) {
        deckAction = .delete(deck)
    }
    
}





#Preview {
    Decks()
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
