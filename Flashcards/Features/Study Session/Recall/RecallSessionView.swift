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

    private func studyContent(
        for currentCard: PracticeSessionCard
    ) -> some View {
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
                    onReview: applyReview,
                    horizontalSwipeProgress: $horizontalSwipeProgress,
                    isTransitioning: $isCardTransitioning
                )
                .id(currentCard.id)

                RecallSessionControls(
                    canUndo: session.canUndo && !isCardTransitioning,
                    onUndo: undoLastReview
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

    private func undoLastReview() {
        do {
            try session.undo(modelContext: modelContext)
            horizontalSwipeProgress = 0
        } catch {
            assertionFailure("Failed to undo card review: \(error)")
        }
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
