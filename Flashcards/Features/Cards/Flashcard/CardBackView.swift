//
//  CardBackView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 01.07.2026.
//

import SwiftUI

struct CardBackView: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let spacing: CGFloat = 16
        static let dividerWidth: CGFloat = 150
        static let exampleHorizontalPadding: CGFloat = 20
    }
    
    
    // MARK: - Properties
    let text: String
    let example: String?
    let highlightedText: String?
    let isInitial: Bool
    let secondaryColor: Color
    let dividerColor: Color
    let highlightColor: Color
    
    
    //MARK: - Initialization
    init(
        text: String,
        example: String? = nil,
        highlightedText: String? = nil,
        isInitial: Bool = false,
        secondaryColor: Color = .secondary,
        dividerColor: Color = .secondary.opacity(0.35),
        highlightColor: Color = .accentColor
    ) {
        self.text = text
        self.example = example
        self.highlightedText = highlightedText
        self.isInitial = isInitial
        self.secondaryColor = secondaryColor
        self.dividerColor = dividerColor
        self.highlightColor = highlightColor
    }
    
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: Constants.spacing) {
            Text(text)
                .font(.title)
            
            if !isInitial, let example {
                Divider()
                    .frame(width: Constants.dividerWidth)
                    .overlay(dividerColor)
                
                if let highlightedText {
                    HighlightedText(
                        text: example,
                        highlightedText: highlightedText,
                        highlightColor: highlightColor
                    )
                    .font(.callout.italic())
                    .foregroundStyle(secondaryColor)
                    .padding(.horizontal, Constants.exampleHorizontalPadding)
                } else {
                    Text(example)
                        .font(.callout.italic())
                        .foregroundStyle(secondaryColor)
                        .padding(.horizontal, Constants.exampleHorizontalPadding)
                }
            }
        }
    }
    
}





#Preview("With example") {
    let card = Card.sampleData[0]
    
    CardBackView(text: card.back, example: card.example, highlightedText: card.front)
}

#Preview("Without example") {
    let card = Card.sampleData[2]
    
    CardBackView(text: card.back)
}
