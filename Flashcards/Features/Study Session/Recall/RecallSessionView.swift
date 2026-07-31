//
//  RecallSessionView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import SwiftUI
import SwiftData

struct RecallSessionView: View {

    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext

    @State private var session: RecallSessionState
    @State private var horizontalSwipeProgress: CGFloat = 0
    @State private var isCardTransitioning = false
    @State private var isAnswerInputPresented = false
    @State private var pendingTypedAnswer: String?
    @State private var answerFeedback: RecallAnswerFeedback?


    // MARK: - Initialization
    init(cards: [PracticeSessionCard]) {
        _session = State(
            initialValue: RecallSessionState(cards: cards)
        )
    }


    // MARK: - Body
    var body: some View {
        Group {
            if session.cards.isEmpty {
                emptyContent
            } else if session.isCompleted {
                completionContent
            } else if let currentCard = session.currentCard {
                studyContent(for: currentCard)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(
                    "\(session.displayedCardNumber) / \(session.cards.count)"
                )
            }
        }
        .sheet(
            isPresented: $isAnswerInputPresented,
            onDismiss: handlePendingTypedAnswer
        ) {
            if let sessionCard = session.currentCard {
                RecallAnswerInputView(
                    sessionCard: sessionCard,
                    onSubmit: { pendingTypedAnswer = $0 }
                )
                .presentationDetents([.height(260)])
                .presentationDragIndicator(.visible)
            }
        }
    }


    // MARK: - Content
    private var emptyContent: some View {
        ContentUnavailableView(
            "No cards to study",
            systemImage: "rectangle.stack"
        )
    }

    private var completionContent: some View {
        VStack {
            ContentUnavailableView(
                "Session completed",
                systemImage: "checkmark.circle"
            )

            Button(action: undoLastReview) {
                Label(
                    "Undo last review",
                    systemImage: "arrowshape.turn.up.backward"
                )
            }
            .buttonStyle(.bordered)
            .disabled(!session.canUndo || isCardTransitioning)
        }
    }

    private func studyContent(for currentCard: PracticeSessionCard) -> some View {
        VStack(spacing: 12) {
            ProgressView(value: session.progress)
                .progressViewStyle(.linear)

            RecallSessionScoreView(
                incorrectCount: session.answerCounts.incorrect,
                correctCount: session.answerCounts.correct,
                horizontalSwipeProgress: horizontalSwipeProgress
            )

            VStack(spacing: 32) {
                SwipeableRecallCard(
                    sessionCard: currentCard,
                    answerFeedback: answerFeedback,
                    onReview: applyReviewAndClearFeedback,
                    horizontalSwipeProgress: $horizontalSwipeProgress,
                    isTransitioning: $isCardTransitioning
                )
                .id(currentCard.id)

                RecallSessionControls(
                    canUndo: session.canUndo && !isCardTransitioning,
                    canEnterAnswer: answerFeedback == nil && !isCardTransitioning,
                    onUndo: undoLastReview,
                    onKeyboard: {
                        isAnswerInputPresented = true
                    }
                )
            }
            .padding(.horizontal, 24)
        }
    }


    // MARK: - Actions
    private func applyReview(_ result: ReviewResult) -> Bool {
        do {
            try session.applyReview(
                result,
                settings: settings.repetition,
                modelContext: modelContext
            )

            return true
        } catch {
            assertionFailure("Failed to save card progress: \(error)")
            return false
        }
    }

    private func applyReviewAndClearFeedback(_ result: ReviewResult) -> Bool {
        guard applyReview(result) else { return false }

        answerFeedback = nil
        pendingTypedAnswer = nil
        return true
    }

    private func undoLastReview() {
        do {
            try session.undo(modelContext: modelContext)
            horizontalSwipeProgress = 0
            answerFeedback = nil
            pendingTypedAnswer = nil
        } catch {
            assertionFailure("Failed to undo card review: \(error)")
        }
    }

    private func handlePendingTypedAnswer() {
        guard let answer = pendingTypedAnswer else { return }
        pendingTypedAnswer = nil

        guard let sessionCard = session.currentCard else { return }

        let expectedAnswer: String

        switch sessionCard.initialSide {
        case .front:
            expectedAnswer = sessionCard.card.back
        case .back:
            expectedAnswer = sessionCard.card.front
        }

        answerFeedback = RecallAnswerFeedback(
            enteredAnswer: answer,
            isCorrect: normalized(answer) == normalized(expectedAnswer)
        )
    }


    // MARK: - Helpers
    private func normalized(_ text: String) -> String {
        text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(
                options: [.caseInsensitive, .diacriticInsensitive],
                locale: .current
            )
    }

}





#Preview {
    NavigationStack {
        RecallSessionView(
            cards: PreviewSampleData.shared.cards.map {
                PracticeSessionCard(
                    card: $0,
                    initialSide: .front
                )
            }
        )
    }
    .environment(AppSettingsStore())
    .modelContainer(PreviewSampleData.shared.modelContainer)
}
