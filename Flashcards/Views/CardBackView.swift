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
        VStack {
            Text(text)
                .font(.title)
            
            if let example {
                Text(example)
            }
        }
    }
}

#Preview {
    CardBackView(text: "Back text", example: "Loren ipsum dolor sit amet, consectetur adipiscing elit.")
}
