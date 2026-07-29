//
//  RecallSessionScoreView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 29.07.2026.
//

import SwiftUI

struct RecallSessionScoreView: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let badgeWidth: CGFloat = 90
        static let edgeOverlap: CGFloat = 28
        static let textInset: CGFloat = 12
    }
    
    
    // MARK: - Properties
    let incorrectCount: Int
    let correctCount: Int


    // MARK: - Body
    var body: some View {
        HStack(spacing: 16) {
            scoreBadge(
                count: incorrectCount,
                color: .orange,
                textOffset: Constants.textInset
            )
            .offset(x: -Constants.edgeOverlap)
            
            Spacer(minLength: 0)
            
            scoreBadge(
                count: correctCount,
                color: .green,
                textOffset: -Constants.textInset
            )
            .offset(x: Constants.edgeOverlap)
        }
        .frame(maxWidth: .infinity)
        .clipped()
    }


    // MARK: - Components
    private func scoreBadge(
        count: Int,
        color: Color,
        textOffset: CGFloat
    ) -> some View {
        Text(count, format: .number)
            .font(.headline.monospacedDigit())
            .foregroundStyle(color)
            .offset(x: textOffset)
            .frame(width: Constants.badgeWidth)
            .padding(.vertical, 9)
            .background(color.opacity(0.12), in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(color.opacity(0.35), lineWidth: 1)
            }
            .contentTransition(.numericText())
            .animation(.snappy, value: count)
    }
    
}



#Preview {
    RecallSessionScoreView(
        incorrectCount: 2,
        correctCount: 5
    )
}
