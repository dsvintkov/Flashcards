//
//  SwipeableRecallCard.swift
//  Flashcards
//
//  Created by Denis Svintkov on 30.07.2026.
//

import Foundation
import SwiftUI
import SwiftData

struct SwipeableRecallCard: View {

    // MARK: - Private Constants
    private enum Constants {
        static let swipeThreshold: CGFloat = 120
        static let cardExitOffset: CGFloat = 700
        static let transitionDuration = 0.2
        static let rotationDivisor: CGFloat = 24
    }


    // MARK: - Properties
    let sessionCard: PracticeSessionCard
    let answerFeedback: RecallAnswerFeedback?
    let onReview: (ReviewResult) -> Bool

    @Binding var horizontalSwipeProgress: CGFloat
    @Binding var isTransitioning: Bool

    @State private var dragOffset: CGSize = .zero

    private var currentHorizontalSwipeProgress: CGFloat {
        let horizontalDistance = dragOffset.width
        let verticalDistance = dragOffset.height

        guard abs(horizontalDistance) > abs(verticalDistance) else {
            return 0
        }

        return min(
            max(
                horizontalDistance / Constants.swipeThreshold,
                -1
            ),
            1
        )
    }

    private var downwardSwipeProgress: CGFloat {
        let horizontalDistance = dragOffset.width
        let verticalDistance = dragOffset.height

        guard
            verticalDistance > 0,
            abs(verticalDistance) > abs(horizontalDistance)
        else {
            return 0
        }

        return min(
            verticalDistance / Constants.swipeThreshold,
            1
        )
    }
    
    private var activeSwipeAction: RecallSwipeAction? {
        if downwardSwipeProgress > 0 {
            return .stopReviewing
        }

        if currentHorizontalSwipeProgress > 0 {
            return .gotIt
        }

        if currentHorizontalSwipeProgress < 0 {
            return .reviewAgain
        }

        return nil
    }
    
    private var swipeBorderOpacity: Double {
        let progress = max(
            abs(currentHorizontalSwipeProgress),
            downwardSwipeProgress
        )

        return Double(progress)
    }


    // MARK: - Body
    var body: some View {
        FlashcardView(
            card: sessionCard.card,
            initialSide: sessionCard.initialSide,
            revealsAnswer: answerFeedback != nil
        )
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    activeSwipeAction?.color.opacity(swipeBorderOpacity) ?? .clear,
                    lineWidth: 3
                )
        }
        .overlay {
            RecallSwipeActionOverlay(
                horizontalSwipeProgress: currentHorizontalSwipeProgress,
                downwardSwipeProgress: downwardSwipeProgress
            )
        }
        .overlay(alignment: .bottom) {
            if let answerFeedback {
                RecallAnswerFeedbackView(feedback: answerFeedback)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                    .transition(
                        .move(edge: .bottom)
                            .combined(with: .opacity)
                    )
                    .allowsHitTesting(false)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: answerFeedback)
        .offset(dragOffset)
        .rotationEffect(
            .degrees(
                Double(dragOffset.width / Constants.rotationDivisor)
            )
        )
        .gesture(cardDragGesture)
        .animation(
            .spring(response: 0.35, dampingFraction: 0.85),
            value: dragOffset
        )
        .allowsHitTesting(!isTransitioning)
    }


    // MARK: - Gestures
    private var cardDragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                guard !isTransitioning else { return }

                dragOffset = value.translation
                horizontalSwipeProgress = currentHorizontalSwipeProgress
            }
            .onEnded(handleSwipe)
    }


    // MARK: - Actions
    private func handleSwipe(_ value: DragGesture.Value) {
        guard !isTransitioning else { return }

        let horizontalDistance = value.translation.width
        let verticalDistance = value.translation.height

        if verticalDistance > Constants.swipeThreshold &&
            abs(verticalDistance) > abs(horizontalDistance) {
            completeSwipe(
                with: .retire,
                exitOffset: CGSize(
                    width: 0,
                    height: Constants.cardExitOffset
                )
            )
        } else if horizontalDistance > Constants.swipeThreshold {
            completeSwipe(
                with: .good,
                exitOffset: CGSize(
                    width: Constants.cardExitOffset,
                    height: 0
                )
            )
        } else if horizontalDistance < -Constants.swipeThreshold {
            completeSwipe(
                with: .again,
                exitOffset: CGSize(
                    width: -Constants.cardExitOffset,
                    height: 0
                )
            )
        } else {
            resetPosition()
        }
    }

    private func completeSwipe(with result: ReviewResult, exitOffset: CGSize) {
        isTransitioning = true
        dragOffset = exitOffset
        horizontalSwipeProgress = currentHorizontalSwipeProgress

        DispatchQueue.main.asyncAfter(
            deadline: .now() + Constants.transitionDuration
        ) {
            horizontalSwipeProgress = 0

            guard onReview(result) else {
                resetPosition()
                return
            }

            isTransitioning = false
        }
    }

    private func resetPosition() {
        dragOffset = .zero
        horizontalSwipeProgress = 0
        isTransitioning = false
    }
}





// MARK: - Preview

private struct SwipeableRecallCardPreview: View {
    @State private var horizontalSwipeProgress: CGFloat = 0
    @State private var isTransitioning = false

    var body: some View {
        SwipeableRecallCard(
            sessionCard: PracticeSessionCard(
                card: PreviewSampleData.shared.cards.first!,
                initialSide: .front
            ),
            answerFeedback: nil,
            onReview: { _ in true },
            horizontalSwipeProgress: $horizontalSwipeProgress,
            isTransitioning: $isTransitioning
        )
        .modelContainer(PreviewSampleData.shared.modelContainer)
        .padding()
    }
}



#Preview {
    SwipeableRecallCardPreview()
}
