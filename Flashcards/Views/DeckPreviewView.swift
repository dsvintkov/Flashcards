//
//  DeckPreviewView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import SwiftUI

struct DeckPreviewView: View {
    let deck: Deck
    
    
    // MARK: - Body
    
    var body: some View {
        VStack {
            Image(deck.image ?? "question")
                .resizable()
                .scaledToFit()
            
            Text(deck.title)
                .font(.headline)
                .lineLimit(2)
            
            HStack {
                Spacer()
                
                Group {
                    Text("\(deck.cards.count)")
                    Image(systemName: "rectangle.stack")
                }
                .foregroundStyle(.green)
                
                Spacer()
                
                Image(systemName: "graduationcap")
                    .foregroundStyle(.blue)
                
                Spacer()
                
                Image(systemName: "checkmark.circle")
                    .foregroundStyle(.orange)
                
                Spacer()
            }
        }
    }
}

#Preview {
    let deck = Deck(title: "Test Deck")
    DeckPreviewView(deck: deck)
}
