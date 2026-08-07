//
//  TypingCardStack.swift
//  Flashcards
//
//  Created by Codex on 06.08.2026.
//

import SwiftUI

struct TypingCardStack: View {

    // MARK: - Private Constants
    private enum Constants {
        static let restingScale = 0.96
        static let restingVerticalOffset: CGFloat = 10
        static let restingOpacity = 0.72
        static let departingOpacity = 0.45
    }


    // MARK: - Properties
    let currentCard: PracticeSessionCard
    let nextCard: PracticeSessionCard?
    let horizontalOffset: CGFloat
    let rotation: Double
    let isTransitioning: Bool


    // MARK: - Body
    var body: some View {
        ZStack {
            if let nextCard {
                TypingPromptCard(sessionCard: nextCard)
                    .scaleEffect(isTransitioning ? 1 : Constants.restingScale)
                    .offset(
                        y: isTransitioning ? 0 : Constants.restingVerticalOffset
                    )
                    .opacity(isTransitioning ? 1 : Constants.restingOpacity)
                    .accessibilityHidden(true)
            }

            TypingPromptCard(sessionCard: currentCard)
                .offset(x: horizontalOffset)
                .rotationEffect(.degrees(rotation))
                .opacity(isTransitioning ? Constants.departingOpacity : 1)
                .zIndex(1)
        }
        .allowsHitTesting(false)
    }
}





#Preview {
    TypingCardStack(
        currentCard: PracticeSessionCard(
            card: Card.sampleData[0],
            initialSide: .front
        ),
        nextCard: PracticeSessionCard(
            card: Card.sampleData[1],
            initialSide: .front
        ),
        horizontalOffset: 70,
        rotation: 4,
        isTransitioning: false
    )
    .padding()
}
