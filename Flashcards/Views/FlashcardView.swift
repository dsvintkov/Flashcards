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
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .rotation3DEffect(
            .degrees(isFlipped ? 180 : 0),
            axis: (x: 0, y: 1, z: 0)
        )
        .animation(.easeInOut(duration: 0.45), value: isFlipped)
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
