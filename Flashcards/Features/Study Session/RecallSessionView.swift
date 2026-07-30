//
//  RecallSessionView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import SwiftUI
import SwiftData

struct RecallSessionView: View {

    private struct ReviewHistoryEntry {
        let cardIndex: Int
        let progressSnapshot: CardProgressSnapshot
        let result: ReviewResult
    }


    // MARK: - Private Constants
    private enum Constants {
        static let swipeThreshold: CGFloat = 120
        static let cardExitOffset: CGFloat = 700
    }


    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext
    
    let cards: [PracticeSessionCard]

    @State private var currentIndex = 0
    @State private var dragOffset: CGSize = .zero
    @State private var isTransitioning = false
    @State private var isSessionCompleted = false
    @State private var reviewHistory: [ReviewHistoryEntry] = []

    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        guard !isSessionCompleted else { return 1 }

        return Double(currentIndex + 1) / Double(cards.count)
    }

    private var answerCounts: (correct: Int, incorrect: Int) {
        var counts = (correct: 0, incorrect: 0)

        for entry in reviewHistory {
            switch entry.result {
            case .good:
                counts.correct += 1
            case .again:
                counts.incorrect += 1
            case .retire:
                break
            }
        }

        return counts
    }

    private var horizontalSwipeProgress: CGFloat {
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
        else { return 0 }

        return min(
            verticalDistance / Constants.swipeThreshold,
            1
        )
    }


    // MARK: - Body
    var body: some View {
        Group {
            if cards.isEmpty {
                ContentUnavailableView(
                    "No cards to study",
                    systemImage: "rectangle.stack"
                )
            } else if isSessionCompleted {
                sessionCompletionContent
            } else {
                VStack(spacing: 12) {
                    ProgressView(value: progress)
                        .progressViewStyle(.linear)

                    RecallSessionScoreView(
                        incorrectCount: answerCounts.incorrect,
                        correctCount: answerCounts.correct,
                        horizontalSwipeProgress: horizontalSwipeProgress
                    )

                    studyContent
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("\(currentIndex + 1) / \(cards.count)")
            }
        }
    }
    
    
    // MARK: - Content
    private var sessionCompletionContent: some View {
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
            .disabled(reviewHistory.isEmpty || isTransitioning)
        }
    }


    private var studyContent: some View {
        VStack(spacing: 32) {
            FlashcardView(
                card: cards[currentIndex].card,
                initialSide: cards[currentIndex].initialSide
            )
            .overlay {
                RecallSwipeActionOverlay(
                    horizontalSwipeProgress: horizontalSwipeProgress,
                    downwardSwipeProgress: downwardSwipeProgress
                )
            }
            .id(cards[currentIndex].id)
            .offset(dragOffset)
            .rotationEffect(.degrees(Double(dragOffset.width / 24)))    // поворачивает карту при свайпе
            .gesture(cardDragGesture)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: dragOffset)
            .allowsHitTesting(!isTransitioning)
            
            RecallSessionControls(
                canUndo: !reviewHistory.isEmpty && !isTransitioning,
                onUndo: undoLastReview
            )
        }
        .padding(.horizontal, 24)
    }


    // MARK: - Gestures
    private var cardDragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset = value.translation
            }
            .onEnded { value in
                handleSwipe(value)
            }
    }

    private func handleSwipe(_ value: DragGesture.Value) {
        guard !isTransitioning else { return }

        let horizontalDistance = value.translation.width
        let verticalDistance = value.translation.height

        if verticalDistance > Constants.swipeThreshold && abs(verticalDistance) > abs(horizontalDistance) {
            applyReview(.retire)
            moveToNextCard(exitOffset: CGSize(width: 0, height: Constants.cardExitOffset))
        } else if horizontalDistance > Constants.swipeThreshold {
            applyReview(.good)
            moveToNextCard(exitOffset: CGSize(width: Constants.cardExitOffset, height: 0))
        } else if horizontalDistance < -Constants.swipeThreshold {
            applyReview(.again)
            moveToNextCard(exitOffset: CGSize(width: -Constants.cardExitOffset, height: 0))
        } else {
            dragOffset = .zero
        }
    }

    private func applyReview(_ result: ReviewResult) {
        let card = cards[currentIndex].card
        let historyEntry = ReviewHistoryEntry(
            cardIndex: currentIndex,
            progressSnapshot: card.progress.makeSnapshot(),
            result: result
        )

        let scheduler = ReviewScheduler(
            configuration: ReviewSchedulerConfiguration()
        )

        scheduler.apply(
            result,
            to: card.progress,
            settings: settings.repetition
        )

        do {
            try modelContext.save()
            reviewHistory.append(historyEntry)
        } catch {
            card.progress.restore(from: historyEntry.progressSnapshot)
            assertionFailure("Failed to save card progress: \(error)")
        }
    }

    private func undoLastReview() {
        guard
            !isTransitioning,
            let historyEntry = reviewHistory.last,
            cards.indices.contains(historyEntry.cardIndex)
        else { return }

        let progress = cards[historyEntry.cardIndex].card.progress
        let reviewedSnapshot = progress.makeSnapshot()

        progress.restore(from: historyEntry.progressSnapshot)

        do {
            try modelContext.save()
            reviewHistory.removeLast()
            currentIndex = historyEntry.cardIndex
            isSessionCompleted = false
            dragOffset = .zero
        } catch {
            progress.restore(from: reviewedSnapshot)
            assertionFailure("Failed to undo card review: \(error)")
        }
    }

    private func moveToNextCard(exitOffset: CGSize) {
        isTransitioning = true
        dragOffset = exitOffset

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if currentIndex < cards.count - 1 {
                currentIndex += 1
            } else {
                isSessionCompleted = true
            }

            dragOffset = .zero
            isTransitioning = false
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
            .environment(AppSettingsStore())
            .modelContainer(PreviewSampleData.shared.modelContainer)
    }
}
