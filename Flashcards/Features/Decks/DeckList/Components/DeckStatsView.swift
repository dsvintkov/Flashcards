//
//  DeckStatsView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 09.07.2026.
//

import SwiftUI

struct DeckStatsView: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let horizontalSpacing: CGFloat = 12
        static let spacingBetweenTextAndImage: CGFloat = 2
    }
    
    
    // MARK: - Properties
    let activeCardCount: Int
    let learningCardCount: Int
    let masteredCardCount: Int
    
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: Constants.horizontalSpacing) {
            Spacer()
            
            HStack(spacing: Constants.spacingBetweenTextAndImage) {
                Text("\(activeCardCount)")
                Image(systemName: "play")
            }
            .foregroundStyle(.accent)
            
            HStack(spacing: Constants.spacingBetweenTextAndImage) {
                Text("\(learningCardCount)")
                Image(systemName: "clock")
            }
            .foregroundStyle(.orange)
            
            HStack(spacing: Constants.spacingBetweenTextAndImage) {
                Text("\(masteredCardCount)")
                Image(systemName: "checkmark.circle")
            }
            .foregroundStyle(.green)
            
            Spacer()
        }
        .lineLimit(1)
    }
    
}





#Preview {
    DeckStatsView(
        activeCardCount: 23,
        learningCardCount: 12,
        masteredCardCount: 1
    )
}
