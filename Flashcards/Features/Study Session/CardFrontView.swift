//
//  CardFrontView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 01.07.2026.
//

import SwiftUI

struct CardFrontView: View {
    var image: String?
    let text: String
    
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 16) {
            if let image {
                Image(image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }
            Text(text)
                .font(.title)
        }
    }
}

#Preview("With image") {
    let card = Card.sampleData[0]
    
    CardFrontView(image: card.imagePath, text: card.front)
}

#Preview("Without image") {
    let card = Card.sampleData[1]
    
    CardFrontView(image: card.imagePath, text: card.front)
}
