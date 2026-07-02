//
//  FlashcardView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import SwiftUI

struct FlashcardView: View {
    
    let card: Card
    
    @State private var isFlipped: Bool = false
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            CardFrontView(image: card.imagePath, text: card.front)
                .opacity(isFlipped ? 0 : 1)
            
            CardBackView(text: card.back, example: card.example)
                .opacity(isFlipped ? 1 : 0)
        }
        .onTapGesture {
            isFlipped.toggle()
        }
    }
    
}

#Preview {
    let card = Card(
        front: "Front",
        back: "Back",
        imagePath: "question",
        example: "Example"
    )
    
    FlashcardView(card: card)
}
