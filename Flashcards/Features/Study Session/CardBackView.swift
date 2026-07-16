//
//  CardBackView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 01.07.2026.
//

import SwiftUI

struct CardBackView: View {
    var text: String
    var example: String?
    
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 16) {
            Text(text)
                .font(.title)
            
            if let example {
                Text(example)
                    .font(.callout.italic())
            }
        }
    }
}





#Preview("With example") {
    let card = Card.sampleData[0]
    
    CardBackView(text: card.back, example: card.example)
}

#Preview("Without example") {
    let card = Card.sampleData[2]
    
    CardBackView(text: card.back)
}

