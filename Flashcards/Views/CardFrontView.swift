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

#Preview {
    CardFrontView(image: "question", text: "Front text")
}
