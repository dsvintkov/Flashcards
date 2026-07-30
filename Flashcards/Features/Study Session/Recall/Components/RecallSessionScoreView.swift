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
        static let restingBackgroundOpacity = 0.12
        static let activeBackgroundOpacity = 0.9
        static let restingBorderOpacity = 0.35
    }
    
    
    // MARK: - Properties
    let incorrectCount: Int
    let correctCount: Int
    let horizontalSwipeProgress: Double


    // MARK: - Initialization
    init(
        incorrectCount: Int,
        correctCount: Int,
        horizontalSwipeProgress: CGFloat = 0
    ) {
        self.incorrectCount = incorrectCount
        self.correctCount = correctCount
        self.horizontalSwipeProgress = min(
            max(Double(horizontalSwipeProgress), -1),
            1
        )
    }


    // MARK: - Body
    var body: some View {
        HStack(spacing: 16) {
            scoreBadge(
                count: incorrectCount,
                color: .orange,
                textOffset: Constants.textInset,
                activationProgress: max(0, -horizontalSwipeProgress)
            )
            .offset(x: -Constants.edgeOverlap)
            
            Spacer()
            
            scoreBadge(
                count: correctCount,
                color: .green,
                textOffset: -Constants.textInset,
                activationProgress: max(0, horizontalSwipeProgress)
            )
            .offset(x: Constants.edgeOverlap)
        }
        .frame(maxWidth: .infinity)
        .clipped()
    }


    // MARK: - UI Components
    private func scoreBadge(
        count: Int,
        color: Color,
        textOffset: CGFloat,
        activationProgress: Double
    ) -> some View {
        let backgroundOpacity =
            Constants.restingBackgroundOpacity +
            (
                Constants.activeBackgroundOpacity -
                Constants.restingBackgroundOpacity
            ) * activationProgress

        let borderOpacity =
            Constants.restingBorderOpacity +
            (1 - Constants.restingBorderOpacity) * activationProgress

        return ZStack {
            Text(count, format: .number)
                .foregroundStyle(color)
                .opacity(1 - activationProgress)
                .contentTransition(.numericText())
                .animation(.snappy, value: count)

            Text("+1")
                .foregroundStyle(.white)
                .opacity(activationProgress)
        }
            .font(.headline.monospacedDigit())
            .offset(x: textOffset)
            .frame(width: Constants.badgeWidth)
            .padding(.vertical, 9)
            .background(color.opacity(backgroundOpacity), in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(color.opacity(borderOpacity), lineWidth: 1)
            }
    }
    
}





#Preview {
    RecallSessionScoreView(
        incorrectCount: 2,
        correctCount: 5
    )
}
