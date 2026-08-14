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
        let searchText = normalizedHighlightedText
        
        guard !searchText.isEmpty else {
            return result
        }
        
        var searchRange = result.startIndex..<result.endIndex
        
        while let matchRange = result[searchRange].range(
            of: searchText,
            options: [.caseInsensitive, .diacriticInsensitive]
        ) {
            result[matchRange].inlinePresentationIntent = .stronglyEmphasized
            result[matchRange].foregroundColor = highlightColor
            
            searchRange = matchRange.upperBound..<result.endIndex
        }
        
        return result
    }

    private var normalizedHighlightedText: String {
        let value = highlightedText
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = value.split(
            maxSplits: 1,
            whereSeparator: { $0.isWhitespace }
        )

        guard parts.count == 2, parts[0].lowercased() == "to" else {
            return value
        }

        return String(parts[1])
    }
    
}





#Preview {
    HighlightedText(
        text: "He swimed in the beawer pool when she was swiming in the money",
        highlightedText: "to swim"
    )
}
