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
    
    @Bindable var deck: Deck
    
    
    // MARK: - Body
    
    var body: some View {
        List {
            Group {
                DeckHeaderView(deck: deck) {
                    isPresentingCardEditor = true
                }
                .padding(.bottom, Constants.headerBottomPadding)
                .enclosingScrollTopEdgePinned()
                
                ForEach(deck.cards) { card in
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
        for index in indexes {
            let card = deck.cards[index]
            let affectedTags = card.tags

            card.tags.removeAll()
            Tag.deleteOrphans(among: affectedTags, from: context)
            context.delete(card)
        }

        deck.updatedAt = Date()
    }
    
}





#Preview {
    NavigationStack {
        DeckView(deck: PreviewSampleData.shared.deck)
            .environment(AppSettingsStore())
            .modelContainer(PreviewSampleData.shared.modelContainer)
    }
}
