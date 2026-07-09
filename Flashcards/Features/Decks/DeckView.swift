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
    }
    
    
    // MARK: - Properties
    let deck: Deck
    
    
    // MARK: - Body
    
    var body: some View {
        List {
            Group {
                DeckHeaderView(deck: deck)
                
                ForEach(deck.cards) { card in
                    CardRow(card: card)
                }
                .padding(.vertical, Constants.verticalPadding)
                .padding(.horizontal, Constants.horizontalPadding)
            }
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .navigationTitle(deck.title)
        .navigationBarTitleDisplayMode(.inline)
        .scrollIndicators(.hidden)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    DeckEditor(deck: deck)
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
            }
        }
    }
}





#Preview {
    NavigationStack {
        DeckView(deck: PreviewSampleData.shared.deck)
            .modelContainer(PreviewSampleData.shared.modelContainer)
    }
}
