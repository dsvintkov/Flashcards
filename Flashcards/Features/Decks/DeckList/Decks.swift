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
    @State private var deckToEdit: Deck?
    @State private var deckToDelete: Deck?
    @State private var deckActionErrorMessage: String?
    
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    if !favoriteDecks.isEmpty {
                        CategorySectionView(
                            title: "Favorite",
                            decks: favoriteDecks,
                            onEditDeck: editDeck,
                            onDeleteDeck: confirmDeckDeletion
                        )
                    }
                    
                    newDeckAction
                    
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
            .sheet(item: $deckToEdit) { deck in
                NavigationStack {
                    DeckEditor(deck: deck, showsCancelButton: true)
                }
            }
            .alert(
                "Delete Deck?",
                isPresented: isDeckDeletionPresented,
                presenting: deckToDelete
            ) { deck in
                Button("Cancel", role: .cancel) {}

                Button("Delete", role: .destructive) {
                    deleteDeck(deck)
                }
            } message: { deck in
                Text("The deck “\(deck.title)” and its \(deck.cards.count) cards will be permanently deleted.")
            }
            .alert(
                "Couldn’t Delete Deck",
                isPresented: isDeckActionErrorPresented
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(deckActionErrorMessage ?? "")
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

    private func editDeck(_ deck: Deck) {
        deckToEdit = deck
    }

    private func confirmDeckDeletion(_ deck: Deck) {
        deckToDelete = deck
    }

    private func deleteDeck(_ deck: Deck) {
        let affectedTags = deck.cards.flatMap(\.tags)

        for card in deck.cards {
            card.tags.removeAll()
        }

        Tag.deleteOrphans(among: affectedTags, from: modelContext)
        modelContext.delete(deck)

        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()

            Task { @MainActor in
                await Task.yield()
                deckActionErrorMessage = "Couldn’t delete the deck. Please try again."
            }
        }
    }

    private var isDeckDeletionPresented: Binding<Bool> {
        Binding(
            get: { deckToDelete != nil },
            set: { isPresented in
                if !isPresented {
                    deckToDelete = nil
                }
            }
        )
    }

    private var isDeckActionErrorPresented: Binding<Bool> {
        Binding(
            get: { deckActionErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    deckActionErrorMessage = nil
                }
            }
        )
    }
    
}





#Preview {
    Decks()
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
