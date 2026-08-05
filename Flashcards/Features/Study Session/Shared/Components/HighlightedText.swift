//
//  HighlightedText.swift
//  Flashcards
//
//  Created by Denis Svintkov on 05.08.2026.
//

import SwiftUI

struct HighlightedText: View {
    
    // MARK: - Properties
    let text: String
    let highlightedText: String
    let highlightColor: Color
    
    
    // MARK: - Initialization
    init(
        text: String,
        highlightedText: String,
        highlightColor: Color = .accentColor
    ) {
        self.text = text
        self.highlightedText = highlightedText
        self.highlightColor = highlightColor
    }
    
    
    // MARK: - Body
    var body: some View {
        Text(formattedText)
    }
    
    
    // MARK: - Private Methods
    private var formattedText: AttributedString {
        var result = AttributedString(text)
        
        guard !highlightedText.isEmpty else {
            return result
        }
        
        var searchRange = result.startIndex..<result.endIndex
        
        while let matchRange = result[searchRange].range(
            of: highlightedText,
            options: [.caseInsensitive, .diacriticInsensitive]
        ) {
            result[matchRange].inlinePresentationIntent = .stronglyEmphasized
            result[matchRange].foregroundColor = highlightColor
            
            searchRange = matchRange.upperBound..<result.endIndex
        }
        
        return result
    }
    
}





#Preview {
    HighlightedText(
        text: "We saw the owl in the owl's nest.",
        highlightedText: "owl"
    )
}
