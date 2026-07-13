//
//  CardFrontView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 01.07.2026.
//

import SwiftUI

struct CardFrontView: View {
    var imageData: Data?
    let text: String
    
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 16) {
            StoredImage(imageData: imageData)
                .scaledToFit()

            Text(text)
                .font(.title)
        }
    }
}





#Preview("Without image") {
    let card = Card.sampleData[1]
    
    CardFrontView(imageData: card.imageData, text: card.front)
}
