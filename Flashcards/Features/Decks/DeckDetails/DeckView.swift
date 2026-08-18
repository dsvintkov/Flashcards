//
//  DeckView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 08.07.2026.
//

import SwiftUI
import SwiftData

struct DeckView: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let verticalPadding: CGFloat = 6
        static let horizontalPadding: CGFloat = 8
        static let headerBottomPadding: CGFloat = 12
    }
    
    
    // MARK: - Properties
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var isPresentingCardEditor = false
    @State private var cardToEdit: Card?

    @AppStorage("deckCardSortOption")
    private var storedSortOption = CardSortOption.progress.rawValue
    
    @Bindable var deck: Deck
    
    
    // MARK: - Body
    
    var body: some View {
        List {
            Group {
                DeckHeaderView(
                    deck: deck,
                    sortOption: sortOptionBinding
                ) {
                    isPresentingCardEditor = true
                }
                .padding(.bottom, Constants.headerBottomPadding)
                .enclosingScrollTopEdgePinned()
                
                ForEach(sortedCards) { card in
                    Button {
                        cardToEdit = card
                    } label: {
                        CardRow(card: card)
                    }
                    .buttonStyle(.plain)
                }
                .onDelete(perform: deleteCard(indexes:))
                .padding(.vertical, Constants.verticalPadding)
                .padding(.horizontal, Constants.horizontalPadding)
            }
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .ignoresSafeArea(edges: .top)
        .navigationTitle(deck.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationLinkIndicatorVisibility(.hidden)
        .navigationDestination(isPresented: $isPresentingCardEditor) {
            CardEditor(deck: deck)
        }
        .navigationDestination(item: $cardToEdit) { card in
            CardEditor(deck: deck, card: card)
        }
        .scrollIndicators(.hidden)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                FavoriteButton(isFavorite: $deck.isFavorite)
                
                NavigationLink {
                    DeckEditor(
                        deck: deck,
                        onDeckDeleted: { dismiss() }
                    )
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
            }
        }
    }
    
    
    // MARK: - Actions
    private func deleteCard(indexes: IndexSet) {
        let visibleCards = sortedCards
        let cardsToDelete = indexes.compactMap { index in
            visibleCards.indices.contains(index) ? visibleCards[index] : nil
        }

        for card in cardsToDelete {
            let affectedTags = card.tags

            card.tags.removeAll()
            Tag.deleteOrphans(among: affectedTags, from: context)
            context.delete(card)
        }

        deck.updatedAt = Date()
    }


    // MARK: - Sorting
    private var sortOption: CardSortOption {
        CardSortOption(rawValue: storedSortOption) ?? .progress
    }

    private var sortOptionBinding: Binding<CardSortOption> {
        Binding(
            get: { sortOption },
            set: { option in
                withAnimation(.smooth(duration: 0.3)) {
                    storedSortOption = option.rawValue
                }
            }
        )
    }

    private var sortedCards: [Card] {
        sortOption.sorted(deck.cards)
    }
    
}





#Preview {
    NavigationStack {
        DeckView(deck: PreviewSampleData.shared.deck)
            .environment(AppSettingsStore())
            .modelContainer(PreviewSampleData.shared.modelContainer)
    }
}
