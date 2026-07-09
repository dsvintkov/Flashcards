//
//  DeckPreviewView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import SwiftUI
import SwiftData

struct DeckPreviewView: View {
    let deck: Deck
    
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 8) {
            Image(deck.image ?? "question")
                .resizable()
                .scaledToFit()
                .frame(height: 180)
                .frame(maxWidth: .infinity)
            
            Text(deck.title)
                .font(.headline)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            
            HStack(spacing: 12) {
                Spacer()
                
                HStack(spacing: 0) {
                    Text("\(deck.cards.count)")
                    Image(systemName: "rectangle.stack")
                }
                .foregroundStyle(.green)
                
                Image(systemName: "graduationcap")
                    .foregroundStyle(.blue)
                
                Image(systemName: "checkmark.circle")
                    .foregroundStyle(.orange)
                
                Spacer()
            }
            .padding(.bottom, 8)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.black, lineWidth: 0.2)
        }
    }
}





#Preview {
    DeckPreviewView(deck: PreviewSampleData.shared.deck)
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
